package transcribe

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"math"
	"mime/multipart"
	"net/http"
	"os"
	"path/filepath"
	"strings"
	"time"

	"companion/server/internal/media"
)

// WhisperChunkSeconds: ~10-minute 16 kHz mono WAV chunks (~19 MB each) —
// bounded upload size and whisper-server memory per request.
const WhisperChunkSeconds = 600

// WhisperServer posts chunks to whisper.cpp's `whisper-server`
// (`POST /inference`, multipart `file`, `response_format=verbose_json`).
// The sidecar loads its model once at startup and keeps it loaded.
type WhisperServer struct {
	base string
	http *http.Client
	ff   Splitter
}

func NewWhisperServer(base string, ff Splitter) *WhisperServer {
	return &WhisperServer{
		base: strings.TrimRight(base, "/"),
		// One chunk on a slow CPU can take a while; still bound it so a
		// wedged sidecar can't stall the queue forever.
		http: &http.Client{Timeout: 45 * time.Minute},
		ff:   ff,
	}
}

func (w *WhisperServer) Name() string { return "whisper" }

func (w *WhisperServer) Transcribe(ctx context.Context, clip media.Clip, hints Hints, workDir string, progress func(int)) ([]Segment, error) {
	prompt := whisperPrompt(hints)
	return runChunked(ctx, w.ff, clip, workDir, WhisperChunkSeconds, media.WAV16k,
		func(ctx context.Context, path string) ([]Segment, error) { return w.chunk(ctx, path, prompt) }, progress)
}

// whisperPrompt is whisper's initial prompt: text it treats as already
// heard, which biases spelling.
func whisperPrompt(h Hints) string {
	var parts []string
	if h.Title != "" {
		parts = append(parts, h.Title+".")
	}
	if h.Author != "" {
		parts = append(parts, "By "+h.Author+".")
	}
	if len(h.Names) > 0 {
		parts = append(parts, h.names()+".")
	}
	return strings.Join(parts, " ")
}

func (w *WhisperServer) chunk(ctx context.Context, wavPath, prompt string) ([]Segment, error) {
	f, err := os.Open(wavPath)
	if err != nil {
		return nil, err
	}
	defer f.Close()

	var body bytes.Buffer
	mw := multipart.NewWriter(&body)
	fw, err := mw.CreateFormFile("file", filepath.Base(wavPath))
	if err != nil {
		return nil, err
	}
	if _, err := io.Copy(fw, f); err != nil {
		return nil, err
	}
	fields := map[string]string{
		"response_format": "verbose_json",
		"temperature":     "0.0",
		"temperature_inc": "0.2",
	}
	if prompt != "" {
		fields["prompt"] = prompt
		fields["carry_initial_prompt"] = "true"
	}
	for k, v := range fields {
		if err := mw.WriteField(k, v); err != nil {
			return nil, err
		}
	}
	if err := mw.Close(); err != nil {
		return nil, err
	}

	req, err := http.NewRequestWithContext(ctx, http.MethodPost, w.base+"/inference", &body)
	if err != nil {
		return nil, err
	}
	req.Header.Set("Content-Type", mw.FormDataContentType())
	res, err := w.http.Do(req)
	if err != nil {
		if ctx.Err() != nil {
			return nil, ctx.Err()
		}
		return nil, fmt.Errorf("whisper-server unreachable: %w", err)
	}
	defer res.Body.Close()
	raw, err := io.ReadAll(io.LimitReader(res.Body, 64<<20))
	if err != nil {
		return nil, fmt.Errorf("whisper-server read failed: %w", err)
	}
	if res.StatusCode != http.StatusOK {
		var e struct {
			Error string `json:"error"`
		}
		msg := strings.TrimSpace(string(raw))
		if json.Unmarshal(raw, &e) == nil && e.Error != "" {
			msg = e.Error
		}
		if len(msg) > 300 {
			msg = msg[:300]
		}
		return nil, fmt.Errorf("whisper-server HTTP %d: %s", res.StatusCode, msg)
	}
	return ParseVerboseJSON(raw)
}

// ParseVerboseJSON parses whisper-server's verbose_json body: segment
// `start`/`end` are float seconds relative to the uploaded chunk.
func ParseVerboseJSON(raw []byte) ([]Segment, error) {
	var v struct {
		Segments []struct {
			Start *float64 `json:"start"`
			End   *float64 `json:"end"`
			Text  string   `json:"text"`
		} `json:"segments"`
	}
	if err := json.Unmarshal(raw, &v); err != nil {
		return nil, fmt.Errorf("whisper-server returned unparseable JSON")
	}
	out := []Segment{}
	for _, s := range v.Segments {
		text := strings.TrimSpace(s.Text)
		if text == "" || s.Start == nil {
			continue
		}
		start := int64(math.Round(*s.Start * 1000))
		end := start
		if s.End != nil {
			end = max(start, int64(math.Round(*s.End*1000)))
		}
		out = append(out, Segment{StartMs: start, EndMs: end, Text: text})
	}
	return out, nil
}
