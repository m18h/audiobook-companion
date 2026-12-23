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
	Ext  string
	Args []string // codec args, placed after -i
}

var (
	// WAV16k: 16 kHz mono PCM16 — whisper's native input.
	WAV16k = Format{Ext: "wav", Args: []string{"-ar", "16000", "-ac", "1", "-c:a", "pcm_s16le"}}
	// AAC32k: 16 kHz mono 32 kbps AAC ≈ 2.4 MB per 10-min clip.
	AAC32k = Format{Ext: "aac", Args: []string{"-ar", "16000", "-ac", "1", "-c:a", "aac", "-b:a", "32k"}}
)

// FFmpeg runs the ffmpeg binary at Path.
type FFmpeg struct{ Path string }

// Split encodes in into chunkSeconds-long files `chunk_%04d.<ext>` inside
// dir and returns their paths in order.
func (f FFmpeg) Split(ctx context.Context, in, dir string, chunkSeconds int, format Format) ([]string, error) {
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return nil, err
	}
	args := []string{"-nostdin", "-hide_banner", "-loglevel", "error", "-y", "-i", in, "-vn"}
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
	return chunks, nil
}
