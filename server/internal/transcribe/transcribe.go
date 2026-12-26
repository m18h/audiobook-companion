// Package transcribe turns a chapter's audio into timestamped segments.
// Both engines split the chapter into fixed-length chunks with ffmpeg and
// checkpoint every finished chunk in a work directory, so a restart
// resumes mid-chapter instead of starting over.
package transcribe

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strings"

	"companion/server/internal/media"
)

// Segment is clip-relative (ms from the start of the transcribed clip).
type Segment struct {
	StartMs int64
	EndMs   int64
	Text    string
}

// Hints help a transcriber spell names; they never add content.
type Hints struct {
	Title, Author string
	Names         []string // characters and places found so far
}

// maxHintNames keeps hints short (whisper's prompt holds ~220 tokens).
const maxHintNames = 60

func (h Hints) names() string { return strings.Join(h.Names[:min(len(h.Names), maxHintNames)], ", ") }

// Transcriber transcribes one stretch of audio. workDir is owned by the call
// for checkpoints; the caller removes it once the segments are persisted.
type Transcriber interface {
	Name() string
	Transcribe(ctx context.Context, clip media.Clip, hints Hints, workDir string, progress func(pct int)) ([]Segment, error)
}

// Splitter is the ffmpeg seam (media.FFmpeg in production).
type Splitter interface {
	Split(ctx context.Context, in media.Clip, dir string, chunkSeconds int, format media.Format) ([]string, error)
}

type manifest struct {
	Chunks       []string `json:"chunks"` // base names inside workDir/chunks
	ChunkSeconds int      `json:"chunkSeconds"`
}

// runChunked splits the clip once (manifest in workDir), then transcribes
// each chunk via do, checkpointing results as seg_NNNN.json and deleting the
// chunk audio as soon as it's done. Chunk-relative timestamps are shifted
// onto the clip timeline by index × chunkSeconds.
func runChunked(ctx context.Context, sp Splitter, clip media.Clip, workDir string, chunkSeconds int, format media.Format,
	do func(ctx context.Context, chunkPath string) ([]Segment, error), progress func(int)) ([]Segment, error) {
	if progress == nil {
		progress = func(int) {}
	}
	if err := os.MkdirAll(workDir, 0o755); err != nil {
		return nil, err
	}
	manPath := filepath.Join(workDir, "manifest.json")
	chunkDir := filepath.Join(workDir, "chunks")

	var man manifest
	if b, err := os.ReadFile(manPath); err == nil && json.Unmarshal(b, &man) == nil &&
		man.ChunkSeconds == chunkSeconds && len(man.Chunks) > 0 {
		// Resume.
	} else {
		// Fresh (or stale) work dir: start clean.
		if err := clearDir(workDir); err != nil {
			return nil, err
		}
		paths, err := sp.Split(ctx, clip, chunkDir, chunkSeconds, format)
		if err != nil {
			return nil, err
		}
		man = manifest{ChunkSeconds: chunkSeconds}
		for _, p := range paths {
			man.Chunks = append(man.Chunks, filepath.Base(p))
		}
		if err := writeJSONAtomic(manPath, man); err != nil {
			return nil, err
		}
	}

	var out []Segment
	n := len(man.Chunks)
	for i, name := range man.Chunks {
		if err := ctx.Err(); err != nil {
			return nil, err
		}
		ckpt := filepath.Join(workDir, fmt.Sprintf("seg_%04d.json", i))
		var segs []Segment
		if b, err := os.ReadFile(ckpt); err == nil && json.Unmarshal(b, &segs) == nil {
			// Checkpointed.
		} else {
			chunkPath := filepath.Join(chunkDir, name)
			if _, err := os.Stat(chunkPath); err != nil {
				return nil, fmt.Errorf("chunk %d missing from work dir: %w", i, err)
			}
			segs, err = do(ctx, chunkPath)
			if err != nil {
				return nil, fmt.Errorf("chunk %d/%d: %w", i+1, n, err)
			}
			if segs == nil {
				segs = []Segment{}
			}
			if err := writeJSONAtomic(ckpt, segs); err != nil {
				return nil, err
			}
			os.Remove(chunkPath)
		}
		offset := int64(i) * int64(chunkSeconds) * 1000
		for _, s := range segs {
			out = append(out, Segment{StartMs: offset + s.StartMs, EndMs: offset + s.EndMs, Text: s.Text})
		}
		progress((i + 1) * 100 / n)
	}
	return out, nil
}

func clearDir(dir string) error {
	entries, err := os.ReadDir(dir)
	if err != nil && !errors.Is(err, os.ErrNotExist) {
		return err
	}
	for _, e := range entries {
		if err := os.RemoveAll(filepath.Join(dir, e.Name())); err != nil {
			return err
		}
	}
	return nil
}

func writeJSONAtomic(path string, v any) error {
	b, err := json.Marshal(v)
	if err != nil {
		return err
	}
	tmp := path + ".tmp"
	if err := os.WriteFile(tmp, b, 0o644); err != nil {
		return err
	}
	return os.Rename(tmp, path)
}
