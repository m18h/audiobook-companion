// Package gemini is a hand-rolled Gemini REST client (no Google SDKs). The
// key travels only in the `x-goog-api-key` header — never a query string.
package gemini

import (
	"bytes"
	"context"
	"encoding/base64"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"strings"
	"time"
)

// Model ids live in ONE place so a deprecation is a one-line fix.
//
// Image-model minefield: the PRD's gemini-2.5-flash-image is deprecated,
// every `-preview` id shut down 2026-06-25, and gemini-3.1-flash-image was
// deprecated 2026-10-06. nano-banana-2.1 is the current stable. No fallback
// chain on purpose. Switch to `gemini-3-pro-image` (the only model formally
// documenting style references, max 3; ~4x the price) if cover-as-style-
// reference quality disappoints.
const (
	Model = "gemini-3.5-flash-lite"
	// ExtractModel finds characters and places: one call per chapter, where
	// recognising a returning character under another spelling needs more
	// than the lite tier.
	ExtractModel    = "gemini-helium"
	ExtractThinking = "low"
	ImageModel      = "gemini-nano-banana-2.1"
	// ImageSize 1K (1024²) ≈ $0.034/image — the quality/cost knob.
	ImageSize = "1K"
)

const defaultBase = "https://generativelanguage.googleapis.com/v1beta"

// Error is a classified Gemini failure.
type Error struct {
	Msg      string
	Auth     bool // key missing/rejected → jobs park in waitingKey
	Rate     bool // 429/503 → back off and retry
	Safety   bool // content-policy refusal → never retried
	NotFound bool // unknown model id
	Billing  bool // key has no allocation (image models have no free tier)
}

func (e *Error) Error() string { return "gemini: " + e.Msg }

// Terminal: retrying is pointless or actively harmful (auto-rewriting to
// dodge a filter risks the user's account under Google's PUP).
func (e *Error) Terminal() bool { return e.Safety || e.Billing }

// AsError unwraps a *Error.
func AsError(err error) (*Error, bool) {
	var e *Error
	ok := errors.As(err, &e)
	return e, ok
}

type Client struct {
	key      string
	base     string
	http     *http.Client
	model    string // text model
	thinking string // thinking level; "" = the model's default
}

// New builds a client; an empty key makes every call fail with Auth.
func New(key string) *Client {
	return &Client{key: key, base: defaultBase, http: &http.Client{Timeout: 6 * time.Minute}, model: Model}
}

// WithModel returns a client whose JSON calls use another text model.
func (c *Client) WithModel(model, thinking string) *Client {
	c2 := *c
	c2.model, c2.thinking = model, thinking
	return &c2
}

// WithBase points the client elsewhere (tests).
func (c *Client) WithBase(base string) *Client {
	c2 := *c
	c2.base = strings.TrimRight(base, "/")
	return &c2
}

// InlineData is an inline media part.
type InlineData struct {
	MimeType string
	Data     []byte
}

// GenerateJSON runs structured generation and returns the raw JSON object
// text (callers schema-validate before persisting).
func (c *Client) GenerateJSON(ctx context.Context, prompt string, schema map[string]any) (json.RawMessage, error) {
	return c.generateJSON(ctx, prompt, schema, nil)
}

// GenerateJSONWithAudio is structured generation over an inline audio clip.
// Callers keep clips small (~10 min, low bitrate) to stay under the inline
// request limit.
func (c *Client) GenerateJSONWithAudio(ctx context.Context, prompt string, audio InlineData, schema map[string]any) (json.RawMessage, error) {
	return c.generateJSON(ctx, prompt, schema, []InlineData{audio})
}

func (c *Client) generateJSON(ctx context.Context, prompt string, schema map[string]any, extra []InlineData) (json.RawMessage, error) {
	parts := []map[string]any{{"text": prompt}}
	for _, d := range extra {
		parts = append(parts, inlinePart(d))
	}
	gen := map[string]any{}
	if schema != nil {
		gen["responseMimeType"] = "application/json"
		gen["responseSchema"] = schema
	}
	if c.thinking != "" {
		gen["thinkingConfig"] = map[string]any{"thinkingLevel": c.thinking}
	}
	body, err := c.post(ctx, c.model, map[string]any{
		"contents":         []any{map[string]any{"parts": parts}},
		"generationConfig": gen,
	})
	if err != nil {
		return nil, err
	}
	text, err := ParseTextResponse(body)
	if err != nil {
		return nil, err
	}
	var probe map[string]json.RawMessage
	if json.Unmarshal([]byte(text), &probe) != nil {
		return nil, &Error{Msg: "model returned invalid JSON"}
	}
	return json.RawMessage(text), nil
}

// Image is a generated image and the mime type the model actually produced.
type Image struct {
	Bytes    []byte
	MimeType string
}

// GenerateImage generates one image from prompt plus style references.
func (c *Client) GenerateImage(ctx context.Context, prompt string, refs []InlineData, aspectRatio string) (Image, error) {
	parts := []map[string]any{{"text": prompt}}
	for _, r := range refs {
		parts = append(parts, inlinePart(r))
	}
	body, err := c.post(ctx, ImageModel, map[string]any{
		"contents": []any{map[string]any{"role": "user", "parts": parts}},
		"generationConfig": map[string]any{
			// TEXT alongside IMAGE: omitting it makes some refusals come back
			// as an empty candidate instead of an explainable message.
			"responseModalities": []string{"IMAGE", "TEXT"},
			"imageConfig": map[string]any{
				"aspectRatio": aspectRatio,
				"imageSize":   ImageSize,
			},
		},
	})
	if err != nil {
		return Image{}, err
	}
	return ParseImageResponse(body)
}

func inlinePart(d InlineData) map[string]any {
	return map[string]any{"inline_data": map[string]any{
		"mime_type": d.MimeType,
		"data":      base64.StdEncoding.EncodeToString(d.Data),
	}}
}

func (c *Client) post(ctx context.Context, model string, payload any) ([]byte, error) {
	if c.key == "" {
		return nil, &Error{Msg: "no Gemini API key configured", Auth: true}
	}
	buf, err := json.Marshal(payload)
	if err != nil {
		return nil, err
	}
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, c.base+"/models/"+model+":generateContent", bytes.NewReader(buf))
	if err != nil {
		return nil, err
	}
	req.Header.Set("x-goog-api-key", c.key)
	req.Header.Set("Content-Type", "application/json")
	res, err := c.http.Do(req)
	if err != nil {
		if ctx.Err() != nil {
			return nil, ctx.Err()
		}
		return nil, &Error{Msg: "request failed: network error"}
	}
	defer res.Body.Close()
	body, err := io.ReadAll(io.LimitReader(res.Body, 64<<20))
	if err != nil {
		return nil, &Error{Msg: "response read failed"}
	}
	if res.StatusCode < 200 || res.StatusCode >= 300 {
		return nil, ClassifyHTTPError(res.StatusCode, body)
	}
	return body, nil
}

// ClassifyHTTPError maps a non-2xx response to a typed error, surfacing the
// API's own message (essential for diagnosis).
func ClassifyHTTPError(code int, body []byte) *Error {
	var env struct {
		Error struct {
			Message string `json:"message"`
		} `json:"error"`
	}
	detail := string(body)
	if json.Unmarshal(body, &env) == nil && env.Error.Message != "" {
		detail = env.Error.Message
	}
	// Checked on the whole message: Google's quota text only gets to the
	// limit after several hundred characters.
	noAllocation := strings.Contains(detail, "limit: 0")
	if len(detail) > 300 {
		detail = detail[:300]
	}
	switch {
	case code == 401 || code == 403 || (code == 400 && strings.Contains(detail, "API key")):
		return &Error{Msg: fmt.Sprintf("key rejected (%d): %s", code, detail), Auth: true}
	case code == 429 || code == 503:
		// 503 = overloaded: transient like a rate limit. `limit: 0` means
		// the key has no allocation for this model at all (image models
		// have NO free tier) — retrying never succeeds.
		if noAllocation {
			return &Error{Msg: "image generation needs a Gemini key with billing enabled — image models have no free tier", Billing: true}
		}
		return &Error{Msg: "rate limited: " + detail, Rate: true}
	case code == 404:
		return &Error{Msg: "model not found: " + detail, NotFound: true}
	default:
		return &Error{Msg: fmt.Sprintf("HTTP %d: %s", code, detail)}
	}
}

type part struct {
	Text       string      `json:"text"`
	Thought    bool        `json:"thought"`
	InlineData *inlineResp `json:"inlineData"`
	InlineSnek *inlineResp `json:"inline_data"`
}

type inlineResp struct {
	MimeType  string `json:"mimeType"`
	MimeSnake string `json:"mime_type"`
	Data      string `json:"data"`
}

type response struct {
	Candidates []struct {
		Content struct {
			Parts []part `json:"parts"`
		} `json:"content"`
		FinishReason string `json:"finishReason"`
	} `json:"candidates"`
	PromptFeedback struct {
		BlockReason string `json:"blockReason"`
	} `json:"promptFeedback"`
}

// ParseTextResponse joins the first candidate's text parts (thought parts
// excluded).
func ParseTextResponse(body []byte) (string, error) {
	var r response
	if err := json.Unmarshal(body, &r); err != nil {
		return "", &Error{Msg: "unparseable response"}
	}
	if len(r.Candidates) == 0 {
		return "", &Error{Msg: "empty response"}
	}
	var b strings.Builder
	for _, p := range r.Candidates[0].Content.Parts {
		if !p.Thought {
			b.WriteString(p.Text)
		}
	}
	if b.Len() == 0 {
		return "", &Error{Msg: "empty response text"}
	}
	return b.String(), nil
}

// ParseImageResponse picks the LAST non-thought image part. Reasoning image
// models emit interim drafts flagged `thought: true` — persisting one would
// be a silent quality bug. The mime type is read, never assumed.
func ParseImageResponse(body []byte) (Image, error) {
	var r response
	if err := json.Unmarshal(body, &r); err != nil {
		return Image{}, &Error{Msg: "unparseable response"}
	}
	if len(r.Candidates) == 0 {
		block := r.PromptFeedback.BlockReason
		if block == "" {
			block = "unknown"
		}
		return Image{}, &Error{Msg: "image request blocked (" + block + ")", Safety: true}
	}
	cand := r.Candidates[0]
	var chosen *inlineResp
	for _, p := range cand.Content.Parts {
		if p.Thought {
			continue
		}
		in := p.InlineData
		if in == nil {
			in = p.InlineSnek
		}
		if in != nil && in.Data != "" {
			chosen = in
		}
	}
	if chosen != nil {
		data, err := base64.StdEncoding.DecodeString(chosen.Data)
		if err != nil {
			return Image{}, &Error{Msg: "image data is not valid base64"}
		}
		mime := chosen.MimeType
		if mime == "" {
			mime = chosen.MimeSnake
		}
		if mime == "" {
			mime = "image/png"
		}
		return Image{Bytes: data, MimeType: mime}, nil
	}
	// No image: a safety stop or the model replied in text.
	finish := cand.FinishReason
	var texts []string
	for _, p := range cand.Content.Parts {
		if p.Text != "" {
			texts = append(texts, p.Text)
		}
	}
	text := strings.TrimSpace(strings.Join(texts, " "))
	msg := "no image returned"
	if finish != "" {
		msg += " (" + finish + ")"
	}
	if text != "" {
		if len(text) > 160 {
			text = text[:160]
		}
		msg += ": " + text
	}
	return Image{}, &Error{
		Msg: msg,
		// STOP + a text-only reply is a soft refusal; RECITATION means the
		// reference covers tripped copyright. Both terminal.
		Safety: strings.Contains(finish, "SAFETY") || strings.Contains(finish, "PROHIBITED") ||
			strings.Contains(finish, "RECITATION") || (finish == "STOP" && text != ""),
	}
}
