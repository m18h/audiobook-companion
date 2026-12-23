package store

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"strings"

	"github.com/google/uuid"
)

// Book statuses (contract).
const (
	StatusQueued     = "queued"
	StatusProcessing = "processing"
	StatusReady      = "ready"
	StatusFailed     = "failed"
)

// Job types and states (contract).
const (
	JobDownload   = "downloadFile"
	JobTranscribe = "transcribeChapter"
	JobExtract    = "extractEntities"
	JobImages     = "generateImages"

	JobPending    = "pending"
	JobRunning    = "running"
	JobDone       = "done"
	JobFailed     = "failed"
	JobWaitingKey = "waitingKey"
)

// JobOrder is the per-chapter DAG, in dependency order.
var JobOrder = []string{JobDownload, JobTranscribe, JobExtract, JobImages}

type Book struct {
	BookID    string
	Status    string
	Error     *string
	Epoch     string
	ArtStyle  string
	Rev       int64
	UpdatedAt int64
}

type LibraryBook struct {
	BookID         string
	LibraryID      string
	Title          string
	Author         string
	SeriesID       *string
	SeriesName     *string
	SeriesNum      *int
	CoverUpdatedAt *int64
}

type Job struct {
	ID         string
	BookID     string
	ChapterIdx int
	Type       string
	State      string
	Attempt    int
	Error      *string
	UpdatedAt  int64
}

// --- books ------------------------------------------------------------------

const bookCols = `book_id, status, error, epoch, art_style, rev, updated_at`

func scanBook(sc interface{ Scan(...any) error }) (Book, error) {
	var b Book
	err := sc.Scan(&b.BookID, &b.Status, &b.Error, &b.Epoch, &b.ArtStyle, &b.Rev, &b.UpdatedAt)
	return b, err
}

func (s *Store) Book(ctx context.Context, id string) (Book, error) {
	b, err := scanBook(s.r.QueryRowContext(ctx, `SELECT `+bookCols+` FROM books WHERE book_id = ?`, id))
	if errors.Is(err, sql.ErrNoRows) {
		return Book{}, ErrNotFound
	}
	return b, err
}

func (s *Store) Books(ctx context.Context) ([]Book, error) {
	rows, err := s.r.QueryContext(ctx, `SELECT `+bookCols+` FROM books ORDER BY updated_at DESC, book_id`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []Book
	for rows.Next() {
		b, err := scanBook(rows)
		if err != nil {
			return nil, err
		}
		out = append(out, b)
	}
	return out, rows.Err()
}

// SetBookStatus updates status/error; returns the previous status.
func (s *Store) SetBookStatus(ctx context.Context, id, status string, errMsg *string) (string, error) {
	var prev string
	err := s.write(ctx, func(tx *sql.Tx) error {
		if err := tx.QueryRowContext(ctx, `SELECT status FROM books WHERE book_id = ?`, id).Scan(&prev); err != nil {
			if errors.Is(err, sql.ErrNoRows) {
				return ErrNotFound
			}
			return err
		}
		_, err := tx.ExecContext(ctx, `UPDATE books SET status = ?, error = ?, updated_at = ? WHERE book_id = ?`,
			status, errMsg, Now(), id)
		return err
	})
	return prev, err
}

func (s *Store) SetArtStyle(ctx context.Context, id, style string) error {
	_, err := s.w.ExecContext(ctx, `UPDATE books SET art_style = ?, updated_at = ? WHERE book_id = ?`, style, Now(), id)
	return err
}

// --- library metadata -------------------------------------------------------

func (s *Store) UpsertLibraryBooks(ctx context.Context, books []LibraryBook) error {
	if len(books) == 0 {
		return nil
	}
	return s.write(ctx, func(tx *sql.Tx) error {
		for _, b := range books {
			if _, err := tx.ExecContext(ctx, `
INSERT INTO library_books (book_id, library_id, title, author, series_id, series_name, series_num, cover_updated_at, updated_at)
VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
ON CONFLICT(book_id) DO UPDATE SET
  library_id = excluded.library_id, title = excluded.title, author = excluded.author,
  series_id = excluded.series_id, series_name = excluded.series_name, series_num = excluded.series_num,
  cover_updated_at = excluded.cover_updated_at, updated_at = excluded.updated_at`,
				b.BookID, b.LibraryID, b.Title, b.Author, b.SeriesID, b.SeriesName, b.SeriesNum, b.CoverUpdatedAt, Now()); err != nil {
				return err
			}
		}
		return nil
	})
}

const libCols = `book_id, library_id, title, author, series_id, series_name, series_num, cover_updated_at`

func scanLib(sc interface{ Scan(...any) error }) (LibraryBook, error) {
	var b LibraryBook
	err := sc.Scan(&b.BookID, &b.LibraryID, &b.Title, &b.Author, &b.SeriesID, &b.SeriesName, &b.SeriesNum, &b.CoverUpdatedAt)
	return b, err
}

func (s *Store) LibraryBook(ctx context.Context, id string) (LibraryBook, error) {
	b, err := scanLib(s.r.QueryRowContext(ctx, `SELECT `+libCols+` FROM library_books WHERE book_id = ?`, id))
	if errors.Is(err, sql.ErrNoRows) {
		return LibraryBook{}, ErrNotFound
	}
	return b, err
}

func (s *Store) LibraryBooksInSeries(ctx context.Context, seriesName string) ([]LibraryBook, error) {
	rows, err := s.r.QueryContext(ctx, `SELECT `+libCols+` FROM library_books WHERE series_name = ? ORDER BY book_id`, seriesName)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []LibraryBook
	for rows.Next() {
		b, err := scanLib(rows)
		if err != nil {
			return nil, err
		}
		out = append(out, b)
	}
	return out, rows.Err()
}

// --- enqueue / wipe ---------------------------------------------------------

// Chapter is a book chapter (chapter == ABS audio file).
type Chapter struct {
	Idx      int
	Title    string
	StartMs  int64
	EndMs    int64
	Summary  string
	AudioIno *string
}

// EnsureBook creates the book row (fresh epoch, status queued) if missing.
// Returns true when it was created.
func (s *Store) EnsureBook(ctx context.Context, id, artStyle string) (bool, error) {
	res, err := s.w.ExecContext(ctx, `
INSERT INTO books (book_id, status, error, epoch, art_style, rev, updated_at)
VALUES (?, ?, NULL, ?, ?, 0, ?) ON CONFLICT(book_id) DO NOTHING`,
		id, StatusQueued, uuid.NewString(), artStyle, Now())
	if err != nil {
		return false, err
	}
	n, _ := res.RowsAffected()
	return n == 1, nil
}

// EnqueueChapters inserts chapters (insert-or-ignore: existing rows and
// their summaries stay) and the per-chapter job set (insert-or-ignore),
// and marks the book queued when anything new was added.
func (s *Store) EnqueueChapters(ctx context.Context, bookID string, chapters []Chapter, jobTypes []string) error {
	return s.write(ctx, func(tx *sql.Tx) error {
		var rev int64
		var added int64
		for _, c := range chapters {
			var exists int
			if err := tx.QueryRowContext(ctx, `SELECT COUNT(*) FROM chapters WHERE book_id = ? AND idx = ?`, bookID, c.Idx).Scan(&exists); err != nil {
				return err
			}
			if exists > 0 {
				continue
			}
			if rev == 0 {
				var err error
				if rev, err = bumpRev(ctx, tx, bookID); err != nil {
					return err
				}
			}
			if _, err := tx.ExecContext(ctx, `
INSERT INTO chapters (book_id, idx, title, start_ms, end_ms, summary, audio_ino, rev)
VALUES (?, ?, ?, ?, ?, '', ?, ?)`, bookID, c.Idx, c.Title, c.StartMs, c.EndMs, c.AudioIno, rev); err != nil {
				return err
			}
		}
		now := Now()
		for _, c := range chapters {
			for _, t := range jobTypes {
				res, err := tx.ExecContext(ctx, `
INSERT INTO jobs (id, book_id, chapter_idx, type, state, attempt, error, updated_at)
VALUES (?, ?, ?, ?, ?, 0, NULL, ?) ON CONFLICT DO NOTHING`, uuid.NewString(), bookID, c.Idx, t, JobPending, now)
				if err != nil {
					return err
				}
				n, _ := res.RowsAffected()
				added += n
			}
		}
		if added > 0 {
			_, err := tx.ExecContext(ctx, `UPDATE books SET status = ?, error = NULL, updated_at = ? WHERE book_id = ?`,
				StatusQueued, now, bookID)
			return err
		}
		return nil
	})
}

// RearmFailedJobs gives a book's failed jobs a fresh retry budget; the book
// goes back to queued when anything was re-armed. Returns the count.
func (s *Store) RearmFailedJobs(ctx context.Context, bookID string) (int64, error) {
	var n int64
	err := s.write(ctx, func(tx *sql.Tx) error {
		now := Now()
		res, err := tx.ExecContext(ctx, `UPDATE jobs SET state = ?, attempt = 0, error = NULL, updated_at = ?
WHERE book_id = ? AND state = ?`, JobPending, now, bookID, JobFailed)
		if err != nil {
			return err
		}
		n, _ = res.RowsAffected()
		if n > 0 {
			_, err = tx.ExecContext(ctx, `UPDATE books SET status = ?, error = NULL, updated_at = ? WHERE book_id = ?`,
				StatusQueued, now, bookID)
		}
		return err
	})
	return n, err
}

// WipeBook deletes every companion row and job of the book and gives it a
// new epoch (clients full-resync). The book row itself survives as queued.
// Image files on disk are the caller's to delete.
func (s *Store) WipeBook(ctx context.Context, bookID, artStyle string) error {
	return s.write(ctx, func(tx *sql.Tx) error {
		for _, q := range []string{
			`DELETE FROM entity_versions WHERE book_id = ?`,
			`DELETE FROM entities WHERE book_id = ?`,
			`DELETE FROM segments WHERE book_id = ?`,
			`DELETE FROM chapters WHERE book_id = ?`,
			`DELETE FROM images WHERE book_id = ?`,
			`DELETE FROM jobs WHERE book_id = ?`,
		} {
			if _, err := tx.ExecContext(ctx, q, bookID); err != nil {
				return err
			}
		}
		_, err := tx.ExecContext(ctx, `
INSERT INTO books (book_id, status, error, epoch, art_style, rev, updated_at) VALUES (?, ?, NULL, ?, ?, 0, ?)
ON CONFLICT(book_id) DO UPDATE SET status = excluded.status, error = NULL, epoch = excluded.epoch,
  art_style = excluded.art_style, updated_at = excluded.updated_at`,
			bookID, StatusQueued, uuid.NewString(), artStyle, Now())
		return err
	})
}

// ResetImages drops the book's image rows, re-arms its generateImages jobs
// and bumps the epoch (deleted images reach clients via full resync).
// Returns the number of re-armed jobs.
func (s *Store) ResetImages(ctx context.Context, bookID, artStyle string) (int64, error) {
	var n int64
	err := s.write(ctx, func(tx *sql.Tx) error {
		if _, err := tx.ExecContext(ctx, `DELETE FROM images WHERE book_id = ?`, bookID); err != nil {
			return err
		}
		now := Now()
		res, err := tx.ExecContext(ctx, `UPDATE jobs SET state = ?, attempt = 0, error = NULL, updated_at = ?
WHERE book_id = ? AND type = ?`, JobPending, now, bookID, JobImages)
		if err != nil {
			return err
		}
		n, _ = res.RowsAffected()
		_, err = tx.ExecContext(ctx, `UPDATE books SET status = ?, error = NULL, epoch = ?, art_style = ?, updated_at = ?
WHERE book_id = ?`, StatusQueued, uuid.NewString(), artStyle, now, bookID)
		return err
	})
	return n, err
}

// --- jobs -------------------------------------------------------------------

const jobCols = `id, book_id, chapter_idx, type, state, attempt, error, updated_at`

func (s *Store) queryJobs(ctx context.Context, q string, args ...any) ([]Job, error) {
	rows, err := s.r.QueryContext(ctx, q, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []Job
	for rows.Next() {
		var j Job
		if err := rows.Scan(&j.ID, &j.BookID, &j.ChapterIdx, &j.Type, &j.State, &j.Attempt, &j.Error, &j.UpdatedAt); err != nil {
			return nil, err
		}
		out = append(out, j)
	}
	return out, rows.Err()
}

// JobsOf lists a book's jobs in chapter, then DAG order.
func (s *Store) JobsOf(ctx context.Context, bookID string) ([]Job, error) {
	return s.queryJobs(ctx, `SELECT `+jobCols+` FROM jobs WHERE book_id = ? ORDER BY chapter_idx, `+jobTypeOrderSQL, bookID)
}

// AllJobs lists every job, grouped by book.
func (s *Store) AllJobs(ctx context.Context) ([]Job, error) {
	return s.queryJobs(ctx, `SELECT `+jobCols+` FROM jobs ORDER BY book_id, chapter_idx, `+jobTypeOrderSQL)
}

// PendingJobs returns jobs in pending or waitingKey state.
func (s *Store) PendingJobs(ctx context.Context) ([]Job, error) {
	return s.queryJobs(ctx, `SELECT `+jobCols+` FROM jobs WHERE state IN (?, ?) ORDER BY chapter_idx, updated_at`,
		JobPending, JobWaitingKey)
}

// CASE type WHEN 'downloadFile' THEN 0 WHEN 'transcribeChapter' THEN 1 … END
var jobTypeOrderSQL = func() string {
	var b strings.Builder
	b.WriteString("CASE type")
	for i, t := range JobOrder {
		fmt.Fprintf(&b, " WHEN '%s' THEN %d", t, i)
	}
	b.WriteString(" ELSE 9 END")
	return b.String()
}()

// SetJobState updates a job; attempt nil keeps the current attempt count.
func (s *Store) SetJobState(ctx context.Context, id, state string, errMsg *string, attempt *int) error {
	var err error
	if attempt == nil {
		_, err = s.w.ExecContext(ctx, `UPDATE jobs SET state = ?, error = ?, updated_at = ? WHERE id = ?`,
			state, errMsg, Now(), id)
	} else {
		_, err = s.w.ExecContext(ctx, `UPDATE jobs SET state = ?, error = ?, attempt = ?, updated_at = ? WHERE id = ?`,
			state, errMsg, *attempt, Now(), id)
	}
	return err
}

// ResetOrphanedJobs: crash recovery — anything left running goes back to pending.
func (s *Store) ResetOrphanedJobs(ctx context.Context) error {
	_, err := s.w.ExecContext(ctx, `UPDATE jobs SET state = ?, updated_at = ? WHERE state = ?`, JobPending, Now(), JobRunning)
	return err
}

// ResetFailedJobs: boot recovery — failed jobs get a clean retry budget and
// failed books go back to queued.
func (s *Store) ResetFailedJobs(ctx context.Context) error {
	return s.write(ctx, func(tx *sql.Tx) error {
		now := Now()
		if _, err := tx.ExecContext(ctx, `UPDATE jobs SET state = ?, attempt = 0, updated_at = ? WHERE state = ?`,
			JobPending, now, JobFailed); err != nil {
			return err
		}
		_, err := tx.ExecContext(ctx, `UPDATE books SET status = ?, updated_at = ? WHERE status = ?`,
			StatusQueued, now, StatusFailed)
		return err
	})
}

// FailDependents fails the still-waiting jobs downstream of jobType in the
// same chapter (they can never run), so the book can settle.
func (s *Store) FailDependents(ctx context.Context, bookID string, chapterIdx int, jobType, msg string) error {
	var after []string
	for i, t := range JobOrder {
		if t == jobType {
			after = JobOrder[i+1:]
		}
	}
	if len(after) == 0 {
		return nil
	}
	return s.write(ctx, func(tx *sql.Tx) error {
		for _, t := range after {
			if _, err := tx.ExecContext(ctx, `UPDATE jobs SET state = ?, error = ?, updated_at = ?
WHERE book_id = ? AND chapter_idx = ? AND type = ? AND state IN (?, ?)`,
				JobFailed, msg, Now(), bookID, chapterIdx, t, JobPending, JobWaitingKey); err != nil {
				return err
			}
		}
		return nil
	})
}

// ReleaseWaitingKeyJobs moves waitingKey jobs back to pending.
func (s *Store) ReleaseWaitingKeyJobs(ctx context.Context) error {
	_, err := s.w.ExecContext(ctx, `UPDATE jobs SET state = ?, updated_at = ? WHERE state = ?`, JobPending, Now(), JobWaitingKey)
	return err
}
