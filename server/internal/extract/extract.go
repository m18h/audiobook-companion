// Package extract runs one Gemini call per chapter: the chapter transcript
// plus the compact rolling registry in, a chapter summary plus entity
// mentions out. Spoiler-safe by construction — the model never sees text
// beyond the chapter being processed. Timestamps are anchored to verbatim
// quotes, never model-generated; merges are conservative.
package extract

import (
	"context"
	"encoding/json"
	"fmt"
	"regexp"
	"sort"
	"strings"
	"time"

	"github.com/google/uuid"

	"diorama/server/internal/gemini"
	"diorama/server/internal/store"
)

// PromptVersion: bump when the extraction prompt changes.
const PromptVersion = 1

// maxTranscriptChars caps the transcript sent per chapter (~60k chars is
// well within flash-lite's window).
const maxTranscriptChars = 60000

var schema = map[string]any{
	"type": "OBJECT",
	"properties": map[string]any{
		"chapter_summary": map[string]any{"type": "STRING"},
		"mentions": map[string]any{
			"type": "ARRAY",
			"items": map[string]any{
				"type": "OBJECT",
				"properties": map[string]any{
					"registry_id":           map[string]any{"type": "STRING"},
					"surface_name":          map[string]any{"type": "STRING"},
					"is_new":                map[string]any{"type": "BOOLEAN"},
					"kind":                  map[string]any{"type": "STRING", "enum": []string{"character", "place"}},
					"role":                  map[string]any{"type": "STRING"},
					"first_mention_quote":   map[string]any{"type": "STRING"},
					"descriptor":            map[string]any{"type": "STRING"},
					"description_as_of_now": map[string]any{"type": "STRING"},
				},
				"required": []string{"surface_name", "is_new", "kind", "descriptor", "description_as_of_now"},
			},
		},
	},
	"required": []string{"chapter_summary", "mentions"},
}

func prompt(registryJSON string, chapterNumber int, transcript string) string {
	return fmt.Sprintf(`You are analyzing an audiobook transcript, one chapter at a time, to build a
spoiler-safe companion. You are given chapter %[1]d ONLY. Do not
invent information beyond this transcript.

KNOWN ENTITIES so far (registry; may be empty):
%[2]s

TASK:
1. Write chapter_summary: ONE sentence summarizing this chapter, revealing
   nothing beyond it.
2. List mentions: every named character and significant place appearing in
   THIS chapter.
   - If an entry matches a registry entity (names, nicknames, titles refer to
     the same one), set registry_id to that id and is_new=false.
   - Otherwise is_new=true (omit registry_id).
   - surface_name: the name as used in this chapter.
   - role: 2-4 words (e.g. "knight of Charlemagne", "capital city").
   - first_mention_quote: a VERBATIM snippet of ≤12 consecutive words from
     the transcript where the entity is first mentioned in this chapter.
   - descriptor: one line (≤12 words) describing the entity as of now.
   - description_as_of_now: 2-3 sentences describing the entity using ONLY
     what a listener knows by the END of this chapter.

TRANSCRIPT OF CHAPTER %[1]d:
%[3]s
`, chapterNumber, registryJSON, transcript)
}

// Generator is the Gemini seam.
type Generator interface {
	GenerateJSON(ctx context.Context, prompt string, schema map[string]any) (json.RawMessage, error)
}

// Store is the persistence seam (implemented by *store.Store).
type Store interface {
	SegmentsOfChapter(ctx context.Context, bookID string, chapterIdx int) ([]store.Segment, error)
	Chapter(ctx context.Context, bookID string, idx int) (store.Chapter, error)
	Entities(ctx context.Context, bookID string) ([]store.Entity, error)
	ApplyExtraction(ctx context.Context, bookID string, chapterIdx int, summary string, entities []store.Entity, versions []store.EntityVersion) error
}

type Service struct {
	store Store
	gen   Generator
	Sleep func(ctx context.Context, d time.Duration) error
	NewID func() string
}

func New(st Store, gen Generator) *Service {
	return &Service{store: st, gen: gen, Sleep: sleepCtx, NewID: uuid.NewString}
}

// Result is the schema-validated model output.
type Result struct {
	ChapterSummary string    `json:"chapter_summary"`
	Mentions       []Mention `json:"mentions"`
}

type Mention struct {
	RegistryID         string `json:"registry_id"`
	SurfaceName        string `json:"surface_name"`
	IsNew              bool   `json:"is_new"`
	Kind               string `json:"kind"`
	Role               string `json:"role"`
	FirstMentionQuote  string `json:"first_mention_quote"`
	Descriptor         string `json:"descriptor"`
	DescriptionAsOfNow string `json:"description_as_of_now"`
}

// ParseResult schema-validates the model's JSON before anything is
// persisted: required keys present with the right types, kind in the enum.
func ParseResult(raw json.RawMessage) (Result, error) {
	var top map[string]json.RawMessage
	if err := json.Unmarshal(raw, &top); err != nil {
		return Result{}, invalid("not a JSON object")
	}
	var r Result
	if err := requireField(top, "chapter_summary", &r.ChapterSummary); err != nil {
		return Result{}, err
	}
	var mentions []map[string]json.RawMessage
	if err := requireField(top, "mentions", &mentions); err != nil {
		return Result{}, err
	}
	for i, m := range mentions {
		var x Mention
		for _, f := range []struct {
			key string
			dst any
		}{
			{"surface_name", &x.SurfaceName},
			{"is_new", &x.IsNew},
			{"kind", &x.Kind},
			{"descriptor", &x.Descriptor},
			{"description_as_of_now", &x.DescriptionAsOfNow},
		} {
			if err := requireField(m, f.key, f.dst); err != nil {
				return Result{}, fmt.Errorf("mentions[%d]: %w", i, err)
			}
		}
		for _, f := range []struct {
			key string
			dst *string
		}{
			{"registry_id", &x.RegistryID},
			{"role", &x.Role},
			{"first_mention_quote", &x.FirstMentionQuote},
		} {
			if v, ok := m[f.key]; ok && string(v) != "null" {
				if err := json.Unmarshal(v, f.dst); err != nil {
					return Result{}, fmt.Errorf("mentions[%d]: %w", i, invalid(f.key+" is not a string"))
				}
			}
		}
		if x.Kind != "character" && x.Kind != "place" {
			return Result{}, fmt.Errorf("mentions[%d]: %w", i, invalid("kind must be character|place"))
		}
		r.Mentions = append(r.Mentions, x)
	}
	return r, nil
}

func requireField(m map[string]json.RawMessage, key string, dst any) error {
	v, ok := m[key]
	if !ok || string(v) == "null" {
		return invalid("missing " + key)
	}
	if err := json.Unmarshal(v, dst); err != nil {
		return invalid(key + " has the wrong type")
	}
	return nil
}

func invalid(msg string) error {
	return &gemini.Error{Msg: "extraction response failed validation: " + msg}
}

// ExtractChapter processes one chapter. Gemini errors propagate typed (the
// scheduler handles retry/waiting states). A chapter without transcript is
// a no-op.
func (s *Service) ExtractChapter(ctx context.Context, bookID string, chapterIdx int) error {
	segments, err := s.store.SegmentsOfChapter(ctx, bookID, chapterIdx)
	if err != nil || len(segments) == 0 {
		return err
	}
	var chapterStart int64
	if ch, err := s.store.Chapter(ctx, bookID, chapterIdx); err == nil {
		chapterStart = ch.StartMs
	}

	var b strings.Builder
	for _, sg := range segments {
		if b.Len() > maxTranscriptChars {
			break
		}
		b.WriteString(sg.Text)
		b.WriteByte('\n')
	}

	registry, err := s.store.Entities(ctx, bookID)
	if err != nil {
		return err
	}
	type regEntry struct {
		ID         string   `json:"id"`
		Name       string   `json:"name"`
		Kind       string   `json:"kind"`
		Aliases    []string `json:"aliases"`
		Descriptor string   `json:"descriptor"`
	}
	reg := make([]regEntry, 0, len(registry))
	for _, e := range registry {
		reg = append(reg, regEntry{ID: e.ID, Name: e.Name, Kind: e.Kind, Aliases: nonNil(e.Aliases), Descriptor: e.Role})
	}
	regJSON, _ := json.Marshal(reg)

	raw, err := s.generateWithRetry(ctx, prompt(string(regJSON), chapterIdx+1, b.String()))
	if err != nil {
		return err
	}
	res, err := ParseResult(raw)
	if err != nil {
		return err
	}

	m := newMerger(registry, segments, chapterIdx, chapterStart, s.NewID)
	for _, mention := range res.Mentions {
		m.apply(mention)
	}
	entities, versions := m.changes()
	return s.store.ApplyExtraction(ctx, bookID, chapterIdx, res.ChapterSummary, entities, versions)
}

// generateWithRetry waits out rate limits in-service (up to 3 retries)
// instead of burning the job's limited pipeline attempts on a spike.
func (s *Service) generateWithRetry(ctx context.Context, p string) (json.RawMessage, error) {
	for attempt := 0; ; attempt++ {
		raw, err := s.gen.GenerateJSON(ctx, p, schema)
		if err == nil {
			return raw, nil
		}
		ge, ok := gemini.AsError(err)
		if !ok || !ge.Rate || attempt >= 3 {
			return nil, err
		}
		if err := s.Sleep(ctx, 30*time.Second); err != nil {
			return nil, err
		}
	}
}

// merger applies mentions to an in-memory copy of the registry, then hands
// back every touched entity and version for one atomic write.
type merger struct {
	byID         map[string]*store.Entity
	order        []string // registry order (name-dedupe picks the first)
	touched      map[string]bool
	touchedOrder []string
	versions     map[string]store.EntityVersion
	vOrder       []string
	segments     []store.Segment
	chapterIdx   int
	chapterStart int64
	newID        func() string
}

func newMerger(reg []store.Entity, segs []store.Segment, chapterIdx int, chapterStart int64, newID func() string) *merger {
	m := &merger{
		byID: map[string]*store.Entity{}, touched: map[string]bool{}, versions: map[string]store.EntityVersion{},
		segments: segs, chapterIdx: chapterIdx, chapterStart: chapterStart, newID: newID,
	}
	for i := range reg {
		e := reg[i]
		m.byID[e.ID] = &e
		m.order = append(m.order, e.ID)
	}
	return m
}

func (m *merger) apply(x Mention) {
	surface := strings.TrimSpace(x.SurfaceName)
	if surface == "" {
		return
	}
	kind := "character"
	if x.Kind == "place" {
		kind = "place"
	}
	role := strings.TrimSpace(x.Role)
	quote := strings.TrimSpace(x.FirstMentionQuote)
	descriptor := strings.TrimSpace(x.Descriptor)
	description := strings.TrimSpace(x.DescriptionAsOfNow)

	// Conservative merge: only trust a model-returned id that exists.
	var existing *store.Entity
	if !x.IsNew && x.RegistryID != "" {
		existing = m.byID[x.RegistryID]
	}
	if existing == nil {
		// New, or an unverifiable id: dedupe by exact (case-insensitive)
		// name within the same kind, never fuzzy.
		for _, id := range m.order {
			if e := m.byID[id]; e.Kind == kind && strings.EqualFold(e.Name, surface) {
				existing = e
				break
			}
		}
	}

	if existing != nil {
		if surface != existing.Name && !contains(existing.Aliases, surface) {
			existing.Aliases = append(existing.Aliases, surface)
		}
		if !containsInt(existing.ChapterIdxs, m.chapterIdx) {
			existing.ChapterIdxs = append(existing.ChapterIdxs, m.chapterIdx)
			sort.Ints(existing.ChapterIdxs)
		}
		if role != "" {
			existing.Role = role
		}
		m.touch(existing.ID)
		m.version(existing.ID, descriptor, description)
		return
	}

	// Quote → timestamp anchoring (never model-generated times).
	heard := m.chapterStart
	if at, ok := AnchorQuote(m.segments, quote); ok {
		heard = at
	}
	e := &store.Entity{
		ID: m.newID(), Kind: kind, Name: surface, Role: role,
		FirstHeardMs: heard, FirstChapterIdx: m.chapterIdx,
		Aliases: []string{}, ChapterIdxs: []int{m.chapterIdx},
	}
	m.byID[e.ID] = e
	m.order = append(m.order, e.ID)
	m.touch(e.ID)
	m.version(e.ID, descriptor, description)
}

func (m *merger) touch(id string) {
	if !m.touched[id] {
		m.touched[id] = true
		m.touchedOrder = append(m.touchedOrder, id)
	}
}

func (m *merger) version(id, descriptor, description string) {
	if _, ok := m.versions[id]; !ok {
		m.vOrder = append(m.vOrder, id)
	}
	m.versions[id] = store.EntityVersion{EntityID: id, AsOfChapter: m.chapterIdx, Descriptor: descriptor, Description: description}
}

func (m *merger) changes() ([]store.Entity, []store.EntityVersion) {
	var es []store.Entity
	for _, id := range m.touchedOrder {
		es = append(es, *m.byID[id])
	}
	var vs []store.EntityVersion
	for _, id := range m.vOrder {
		vs = append(vs, m.versions[id])
	}
	return es, vs
}

var (
	nonAlnum = regexp.MustCompile(`[^a-z0-9 ]`)
	spaces   = regexp.MustCompile(`\s+`)
)

func norm(s string) string {
	s = strings.ToLower(s)
	s = nonAlnum.ReplaceAllString(s, "")
	s = spaces.ReplaceAllString(s, " ")
	return strings.TrimSpace(s)
}

// AnchorQuote locates a verbatim quote in the chapter's segments and
// returns the global-timeline start of the segment the match STARTS in.
// Matching is case/punctuation-normalized; falls back to the quote's first
// half. ok=false when not found (or the quote is too short to trust).
func AnchorQuote(segments []store.Segment, quote string) (int64, bool) {
	if quote == "" || len(segments) == 0 {
		return 0, false
	}
	q := norm(quote)
	if len(q) < 8 {
		return 0, false
	}
	var full strings.Builder
	starts := make([]int, len(segments))
	for i, s := range segments {
		starts[i] = full.Len()
		full.WriteString(norm(s.Text))
		full.WriteByte(' ')
	}
	text := full.String()
	at := strings.Index(text, q)
	if at < 0 {
		half := strings.TrimSpace(q[:len(q)/2])
		if len(half) < 8 {
			return 0, false
		}
		if at = strings.Index(text, half); at < 0 {
			return 0, false
		}
	}
	for i := len(starts) - 1; i >= 0; i-- {
		if at >= starts[i] {
			return segments[i].StartMs, true
		}
	}
	return 0, false
}

func contains(xs []string, s string) bool {
	for _, x := range xs {
		if x == s {
			return true
		}
	}
	return false
}

func containsInt(xs []int, n int) bool {
	for _, x := range xs {
		if x == n {
			return true
		}
	}
	return false
}

func nonNil(s []string) []string {
	if s == nil {
		return []string{}
	}
	return s
}

func sleepCtx(ctx context.Context, d time.Duration) error {
	t := time.NewTimer(d)
	defer t.Stop()
	select {
	case <-ctx.Done():
		return ctx.Err()
	case <-t.C:
		return nil
	}
}
