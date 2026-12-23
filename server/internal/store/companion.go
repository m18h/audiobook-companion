package store

import (
	"context"
	"database/sql"
	"encoding/json"
	"errors"
)

type Segment struct {
	ChapterIdx int
	StartMs    int64
	EndMs      int64
	Text       string
}

type Entity struct {
	ID              string
	BookID          string
	Kind            string // character|place
	Name            string
	Role            string
	FirstHeardMs    int64
	FirstChapterIdx int
	Aliases         []string
	ChapterIdxs     []int
}

type EntityVersion struct {
	EntityID    string
	AsOfChapter int
	Descriptor  string
	Description string
}

type Image struct {
	ID           string
	BookID       string
	Kind         string
	TargetID     string
	ChapterIdx   int
	VariantIndex int
	FilePath     string // relative to the data dir
	MimeType     string
	CacheKey     string
}

// --- chapters & segments ----------------------------------------------------

func (s *Store) Chapters(ctx context.Context, bookID string) ([]Chapter, error) {
	rows, err := s.r.QueryContext(ctx,
		`SELECT idx, title, start_ms, end_ms, summary, audio_ino FROM chapters WHERE book_id = ? ORDER BY idx`, bookID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []Chapter
	for rows.Next() {
		var c Chapter
		if err := rows.Scan(&c.Idx, &c.Title, &c.StartMs, &c.EndMs, &c.Summary, &c.AudioIno); err != nil {
			return nil, err
		}
		out = append(out, c)
	}
	return out, rows.Err()
}

// Chapter returns one chapter of a book.
func (s *Store) Chapter(ctx context.Context, bookID string, idx int) (Chapter, error) {
	var c Chapter
	err := s.r.QueryRowContext(ctx,
		`SELECT idx, title, start_ms, end_ms, summary, audio_ino FROM chapters WHERE book_id = ? AND idx = ?`, bookID, idx).
		Scan(&c.Idx, &c.Title, &c.StartMs, &c.EndMs, &c.Summary, &c.AudioIno)
	if errors.Is(err, sql.ErrNoRows) {
		return c, ErrNotFound
	}
	return c, err
}

// InsertSegments writes transcript segments (global timeline) in one
// transaction; rows with the same (chapter, startMs) are replaced.
func (s *Store) InsertSegments(ctx context.Context, bookID string, segs []Segment) error {
	if len(segs) == 0 {
		return nil
	}
	return s.write(ctx, func(tx *sql.Tx) error {
		rev, err := bumpRev(ctx, tx, bookID)
		if err != nil {
			return err
		}
		stmt, err := tx.PrepareContext(ctx, `
INSERT INTO segments (book_id, chapter_idx, start_ms, end_ms, content, rev) VALUES (?, ?, ?, ?, ?, ?)
ON CONFLICT(book_id, chapter_idx, start_ms) DO UPDATE SET end_ms = excluded.end_ms, content = excluded.content, rev = excluded.rev`)
		if err != nil {
			return err
		}
		defer stmt.Close()
		for _, sg := range segs {
			if _, err := stmt.ExecContext(ctx, bookID, sg.ChapterIdx, sg.StartMs, sg.EndMs, sg.Text, rev); err != nil {
				return err
			}
		}
		return nil
	})
}

func (s *Store) SegmentsOfChapter(ctx context.Context, bookID string, chapterIdx int) ([]Segment, error) {
	rows, err := s.r.QueryContext(ctx, `SELECT chapter_idx, start_ms, end_ms, content FROM segments
WHERE book_id = ? AND chapter_idx = ? ORDER BY start_ms`, bookID, chapterIdx)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []Segment
	for rows.Next() {
		var sg Segment
		if err := rows.Scan(&sg.ChapterIdx, &sg.StartMs, &sg.EndMs, &sg.Text); err != nil {
			return nil, err
		}
		out = append(out, sg)
	}
	return out, rows.Err()
}

// --- entities ---------------------------------------------------------------

func scanEntity(sc interface{ Scan(...any) error }) (Entity, error) {
	var e Entity
	var aliases, chapters string
	if err := sc.Scan(&e.ID, &e.BookID, &e.Kind, &e.Name, &e.Role, &e.FirstHeardMs, &e.FirstChapterIdx, &aliases, &chapters); err != nil {
		return e, err
	}
	if err := json.Unmarshal([]byte(aliases), &e.Aliases); err != nil {
		return e, err
	}
	if err := json.Unmarshal([]byte(chapters), &e.ChapterIdxs); err != nil {
		return e, err
	}
	if e.Aliases == nil {
		e.Aliases = []string{}
	}
	if e.ChapterIdxs == nil {
		e.ChapterIdxs = []int{}
	}
	return e, nil
}

const entityCols = `id, book_id, kind, name, role, first_heard_ms, first_chapter_idx, aliases_json, chapter_idxs_json`

// Entities returns the book's registry in creation order.
func (s *Store) Entities(ctx context.Context, bookID string) ([]Entity, error) {
	rows, err := s.r.QueryContext(ctx, `SELECT `+entityCols+` FROM entities WHERE book_id = ? ORDER BY rowid`, bookID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []Entity
	for rows.Next() {
		e, err := scanEntity(rows)
		if err != nil {
			return nil, err
		}
		out = append(out, e)
	}
	return out, rows.Err()
}

func (s *Store) VersionsForBook(ctx context.Context, bookID string) ([]EntityVersion, error) {
	rows, err := s.r.QueryContext(ctx, `SELECT entity_id, as_of_chapter, descriptor, description FROM entity_versions
WHERE book_id = ? ORDER BY entity_id, as_of_chapter`, bookID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []EntityVersion
	for rows.Next() {
		var v EntityVersion
		if err := rows.Scan(&v.EntityID, &v.AsOfChapter, &v.Descriptor, &v.Description); err != nil {
			return nil, err
		}
		out = append(out, v)
	}
	return out, rows.Err()
}

// ApplyExtraction persists one chapter's extraction result atomically: the
// chapter summary (when non-empty), every touched entity and its versions.
func (s *Store) ApplyExtraction(ctx context.Context, bookID string, chapterIdx int, summary string,
	entities []Entity, versions []EntityVersion) error {
	return s.write(ctx, func(tx *sql.Tx) error {
		rev, err := bumpRev(ctx, tx, bookID)
		if err != nil {
			return err
		}
		if summary != "" {
			if _, err := tx.ExecContext(ctx, `UPDATE chapters SET summary = ?, rev = ? WHERE book_id = ? AND idx = ?`,
				summary, rev, bookID, chapterIdx); err != nil {
				return err
			}
		}
		now := Now()
		for _, e := range entities {
			aliases, _ := json.Marshal(nonNil(e.Aliases))
			chapters, _ := json.Marshal(nonNilInts(e.ChapterIdxs))
			if _, err := tx.ExecContext(ctx, `
INSERT INTO entities (id, book_id, kind, name, role, first_heard_ms, first_chapter_idx, aliases_json, chapter_idxs_json, rev, updated_at)
VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
ON CONFLICT(id) DO UPDATE SET kind = excluded.kind, name = excluded.name, role = excluded.role,
  first_heard_ms = excluded.first_heard_ms, first_chapter_idx = excluded.first_chapter_idx,
  aliases_json = excluded.aliases_json, chapter_idxs_json = excluded.chapter_idxs_json,
  rev = excluded.rev, updated_at = excluded.updated_at`,
				e.ID, bookID, e.Kind, e.Name, e.Role, e.FirstHeardMs, e.FirstChapterIdx, string(aliases), string(chapters), rev, now); err != nil {
				return err
			}
		}
		for _, v := range versions {
			if _, err := tx.ExecContext(ctx, `
INSERT INTO entity_versions (entity_id, book_id, as_of_chapter, descriptor, description, rev) VALUES (?, ?, ?, ?, ?, ?)
ON CONFLICT(entity_id, as_of_chapter) DO UPDATE SET descriptor = excluded.descriptor,
  description = excluded.description, rev = excluded.rev`,
				v.EntityID, bookID, v.AsOfChapter, v.Descriptor, v.Description, rev); err != nil {
				return err
			}
		}
		return nil
	})
}

func nonNil(s []string) []string {
	if s == nil {
		return []string{}
	}
	return s
}

func nonNilInts(s []int) []int {
	if s == nil {
		return []int{}
	}
	return s
}

// --- images -----------------------------------------------------------------

const imageCols = `id, book_id, kind, target_id, chapter_idx, variant_index, file_path, mime_type, cache_key`

func scanImage(sc interface{ Scan(...any) error }) (Image, error) {
	var im Image
	err := sc.Scan(&im.ID, &im.BookID, &im.Kind, &im.TargetID, &im.ChapterIdx, &im.VariantIndex, &im.FilePath, &im.MimeType, &im.CacheKey)
	return im, err
}

// ImageFor looks an image up by its upsert key.
func (s *Store) ImageFor(ctx context.Context, bookID, kind, targetID string, variant int) (Image, error) {
	im, err := scanImage(s.r.QueryRowContext(ctx, `SELECT `+imageCols+` FROM images
WHERE book_id = ? AND kind = ? AND target_id = ? AND variant_index = ?`, bookID, kind, targetID, variant))
	if errors.Is(err, sql.ErrNoRows) {
		return im, ErrNotFound
	}
	return im, err
}

func (s *Store) ImageByID(ctx context.Context, bookID, id string) (Image, error) {
	im, err := scanImage(s.r.QueryRowContext(ctx, `SELECT `+imageCols+` FROM images WHERE book_id = ? AND id = ?`, bookID, id))
	if errors.Is(err, sql.ErrNoRows) {
		return im, ErrNotFound
	}
	return im, err
}

// UpsertImage writes an image row keyed by (book, kind, target, variant).
func (s *Store) UpsertImage(ctx context.Context, im Image) error {
	return s.write(ctx, func(tx *sql.Tx) error {
		rev, err := bumpRev(ctx, tx, im.BookID)
		if err != nil {
			return err
		}
		_, err = tx.ExecContext(ctx, `
INSERT INTO images (id, book_id, kind, target_id, chapter_idx, variant_index, file_path, mime_type, cache_key, rev, created_at)
VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
ON CONFLICT(book_id, kind, target_id, variant_index) DO UPDATE SET id = excluded.id, chapter_idx = excluded.chapter_idx,
  file_path = excluded.file_path, mime_type = excluded.mime_type, cache_key = excluded.cache_key,
  rev = excluded.rev, created_at = excluded.created_at`,
			im.ID, im.BookID, im.Kind, im.TargetID, im.ChapterIdx, im.VariantIndex, im.FilePath, im.MimeType, im.CacheKey, rev, Now())
		return err
	})
}

// --- delta sync -------------------------------------------------------------

// Companion is a (possibly delta) snapshot of a book's companion data.
type Companion struct {
	Book     Book
	Full     bool
	Chapters []Chapter
	Segments []Segment
	Entities []Entity
	Versions []EntityVersion
	Images   []Image
}

// CompanionSince reads the book's companion rows from one consistent
// snapshot. A full snapshot is returned when epoch mismatches the book's or
// since is nil; otherwise only rows with rev > *since.
func (s *Store) CompanionSince(ctx context.Context, bookID, epoch string, since *int64) (Companion, error) {
	var c Companion
	// Deferred transaction on the reader pool: WAL gives it one snapshot
	// from the first read on, so rows and the book's rev agree.
	tx, err := s.r.BeginTx(ctx, nil)
	if err != nil {
		return c, err
	}
	defer tx.Rollback()

	c.Book, err = scanBook(tx.QueryRowContext(ctx, `SELECT `+bookCols+` FROM books WHERE book_id = ?`, bookID))
	if errors.Is(err, sql.ErrNoRows) {
		return c, ErrNotFound
	}
	if err != nil {
		return c, err
	}
	var after int64 = -1
	c.Full = since == nil || epoch != c.Book.Epoch
	if !c.Full {
		after = *since
	}

	if c.Chapters, err = queryRows(ctx, tx, `SELECT idx, title, start_ms, end_ms, summary, audio_ino FROM chapters
WHERE book_id = ? AND rev > ? ORDER BY idx`, []any{bookID, after}, func(sc scanner) (Chapter, error) {
		var ch Chapter
		err := sc.Scan(&ch.Idx, &ch.Title, &ch.StartMs, &ch.EndMs, &ch.Summary, &ch.AudioIno)
		return ch, err
	}); err != nil {
		return c, err
	}
	if c.Segments, err = queryRows(ctx, tx, `SELECT chapter_idx, start_ms, end_ms, content FROM segments
WHERE book_id = ? AND rev > ? ORDER BY start_ms, chapter_idx`, []any{bookID, after}, func(sc scanner) (Segment, error) {
		var sg Segment
		err := sc.Scan(&sg.ChapterIdx, &sg.StartMs, &sg.EndMs, &sg.Text)
		return sg, err
	}); err != nil {
		return c, err
	}
	if c.Entities, err = queryRows(ctx, tx, `SELECT `+entityCols+` FROM entities
WHERE book_id = ? AND rev > ? ORDER BY rowid`, []any{bookID, after}, func(sc scanner) (Entity, error) {
		return scanEntity(sc)
	}); err != nil {
		return c, err
	}
	if c.Versions, err = queryRows(ctx, tx, `SELECT entity_id, as_of_chapter, descriptor, description FROM entity_versions
WHERE book_id = ? AND rev > ? ORDER BY entity_id, as_of_chapter`, []any{bookID, after}, func(sc scanner) (EntityVersion, error) {
		var v EntityVersion
		err := sc.Scan(&v.EntityID, &v.AsOfChapter, &v.Descriptor, &v.Description)
		return v, err
	}); err != nil {
		return c, err
	}
	if c.Images, err = queryRows(ctx, tx, `SELECT `+imageCols+` FROM images
WHERE book_id = ? AND rev > ? ORDER BY chapter_idx, kind, target_id, variant_index`, []any{bookID, after}, func(sc scanner) (Image, error) {
		return scanImage(sc)
	}); err != nil {
		return c, err
	}
	return c, nil
}

type scanner interface{ Scan(...any) error }

func queryRows[T any](ctx context.Context, tx *sql.Tx, q string, args []any, scan func(scanner) (T, error)) ([]T, error) {
	rows, err := tx.QueryContext(ctx, q, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := []T{}
	for rows.Next() {
		v, err := scan(rows)
		if err != nil {
			return nil, err
		}
		out = append(out, v)
	}
	return out, rows.Err()
}
