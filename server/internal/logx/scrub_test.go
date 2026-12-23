package logx

import (
	"bytes"
	"errors"
	"log/slog"
	"strings"
	"testing"
)

func TestScrubbingHandler(t *testing.T) {
	var buf bytes.Buffer
	log := New(&buf, slog.LevelInfo, "abs-server-key-123", "")
	log.Info("calling https://user:pw@abs.local/api?token=abc with Bearer eyJhbGciOi.eyJzdWIiOi.sig",
		"err", errors.New("x-goog-api-key=AIzaSyA1234567890abcdefghijklmnop failed"),
		"key", "abs-server-key-123",
		slog.Group("req", "auth", "Bearer sometoken"))
	out := buf.String()
	for _, leak := range []string{"pw@", "token=abc", "eyJhbGciOi", "AIzaSyA1234567890", "abs-server-key-123", "sometoken"} {
		if strings.Contains(out, leak) {
			t.Errorf("leaked %q in %s", leak, out)
		}
	}
	if !strings.Contains(out, "abs.local/api") {
		t.Errorf("over-scrubbed: %s", out)
	}
}
