// Package media wraps ffmpeg: chapter audio → fixed-length chunks for the
// transcribers (16 kHz mono WAV for whisper, low-bitrate AAC for Gemini).
package media

import (
	"bytes"
	"context"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"sort"
	"strconv"
	"strings"
)

// Format is a chunk encoding.
type Format struct {
	Ext      string
	Args     []string // codec args, placed after -i
	minBytes int64    // about a quarter second
}

var (
	// WAV16k: 16 kHz mono PCM16 — whisper's native input.
	WAV16k = Format{Ext: "wav", Args: []string{"-ar", "16000", "-ac", "1", "-c:a", "pcm_s16le"}, minBytes: 8000}
	// AAC32k: 16 kHz mono 32 kbps AAC ≈ 2.4 MB per 10-min clip.
	AAC32k = Format{Ext: "aac", Args: []string{"-ar", "16000", "-ac", "1", "-c:a", "aac", "-b:a", "32k"}, minBytes: 1000}
)

// Clip is a stretch of an audio file; EndMs 0 means up to its end.
type Clip struct {
	Path           string
	StartMs, EndMs int64
}

// inputArgs seeks on the input side: fast on long files, and accurate
// because the audio is always re-encoded.
func (c Clip) inputArgs() []string {
	var args []string
	if c.StartMs > 0 {
		args = append(args, "-ss", seconds(c.StartMs))
	}
	if c.EndMs > 0 {
		args = append(args, "-t", seconds(c.EndMs-c.StartMs))
	}
	return append(args, "-i", c.Path)
}

func seconds(ms int64) string { return strconv.FormatFloat(float64(ms)/1000, 'f', 3, 64) }

// FFmpeg runs the ffmpeg binary at Path.
type FFmpeg struct{ Path string }

// Split encodes in into chunkSeconds-long files `chunk_%04d.<ext>` inside
// dir and returns their paths in order.
func (f FFmpeg) Split(ctx context.Context, in Clip, dir string, chunkSeconds int, format Format) ([]string, error) {
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return nil, err
	}
	args := []string{"-nostdin", "-hide_banner", "-loglevel", "error", "-y"}
	args = append(args, in.inputArgs()...)
	args = append(args, "-vn")
	args = append(args, format.Args...)
	args = append(args, "-f", "segment", "-segment_time", strconv.Itoa(chunkSeconds),
		filepath.Join(dir, "chunk_%04d."+format.Ext))
	cmd := exec.CommandContext(ctx, f.Path, args...)
	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	if err := cmd.Run(); err != nil {
		if ctx.Err() != nil {
			return nil, ctx.Err()
		}
		msg := strings.TrimSpace(stderr.String())
		if len(msg) > 400 {
			msg = msg[len(msg)-400:]
		}
		return nil, fmt.Errorf("ffmpeg split failed: %v: %s", err, msg)
	}
	chunks, err := filepath.Glob(filepath.Join(dir, "chunk_*."+format.Ext))
	if err != nil {
		return nil, err
	}
	sort.Strings(chunks)
	if len(chunks) == 0 {
		return nil, fmt.Errorf("ffmpeg produced no chunks")
	}
	// Audio ending on a chunk boundary leaves a last chunk of a few empty
	// frames, which transcribers reject as malformed.
	if last := len(chunks) - 1; last > 0 {
		if fi, err := os.Stat(chunks[last]); err != nil {
			return nil, err
		} else if fi.Size() < format.minBytes {
			chunks = chunks[:last]
		}
	}
	return chunks, nil
}
