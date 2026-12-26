package pipeline

import (
	"context"
	"errors"
	"fmt"
	"os"
	"path/filepath"

	"companion/server/internal/extract"
	"companion/server/internal/images"
	"companion/server/internal/media"
	"companion/server/internal/store"
	"companion/server/internal/transcribe"
)

// maxSilentMs: a chapter up to this long may have no speech at all (music,
// credits). A longer one without text means transcription went wrong.
const maxSilentMs = 5 * 60 * 1000

// Downloader streams an ABS audio file with the server key.
type Downloader interface {
	Download(ctx context.Context, itemID, ino, dst string, progress func(received, total int64)) error
}

// RealSteps wires the jobs to ABS, the transcriber, extraction and images.
type RealSteps struct {
	Store       *store.Store
	ABS         Downloader
	Transcriber transcribe.Transcriber
	Extractor   *extract.Service
	Imager      *images.Service
	DataDir     string
}

func (r *RealSteps) audioPath(bookID, ino string) string {
	return filepath.Join(r.DataDir, "books", bookID, "audio", ino+".audio")
}

func (r *RealSteps) chapter(ctx context.Context, job store.Job) (store.Chapter, error) {
	ch, err := r.Store.Chapter(ctx, job.BookID, job.ChapterIdx)
	if err != nil {
		return ch, fmt.Errorf("chapter %d: %w", job.ChapterIdx, err)
	}
	return ch, nil
}

func (r *RealSteps) Download(ctx context.Context, job store.Job, activity func(string)) error {
	ch, err := r.chapter(ctx, job)
	if err != nil {
		return err
	}
	for _, p := range ch.Audio {
		if err := r.ensureAudio(ctx, job, p.Ino, activity); err != nil {
			return err
		}
	}
	return nil
}

func (r *RealSteps) ensureAudio(ctx context.Context, job store.Job, ino string, activity func(string)) error {
	dst := r.audioPath(job.BookID, ino)
	if fi, err := os.Stat(dst); err == nil && fi.Size() > 0 {
		return nil
	}
	n := job.ChapterIdx + 1
	activity(fmt.Sprintf("Downloading Ch. %d", n))
	return r.ABS.Download(ctx, job.BookID, ino, dst, func(received, total int64) {
		activity(fmt.Sprintf("Downloading Ch. %d · %d%%", n, received*100/total))
	})
}

func (r *RealSteps) Transcribe(ctx context.Context, job store.Job, activity func(string)) error {
	ch, err := r.chapter(ctx, job)
	if err != nil {
		return err
	}
	hints, err := r.hints(ctx, job.BookID)
	if err != nil {
		return err
	}
	n := job.ChapterIdx + 1
	workDir := filepath.Join(r.DataDir, "work", job.BookID, fmt.Sprintf("ch%d", job.ChapterIdx))
	var rows []store.Segment
	for i, p := range ch.Audio {
		// Audio is dropped once transcribed; a re-armed job (or a lost
		// cache) fetches it again.
		if err := r.ensureAudio(ctx, job, p.Ino, activity); err != nil {
			return err
		}
		activity(fmt.Sprintf("Transcribing Ch. %d", n))
		clip := media.Clip{Path: r.audioPath(job.BookID, p.Ino), StartMs: p.StartMs, EndMs: p.EndMs}
		segs, err := r.Transcriber.Transcribe(ctx, clip, hints, filepath.Join(workDir, fmt.Sprintf("p%d", i)), func(pct int) {
			activity(fmt.Sprintf("Transcribing Ch. %d · %d%%", n, (i*100+min(pct, 100))/len(ch.Audio)))
		})
		if err != nil {
			return err
		}
		for _, s := range segs {
			rows = append(rows, store.Segment{ChapterIdx: job.ChapterIdx, StartMs: p.AtMs + s.StartMs, EndMs: p.AtMs + s.EndMs, Text: s.Text})
		}
	}
	if len(rows) == 0 && ch.EndMs-ch.StartMs > maxSilentMs {
		return errors.New("transcription produced no text")
	}
	if err := r.Store.InsertSegments(ctx, job.BookID, rows); err != nil {
		return err
	}
	os.RemoveAll(workDir)
	r.dropAudio(ctx, job, ch)
	return nil
}

// hints: the book and the names found in the chapters before, so a name
// keeps one spelling across the book.
func (r *RealSteps) hints(ctx context.Context, bookID string) (transcribe.Hints, error) {
	book, err := r.Store.LibraryBook(ctx, bookID)
	if err != nil && !errors.Is(err, store.ErrNotFound) {
		return transcribe.Hints{}, err
	}
	h := transcribe.Hints{Title: book.Title, Author: book.Author}
	entities, err := r.Store.Entities(ctx, bookID)
	if err != nil {
		return transcribe.Hints{}, err
	}
	for _, e := range entities {
		h.Names = append(h.Names, e.Name)
	}
	return h, nil
}

// dropAudio deletes the chapter's audio files, except those another chapter
// still has to be transcribed from. Best effort: on error the files stay.
func (r *RealSteps) dropAudio(ctx context.Context, job store.Job, ch store.Chapter) {
	jobs, err := r.Store.JobsOf(ctx, job.BookID)
	if err != nil {
		return
	}
	chapters, err := r.Store.Chapters(ctx, job.BookID)
	if err != nil {
		return
	}
	waiting := map[int]bool{}
	for _, j := range jobs {
		if j.Type == store.JobTranscribe && j.ID != job.ID && j.State != store.JobDone {
			waiting[j.ChapterIdx] = true
		}
	}
	needed := map[string]bool{}
	for _, c := range chapters {
		if waiting[c.Idx] {
			for _, p := range c.Audio {
				needed[p.Ino] = true
			}
		}
	}
	for _, p := range ch.Audio {
		if !needed[p.Ino] {
			os.Remove(r.audioPath(job.BookID, p.Ino))
		}
	}
}

func (r *RealSteps) Extract(ctx context.Context, job store.Job, _ func(string)) error {
	return r.Extractor.ExtractChapter(ctx, job.BookID, job.ChapterIdx)
}

func (r *RealSteps) Images(ctx context.Context, job store.Job, activity func(string)) error {
	return r.Imager.GenerateForChapter(ctx, job.BookID, job.ChapterIdx, activity)
}
