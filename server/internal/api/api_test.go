package api

import (
	"compress/gzip"
	"context"
	"encoding/json"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"net/url"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"companion/server/internal/store"
)

var timeZero time.Time

type passAuth struct{}

func (passAuth) Middleware(h http.Handler) http.Handler  { return h }
func (passAuth) RequireItem(h http.Handler) http.Handler { return h }

type fakePipe struct{ paused bool }

func (f *fakePipe) Paused() bool                                          { return f.paused }
func (f *fakePipe) Activity() *string                                     { return nil }
func (f *fakePipe) SetPaused(_ context.Context, p bool) error             { f.paused = p; return nil }
func (f *fakePipe) Process(context.Context, string, string) error         { return nil }
func (f *fakePipe) ReprocessAll(context.Context, string, string) error    { return nil }
func (f *fakePipe) ReprocessImages(context.Context, string, string) error { return nil }

func setup(t *testing.T) (http.Handler, *store.Store, string) {
	t.Helper()
	dir := t.TempDir()
	st, err := store.Open(context.Background(), filepath.Join(dir, "t.db"))
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { st.Close() })
	s := &Server{Store: st, Pipeline: &fakePipe{}, Auth: passAuth{}, ABSURL: &url.URL{Scheme: "http", Host: "abs.invalid"},
		DataDir: dir, Transcriber: "whisper",
		Log: slog.New(slog.NewTextHandler(io.Discard, nil))}
	return s.Handler(), st, dir
}

func get(h http.Handler, method, path string, gz bool) *httptest.ResponseRecorder {
	req := httptest.NewRequest(method, path, nil)
	if gz {
		req.Header.Set("Accept-Encoding", "gzip")
	}
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, req)
	return rec
}

func body(t *testing.T, rec *httptest.ResponseRecorder) string {
	t.Helper()
	var r io.Reader = rec.Body
	if rec.Header().Get("Content-Encoding") == "gzip" {
		zr, err := gzip.NewReader(rec.Body)
		if err != nil {
			t.Fatal(err)
		}
		r = zr
	}
	b, _ := io.ReadAll(r)
	return string(b)
}

func TestStatusShapeUsesNullsAndEmptyArrays(t *testing.T) {
	h, st, _ := setup(t)
	rec := get(h, "GET", "/companion/status", false)
	if b := body(t, rec); !strings.Contains(b, `"activity":null`) || !strings.Contains(b, `"books":[]`) {
		t.Fatalf("empty status: %s", b)
	}
	ctx := context.Background()
	st.EnsureBook(ctx, "li_1", "ink")
	b := body(t, get(h, "GET", "/companion/status", false))
	if !strings.Contains(b, `"error":null`) || !strings.Contains(b, `"jobs":[]`) || !strings.Contains(b, `"status":"queued"`) {
		t.Fatalf("book status: %s", b)
	}
}

func TestCompanionGzipAndShape(t *testing.T) {
	h, st, _ := setup(t)
	ctx := context.Background()
	st.EnsureBook(ctx, "li_1", "ink")
	st.EnqueueChapters(ctx, "li_1", []store.Chapter{{Idx: 0, Title: "One", EndMs: 1000}}, nil)
	long := strings.Repeat("words ", 400)
	st.InsertSegments(ctx, "li_1", []store.Segment{{ChapterIdx: 0, StartMs: 0, EndMs: 500, Text: long}})
	st.ApplyExtraction(ctx, "li_1", 0, "", []store.Entity{{ID: "e1", Kind: "character", Name: "Wren", FirstChapterIdx: 0}}, nil)

	rec := get(h, "GET", "/companion/books/li_1/companion", true)
	if rec.Code != 200 || rec.Header().Get("Content-Encoding") != "gzip" {
		t.Fatalf("code=%d enc=%q", rec.Code, rec.Header().Get("Content-Encoding"))
	}
	raw := body(t, rec)
	var c map[string]any
	if err := json.Unmarshal([]byte(raw), &c); err != nil {
		t.Fatal(err)
	}
	if c["full"] != true || !strings.Contains(raw, `"aliases":[]`) || !strings.Contains(raw, `"chapterIdxs":[]`) ||
		!strings.Contains(raw, `"versions":[]`) || !strings.Contains(raw, `"images":[]`) {
		t.Fatalf("shape: %.400s", raw)
	}
	rev := int64(c["rev"].(float64))

	// Delta with the same epoch/rev is empty; ungzipped when not asked.
	rec = get(h, "GET", "/companion/books/li_1/companion?epoch="+c["epoch"].(string)+"&since="+jsonInt(rev), false)
	raw = body(t, rec)
	if rec.Header().Get("Content-Encoding") != "" || !strings.Contains(raw, `"full":false`) || !strings.Contains(raw, `"segments":[]`) {
		t.Fatalf("delta: %s", raw)
	}

	if rec := get(h, "GET", "/companion/books/li_404/companion", false); rec.Code != 404 || !strings.Contains(body(t, rec), `"error"`) {
		t.Fatalf("unknown book: %d", rec.Code)
	}
}

func jsonInt(n int64) string { b, _ := json.Marshal(n); return string(b) }

func TestImageBytesNotGzipped(t *testing.T) {
	h, st, dir := setup(t)
	ctx := context.Background()
	st.EnsureBook(ctx, "li_1", "ink")
	os.MkdirAll(filepath.Join(dir, "books/li_1/images"), 0o755)
	os.WriteFile(filepath.Join(dir, "books/li_1/images/chapter_ch0.jpg"), []byte(strings.Repeat("x", 5000)), 0o644)
	st.UpsertImage(ctx, store.Image{ID: "img1", BookID: "li_1", Kind: "chapterArt", TargetID: "ch0",
		FilePath: "books/li_1/images/chapter_ch0.jpg", MimeType: "image/jpeg", CacheKey: "abc"})

	rec := get(h, "GET", "/companion/books/li_1/images/img1", true)
	if rec.Code != 200 || rec.Header().Get("Content-Type") != "image/jpeg" || rec.Header().Get("Content-Encoding") != "" || rec.Body.Len() != 5000 {
		t.Fatalf("code=%d type=%q enc=%q len=%d", rec.Code, rec.Header().Get("Content-Type"), rec.Header().Get("Content-Encoding"), rec.Body.Len())
	}
	if rec := get(h, "GET", "/companion/books/li_1/images/nope", false); rec.Code != 404 {
		t.Fatalf("unknown image: %d", rec.Code)
	}
	if rec := get(h, "GET", "/companion/books/li_2/images/img1", false); rec.Code != 404 {
		t.Fatal("image served under another book")
	}
}

func TestReprocessValidation(t *testing.T) {
	h, _, _ := setup(t)
	req := httptest.NewRequest("POST", "/companion/books/li_1/reprocess", strings.NewReader(`{"scope":"some"}`))
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, req)
	if rec.Code != 400 {
		t.Fatalf("bad scope: %d", rec.Code)
	}
	req = httptest.NewRequest("POST", "/companion/books/li_1/process", strings.NewReader(`{"artStyle":"crayon"}`))
	rec = httptest.NewRecorder()
	h.ServeHTTP(rec, req)
	if rec.Code != 400 {
		t.Fatalf("bad style: %d", rec.Code)
	}
}
