// Package store is the server's SQLite persistence: the job queue, the
// companion data the app syncs, and the global monotonic rev counter that
// makes delta sync possible.
//
// Every write transaction that touches companion rows (chapters, segments,
// entities, versions, images) bumps the global rev once and stamps each row
// it writes with it; the book row's `rev` tracks the newest such stamp.
// Deletions are never delta-synced: they change the book's epoch, which
// forces clients into a full resync.
package store

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"net/url"
	"time"

	_ "modernc.org/sqlite" // pure-Go driver, CGO_ENABLED=0 builds
)

// Store wraps a single-writer connection (immediate transactions, so write
// transactions never deadlock on lock upgrades) and a reader pool.
type Store struct {
	w *sql.DB
	r *sql.DB
}

// ErrNotFound is returned when a requested row does not exist.
var ErrNotFound = errors.New("not found")

// Open opens (creating if needed) the database at path and migrates it.
func Open(ctx context.Context, path string) (*Store, error) {
	dsn := func(extra string) string {
		q := url.Values{}
		q.Add("_pragma", "journal_mode(WAL)")
		q.Add("_pragma", "busy_timeout(10000)")
		q.Add("_pragma", "foreign_keys(1)")
		q.Add("_pragma", "synchronous(NORMAL)")
		if extra != "" {
			q.Add("_txlock", extra)
		}
		return "file:" + path + "?" + q.Encode()
	}
	w, err := sql.Open("sqlite", dsn("immediate"))
	if err != nil {
		return nil, err
	}
	w.SetMaxOpenConns(1)
	if err := migrate(ctx, w); err != nil {
		w.Close()
		return nil, fmt.Errorf("migrate: %w", err)
	}
	r, err := sql.Open("sqlite", dsn(""))
	if err != nil {
		w.Close()
		return nil, err
	}
	r.SetMaxOpenConns(4)
	return &Store{w: w, r: r}, nil
}

func (s *Store) Close() error {
	return errors.Join(s.r.Close(), s.w.Close())
}

// Now is the wall clock in ms (overridable in tests).
var Now = func() int64 { return time.Now().UnixMilli() }

// migrations[i] upgrades user_version i → i+1. Append only.
var migrations = []string{
	`
CREATE TABLE rev_counter (
  id  INTEGER PRIMARY KEY CHECK (id = 1),
  rev INTEGER NOT NULL
);
INSERT INTO rev_counter (id, rev) VALUES (1, 0);

CREATE TABLE settings (
  k TEXT PRIMARY KEY,
  v TEXT NOT NULL
);

CREATE TABLE books (
  book_id    TEXT PRIMARY KEY,
  status     TEXT NOT NULL,           -- queued|processing|ready|failed
  error      TEXT,
  epoch      TEXT NOT NULL,           -- changes on wipe / images reprocess
  art_style  TEXT NOT NULL,
  rev        INTEGER NOT NULL DEFAULT 0, -- newest companion-row rev
  updated_at INTEGER NOT NULL
);

-- ABS metadata for processed books and their series siblings (image style
-- references: own cover + nearest series siblings).
CREATE TABLE library_books (
  book_id          TEXT PRIMARY KEY,
  library_id       TEXT NOT NULL DEFAULT '',
  title            TEXT NOT NULL,
  author           TEXT NOT NULL DEFAULT '',
  series_id        TEXT,
  series_name      TEXT,
  series_num       INTEGER,
  cover_updated_at INTEGER,
  updated_at       INTEGER NOT NULL
);
CREATE INDEX library_books_series ON library_books(series_name);

CREATE TABLE chapters (
  book_id   TEXT NOT NULL,
  idx       INTEGER NOT NULL,
  title     TEXT NOT NULL,
  start_ms  INTEGER NOT NULL,
  end_ms    INTEGER NOT NULL,
  summary   TEXT NOT NULL DEFAULT '',
  audio_ino TEXT,
  rev       INTEGER NOT NULL,
  PRIMARY KEY (book_id, idx)
);

CREATE TABLE segments (
  book_id     TEXT NOT NULL,
  chapter_idx INTEGER NOT NULL,
  start_ms    INTEGER NOT NULL,
  end_ms      INTEGER NOT NULL,
  content     TEXT NOT NULL,
  rev         INTEGER NOT NULL,
  UNIQUE (book_id, chapter_idx, start_ms)
);
CREATE INDEX segments_rev ON segments(book_id, rev);

CREATE TABLE entities (
  id                TEXT PRIMARY KEY,
  book_id           TEXT NOT NULL,
  kind              TEXT NOT NULL,     -- character|place
  name              TEXT NOT NULL,
  role              TEXT NOT NULL DEFAULT '',
  first_heard_ms    INTEGER NOT NULL,
  first_chapter_idx INTEGER NOT NULL,
  aliases_json      TEXT NOT NULL DEFAULT '[]',
  chapter_idxs_json TEXT NOT NULL DEFAULT '[]',
  rev               INTEGER NOT NULL,
  updated_at        INTEGER NOT NULL
);
CREATE INDEX entities_book ON entities(book_id, rev);

CREATE TABLE entity_versions (
  entity_id     TEXT NOT NULL,
  book_id       TEXT NOT NULL,
  as_of_chapter INTEGER NOT NULL,
  descriptor    TEXT NOT NULL,
  description   TEXT NOT NULL,
  rev           INTEGER NOT NULL,
  PRIMARY KEY (entity_id, as_of_chapter)
);
CREATE INDEX entity_versions_book ON entity_versions(book_id, rev);

CREATE TABLE jobs (
  id          TEXT PRIMARY KEY,
  book_id     TEXT NOT NULL,
  chapter_idx INTEGER NOT NULL,
  type        TEXT NOT NULL,   -- downloadFile|transcribeChapter|extractEntities|generateImages
  state       TEXT NOT NULL,   -- pending|running|done|failed|waitingKey
  attempt     INTEGER NOT NULL DEFAULT 0,
  error       TEXT,
  updated_at  INTEGER NOT NULL,
  UNIQUE (book_id, chapter_idx, type)
);
CREATE INDEX jobs_state ON jobs(state);

CREATE TABLE images (
  id            TEXT PRIMARY KEY,
  book_id       TEXT NOT NULL,
  kind          TEXT NOT NULL,   -- chapterArt|portrait|placeArt|altLook
  target_id     TEXT NOT NULL,   -- entity id, or ch<N> for chapter art
  chapter_idx   INTEGER NOT NULL,
  variant_index INTEGER NOT NULL DEFAULT 0,
  file_path     TEXT NOT NULL,   -- relative to the data dir
  mime_type     TEXT NOT NULL,
  cache_key     TEXT NOT NULL,
  rev           INTEGER NOT NULL,
  created_at    INTEGER NOT NULL,
  UNIQUE (book_id, kind, target_id, variant_index)
);
CREATE INDEX images_book ON images(book_id, rev);
`,
	// A chapter is a list of audio pieces instead of one whole file.
	`
ALTER TABLE chapters ADD COLUMN audio TEXT NOT NULL DEFAULT '[]';
UPDATE chapters SET audio = json_array(json_object('ino', audio_ino, 'atMs', start_ms)) WHERE audio_ino IS NOT NULL;
ALTER TABLE chapters DROP COLUMN audio_ino;
`,
}

func migrate(ctx context.Context, db *sql.DB) error {
	var v int
	if err := db.QueryRowContext(ctx, `PRAGMA user_version`).Scan(&v); err != nil {
		return err
	}
	if v > len(migrations) {
		return fmt.Errorf("database schema v%d is newer than this server (v%d)", v, len(migrations))
	}
	for i := v; i < len(migrations); i++ {
		tx, err := db.BeginTx(ctx, nil)
		if err != nil {
			return err
		}
		if _, err := tx.ExecContext(ctx, migrations[i]); err != nil {
			tx.Rollback()
			return fmt.Errorf("v%d→v%d: %w", i, i+1, err)
		}
		if _, err := tx.ExecContext(ctx, fmt.Sprintf(`PRAGMA user_version = %d`, i+1)); err != nil {
			tx.Rollback()
			return err
		}
		if err := tx.Commit(); err != nil {
			return err
		}
	}
	return nil
}

// write runs fn in an immediate write transaction.
func (s *Store) write(ctx context.Context, fn func(tx *sql.Tx) error) error {
	tx, err := s.w.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	if err := fn(tx); err != nil {
		tx.Rollback()
		return err
	}
	return tx.Commit()
}

// bumpRev increments the global rev and stamps the book row with it.
// Call once per write transaction that touches companion rows of bookID.
func bumpRev(ctx context.Context, tx *sql.Tx, bookID string) (int64, error) {
	var rev int64
	if err := tx.QueryRowContext(ctx,
		`UPDATE rev_counter SET rev = rev + 1 WHERE id = 1 RETURNING rev`).Scan(&rev); err != nil {
		return 0, err
	}
	if _, err := tx.ExecContext(ctx,
		`UPDATE books SET rev = ?, updated_at = ? WHERE book_id = ?`, rev, Now(), bookID); err != nil {
		return 0, err
	}
	return rev, nil
}

// --- settings ---------------------------------------------------------------

func (s *Store) Setting(ctx context.Context, k string) (string, bool, error) {
	var v string
	err := s.r.QueryRowContext(ctx, `SELECT v FROM settings WHERE k = ?`, k).Scan(&v)
	if errors.Is(err, sql.ErrNoRows) {
		return "", false, nil
	}
	return v, err == nil, err
}

func (s *Store) SetSetting(ctx context.Context, k, v string) error {
	_, err := s.w.ExecContext(ctx,
		`INSERT INTO settings (k, v) VALUES (?, ?) ON CONFLICT(k) DO UPDATE SET v = excluded.v`, k, v)
	return err
}
