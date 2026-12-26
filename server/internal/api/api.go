// Package api implements the server ↔ app HTTP contract (API.md).
package api

import (
	"compress/gzip"
	"context"
	"encoding/json"
	"errors"
	"io"
	"log/slog"
	"net/http"
	"net/url"
	"os"
	"path/filepath"
	"regexp"
	"strconv"
	"strings"
	"time"

	"companion/server/internal/abs"
	"companion/server/internal/images"
	"companion/server/internal/pipeline"
	"companion/server/internal/store"
)

// Version is reported by /healthz.
const Version = "0.1.0"

// Pipeline is the scheduler seam used by the handlers.
type Pipeline interface {
	Paused() bool
	Activity() *string
	SetPaused(ctx context.Context, paused bool) error
	Process(ctx context.Context, bookID, artStyle string) error
	ReprocessAll(ctx context.Context, bookID, artStyle string) error
	ReprocessImages(ctx context.Context, bookID, artStyle string) error
}

// Auth is the bearer/item gate (implemented by *auth.Authenticator).
type Auth interface {
	Middleware(http.Handler) http.Handler
	RequireItem(http.Handler) http.Handler
}

type Server struct {
	Store            *store.Store
	Pipeline         Pipeline
	Auth             Auth
	ABSURL           *url.URL // proxied for absRoutes
	DataDir          string
	Transcriber      string
	GeminiConfigured bool
	Log              *slog.Logger
}

// Handler builds the routed, logged handler.
func (s *Server) Handler() http.Handler {
	mux := http.NewServeMux()
	authed := func(h http.HandlerFunc) http.Handler { return s.Auth.Middleware(h) }
	book := func(h http.HandlerFunc) http.Handler {
		return s.Auth.Middleware(validBookID(s.Auth.RequireItem(h)))
	}

	mux.HandleFunc("GET /healthz", s.healthz)
	mux.Handle("GET /companion/status", authed(s.status))
	mux.Handle("POST /companion/pipeline/pause", authed(s.setPaused(true)))
	mux.Handle("POST /companion/pipeline/resume", authed(s.setPaused(false)))
	mux.Handle("POST /companion/books/{bookId}/process", book(s.process))
	mux.Handle("POST /companion/books/{bookId}/reprocess", book(s.reprocess))
	mux.Handle("GET /companion/books/{bookId}/companion", book(s.companion))
	mux.Handle("GET /companion/books/{bookId}/images/{imageId}", book(s.image))
	proxy := newABSProxy(s.ABSURL, s.Log)
	for _, route := range absRoutes {
		mux.Handle(route, proxy)
	}
	mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		writeError(w, r, http.StatusNotFound, "no such route")
	})
	return s.recoverer(s.logRequests(mux))
}

// --- DTOs (contract field names; nullable fields are pointers) ---------------

type jobDTO struct {
	ID         string  `json:"id"`
	ChapterIdx int     `json:"chapterIdx"`
	Type       string  `json:"type"`
	State      string  `json:"state"`
	Attempt    int     `json:"attempt"`
	Error      *string `json:"error"`
	UpdatedAt  int64   `json:"updatedAt"`
}

type bookDTO struct {
	BookID    string   `json:"bookId"`
	Status    string   `json:"status"`
	Error     *string  `json:"error"`
	Epoch     string   `json:"epoch"`
	Rev       int64    `json:"rev"`
	UpdatedAt int64    `json:"updatedAt"`
	Jobs      []jobDTO `json:"jobs"`
}

type statusDTO struct {
	Paused           bool      `json:"paused"`
	Activity         *string   `json:"activity"`
	Transcriber      string    `json:"transcriber"`
	GeminiConfigured bool      `json:"geminiConfigured"`
	Books            []bookDTO `json:"books"`
}

type chapterDTO struct {
	Idx     int    `json:"idx"`
	Title   string `json:"title"`
	StartMs int64  `json:"startMs"`
	EndMs   int64  `json:"endMs"`
	Summary string `json:"summary"`
}

type segmentDTO struct {
	ChapterIdx int    `json:"chapterIdx"`
	StartMs    int64  `json:"startMs"`
	EndMs      int64  `json:"endMs"`
	Text       string `json:"text"`
}

type entityDTO struct {
	ID              string   `json:"id"`
	Kind            string   `json:"kind"`
	Name            string   `json:"name"`
	Role            string   `json:"role"`
	FirstHeardMs    int64    `json:"firstHeardMs"`
	FirstChapterIdx int      `json:"firstChapterIdx"`
	Aliases         []string `json:"aliases"`
	ChapterIdxs     []int    `json:"chapterIdxs"`
}

type versionDTO struct {
	EntityID    string `json:"entityId"`
	AsOfChapter int    `json:"asOfChapter"`
	Descriptor  string `json:"descriptor"`
	Description string `json:"description"`
}

type imageDTO struct {
	ID           string `json:"id"`
	Kind         string `json:"kind"`
	TargetID     string `json:"targetId"`
	ChapterIdx   int    `json:"chapterIdx"`
	VariantIndex int    `json:"variantIndex"`
	CacheKey     string `json:"cacheKey"`
	MimeType     string `json:"mimeType"`
}

type companionDTO struct {
	BookID   string       `json:"bookId"`
	Epoch    string       `json:"epoch"`
	Rev      int64        `json:"rev"`
	Full     bool         `json:"full"`
	Status   string       `json:"status"`
	Chapters []chapterDTO `json:"chapters"`
	Segments []segmentDTO `json:"segments"`
	Entities []entityDTO  `json:"entities"`
	Versions []versionDTO `json:"versions"`
	Images   []imageDTO   `json:"images"`
}

func toBookDTO(b store.Book, jobs []store.Job) bookDTO {
	d := bookDTO{BookID: b.BookID, Status: b.Status, Error: b.Error, Epoch: b.Epoch, Rev: b.Rev,
		UpdatedAt: b.UpdatedAt, Jobs: make([]jobDTO, 0, len(jobs))}
	for _, j := range jobs {
		d.Jobs = append(d.Jobs, jobDTO{ID: j.ID, ChapterIdx: j.ChapterIdx, Type: j.Type, State: j.State,
			Attempt: j.Attempt, Error: j.Error, UpdatedAt: j.UpdatedAt})
	}
	return d
}

// --- handlers ------------------------------------------------------------------

func (s *Server) healthz(w http.ResponseWriter, r *http.Request) {
	writeJSON(w, r, http.StatusOK, map[string]any{
		"app": "audiobook-companion", "ok": true, "version": Version,
		"transcriber": s.Transcriber, "geminiConfigured": s.GeminiConfigured,
	})
}

// status is polled every few seconds: two local queries, no ABS calls.
func (s *Server) status(w http.ResponseWriter, r *http.Request) {
	books, err := s.Store.Books(r.Context())
	if err != nil {
		s.internal(w, r, err)
		return
	}
	jobs, err := s.Store.AllJobs(r.Context())
	if err != nil {
		s.internal(w, r, err)
		return
	}
	byBook := map[string][]store.Job{}
	for _, j := range jobs {
		byBook[j.BookID] = append(byBook[j.BookID], j)
	}
	out := statusDTO{
		Paused: s.Pipeline.Paused(), Activity: s.Pipeline.Activity(), Transcriber: s.Transcriber,
		GeminiConfigured: s.GeminiConfigured, Books: make([]bookDTO, 0, len(books)),
	}
	for _, b := range books {
		out.Books = append(out.Books, toBookDTO(b, byBook[b.BookID]))
	}
	writeJSON(w, r, http.StatusOK, out)
}

func (s *Server) setPaused(paused bool) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		if err := s.Pipeline.SetPaused(r.Context(), paused); err != nil {
			s.internal(w, r, err)
			return
		}
		writeJSON(w, r, http.StatusOK, map[string]bool{"paused": paused})
	}
}

type processBody struct {
	ArtStyle string `json:"artStyle"`
	Scope    string `json:"scope"`
}

func (s *Server) readBody(w http.ResponseWriter, r *http.Request) (processBody, bool) {
	var b processBody
	raw, err := io.ReadAll(http.MaxBytesReader(w, r.Body, 64<<10))
	if err != nil {
		writeError(w, r, http.StatusBadRequest, "request body too large")
		return b, false
	}
	if len(strings.TrimSpace(string(raw))) > 0 {
		if err := json.Unmarshal(raw, &b); err != nil {
			writeError(w, r, http.StatusBadRequest, "request body is not valid JSON")
			return b, false
		}
	}
	if b.ArtStyle != "" && !images.ValidStyle(b.ArtStyle) {
		writeError(w, r, http.StatusBadRequest, "artStyle must be storybook, painterly or ink")
		return b, false
	}
	return b, true
}

func (s *Server) process(w http.ResponseWriter, r *http.Request) {
	body, ok := s.readBody(w, r)
	if !ok {
		return
	}
	id := r.PathValue("bookId")
	if err := s.Pipeline.Process(r.Context(), id, body.ArtStyle); err != nil {
		s.pipelineError(w, r, err)
		return
	}
	s.writeBook(w, r, id, http.StatusAccepted)
}

func (s *Server) reprocess(w http.ResponseWriter, r *http.Request) {
	body, ok := s.readBody(w, r)
	if !ok {
		return
	}
	id := r.PathValue("bookId")
	var err error
	switch body.Scope {
	case "all":
		err = s.Pipeline.ReprocessAll(r.Context(), id, body.ArtStyle)
	case "images":
		err = s.Pipeline.ReprocessImages(r.Context(), id, body.ArtStyle)
	default:
		writeError(w, r, http.StatusBadRequest, `scope must be "all" or "images"`)
		return
	}
	if err != nil {
		s.pipelineError(w, r, err)
		return
	}
	s.writeBook(w, r, id, http.StatusAccepted)
}

func (s *Server) writeBook(w http.ResponseWriter, r *http.Request, id string, status int) {
	b, err := s.Store.Book(r.Context(), id)
	if err != nil {
		s.internal(w, r, err)
		return
	}
	jobs, err := s.Store.JobsOf(r.Context(), id)
	if err != nil {
		s.internal(w, r, err)
		return
	}
	writeJSON(w, r, status, toBookDTO(b, jobs))
}

func (s *Server) pipelineError(w http.ResponseWriter, r *http.Request, err error) {
	var ae *abs.Error
	switch {
	case errors.Is(err, store.ErrNotFound):
		writeError(w, r, http.StatusNotFound, "book is not processed on this server")
	case errors.Is(err, pipeline.ErrNoAudio):
		writeError(w, r, http.StatusUnprocessableEntity, err.Error())
	case errors.Is(err, pipeline.ErrImagesDisabled):
		writeError(w, r, http.StatusConflict, err.Error())
	case errors.As(err, &ae):
		switch ae.Kind {
		case abs.NotFound:
			writeError(w, r, http.StatusNotFound, "book not found")
		case abs.Unauthorized, abs.Forbidden:
			// The SERVER's key was refused — never a 401 (that would sign
			// the user out).
			s.Log.Error("ABS rejected the server API key", "err", err)
			writeError(w, r, http.StatusBadGateway, "Audiobookshelf rejected the server's API key")
		default:
			s.Log.Warn("ABS call failed", "err", err)
			writeError(w, r, http.StatusBadGateway, "Audiobookshelf is unreachable")
		}
	default:
		s.internal(w, r, err)
	}
}

func (s *Server) companion(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("bookId")
	q := r.URL.Query()
	var since *int64
	if v := q.Get("since"); v != "" {
		if n, err := strconv.ParseInt(v, 10, 64); err == nil && n >= 0 {
			since = &n
		}
	}
	c, err := s.Store.CompanionSince(r.Context(), id, q.Get("epoch"), since)
	if errors.Is(err, store.ErrNotFound) {
		writeError(w, r, http.StatusNotFound, "book is not processed on this server")
		return
	}
	if err != nil {
		s.internal(w, r, err)
		return
	}
	out := companionDTO{
		BookID: id, Epoch: c.Book.Epoch, Rev: c.Book.Rev, Full: c.Full, Status: c.Book.Status,
		Chapters: make([]chapterDTO, 0, len(c.Chapters)),
		Segments: make([]segmentDTO, 0, len(c.Segments)),
		Entities: make([]entityDTO, 0, len(c.Entities)),
		Versions: make([]versionDTO, 0, len(c.Versions)),
		Images:   make([]imageDTO, 0, len(c.Images)),
	}
	for _, ch := range c.Chapters {
		out.Chapters = append(out.Chapters, chapterDTO{Idx: ch.Idx, Title: ch.Title, StartMs: ch.StartMs, EndMs: ch.EndMs, Summary: ch.Summary})
	}
	for _, sg := range c.Segments {
		out.Segments = append(out.Segments, segmentDTO{ChapterIdx: sg.ChapterIdx, StartMs: sg.StartMs, EndMs: sg.EndMs, Text: sg.Text})
	}
	for _, e := range c.Entities {
		aliases, chapters := e.Aliases, e.ChapterIdxs
		if aliases == nil {
			aliases = []string{}
		}
		if chapters == nil {
			chapters = []int{}
		}
		out.Entities = append(out.Entities, entityDTO{ID: e.ID, Kind: e.Kind, Name: e.Name, Role: e.Role,
			FirstHeardMs: e.FirstHeardMs, FirstChapterIdx: e.FirstChapterIdx, Aliases: aliases, ChapterIdxs: chapters})
	}
	for _, v := range c.Versions {
		out.Versions = append(out.Versions, versionDTO{EntityID: v.EntityID, AsOfChapter: v.AsOfChapter, Descriptor: v.Descriptor, Description: v.Description})
	}
	for _, im := range c.Images {
		out.Images = append(out.Images, imageDTO{ID: im.ID, Kind: im.Kind, TargetID: im.TargetID, ChapterIdx: im.ChapterIdx,
			VariantIndex: im.VariantIndex, CacheKey: im.CacheKey, MimeType: im.MimeType})
	}
	writeJSON(w, r, http.StatusOK, out)
}

func (s *Server) image(w http.ResponseWriter, r *http.Request) {
	im, err := s.Store.ImageByID(r.Context(), r.PathValue("bookId"), r.PathValue("imageId"))
	if errors.Is(err, store.ErrNotFound) {
		writeError(w, r, http.StatusNotFound, "image not found")
		return
	}
	if err != nil {
		s.internal(w, r, err)
		return
	}
	f, err := os.Open(filepath.Join(s.DataDir, im.FilePath))
	if err != nil {
		writeError(w, r, http.StatusNotFound, "image not found")
		return
	}
	defer f.Close()
	fi, err := f.Stat()
	if err != nil {
		s.internal(w, r, err)
		return
	}
	w.Header().Set("Content-Type", im.MimeType)
	// Every written image gets a fresh id, so the bytes behind an id never
	// change — clients may cache by URL indefinitely.
	w.Header().Set("ETag", `"`+im.ID+`"`)
	w.Header().Set("Cache-Control", "private, max-age=31536000, immutable")
	http.ServeContent(w, r, "", fi.ModTime(), f)
}

// --- plumbing --------------------------------------------------------------------

var bookIDRe = regexp.MustCompile(`^[A-Za-z0-9_-]{1,128}$`)

func validBookID(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if !bookIDRe.MatchString(r.PathValue("bookId")) {
			writeError(w, r, http.StatusBadRequest, "invalid book id")
			return
		}
		next.ServeHTTP(w, r)
	})
}

func (s *Server) internal(w http.ResponseWriter, r *http.Request, err error) {
	s.Log.Error("request failed", "path", r.URL.Path, "err", err)
	writeError(w, r, http.StatusInternalServerError, "internal error")
}

func writeError(w http.ResponseWriter, r *http.Request, status int, msg string) {
	writeJSON(w, r, status, map[string]string{"error": msg})
}

// gzipMin: smaller bodies aren't worth compressing.
const gzipMin = 1024

// writeJSON encodes v, gzipping it when the client accepts gzip.
func writeJSON(w http.ResponseWriter, r *http.Request, status int, v any) {
	body, err := json.Marshal(v)
	if err != nil {
		status, body = http.StatusInternalServerError, []byte(`{"error":"internal error"}`)
	}
	h := w.Header()
	h.Set("Content-Type", "application/json")
	h.Add("Vary", "Accept-Encoding")
	if len(body) >= gzipMin && acceptsGzip(r) {
		h.Set("Content-Encoding", "gzip")
		w.WriteHeader(status)
		gz, _ := gzip.NewWriterLevel(w, gzip.BestSpeed)
		gz.Write(body)
		gz.Close()
		return
	}
	h.Set("Content-Length", strconv.Itoa(len(body)))
	w.WriteHeader(status)
	w.Write(body)
}

func acceptsGzip(r *http.Request) bool {
	for _, part := range strings.Split(r.Header.Get("Accept-Encoding"), ",") {
		enc, params, _ := strings.Cut(strings.TrimSpace(part), ";")
		if !strings.EqualFold(strings.TrimSpace(enc), "gzip") {
			continue
		}
		if qv, ok := strings.CutPrefix(strings.TrimSpace(params), "q="); ok {
			if q, err := strconv.ParseFloat(strings.TrimSpace(qv), 64); err == nil && q == 0 {
				return false
			}
		}
		return true
	}
	return false
}

type statusRecorder struct {
	http.ResponseWriter
	status int
}

// Unwrap lets the proxy flush streamed responses.
func (s *statusRecorder) Unwrap() http.ResponseWriter { return s.ResponseWriter }

func (s *statusRecorder) WriteHeader(code int) {
	s.status = code
	s.ResponseWriter.WriteHeader(code)
}

func (s *Server) logRequests(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		start := time.Now()
		rec := &statusRecorder{ResponseWriter: w, status: http.StatusOK}
		next.ServeHTTP(rec, r)
		// Path only: never headers (Authorization) or query strings.
		s.Log.Debug("http", "method", r.Method, "path", r.URL.Path, "status", rec.status,
			"ms", time.Since(start).Milliseconds())
	})
}

func (s *Server) recoverer(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		defer func() {
			if v := recover(); v != nil {
				if v == http.ErrAbortHandler {
					panic(v)
				}
				s.Log.Error("panic", "path", r.URL.Path, "panic", v)
				writeError(w, r, http.StatusInternalServerError, "internal error")
			}
		}()
		next.ServeHTTP(w, r)
	})
}
