package transcribe

import (
	"context"
	"encoding/json"
	"fmt"
	"math"
	"os"
	"strconv"
	"strings"
	"time"

	"companion/server/internal/gemini"
	"companion/server/internal/media"
)

// TranscribePromptVersion: bump when the transcription prompt changes.
const TranscribePromptVersion = 2

// CloudClipSeconds: short enough that model timestamp drift stays bounded
// and the inline payload stays under the request limit; long enough that
// per-call overhead doesn't dominate.
const CloudClipSeconds = 600

const clipRules = `Transcribe this audio clip of an audiobook verbatim.

Return JSON: {"segments":[{"start":"M:SS","end":"M:SS","text":"…"},…]}
Rules:
- Timestamps are relative to the START OF THIS CLIP, format M:SS or H:MM:SS.
- Split segments at sentence boundaries, roughly 5–25 words each.
- Transcribe exactly what is spoken. No commentary, no summaries, no
  speaker labels, no sound descriptions.
`

// clipPrompt adds what is known about the book, for spelling only.
func clipPrompt(h Hints) string {
	var b strings.Builder
	b.WriteString(clipRules)
	if h.Title != "" {
		fmt.Fprintf(&b, "- The book is %q", h.Title)
		if h.Author != "" {
			fmt.Fprintf(&b, " by %q", h.Author)
		}
		b.WriteString(". Use that ONLY to spell names correctly.\n")
	}
	if len(h.Names) > 0 {
		fmt.Fprintf(&b, "- Names that may come up, spelled correctly: %s. Write one only\n  where you hear it.\n", h.names())
	}
	return b.String()
}

var clipSchema = map[string]any{
	"type": "object",
	"properties": map[string]any{
		"segments": map[string]any{
			"type": "array",
			"items": map[string]any{
				"type": "object",
				"properties": map[string]any{
					"start": map[string]any{"type": "string"},
					"end":   map[string]any{"type": "string"},
					"text":  map[string]any{"type": "string"},
				},
				"required": []string{"start", "end", "text"},
			},
		},
	},
	"required": []string{"segments"},
}

// AudioGenerator is the Gemini seam.
type AudioGenerator interface {
	GenerateJSONWithAudio(ctx context.Context, prompt string, audio gemini.InlineData, schema map[string]any) (json.RawMessage, error)
}

// Gemini transcribes through the configured Gemini key: the chapter is
// transcoded to 32 kbps AAC, split into 10-minute clips, and each clip's
// timestamped JSON is offset onto the chapter timeline. Sends AUDIO to
// Google — opt-in via COMPANION_TRANSCRIBER=gemini.
type Gemini struct {
	gen   AudioGenerator
	ff    Splitter
	Sleep func(ctx context.Context, d time.Duration) error
}

func NewGemini(gen AudioGenerator, ff Splitter) *Gemini {
	return &Gemini{gen: gen, ff: ff, Sleep: SleepCtx}
}

func (g *Gemini) Name() string { return "gemini" }

func (g *Gemini) Transcribe(ctx context.Context, clip media.Clip, hints Hints, workDir string, progress func(int)) ([]Segment, error) {
	prompt := clipPrompt(hints)
	return runChunked(ctx, g.ff, clip, workDir, CloudClipSeconds, media.AAC32k,
		func(ctx context.Context, path string) ([]Segment, error) { return g.clip(ctx, path, prompt) }, progress)
}

// clip transcribes one clip with in-engine retries, so a transient failure
// doesn't redo (and re-pay for) the chapter's finished clips.
func (g *Gemini) clip(ctx context.Context, path, prompt string) ([]Segment, error) {
	b, err := os.ReadFile(path)
	if err != nil {
		return nil, err
	}
	for attempt := 0; ; attempt++ {
		raw, err := g.gen.GenerateJSONWithAudio(ctx, prompt, gemini.InlineData{MimeType: "audio/aac", Data: b}, clipSchema)
		if err == nil {
			var m map[string]any
			if err := json.Unmarshal(raw, &m); err != nil {
				return nil, &gemini.Error{Msg: "model returned invalid JSON"}
			}
			return SegmentsFromClipJSON(m, 0), nil
		}
		ge, isGemini := gemini.AsError(err)
		if ctx.Err() != nil || (isGemini && (ge.Auth || ge.Terminal())) || attempt >= 2 {
			return nil, err
		}
		// Rate limits get a longer breather than flakes.
		wait := 5 * time.Second
		if isGemini && ge.Rate {
			wait = 30 * time.Second
		}
		if err := g.Sleep(ctx, wait); err != nil {
			return nil, err
		}
	}
}

// ParseClipTimestamp parses "M:SS", "MM:SS", "H:MM:SS" (optionally
// fractional seconds, or bare seconds) → ms; ok=false when unparseable.
func ParseClipTimestamp(raw string) (int64, bool) {
	parts := strings.Split(strings.TrimSpace(raw), ":")
	if len(parts) == 0 || len(parts) > 3 {
		return 0, false
	}
	ms := 0.0
	for _, p := range parts {
		v, err := strconv.ParseFloat(strings.TrimSpace(p), 64)
		if err != nil || v < 0 || math.IsNaN(v) || math.IsInf(v, 0) {
			return 0, false
		}
		ms = ms*60 + v
	}
	return int64(math.Round(ms * 1000)), true
}

// SegmentsFromClipJSON validates clip JSON into segments shifted by
// clipOffsetMs. Unparseable or empty rows are dropped rather than failing
// the chapter; end is clamped to ≥ start and defaults to start.
func SegmentsFromClipJSON(j map[string]any, clipOffsetMs int64) []Segment {
	out := []Segment{}
	rows, _ := j["segments"].([]any)
	for _, r := range rows {
		m, ok := r.(map[string]any)
		if !ok {
			continue
		}
		text, _ := m["text"].(string)
		text = strings.TrimSpace(text)
		if text == "" {
			continue
		}
		startRaw, _ := m["start"].(string)
		start, ok := ParseClipTimestamp(startRaw)
		if !ok {
			continue
		}
		endRaw, _ := m["end"].(string)
		end, ok := ParseClipTimestamp(endRaw)
		if !ok || end < start {
			end = start
		}
		out = append(out, Segment{StartMs: clipOffsetMs + start, EndMs: clipOffsetMs + end, Text: text})
	}
	return out
}

// SleepCtx waits d or until ctx ends.
func SleepCtx(ctx context.Context, d time.Duration) error {
	t := time.NewTimer(d)
	defer t.Stop()
	select {
	case <-ctx.Done():
		return ctx.Err()
	case <-t.C:
		return nil
	}
}
