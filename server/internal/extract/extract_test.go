package extract

import (
	"context"
	"encoding/json"
	"path/filepath"
	"reflect"
	"strings"
	"testing"

	"companion/server/internal/gemini"
	"companion/server/internal/store"
)

type fakeGen struct {
	responses []string
	prompts   []string
}

func (f *fakeGen) GenerateJSON(_ context.Context, prompt string, _ map[string]any) (json.RawMessage, error) {
	f.prompts = append(f.prompts, prompt)
	r := f.responses[len(f.prompts)-1]
	return json.RawMessage(r), nil
}

func openStore(t *testing.T) *store.Store {
	t.Helper()
	s, err := store.Open(context.Background(), filepath.Join(t.TempDir(), "t.db"))
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { s.Close() })
	if _, err := s.EnsureBook(context.Background(), "b1", "ink"); err != nil {
		t.Fatal(err)
	}
	return s
}

func seedChapter(t *testing.T, s *store.Store, idx int, startMs int64, lines []string) {
	t.Helper()
	ctx := context.Background()
	if err := s.EnqueueChapters(ctx, "b1", []store.Chapter{{
		Idx: idx, Title: "Part", StartMs: startMs, EndMs: startMs + int64(len(lines))*10000,
	}}, nil); err != nil {
		t.Fatal(err)
	}
	var segs []store.Segment
	for i, l := range lines {
		segs = append(segs, store.Segment{ChapterIdx: idx, StartMs: startMs + int64(i)*10000, EndMs: startMs + int64(i+1)*10000, Text: l})
	}
	if err := s.InsertSegments(ctx, "b1", segs); err != nil {
		t.Fatal(err)
	}
}

func mention(fields map[string]any) map[string]any {
	m := map[string]any{"is_new": true, "kind": "character", "descriptor": "d", "description_as_of_now": "v"}
	for k, v := range fields {
		m[k] = v
	}
	return m
}

func resp(t *testing.T, summary string, mentions ...map[string]any) string {
	t.Helper()
	if mentions == nil {
		mentions = []map[string]any{}
	}
	b, err := json.Marshal(map[string]any{"chapter_summary": summary, "mentions": mentions})
	if err != nil {
		t.Fatal(err)
	}
	return string(b)
}

func TestAnchorQuote(t *testing.T) {
	segs := []store.Segment{
		{StartMs: 0, Text: "In the court of Charlemagne there was a great feast."},
		{StartMs: 10000, Text: "The knight Orlando sat at the high table."},
		{StartMs: 20000, Text: "Wine was poured for every guest."},
	}
	cases := []struct {
		quote  string
		want   int64
		wantOK bool
	}{
		{"the knight Orlando sat", 10000, true},
		{"The Knight, Orlando — sat!", 10000, true},                    // case/punctuation-insensitive
		{"completely absent words here", 0, false},                     // not found
		{"great feast. The knight Orlando", 0, true},                   // spans segments → where it STARTS
		{"Wine was poured for every guest and then some", 20000, true}, // first-half fallback
		{"Orlando", 0, false},                                          // too short to trust
	}
	for _, c := range cases {
		got, ok := AnchorQuote(segs, c.quote)
		if ok != c.wantOK || (ok && got != c.want) {
			t.Errorf("AnchorQuote(%q) = %d,%v; want %d,%v", c.quote, got, ok, c.want, c.wantOK)
		}
	}
}

func TestFirstHeard(t *testing.T) {
	segs := []store.Segment{
		{StartMs: 5000, Text: "He was a fine dancer, they said."},
		{StartMs: 10000, Text: "That was when Dancer's men came in."},
		{StartMs: 20000, Text: "Everyone left."},
	}
	for _, c := range []struct {
		quote, name string
		want        int64
	}{
		{"everyone left", "Dancer", 20000},          // a quote that matches wins
		{"", "Dancer", 10000},                       // no quote: the name, not the ordinary word
		{"not in the transcript", "Dancer", 10000},  // paraphrased quote: the name
		{"", "Dan", 20000},                          // whole names only
		{"not in the transcript", "Octavia", 20000}, // unplaceable: end of chapter, never its start
	} {
		if got := FirstHeard(segs, c.quote, c.name); got != c.want {
			t.Errorf("FirstHeard(%q, %q) = %d, want %d", c.quote, c.name, got, c.want)
		}
	}
}

func TestNewEntitiesAnchoredWithSummary(t *testing.T) {
	ctx := context.Background()
	s := openStore(t)
	seedChapter(t, s, 0, 0, []string{
		"In the court of Charlemagne there was a great feast.",
		"The knight Orlando sat at the high table.",
		"Angelica arrived from distant Cathay.",
	})
	gen := &fakeGen{responses: []string{resp(t, "A feast is held at court.",
		mention(map[string]any{"surface_name": "Orlando", "role": "knight of Charlemagne",
			"first_mention_quote": "The knight Orlando sat at the high table"}),
		mention(map[string]any{"surface_name": "Cathay", "kind": "place", "role": "distant kingdom",
			"first_mention_quote": "arrived from distant Cathay"}),
	)}}
	if err := New(s, gen).ExtractChapter(ctx, "b1", 0); err != nil {
		t.Fatal(err)
	}
	ents, _ := s.Entities(ctx, "b1")
	if len(ents) != 2 {
		t.Fatalf("want 2 entities, got %d", len(ents))
	}
	byName := map[string]store.Entity{}
	for _, e := range ents {
		byName[e.Name] = e
	}
	if o := byName["Orlando"]; o.Kind != "character" || o.FirstHeardMs != 10000 || o.FirstChapterIdx != 0 {
		t.Fatalf("Orlando: %+v", o)
	}
	if c := byName["Cathay"]; c.Kind != "place" || c.FirstHeardMs != 20000 {
		t.Fatalf("Cathay: %+v", c)
	}
	ch, _ := s.Chapter(ctx, "b1", 0)
	if ch.Summary != "A feast is held at court." {
		t.Fatalf("summary %q", ch.Summary)
	}
	vs, _ := s.VersionsForBook(ctx, "b1")
	if len(vs) != 2 || vs[0].AsOfChapter != 0 {
		t.Fatalf("versions %+v", vs)
	}
}

func TestRegistryMergeKeepsAnchorAddsAliasAndVersion(t *testing.T) {
	ctx := context.Background()
	s := openStore(t)
	seedChapter(t, s, 0, 0, []string{"The knight Orlando sat at the table."})
	seedChapter(t, s, 1, 100000, []string{"Count Orlando rode out at dawn."})
	gen := &fakeGen{responses: []string{resp(t, "s1",
		mention(map[string]any{"surface_name": "Orlando", "role": "knight", "first_mention_quote": "The knight Orlando sat"}))}}
	svc := New(s, gen)
	if err := svc.ExtractChapter(ctx, "b1", 0); err != nil {
		t.Fatal(err)
	}
	ents, _ := s.Entities(ctx, "b1")
	id := ents[0].ID
	gen.responses = append(gen.responses, resp(t, "s2", mention(map[string]any{
		"is_new": false, "registry_id": id, "surface_name": "Count Orlando", "role": "count and knight",
		"first_mention_quote": "Count Orlando rode out", "description_as_of_now": "v1",
	})))
	if err := svc.ExtractChapter(ctx, "b1", 1); err != nil {
		t.Fatal(err)
	}

	ents, _ = s.Entities(ctx, "b1")
	if len(ents) != 1 {
		t.Fatalf("merge duplicated: %d entities", len(ents))
	}
	e := ents[0]
	if e.Name != "Orlando" || !reflect.DeepEqual(e.Aliases, []string{"Count Orlando"}) ||
		!reflect.DeepEqual(e.ChapterIdxs, []int{0, 1}) || e.FirstHeardMs != 0 || e.Role != "knight" { // the introduction stays
		t.Fatalf("merged entity: %+v", e)
	}
	vs, _ := s.VersionsForBook(ctx, "b1")
	if len(vs) != 2 || vs[1].AsOfChapter != 1 || vs[1].Description != "v1" {
		t.Fatalf("versions %+v", vs)
	}
	// The second prompt carried the registry, and only chapter 2's text.
	if !strings.Contains(gen.prompts[1], id) || !strings.Contains(gen.prompts[1], "Orlando") {
		t.Fatal("registry missing from prompt")
	}
	if strings.Contains(gen.prompts[0], "Count Orlando rode out") {
		t.Fatal("chapter 1 prompt saw chapter 2 text")
	}
}

func TestUnknownRegistryIDFallsBackToNameDedupe(t *testing.T) {
	ctx := context.Background()
	s := openStore(t)
	seedChapter(t, s, 0, 0, []string{"Orlando appears."})
	gen := &fakeGen{responses: []string{resp(t, "s",
		mention(map[string]any{"surface_name": "Orlando", "first_mention_quote": "Orlando appears"}),
		mention(map[string]any{"is_new": false, "registry_id": "bogus-id", "surface_name": "orlando", "description_as_of_now": "v2"}),
		// Same name, different kind: a separate entity.
		mention(map[string]any{"surface_name": "Orlando", "kind": "place"}),
	)}}
	if err := New(s, gen).ExtractChapter(ctx, "b1", 0); err != nil {
		t.Fatal(err)
	}
	ents, _ := s.Entities(ctx, "b1")
	if len(ents) != 2 {
		t.Fatalf("want 2 entities (character + place), got %d", len(ents))
	}
}

func TestInvalidResponseIsRejectedBeforePersisting(t *testing.T) {
	ctx := context.Background()
	s := openStore(t)
	seedChapter(t, s, 0, 0, []string{"Orlando appears."})
	bad := []string{
		`{"mentions": []}`, // missing summary
		`{"chapter_summary": "s", "mentions": [{"surface_name": "X", "is_new": true, "kind": "dragon", "descriptor": "d", "description_as_of_now": "v"}]}`,
		`{"chapter_summary": "s", "mentions": [{"surface_name": "X", "kind": "place", "descriptor": "d", "description_as_of_now": "v"}]}`, // is_new missing
		`{"chapter_summary": 5, "mentions": []}`,
	}
	for _, b := range bad {
		err := New(s, &fakeGen{responses: []string{b}}).ExtractChapter(ctx, "b1", 0)
		if _, ok := gemini.AsError(err); !ok {
			t.Errorf("response %s: want a gemini validation error, got %v", b, err)
		}
	}
	ents, _ := s.Entities(ctx, "b1")
	ch, _ := s.Chapter(ctx, "b1", 0)
	if len(ents) != 0 || ch.Summary != "" {
		t.Fatal("invalid responses must not persist anything")
	}
}
