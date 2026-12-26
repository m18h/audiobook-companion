// Package extract runs one Gemini call per chapter: the chapter transcript
// plus the compact rolling registry in, a chapter summary plus entity
// mentions out. Spoiler-safe by construction — the model never sees text
// beyond the chapter being processed. Timestamps are anchored to verbatim
// quotes, never model-generated; merges are conservative.
package extract

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"regexp"
	"sort"
	"strings"
	"time"

	"github.com/google/uuid"

	"companion/server/internal/gemini"
	"companion/server/internal/store"
)

// PromptVersion: bump when the extraction prompt changes.
const PromptVersion = 3

// maxTranscriptChars caps the transcript sent per chapter: about 3.5 hours
// of narration (~50k tokens). Text past it is not analysed.
const maxTranscriptChars = 200_000

var schema = map[string]any{
	"type": "OBJECT",
	"properties": map[string]any{
		"chapter_summary": map[string]any{"type": "STRING"},
		"mentions": map[string]any{
			"type": "ARRAY",
			"items": map[string]any{
				"type": "OBJECT",
				"properties": map[string]any{
					"registry_id":           map[string]any{"type": "STRING"},
					"surface_name":          map[string]any{"type": "STRING"},
					"is_new":                map[string]any{"type": "BOOLEAN"},
					"kind":                  map[string]any{"type": "STRING", "enum": []string{"character", "place"}},
					"role":                  map[string]any{"type": "STRING"},
					"first_mention_quote":   map[string]any{"type": "STRING"},
					"descriptor":            map[string]any{"type": "STRING"},
					"description_as_of_now": map[string]any{"type": "STRING"},
				},
				// Everything: the model leaves optional fields out.
				"required": []string{"registry_id", "surface_name", "is_new", "kind", "role", "first_mention_quote", "descriptor", "description_as_of_now"},
			},
		},
	},
	"required": []string{"chapter_summary", "mentions"},
}

func prompt(title, author, registryJSON string, chapterNumber int, transcript string) string {
	return fmt.Sprintf(`You are analyzing an audiobook transcript, one chapter at a time, to build a
spoiler-safe companion. You are given chapter %[1]d ONLY.

BOOK: %[4]q by %[5]q. If you know this book, use that ONLY to spell names
correctly. Everything else must come from the transcript below: never state
or hint at anything that is not in it.

The transcript is automatic speech recognition. Names are often misspelled,
and the same name can be spelled differently from line to line and from
chapter to chapter ("Siobhan", "Shivon", "Chevonne").

Some of it may not be the story: credits, publisher announcements, adverts,
and trailers or excerpts for OTHER books. Leave all of that out of both the
summary and the mentions. If nothing here belongs to this book's story, return
an empty chapter_summary and no mentions.

KNOWN ENTITIES so far (registry; may be empty):
%[2]s

TASK:
1. Write chapter_summary: ONE sentence summarizing this chapter, revealing
   nothing beyond it.
2. List mentions: every named character and significant place that appears or
   is talked about in THIS chapter. Include the narrator when they are a
   character, and every registry entity that returns. One entry per entity.
   - First compare with the registry. A name that sounds alike, a nickname, a
     surname or a title can all mean a known entity: weigh who they are and
     who they are with. On a match set registry_id to that id and
     is_new=false.
   - Only when no known entity fits: is_new=true and registry_id="".
   - surface_name: the name, correctly spelled.
   - role: 2-4 words introducing them as at their first appearance (e.g.
     "knight of Charlemagne", "capital city"). Never something that is only
     revealed later in the chapter.
   - first_mention_quote: a snippet of ≤12 consecutive words from the
     transcript where the entity is first mentioned in this chapter, copied
     EXACTLY as transcribed, misspellings included.
   - descriptor: one line (≤12 words) describing the entity as of now.
   - description_as_of_now: 2-3 sentences describing the entity using ONLY
     what a listener knows by the END of this chapter.

TRANSCRIPT OF CHAPTER %[1]d:
%[3]s
`, chapterNumber, registryJSON, transcript, title, author)
}

// Generator is the Gemini seam.
type Generator interface {
	GenerateJSON(ctx context.Context, prompt string, schema map[string]any) (json.RawMessage, error)
}

// Store is the persistence seam (implemented by *store.Store).
type Store interface {
	SegmentsOfChapter(ctx context.Context, bookID string, chapterIdx int) ([]store.Segment, error)
	Entities(ctx context.Context, bookID string) ([]store.Entity, error)
	VersionsForBook(ctx context.Context, bookID string) ([]store.EntityVersion, error)
	LibraryBook(ctx context.Context, id string) (store.LibraryBook, error)
	ApplyExtraction(ctx context.Context, bookID string, chapterIdx int, summary string, entities []store.Entity, versions []store.EntityVersion) error
}

type Service struct {
	store Store
	gen   Generator
	Sleep func(ctx context.Context, d time.Duration) error
	NewID func() string
}

func New(st Store, gen Generator) *Service {
	return &Service{store: st, gen: gen, Sleep: sleepCtx, NewID: uuid.NewString}
}

// Result is the schema-validated model output.
type Result struct {
	ChapterSummary string    `json:"chapter_summary"`
	Mentions       []Mention `json:"mentions"`
}

type Mention struct {
	RegistryID         string `json:"registry_id"`
	SurfaceName        string `json:"surface_name"`
	IsNew              bool   `json:"is_new"`
	Kind               string `json:"kind"`
	Role               string `json:"role"`
	FirstMentionQuote  string `json:"first_mention_quote"`
	Descriptor         string `json:"descriptor"`
	DescriptionAsOfNow string `json:"description_as_of_now"`
}

// ParseResult schema-validates the model's JSON before anything is
// persisted: required keys present with the right types, kind in the enum.
func ParseResult(raw json.RawMessage) (Result, error) {
	var top map[string]json.RawMessage
	if err := json.Unmarshal(raw, &top); err != nil {
		return Result{}, invalid("not a JSON object")
	}
	var r Result
	if err := requireField(top, "chapter_summary", &r.ChapterSummary); err != nil {
		return Result{}, err
	}
	var mentions []map[string]json.RawMessage
	if err := requireField(top, "mentions", &mentions); err != nil {
		return Result{}, err
	}
	for i, m := range mentions {
		var x Mention
		for _, f := range []struct {
			key string
			dst any
		}{
			{"surface_name", &x.SurfaceName},
			{"is_new", &x.IsNew},
			{"kind", &x.Kind},
			{"descriptor", &x.Descriptor},
			{"description_as_of_now", &x.DescriptionAsOfNow},
		} {
			if err := requireField(m, f.key, f.dst); err != nil {
				return Result{}, fmt.Errorf("mentions[%d]: %w", i, err)
			}
		}
		for _, f := range []struct {
			key string
			dst *string
		}{
			{"registry_id", &x.RegistryID},
			{"role", &x.Role},
			{"first_mention_quote", &x.FirstMentionQuote},
		} {
			if v, ok := m[f.key]; ok && string(v) != "null" {
				if err := json.Unmarshal(v, f.dst); err != nil {
					return Result{}, fmt.Errorf("mentions[%d]: %w", i, invalid(f.key+" is not a string"))
				}
			}
		}
		if x.Kind != "character" && x.Kind != "place" {
			return Result{}, fmt.Errorf("mentions[%d]: %w", i, invalid("kind must be character|place"))
		}
		r.Mentions = append(r.Mentions, x)
	}
	return r, nil
}

func requireField(m map[string]json.RawMessage, key string, dst any) error {
	v, ok := m[key]
	if !ok || string(v) == "null" {
		return invalid("missing " + key)
	}
	if err := json.Unmarshal(v, dst); err != nil {
		return invalid(key + " has the wrong type")
	}
	return nil
}

func invalid(msg string) error {
	return &gemini.Error{Msg: "extraction response failed validation: " + msg}
}

// ExtractChapter processes one chapter. Gemini errors propagate typed (the
// scheduler handles retry/waiting states). A chapter without transcript is
// a no-op.
func (s *Service) ExtractChapter(ctx context.Context, bookID string, chapterIdx int) error {
	segments, err := s.store.SegmentsOfChapter(ctx, bookID, chapterIdx)
	if err != nil || len(segments) == 0 {
		return err
	}

	var b strings.Builder
	for _, sg := range segments {
		if b.Len() > maxTranscriptChars {
			break
		}
		b.WriteString(sg.Text)
		b.WriteByte('\n')
	}

	registry, err := s.store.Entities(ctx, bookID)
	if err != nil {
		return err
	}
	type regEntry struct {
		ID         string   `json:"id"`
		Name       string   `json:"name"`
		Kind       string   `json:"kind"`
		Aliases    []string `json:"aliases"`
		Descriptor string   `json:"descriptor"`
	}
	latest, err := s.latestDescriptors(ctx, bookID, chapterIdx)
	if err != nil {
		return err
	}
	reg := make([]regEntry, 0, len(registry))
	for _, e := range registry {
		descriptor := latest[e.ID]
		if descriptor == "" {
			descriptor = e.Role
		}
		reg = append(reg, regEntry{ID: e.ID, Name: e.Name, Kind: e.Kind, Aliases: nonNil(e.Aliases), Descriptor: descriptor})
	}
	regJSON, _ := json.Marshal(reg)

	book, err := s.store.LibraryBook(ctx, bookID)
	if err != nil && !errors.Is(err, store.ErrNotFound) {
		return err
	}
	raw, err := s.generateWithRetry(ctx, prompt(book.Title, book.Author, string(regJSON), chapterIdx+1, b.String()))
	if err != nil {
		return err
	}
	res, err := ParseResult(raw)
	if err != nil {
		return err
	}

	m := newMerger(registry, segments, chapterIdx, s.NewID)
	for _, mention := range res.Mentions {
		m.apply(mention)
	}
	entities, versions := m.changes()
	return s.store.ApplyExtraction(ctx, bookID, chapterIdx, res.ChapterSummary, entities, versions)
}

// latestDescriptors maps each entity to its newest one-line descriptor from
// before chapterIdx.
func (s *Service) latestDescriptors(ctx context.Context, bookID string, chapterIdx int) (map[string]string, error) {
	versions, err := s.store.VersionsForBook(ctx, bookID)
	if err != nil {
		return nil, err
	}
	out := map[string]string{}
	asOf := map[string]int{}
	for _, v := range versions {
		if prev, ok := asOf[v.EntityID]; v.AsOfChapter < chapterIdx && (!ok || v.AsOfChapter > prev) {
			asOf[v.EntityID], out[v.EntityID] = v.AsOfChapter, v.Descriptor
		}
	}
	return out, nil
}

// generateWithRetry waits out rate limits in-service (up to 3 retries)
// instead of burning the job's limited pipeline attempts on a spike.
func (s *Service) generateWithRetry(ctx context.Context, p string) (json.RawMessage, error) {
	for attempt := 0; ; attempt++ {
		raw, err := s.gen.GenerateJSON(ctx, p, schema)
		if err == nil {
			return raw, nil
		}
		ge, ok := gemini.AsError(err)
		if !ok || !ge.Rate || attempt >= 3 {
			return nil, err
		}
		if err := s.Sleep(ctx, 30*time.Second); err != nil {
			return nil, err
		}
	}
}

// merger applies mentions to an in-memory copy of the registry, then hands
// back every touched entity and version for one atomic write.
type merger struct {
	byID         map[string]*store.Entity
	order        []string // registry order (name-dedupe picks the first)
	touched      map[string]bool
	touchedOrder []string
	versions     map[string]store.EntityVersion
	vOrder       []string
	segments     []store.Segment
	chapterIdx   int
	newID        func() string
}

func newMerger(reg []store.Entity, segs []store.Segment, chapterIdx int, newID func() string) *merger {
	m := &merger{
		byID: map[string]*store.Entity{}, touched: map[string]bool{}, versions: map[string]store.EntityVersion{},
		segments: segs, chapterIdx: chapterIdx, newID: newID,
	}
	for i := range reg {
		e := reg[i]
		m.byID[e.ID] = &e
		m.order = append(m.order, e.ID)
	}
	return m
}

func (m *merger) apply(x Mention) {
	surface := strings.TrimSpace(x.SurfaceName)
	if surface == "" {
		return
	}
	kind := "character"
	if x.Kind == "place" {
		kind = "place"
	}
	role := strings.TrimSpace(x.Role)
	quote := strings.TrimSpace(x.FirstMentionQuote)
	descriptor := strings.TrimSpace(x.Descriptor)
	description := strings.TrimSpace(x.DescriptionAsOfNow)

	// Conservative merge: only trust a model-returned id that exists.
	var existing *store.Entity
	if !x.IsNew && x.RegistryID != "" {
		existing = m.byID[x.RegistryID]
	}
	if existing == nil {
		// New, or an unverifiable id: dedupe by exact (case-insensitive)
		// name within the same kind, never fuzzy.
		for _, id := range m.order {
			if e := m.byID[id]; e.Kind == kind && strings.EqualFold(e.Name, surface) {
				existing = e
				break
			}
		}
	}

	if existing != nil {
		if surface != existing.Name && !contains(existing.Aliases, surface) {
			existing.Aliases = append(existing.Aliases, surface)
		}
		if !containsInt(existing.ChapterIdxs, m.chapterIdx) {
			existing.ChapterIdxs = append(existing.ChapterIdxs, m.chapterIdx)
			sort.Ints(existing.ChapterIdxs)
		}
		// The role is shown as soon as the entity is met, so it stays the
		// introduction; later developments live in the gated versions.
		if existing.Role == "" {
			existing.Role = role
		}
		m.touch(existing.ID)
		m.version(existing.ID, descriptor, description)
		return
	}

	e := &store.Entity{
		ID: m.newID(), Kind: kind, Name: surface, Role: role,
		FirstHeardMs: FirstHeard(m.segments, quote, surface), FirstChapterIdx: m.chapterIdx,
		Aliases: []string{}, ChapterIdxs: []int{m.chapterIdx},
	}
	m.byID[e.ID] = e
	m.order = append(m.order, e.ID)
	m.touch(e.ID)
	m.version(e.ID, descriptor, description)
}

func (m *merger) touch(id string) {
	if !m.touched[id] {
		m.touched[id] = true
		m.touchedOrder = append(m.touchedOrder, id)
	}
}

func (m *merger) version(id, descriptor, description string) {
	if _, ok := m.versions[id]; !ok {
		m.vOrder = append(m.vOrder, id)
	}
	m.versions[id] = store.EntityVersion{EntityID: id, AsOfChapter: m.chapterIdx, Descriptor: descriptor, Description: description}
}

func (m *merger) changes() ([]store.Entity, []store.EntityVersion) {
	var es []store.Entity
	for _, id := range m.touchedOrder {
		es = append(es, *m.byID[id])
	}
	var vs []store.EntityVersion
	for _, id := range m.vOrder {
		vs = append(vs, m.versions[id])
	}
	return es, vs
}

var (
	nonAlnum = regexp.MustCompile(`[^a-z0-9 ]`)
	spaces   = regexp.MustCompile(`\s+`)
)

func norm(s string) string {
	s = strings.ToLower(s)
	s = nonAlnum.ReplaceAllString(s, "")
	s = spaces.ReplaceAllString(s, " ")
	return strings.TrimSpace(s)
}

// AnchorQuote locates a verbatim quote in the chapter's segments and
// returns the global-timeline start of the segment the match STARTS in.
// Matching is case/punctuation-normalized; falls back to the quote's first
// half. ok=false when not found (or the quote is too short to trust).
func AnchorQuote(segments []store.Segment, quote string) (int64, bool) {
	if quote == "" || len(segments) == 0 {
		return 0, false
	}
	q := norm(quote)
	if len(q) < 8 {
		return 0, false
	}
	var full strings.Builder
	starts := make([]int, len(segments))
	for i, s := range segments {
		starts[i] = full.Len()
		full.WriteString(norm(s.Text))
		full.WriteByte(' ')
	}
	text := full.String()
	at := strings.Index(text, q)
	if at < 0 {
		half := strings.TrimSpace(q[:len(q)/2])
		if len(half) < 8 {
			return 0, false
		}
		if at = strings.Index(text, half); at < 0 {
			return 0, false
		}
	}
	for i := len(starts) - 1; i >= 0; i-- {
		if at >= starts[i] {
			return segments[i].StartMs, true
		}
	}
	return 0, false
}

// FirstHeard is when an entity is first mentioned (never a model-generated
// time): where its quote is, else where its name is first spoken, else the
// chapter's last segment. Too late is safe, too early is a spoiler.
func FirstHeard(segments []store.Segment, quote, name string) int64 {
	if at, ok := AnchorQuote(segments, quote); ok {
		return at
	}
	// Case-sensitive: many names are also ordinary words.
	re := regexp.MustCompile(`\b` + regexp.QuoteMeta(name) + `\b`)
	for _, s := range segments {
		if re.MatchString(s.Text) {
			return s.StartMs
		}
	}
	return segments[len(segments)-1].StartMs
}

func contains(xs []string, s string) bool {
	for _, x := range xs {
		if x == s {
			return true
		}
	}
	return false
}

func containsInt(xs []int, n int) bool {
	for _, x := range xs {
		if x == n {
			return true
		}
	}
	return false
}

func nonNil(s []string) []string {
	if s == nil {
		return []string{}
	}
	return s
}

func sleepCtx(ctx context.Context, d time.Duration) error {
	t := time.NewTimer(d)
	defer t.Stop()
	select {
	case <-ctx.Done():
		return ctx.Err()
	case <-t.C:
		return nil
	}
}
