package pipeline

import (
	"context"
	"errors"
	"fmt"
	"os"
	"path/filepath"

	"diorama/server/internal/extract"
	"diorama/server/internal/images"
	"diorama/server/internal/store"
	"diorama/server/internal/transcribe"
)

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

func (r *RealSteps) chapter(ctx context.Context, job store.Job) (store.Chapter, string, error) {
	ch, err := r.Store.Chapter(ctx, job.BookID, job.ChapterIdx)
	if err != nil {
		return ch, "", fmt.Errorf("chapter %d: %w", job.ChapterIdx, err)
	}
	if ch.AudioIno == nil || *ch.AudioIno == "" {
		return ch, "", errors.New("chapter has no audio file")
	}
	return ch, *ch.AudioIno, nil
}

func (r *RealSteps) Download(ctx context.Context, job store.Job, activity func(string)) error {
	_, ino, err := r.chapter(ctx, job)
	if err != nil {
		return err
	}
	return r.ensureAudio(ctx, job, ino, activity)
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
	ch, ino, err := r.chapter(ctx, job)
	if err != nil {
		return err
	}
	// The audio is dropped after a successful transcription; a re-armed
	// job (or a lost cache) fetches it again.
	if err := r.ensureAudio(ctx, job, ino, activity); err != nil {
		return err
	}
	n := job.ChapterIdx + 1
	activity(fmt.Sprintf("Transcribing Ch. %d", n))
	workDir := filepath.Join(r.DataDir, "work", job.BookID, fmt.Sprintf("ch%d", job.ChapterIdx))
	segs, err := r.Transcriber.Transcribe(ctx, r.audioPath(job.BookID, ino), workDir, func(pct int) {
		activity(fmt.Sprintf("Transcribing Ch. %d · %d%%", n, min(pct, 100)))
	})
	if err != nil {
		return err
	}
	if len(segs) == 0 {
		return errors.New("transcription produced no text")
	}
	rows := make([]store.Segment, len(segs))
	for i, s := range segs {
		rows[i] = store.Segment{ChapterIdx: job.ChapterIdx, StartMs: ch.StartMs + s.StartMs, EndMs: ch.StartMs + s.EndMs, Text: s.Text}
	}
	if err := r.Store.InsertSegments(ctx, job.BookID, rows); err != nil {
		return err
	}
	os.RemoveAll(workDir)
	os.Remove(r.audioPath(job.BookID, ino))
	return nil
}

func (r *RealSteps) Extract(ctx context.Context, job store.Job, _ func(string)) error {
	return r.Extractor.ExtractChapter(ctx, job.BookID, job.ChapterIdx)
}

func (r *RealSteps) Images(ctx context.Context, job store.Job, activity func(string)) error {
	return r.Imager.GenerateForChapter(ctx, job.BookID, job.ChapterIdx, activity)
}
