// Package auth validates the app's ABS bearer token against ABS itself.
//
// Contract rules: 401 ONLY when ABS rejected the token (the app treats 401
// as "refresh, retry once, else sign out"); 502 when ABS is unreachable or
// failing; positive results are cached for 5 minutes keyed by sha256 —
// the raw token is never stored or logged.
package auth

import (
	"context"
	"crypto/sha256"
	"encoding/json"
	"log/slog"
	"net/http"
	"strings"
	"sync"
	"time"

	"companion/server/internal/abs"
)

const ttl = 5 * time.Minute

// ABS is the validation seam (implemented by *abs.Client).
type ABS interface {
	Me(ctx context.Context, userToken string) error
	CanSeeItem(ctx context.Context, userToken, itemID string) error
}

type Authenticator struct {
	abs   ABS
	log   *slog.Logger
	now   func() time.Time
	me    *cache
	items *cache
}

func New(a ABS, log *slog.Logger) *Authenticator {
	return &Authenticator{abs: a, log: log, now: time.Now, me: newCache(), items: newCache()}
}

type ctxKey struct{}

// Middleware requires a bearer token ABS accepts.
func (a *Authenticator) Middleware(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		token, ok := bearer(r)
		if !ok {
			writeErr(w, http.StatusUnauthorized, "missing bearer token")
			return
		}
		key := sha256.Sum256([]byte(token))
		if !a.me.valid(key, a.now()) {
			if err := a.abs.Me(r.Context(), token); err != nil {
				status, msg := mapMe(err)
				if status == http.StatusBadGateway {
					a.log.Warn("auth: ABS unavailable", "err", err)
				}
				writeErr(w, status, msg)
				return
			}
			a.me.put(key, a.now().Add(ttl))
		}
		next.ServeHTTP(w, r.WithContext(context.WithValue(r.Context(), ctxKey{}, token)))
	})
}

// RequireItem gates book-scoped routes: the user must be able to see the
// ABS item named by the {bookId} path value.
func (a *Authenticator) RequireItem(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		token, _ := r.Context().Value(ctxKey{}).(string)
		itemID := r.PathValue("bookId")
		key := sha256.Sum256([]byte(token + "\x00" + itemID))
		if !a.items.valid(key, a.now()) {
			if err := a.abs.CanSeeItem(r.Context(), token, itemID); err != nil {
				status, msg := mapItem(err)
				if status == http.StatusBadGateway {
					a.log.Warn("auth: ABS unavailable (item check)", "err", err)
				}
				writeErr(w, status, msg)
				return
			}
			a.items.put(key, a.now().Add(ttl))
		}
		next.ServeHTTP(w, r)
	})
}

func mapMe(err error) (int, string) {
	switch abs.KindOf(err) {
	case abs.Unauthorized, abs.Forbidden:
		return http.StatusUnauthorized, "Audiobookshelf rejected the token"
	default:
		return http.StatusBadGateway, "Audiobookshelf is unreachable"
	}
}

func mapItem(err error) (int, string) {
	switch abs.KindOf(err) {
	case abs.Unauthorized:
		return http.StatusUnauthorized, "Audiobookshelf rejected the token"
	case abs.NotFound, abs.Forbidden:
		// 403 here means "valid user, no access to this item" — never 401,
		// which would sign the user out.
		return http.StatusNotFound, "book not found"
	default:
		return http.StatusBadGateway, "Audiobookshelf is unreachable"
	}
}

func bearer(r *http.Request) (string, bool) {
	h := r.Header.Get("Authorization")
	if len(h) < 7 || !strings.EqualFold(h[:7], "bearer ") {
		return "", false
	}
	t := strings.TrimSpace(h[7:])
	return t, t != ""
}

func writeErr(w http.ResponseWriter, status int, msg string) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	json.NewEncoder(w).Encode(map[string]string{"error": msg})
}

// cache holds positive results until their expiry.
type cache struct {
	mu sync.Mutex
	m  map[[32]byte]time.Time
}

func newCache() *cache { return &cache{m: map[[32]byte]time.Time{}} }

func (c *cache) valid(k [32]byte, now time.Time) bool {
	c.mu.Lock()
	defer c.mu.Unlock()
	exp, ok := c.m[k]
	return ok && now.Before(exp)
}

func (c *cache) put(k [32]byte, exp time.Time) {
	c.mu.Lock()
	defer c.mu.Unlock()
	if len(c.m) >= 1024 {
		now := exp.Add(-ttl)
		for key, e := range c.m {
			if !now.Before(e) {
				delete(c.m, key)
			}
		}
	}
	c.m[k] = exp
}
