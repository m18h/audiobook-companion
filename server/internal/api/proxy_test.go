package api

import (
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"net/url"
	"strings"
	"testing"
)

// frontDoor serves a Server whose ABS is the given handler, mounted under
// /audiobookshelf like a real ABS with a router base path.
func frontDoor(t *testing.T, absHandler http.HandlerFunc) (front, absSrv *httptest.Server) {
	t.Helper()
	absSrv = httptest.NewServer(absHandler)
	t.Cleanup(absSrv.Close)
	target, err := url.Parse(absSrv.URL + "/audiobookshelf")
	if err != nil {
		t.Fatal(err)
	}
	s := &Server{Pipeline: &fakePipe{}, Auth: passAuth{}, ABSURL: target,
		Log: slog.New(slog.NewTextHandler(io.Discard, nil))}
	front = httptest.NewServer(s.Handler())
	t.Cleanup(front.Close)
	return front, absSrv
}

func do(t *testing.T, method, u, body string, headers map[string]string) (*http.Response, string) {
	t.Helper()
	req, err := http.NewRequest(method, u, strings.NewReader(body))
	if err != nil {
		t.Fatal(err)
	}
	for k, v := range headers {
		req.Header.Set(k, v)
	}
	res, err := http.DefaultClient.Do(req)
	if err != nil {
		t.Fatal(err)
	}
	defer res.Body.Close()
	b, err := io.ReadAll(res.Body)
	if err != nil {
		t.Fatal(err)
	}
	return res, string(b)
}

func TestProxyForwardsLoginAndRefresh(t *testing.T) {
	var absHost string
	front, absSrv := frontDoor(t, func(w http.ResponseWriter, r *http.Request) {
		absHost = r.Host
		body, _ := io.ReadAll(r.Body)
		switch r.Method + " " + r.URL.Path {
		case "POST /audiobookshelf/login":
			if r.Header.Get("X-Return-Tokens") != "true" || r.Header.Get("X-Forwarded-For") == "" ||
				r.Header.Get("Authorization") != "" {
				t.Errorf("login headers: %v", r.Header)
			}
			if string(body) != `{"username":"m","password":"right"}` {
				w.WriteHeader(http.StatusUnauthorized)
				return
			}
			io.WriteString(w, `{"user":{"accessToken":"at"}}`)
		case "POST /audiobookshelf/auth/refresh":
			io.WriteString(w, r.Header.Get("X-Refresh-Token"))
		default:
			t.Errorf("unexpected ABS call: %s %s", r.Method, r.URL.Path)
		}
	})

	res, body := do(t, "POST", front.URL+"/login", `{"username":"m","password":"right"}`,
		map[string]string{"X-Return-Tokens": "true"})
	if res.StatusCode != 200 || body != `{"user":{"accessToken":"at"}}` {
		t.Fatalf("login: %d %s", res.StatusCode, body)
	}
	if absHost != strings.TrimPrefix(absSrv.URL, "http://") {
		t.Fatalf("ABS saw Host %q", absHost)
	}
	if res, _ := do(t, "POST", front.URL+"/login", `{"username":"m","password":"wrong"}`,
		map[string]string{"X-Return-Tokens": "true"}); res.StatusCode != 401 {
		t.Fatalf("bad password: %d", res.StatusCode)
	}
	if _, body := do(t, "POST", front.URL+"/auth/refresh", "", map[string]string{"X-Refresh-Token": "rt"}); body != "rt" {
		t.Fatalf("refresh: %q", body)
	}
}

func TestProxyStreamsAPIWithCallerCredentials(t *testing.T) {
	front, _ := frontDoor(t, func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/audiobookshelf/api/items/li_1/file/11" || r.URL.RawQuery != "a=1" {
			t.Errorf("path: %s", r.URL)
		}
		if r.Header.Get("Authorization") != "Bearer user-token" {
			t.Errorf("authorization: %q", r.Header.Get("Authorization"))
		}
		http.ServeContent(w, r, "a.mp3", timeZero, strings.NewReader("0123456789"))
	})
	res, body := do(t, "GET", front.URL+"/api/items/li_1/file/11?a=1", "",
		map[string]string{"Authorization": "Bearer user-token", "Range": "bytes=2-4"})
	if res.StatusCode != http.StatusPartialContent || body != "234" || res.Header.Get("Content-Range") != "bytes 2-4/10" {
		t.Fatalf("range: %d %q %q", res.StatusCode, body, res.Header.Get("Content-Range"))
	}
}

func TestOnlyABSRoutesReachABS(t *testing.T) {
	front, _ := frontDoor(t, func(w http.ResponseWriter, r *http.Request) {
		t.Errorf("leaked to ABS: %s", r.URL.Path)
	})
	for _, p := range []string{"/", "/audiobookshelf/", "/socket.io/", "/companion/nope"} {
		if res, _ := do(t, "GET", front.URL+p, "", nil); res.StatusCode != 404 {
			t.Errorf("%s: %d", p, res.StatusCode)
		}
	}
	if res, body := do(t, "GET", front.URL+"/healthz", "", nil); res.StatusCode != 200 || !strings.Contains(body, `"app":"audiobook-companion"`) {
		t.Fatalf("healthz: %d %s", res.StatusCode, body)
	}
}

func TestProxyAnswers502WhenABSIsDown(t *testing.T) {
	front, absSrv := frontDoor(t, func(http.ResponseWriter, *http.Request) {})
	absSrv.Close()
	for _, p := range []string{"/auth/refresh", "/api/libraries"} {
		res, body := do(t, "POST", front.URL+p, "", nil)
		if res.StatusCode != http.StatusBadGateway || !strings.Contains(body, "Audiobookshelf is unreachable") {
			t.Fatalf("%s: %d %s", p, res.StatusCode, body)
		}
	}
}
