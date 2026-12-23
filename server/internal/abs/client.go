// Package abs is a thin Audiobookshelf HTTP client. Background work uses
// the server's own API key; auth checks forward the user's bearer token.
package abs

import (
	"context"
	"encoding/base64"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"os"
	"path/filepath"
	"strings"
	"time"
)

// Kind classifies an ABS failure.
type Kind int

const (
	// Unavailable: network failure, timeout, or a 5xx — not the caller's fault.
	Unavailable Kind = iota
	// Unauthorized: ABS answered 401 (or 403 on /api/me).
	Unauthorized
	// Forbidden: ABS answered 403.
	Forbidden
	// NotFound: ABS answered 404.
	NotFound
	// Invalid: unexpected status or an unparseable body.
	Invalid
)

// Error is a classified ABS failure. Messages never carry tokens or keys.
type Error struct {
	Kind   Kind
	Status int
	Msg    string
}

func (e *Error) Error() string { return "abs: " + e.Msg }

// KindOf extracts the Kind of err (Unavailable for unclassified errors).
func KindOf(err error) Kind {
	var e *Error
	if errors.As(err, &e) {
		return e.Kind
	}
	return Unavailable
}

type Client struct {
	base   string
	apiKey string
	http   *http.Client // short calls
	dl     *http.Client // downloads (no overall timeout)
}

// New builds a client for base (already normalized, no trailing slash).
func New(base, apiKey string) *Client {
	return &Client{
		base:   base,
		apiKey: apiKey,
		http:   &http.Client{Timeout: 20 * time.Second},
		dl:     &http.Client{},
	}
}

func (c *Client) do(ctx context.Context, hc *http.Client, token, path string, q url.Values) (*http.Response, error) {
	u := c.base + path
	if len(q) > 0 {
		u += "?" + q.Encode()
	}
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, u, nil)
	if err != nil {
		return nil, &Error{Kind: Invalid, Msg: "bad request"}
	}
	req.Header.Set("Authorization", "Bearer "+token)
	res, err := hc.Do(req)
	if err != nil {
		if ctx.Err() != nil {
			return nil, ctx.Err()
		}
		// Never echo the URL/error verbatim beyond the path: keep it terse.
		return nil, &Error{Kind: Unavailable, Msg: "server unreachable (" + path + ")"}
	}
	if res.StatusCode >= 200 && res.StatusCode < 300 {
		return res, nil
	}
	io.Copy(io.Discard, io.LimitReader(res.Body, 64<<10))
	res.Body.Close()
	return nil, statusError(res.StatusCode, path)
}

func statusError(code int, path string) *Error {
	switch {
	case code == http.StatusUnauthorized:
		return &Error{Kind: Unauthorized, Status: code, Msg: "not authorized (" + path + ")"}
	case code == http.StatusForbidden:
		return &Error{Kind: Forbidden, Status: code, Msg: "forbidden (" + path + ")"}
	case code == http.StatusNotFound:
		return &Error{Kind: NotFound, Status: code, Msg: "not found (" + path + ")"}
	case code >= 500:
		return &Error{Kind: Unavailable, Status: code, Msg: fmt.Sprintf("server error %d (%s)", code, path)}
	default:
		return &Error{Kind: Invalid, Status: code, Msg: fmt.Sprintf("unexpected status %d (%s)", code, path)}
	}
}

func (c *Client) getJSON(ctx context.Context, token, path string, q url.Values, out any) error {
	res, err := c.do(ctx, c.http, token, path, q)
	if err != nil {
		return err
	}
	defer res.Body.Close()
	if err := json.NewDecoder(io.LimitReader(res.Body, 32<<20)).Decode(out); err != nil {
		return &Error{Kind: Invalid, Status: res.StatusCode, Msg: "unparseable response (" + path + ")"}
	}
	return nil
}

func (c *Client) getOK(ctx context.Context, token, path string) error {
	res, err := c.do(ctx, c.http, token, path, nil)
	if err != nil {
		return err
	}
	io.Copy(io.Discard, io.LimitReader(res.Body, 32<<20))
	return res.Body.Close()
}

// --- user-token calls (auth) ------------------------------------------------

// Me validates a user's bearer token via GET /api/me.
func (c *Client) Me(ctx context.Context, userToken string) error {
	return c.getOK(ctx, userToken, "/api/me")
}

// CanSeeItem checks GET /api/items/{id} with the user's token.
func (c *Client) CanSeeItem(ctx context.Context, userToken, itemID string) error {
	return c.getOK(ctx, userToken, "/api/items/"+url.PathEscape(itemID))
}

// --- server-key calls (background work) -------------------------------------

// Item fetches the expanded item detail.
func (c *Client) Item(ctx context.Context, itemID string) (ItemDetail, error) {
	var raw map[string]any
	if err := c.getJSON(ctx, c.apiKey, "/api/items/"+url.PathEscape(itemID), url.Values{"expanded": {"1"}}, &raw); err != nil {
		return ItemDetail{}, err
	}
	return ParseItemDetail(raw)
}

// SeriesItems lists a library's items belonging to a series (ABS filter
// syntax: `series.<base64(seriesId)>`).
func (c *Client) SeriesItems(ctx context.Context, libraryID, seriesID string) ([]ItemSummary, error) {
	var raw struct {
		Results []map[string]any `json:"results"`
	}
	q := url.Values{
		"filter":   {"series." + base64.StdEncoding.EncodeToString([]byte(seriesID))},
		"limit":    {"0"},
		"minified": {"1"},
	}
	if err := c.getJSON(ctx, c.apiKey, "/api/libraries/"+url.PathEscape(libraryID)+"/items", q, &raw); err != nil {
		return nil, err
	}
	out := make([]ItemSummary, 0, len(raw.Results))
	for _, r := range raw.Results {
		if s, ok := parseSeriesMember(r, seriesID); ok {
			out = append(out, s)
		}
	}
	return out, nil
}

// CoverPath is the cover request path+query; also the style-reference
// identity inside image cache keys (the whole reference set is hashed).
func CoverPath(itemID string, width int, updatedAt *int64) string {
	p := fmt.Sprintf("/api/items/%s/cover?width=%d", url.PathEscape(itemID), width)
	if updatedAt != nil {
		p += fmt.Sprintf("&ts=%d", *updatedAt)
	}
	return p
}

// Fetch GETs a server-relative path (e.g. a CoverPath) with the server key
// and returns the body and its mime type.
func (c *Client) Fetch(ctx context.Context, pathAndQuery string) ([]byte, string, error) {
	path, rawQ, _ := strings.Cut(pathAndQuery, "?")
	q, _ := url.ParseQuery(rawQ)
	res, err := c.do(ctx, c.http, c.apiKey, path, q)
	if err != nil {
		return nil, "", err
	}
	defer res.Body.Close()
	b, err := io.ReadAll(io.LimitReader(res.Body, 20<<20))
	if err != nil {
		return nil, "", &Error{Kind: Unavailable, Msg: "read failed (" + path + ")"}
	}
	mime, _, _ := strings.Cut(res.Header.Get("Content-Type"), ";")
	if mime = strings.TrimSpace(mime); mime == "" {
		mime = "image/jpeg"
	}
	return b, mime, nil
}

// Download streams /api/items/{id}/file/{ino} to dst atomically (via a
// .part file); progress gets (received, total) on each whole-percent change
// when the size is known.
func (c *Client) Download(ctx context.Context, itemID, ino, dst string, progress func(received, total int64)) error {
	path := "/api/items/" + url.PathEscape(itemID) + "/file/" + url.PathEscape(ino)
	res, err := c.do(ctx, c.dl, c.apiKey, path, nil)
	if err != nil {
		return err
	}
	defer res.Body.Close()
	if err := os.MkdirAll(filepath.Dir(dst), 0o755); err != nil {
		return err
	}
	part := dst + ".part"
	f, err := os.Create(part)
	if err != nil {
		return err
	}
	pw := &progressWriter{w: f, total: res.ContentLength, fn: progress}
	_, err = io.Copy(pw, res.Body)
	if cerr := f.Close(); err == nil {
		err = cerr
	}
	if err != nil {
		os.Remove(part)
		if ctx.Err() != nil {
			return ctx.Err()
		}
		return &Error{Kind: Unavailable, Msg: "download interrupted (" + path + ")"}
	}
	return os.Rename(part, dst)
}

type progressWriter struct {
	w        io.Writer
	n, total int64
	fn       func(int64, int64)
	lastPct  int64
}

func (p *progressWriter) Write(b []byte) (int, error) {
	n, err := p.w.Write(b)
	p.n += int64(n)
	if p.fn != nil {
		if p.total > 0 {
			if pct := p.n * 100 / p.total; pct != p.lastPct {
				p.lastPct = pct
				p.fn(p.n, p.total)
			}
		}
	}
	return n, err
}
