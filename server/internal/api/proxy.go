package api

import (
	"log/slog"
	"net"
	"net/http"
	"net/http/httputil"
	"net/url"
	"time"
)

// absRoutes are the Audiobookshelf routes served through this server: login,
// token refresh and the whole REST API (library, covers, audio files,
// progress). The ABS web UI and its websocket are not exposed. This server's own
// routes live under /companion/ so they can never shadow an ABS route.
var absRoutes = []string{"/login", "/logout", "/auth/", "/status", "/api/"}

// newABSProxy forwards requests verbatim to ABS with the CALLER's
// credentials. ABS does all authentication and authorization; the server's
// own API key is never attached. Bodies (they carry passwords) and headers
// are never logged.
func newABSProxy(target *url.URL, log *slog.Logger) http.Handler {
	tr := http.DefaultTransport.(*http.Transport).Clone()
	// Fail before the app's own 30 s receive timeout does.
	tr.DialContext = (&net.Dialer{Timeout: 5 * time.Second, KeepAlive: 30 * time.Second}).DialContext
	tr.MaxIdleConnsPerHost = 32  // cover grids load many images at once
	tr.DisableCompression = true // pass ABS's encoding through untouched

	return &httputil.ReverseProxy{
		Transport: tr,
		Rewrite: func(r *httputil.ProxyRequest) {
			r.SetURL(target) // joins a base path and sets Host to ABS's
			// ABS rate-limits logins per client IP.
			r.SetXForwarded()
		},
		ErrorLog: slog.NewLogLogger(log.Handler(), slog.LevelWarn),
		ErrorHandler: func(w http.ResponseWriter, r *http.Request, err error) {
			if r.Context().Err() == nil { // else: the client went away
				log.Warn("proxy: ABS unavailable", "path", r.URL.Path, "err", err)
			}
			writeError(w, r, http.StatusBadGateway, "Audiobookshelf is unreachable")
		},
	}
}
