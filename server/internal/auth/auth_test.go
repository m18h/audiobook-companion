package auth

import (
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"sync/atomic"
	"testing"

	"companion/server/internal/abs"
)

// fakeABS answers /api/me and /api/items/{id} with configurable statuses.
func fakeABS(t *testing.T, meStatus, itemStatus *int, calls *atomic.Int32) *httptest.Server {
	t.Helper()
	mux := http.NewServeMux()
	mux.HandleFunc("GET /api/me", func(w http.ResponseWriter, r *http.Request) {
		calls.Add(1)
		if r.Header.Get("Authorization") != "Bearer user-token" {
			w.WriteHeader(401)
			return
		}
		w.WriteHeader(*meStatus)
		io.WriteString(w, `{"id":"u1"}`)
	})
	mux.HandleFunc("GET /api/items/{id}", func(w http.ResponseWriter, r *http.Request) {
		calls.Add(1)
		w.WriteHeader(*itemStatus)
		io.WriteString(w, `{"id":"li_1"}`)
	})
	srv := httptest.NewServer(mux)
	t.Cleanup(srv.Close)
	return srv
}

func handler(a *Authenticator) http.Handler {
	mux := http.NewServeMux()
	ok := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) { w.WriteHeader(204) })
	mux.Handle("GET /companion/status", a.Middleware(ok))
	mux.Handle("GET /companion/books/{bookId}/companion", a.Middleware(a.RequireItem(ok)))
	return mux
}

func do(h http.Handler, path, token string) int {
	req := httptest.NewRequest("GET", path, nil)
	if token != "" {
		req.Header.Set("Authorization", "Bearer "+token)
	}
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, req)
	return rec.Code
}

func TestStatusMapping(t *testing.T) {
	cases := []struct {
		name       string
		me, item   int
		path       string
		token      string
		wantStatus int
	}{
		{"valid token", 200, 200, "/companion/status", "user-token", 204},
		{"missing token", 200, 200, "/companion/status", "", 401},
		{"ABS rejects token", 200, 200, "/companion/status", "stale-token", 401},
		{"ABS 403 on me", 403, 200, "/companion/status", "user-token", 401},
		{"ABS 500", 500, 200, "/companion/status", "user-token", 502},
		{"ABS 503", 503, 200, "/companion/status", "user-token", 502},
		{"item visible", 200, 200, "/companion/books/li_1/companion", "user-token", 204},
		{"item 404", 200, 404, "/companion/books/li_1/companion", "user-token", 404},
		{"item 403 is not a sign-out", 200, 403, "/companion/books/li_1/companion", "user-token", 404},
		{"item 401", 200, 401, "/companion/books/li_1/companion", "user-token", 401},
		{"item ABS 502", 200, 502, "/companion/books/li_1/companion", "user-token", 502},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			me, item := c.me, c.item
			var calls atomic.Int32
			srv := fakeABS(t, &me, &item, &calls)
			a := New(abs.New(srv.URL, "server-key"), slog.New(slog.NewTextHandler(io.Discard, nil)))
			if got := do(handler(a), c.path, c.token); got != c.wantStatus {
				t.Fatalf("status %d, want %d", got, c.wantStatus)
			}
		})
	}
}

func TestUnreachableABSIs502(t *testing.T) {
	srv := httptest.NewServer(http.NotFoundHandler())
	url := srv.URL
	srv.Close()
	a := New(abs.New(url, "k"), slog.New(slog.NewTextHandler(io.Discard, nil)))
	if got := do(handler(a), "/companion/status", "user-token"); got != 502 {
		t.Fatalf("status %d, want 502", got)
	}
}

func TestPositiveResultsAreCached(t *testing.T) {
	me, item := 200, 200
	var calls atomic.Int32
	srv := fakeABS(t, &me, &item, &calls)
	a := New(abs.New(srv.URL, "k"), slog.New(slog.NewTextHandler(io.Discard, nil)))
	h := handler(a)
	for range 3 {
		if got := do(h, "/companion/books/li_1/companion", "user-token"); got != 204 {
			t.Fatalf("status %d", got)
		}
	}
	if n := calls.Load(); n != 2 { // one /api/me + one item check
		t.Fatalf("ABS called %d times, want 2", n)
	}
	// Rejections are not cached: a now-valid answer goes through.
	me = 500
	if got := do(h, "/companion/status", "other-token"); got != 401 {
		t.Fatalf("other token: %d", got)
	}
}
