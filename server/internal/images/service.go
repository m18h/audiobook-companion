package images

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"os"
	"path/filepath"
	"sort"
	"strings"

	"github.com/google/uuid"

	"companion/server/internal/abs"
	"companion/server/internal/gemini"
	"companion/server/internal/store"
)

// MaxSubjectImagesPerChapter caps paid subject art per chapter on top of
// the chapter's own art: extraction is generous and every image is billed,
// so earliest-heard subjects win; the rest keep their placeholder.
const MaxSubjectImagesPerChapter = 4

// Store is the persistence seam (implemented by *store.Store).
type Store interface {
	Book(ctx context.Context, id string) (store.Book, error)
	LibraryBook(ctx context.Context, id string) (store.LibraryBook, error)
	LibraryBooksInSeries(ctx context.Context, seriesName string) ([]store.LibraryBook, error)
	UpsertLibraryBooks(ctx context.Context, books []store.LibraryBook) error
	Chapter(ctx context.Context, bookID string, idx int) (store.Chapter, error)
	Entities(ctx context.Context, bookID string) ([]store.Entity, error)
	VersionsForBook(ctx context.Context, bookID string) ([]store.EntityVersion, error)
	ImageFor(ctx context.Context, bookID, kind, targetID string, variant int) (store.Image, error)
	UpsertImage(ctx context.Context, im store.Image) error
}

// ABS is the cover/series seam (implemented by *abs.Client, server key).
type ABS interface {
	SeriesItems(ctx context.Context, libraryID, seriesID string) ([]abs.ItemSummary, error)
	Fetch(ctx context.Context, pathAndQuery string) ([]byte, string, error)
}

// Generator is the Gemini seam.
type Generator interface {
	GenerateImage(ctx context.Context, prompt string, refs []gemini.InlineData, aspectRatio string) (gemini.Image, error)
}

type Service struct {
	store   Store
	abs     ABS
	gen     Generator
	dataDir string
	dryRun  bool
	log     *slog.Logger
}

func New(st Store, a ABS, gen Generator, dataDir string, dryRun bool, log *slog.Logger) *Service {
	return &Service{store: st, abs: a, gen: gen, dataDir: dataDir, dryRun: dryRun, log: log}
}

// BookImagesDir is the relative (to the data dir) directory of a book's art.
func BookImagesDir(bookID string) string { return filepath.Join("books", bookID, "images") }

// GenerateForChapter draws what becomes visible when chapterIdx unlocks:
// the chapter's key-scene art plus portraits/places for subjects first
// heard in it. Each prompt carries only this chapter's summary and the
// subject's description as of this chapter.
func (s *Service) GenerateForChapter(ctx context.Context, bookID string, chapterIdx int, activity func(string)) error {
	if activity == nil {
		activity = func(string) {}
	}
	book, err := s.store.Book(ctx, bookID)
	if err != nil {
		return err
	}
	chapter, err := s.store.Chapter(ctx, bookID, chapterIdx)
	if errors.Is(err, store.ErrNotFound) {
		return nil
	} else if err != nil {
		return err
	}
	lib, err := s.store.LibraryBook(ctx, bookID)
	if err != nil && !errors.Is(err, store.ErrNotFound) {
		return err
	}
	title := lib.Title
	if title == "" {
		title = "this book"
	}

	refs, err := s.styleReferences(ctx, bookID, lib)
	if err != nil {
		return err
	}
	g := &generation{svc: s, bookID: bookID, style: book.ArtStyle, refs: refs}

	// 1. Chapter art. No summary means no speech (credits, music): nothing
	// to draw, so nothing to pay for.
	if chapter.Summary != "" {
		activity(fmt.Sprintf("Drawing Ch. %d", chapterIdx+1))
		if err := g.one(ctx, ChapterArt, fmt.Sprintf("ch%d", chapterIdx), chapterIdx, BuildPrompt(PromptInput{
			Kind: ChapterArt, Style: book.ArtStyle, BookTitle: title, Author: lib.Author,
			ChapterNumber: chapterIdx + 1, ChapterTitle: chapter.Title, ChapterSummary: chapter.Summary,
		})); err != nil {
			return err
		}
	}

	// 2. Subjects introduced in this chapter, earliest heard first.
	entities, err := s.store.Entities(ctx, bookID)
	if err != nil {
		return err
	}
	versions, err := s.store.VersionsForBook(ctx, bookID)
	if err != nil {
		return err
	}
	var subjects []store.Entity
	for _, e := range entities {
		if e.FirstChapterIdx == chapterIdx {
			subjects = append(subjects, e)
		}
	}
	sort.SliceStable(subjects, func(i, j int) bool { return subjects[i].FirstHeardMs < subjects[j].FirstHeardMs })
	if len(subjects) > MaxSubjectImagesPerChapter {
		subjects = subjects[:MaxSubjectImagesPerChapter]
	}
	for _, e := range subjects {
		// The description as of this chapter — never the latest (a later
		// version can describe things the listener hasn't reached).
		var asOf *store.EntityVersion
		for i := range versions {
			v := &versions[i]
			if v.EntityID == e.ID && v.AsOfChapter <= chapterIdx && (asOf == nil || v.AsOfChapter > asOf.AsOfChapter) {
				asOf = v
			}
		}
		kind := Portrait
		if e.Kind == "place" {
			kind = PlaceArt
		}
		role, desc := e.Role, ""
		if asOf != nil {
			if asOf.Descriptor != "" {
				role = asOf.Descriptor
			}
			desc = asOf.Description
		}
		activity("Drawing " + e.Name)
		if err := g.one(ctx, kind, e.ID, chapterIdx, BuildPrompt(PromptInput{
			Kind: kind, Style: book.ArtStyle, BookTitle: title, Author: lib.Author,
			EntityName: e.Name, EntityRole: role, EntityDescription: desc,
		})); err != nil {
			return err
		}
	}
	return nil
}

// styleReferences returns cover paths: own cover first, then series
// siblings by number proximity (capped). Sibling metadata is refreshed from
// ABS when possible; a failure falls back to what's cached.
func (s *Service) styleReferences(ctx context.Context, bookID string, own store.LibraryBook) ([]string, error) {
	if own.BookID == "" {
		return nil, nil
	}
	var siblings []store.LibraryBook
	if own.SeriesName != nil && *own.SeriesName != "" {
		if own.SeriesID != nil && *own.SeriesID != "" && own.LibraryID != "" {
			items, err := s.abs.SeriesItems(ctx, own.LibraryID, *own.SeriesID)
			if err != nil {
				if ctx.Err() != nil {
					return nil, ctx.Err()
				}
				s.log.Warn("series sibling refresh failed", "book", bookID, "err", err)
			} else {
				var rows []store.LibraryBook
				for _, it := range items {
					if it.ID == bookID {
						continue
					}
					rows = append(rows, LibraryRow(it, *own.SeriesName))
				}
				if err := s.store.UpsertLibraryBooks(ctx, rows); err != nil {
					return nil, err
				}
			}
		}
		all, err := s.store.LibraryBooksInSeries(ctx, *own.SeriesName)
		if err != nil {
			return nil, err
		}
		for _, b := range all {
			if b.BookID != bookID {
				siblings = append(siblings, b)
			}
		}
	}
	ordered := OrderStyleReferences(own, siblings, own.SeriesNum,
		func(b store.LibraryBook) *int { return b.SeriesNum }, MaxStyleReferences)
	out := make([]string, len(ordered))
	for i, b := range ordered {
		out[i] = abs.CoverPath(b.BookID, 800, b.CoverUpdatedAt)
	}
	return out, nil
}

// LibraryRow maps ABS item metadata to a library cache row; seriesName
// overrides the item's own (siblings are grouped under the owner's name).
func LibraryRow(it abs.ItemSummary, seriesName string) store.LibraryBook {
	row := store.LibraryBook{
		BookID: it.ID, LibraryID: it.LibraryID, Title: it.Title, Author: it.Author, SeriesNum: it.SeriesNum,
	}
	if it.UpdatedAt != 0 {
		row.CoverUpdatedAt = new(it.UpdatedAt)
	}
	if it.SeriesID != "" {
		row.SeriesID = new(it.SeriesID)
	}
	if seriesName == "" {
		seriesName = it.SeriesName
	}
	if seriesName != "" {
		row.SeriesName = &seriesName
	}
	return row
}

// generation holds per-chapter state; reference bytes are fetched lazily,
// only once something actually needs drawing.
type generation struct {
	svc      *Service
	bookID   string
	style    string
	refs     []string
	refBytes []gemini.InlineData
	fetched  bool
}

func (g *generation) references(ctx context.Context) []gemini.InlineData {
	if g.fetched {
		return g.refBytes
	}
	g.fetched = true
	for _, path := range g.refs {
		b, mime, err := g.svc.abs.Fetch(ctx, path)
		if err != nil || len(b) == 0 {
			// A cover that fails to load is skipped, not fatal.
			g.svc.log.Warn("reference cover failed", "book", g.bookID, "err", err)
			continue
		}
		g.refBytes = append(g.refBytes, gemini.InlineData{MimeType: mime, Data: b})
	}
	return g.refBytes
}

// one: cache-key check → prompt log → Gemini → file → row.
func (g *generation) one(ctx context.Context, kind Kind, targetID string, chapterIdx int, prompt string) error {
	s := g.svc
	key := CacheKey(prompt, g.style, g.refs, gemini.ImageModel)
	existing, err := s.store.ImageFor(ctx, g.bookID, string(kind), targetID, 0)
	if err != nil && !errors.Is(err, store.ErrNotFound) {
		return err
	}
	if err == nil && existing.CacheKey == key {
		if _, statErr := os.Stat(filepath.Join(s.dataDir, existing.FilePath)); statErr == nil {
			return nil // cached: no-op
		}
	}

	// Always logged in full so prompt wording is reviewable.
	s.log.Info("image prompt", "book", g.bookID, "kind", string(kind), "target", targetID,
		"refs", len(g.refs), "cacheKey", key[:12], "promptVersion", PromptVersion, "prompt", prompt)
	if s.dryRun {
		s.log.Info("image dry run — skipping generation", "book", g.bookID, "kind", string(kind), "target", targetID)
		return nil
	}

	img, err := s.gen.GenerateImage(ctx, prompt, g.references(ctx), kind.AspectRatio())
	if err != nil {
		return err
	}
	rel := filepath.Join(BookImagesDir(g.bookID), kind.Slug()+"_"+targetID+"."+extFor(img.MimeType))
	full := filepath.Join(s.dataDir, rel)
	if err := os.MkdirAll(filepath.Dir(full), 0o755); err != nil {
		return err
	}
	tmp := full + ".tmp"
	if err := os.WriteFile(tmp, img.Bytes, 0o644); err != nil {
		return err
	}
	if err := os.Rename(tmp, full); err != nil {
		return err
	}
	// A fresh id per written image: clients cache art by URL (= id), so a
	// redraw must never reuse the old one.
	if err := s.store.UpsertImage(ctx, store.Image{
		ID: uuid.NewString(), BookID: g.bookID, Kind: string(kind), TargetID: targetID, ChapterIdx: chapterIdx,
		VariantIndex: 0, FilePath: rel, MimeType: img.MimeType, CacheKey: key,
	}); err != nil {
		return err
	}
	// An older file with a different extension is now orphaned.
	if existing.FilePath != "" && existing.FilePath != rel {
		os.Remove(filepath.Join(s.dataDir, existing.FilePath))
	}
	s.log.Info("image written", "book", g.bookID, "file", rel, "kb", len(img.Bytes)/1024)
	return nil
}

func extFor(mime string) string {
	switch {
	case strings.Contains(mime, "jpeg"), strings.Contains(mime, "jpg"):
		return "jpg"
	case strings.Contains(mime, "webp"):
		return "webp"
	default:
		return "png"
	}
}
