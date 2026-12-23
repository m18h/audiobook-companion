// Package logx wraps slog with a scrubbing handler: tokens, API keys and
// URLs carrying credentials never reach the log sink (MASVS-STORAGE-3).
package logx

import (
	"context"
	"fmt"
	"io"
	"log/slog"
	"regexp"
	"strings"
)

var patterns = []struct {
	re   *regexp.Regexp
	repl string
}{
	// Authorization headers / bearer tokens.
	{regexp.MustCompile(`(?i)\bbearer\s+[A-Za-z0-9._~+/=-]+`), "Bearer [redacted]"},
	// JWTs (ABS access/refresh tokens) wherever they appear.
	{regexp.MustCompile(`eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+`), "[redacted-jwt]"},
	// Google API keys.
	{regexp.MustCompile(`AIza[0-9A-Za-z_-]{20,}`), "[redacted-key]"},
	// Credential-ish query/header parameters.
	{regexp.MustCompile(`(?i)\b(token|api_key|apikey|key|x-goog-api-key|password|secret)=([^&\s"']+)`), "$1=[redacted]"},
	// URLs with embedded credentials.
	{regexp.MustCompile(`(?i)([a-z][a-z0-9+.-]*://)[^/@\s]+@`), "$1[redacted]@"},
}

// Scrub removes secrets from s: every known secret verbatim, then generic
// token/key/credential patterns.
func Scrub(s string, secrets ...string) string {
	for _, sec := range secrets {
		if len(sec) >= 4 {
			s = strings.ReplaceAll(s, sec, "[redacted]")
		}
	}
	for _, p := range patterns {
		s = p.re.ReplaceAllString(s, p.repl)
	}
	return s
}

// Handler scrubs the message and every string-ish attribute (including
// errors and Stringers) before delegating.
type Handler struct {
	inner   slog.Handler
	secrets []string
}

// NewHandler wraps inner; secrets are additionally redacted verbatim.
func NewHandler(inner slog.Handler, secrets ...string) *Handler {
	var s []string
	for _, x := range secrets {
		if x != "" {
			s = append(s, x)
		}
	}
	return &Handler{inner: inner, secrets: s}
}

// New builds a scrubbing text logger writing to w.
func New(w io.Writer, level slog.Level, secrets ...string) *slog.Logger {
	return slog.New(NewHandler(slog.NewTextHandler(w, &slog.HandlerOptions{Level: level}), secrets...))
}

func (h *Handler) Enabled(ctx context.Context, l slog.Level) bool { return h.inner.Enabled(ctx, l) }

func (h *Handler) Handle(ctx context.Context, r slog.Record) error {
	out := slog.NewRecord(r.Time, r.Level, Scrub(r.Message, h.secrets...), r.PC)
	r.Attrs(func(a slog.Attr) bool {
		out.AddAttrs(h.scrubAttr(a))
		return true
	})
	return h.inner.Handle(ctx, out)
}

func (h *Handler) WithAttrs(attrs []slog.Attr) slog.Handler {
	clean := make([]slog.Attr, len(attrs))
	for i, a := range attrs {
		clean[i] = h.scrubAttr(a)
	}
	return &Handler{inner: h.inner.WithAttrs(clean), secrets: h.secrets}
}

func (h *Handler) WithGroup(name string) slog.Handler {
	return &Handler{inner: h.inner.WithGroup(name), secrets: h.secrets}
}

func (h *Handler) scrubAttr(a slog.Attr) slog.Attr {
	v := a.Value.Resolve()
	switch v.Kind() {
	case slog.KindString:
		return slog.String(a.Key, Scrub(v.String(), h.secrets...))
	case slog.KindGroup:
		g := v.Group()
		out := make([]any, len(g))
		for i, ga := range g {
			out[i] = h.scrubAttr(ga)
		}
		return slog.Group(a.Key, out...)
	case slog.KindAny:
		switch x := v.Any().(type) {
		case error:
			return slog.String(a.Key, Scrub(x.Error(), h.secrets...))
		case fmt.Stringer:
			return slog.String(a.Key, Scrub(x.String(), h.secrets...))
		case []byte:
			return slog.String(a.Key, Scrub(string(x), h.secrets...))
		default:
			return slog.String(a.Key, Scrub(fmt.Sprint(x), h.secrets...))
		}
	}
	return slog.Attr{Key: a.Key, Value: v}
}
