package images

import (
	"context"
	"io"
	"log/slog"
	"os"
	"path/filepath"
	"reflect"
	"strings"
	"testing"

	"companion/server/internal/abs"
	"companion/server/internal/gemini"
	"companion/server/internal/store"
)

type fakeABS struct {
	series  []abs.ItemSummary
	fetched []string
}

func (f *fakeABS) SeriesItems(context.Context, string, string) ([]abs.ItemSummary, error) {
	return f.series, nil
}

func (f *fakeABS) Fetch(_ context.Context, p string) ([]byte, string, error) {
	f.fetched = append(f.fetched, p)
	return []byte("cover"), "image/jpeg", nil
}

type fakeGen struct {
	prompts []string
	refs    int
}

func (f *fakeGen) GenerateImage(_ context.Context, prompt string, refs []gemini.InlineData, _ string) (gemini.Image, error) {
	f.prompts = append(f.prompts, prompt)
	f.refs = len(refs)
	return gemini.Image{Bytes: []byte("png"), MimeType: "image/png"}, nil
}

func TestGenerateForChapter(t *testing.T) {
	ctx := context.Background()
	dir := t.TempDir()
	st, err := store.Open(ctx, filepath.Join(dir, "t.db"))
	if err != nil {
		t.Fatal(err)
	}
	defer st.Close()
	st.EnsureBook(ctx, "b2", StyleInk)
	st.EnqueueChapters(ctx, "b2", []store.Chapter{{Idx: 0, Title: "Arrival", EndMs: 1000}}, nil)
	st.ApplyExtraction(ctx, "b2", 0, "Wren reaches the lighthouse.", []store.Entity{
		{ID: "e1", Kind: "character", Name: "Wren", FirstHeardMs: 10, FirstChapterIdx: 0},
		{ID: "e2", Kind: "place", Name: "Harbourlight", FirstHeardMs: 5, FirstChapterIdx: 0},
	}, []store.EntityVersion{{EntityID: "e1", AsOfChapter: 0, Descriptor: "keeper", Description: "Quiet."}})
	st.UpsertLibraryBooks(ctx, []store.LibraryBook{{BookID: "b2", LibraryID: "lib", Title: "Salt", SeriesID: new("s1"),
		SeriesName: new("Salt Saga"), SeriesNum: new(2), CoverUpdatedAt: new(int64(7))}})

	a := &fakeABS{series: []abs.ItemSummary{
		{ID: "b1", SeriesNum: new(1), UpdatedAt: 1}, {ID: "b2", SeriesNum: new(2)}, {ID: "b9", SeriesNum: new(9), UpdatedAt: 9},
	}}
	gen := &fakeGen{}
	svc := New(st, a, gen, dir, false, slog.New(slog.NewTextHandler(io.Discard, nil)))
	if err := svc.GenerateForChapter(ctx, "b2", 0, nil); err != nil {
		t.Fatal(err)
	}
	if len(gen.prompts) != 3 || gen.refs != 3 {
		t.Fatalf("prompts=%d refs=%d", len(gen.prompts), gen.refs)
	}
	// Own cover first, then nearest series numbers.
	want := []string{"/api/items/b2/cover?width=800&ts=7", "/api/items/b1/cover?width=800&ts=1", "/api/items/b9/cover?width=800&ts=9"}
	if !reflect.DeepEqual(a.fetched, want) {
		t.Fatalf("refs %v", a.fetched)
	}
	// Earliest-heard subject first; the portrait uses the as-of descriptor.
	if !strings.Contains(gen.prompts[1], "Place: Harbourlight") || !strings.Contains(gen.prompts[2], "Role in the story: keeper") {
		t.Fatalf("subject prompts:\n%s\n---\n%s", gen.prompts[1], gen.prompts[2])
	}
	im, err := st.ImageFor(ctx, "b2", string(Portrait), "e1", 0)
	if err != nil {
		t.Fatal(err)
	}
	if b, err := os.ReadFile(filepath.Join(dir, im.FilePath)); err != nil || string(b) != "png" {
		t.Fatalf("file: %v", err)
	}

	// Same inputs → cache hit, no new spend.
	if err := svc.GenerateForChapter(ctx, "b2", 0, nil); err != nil {
		t.Fatal(err)
	}
	if len(gen.prompts) != 3 {
		t.Fatalf("cached images regenerated (%d calls)", len(gen.prompts))
	}

	// A chapter without speech has no summary and costs nothing.
	st.EnqueueChapters(ctx, "b2", []store.Chapter{{Idx: 1, Title: "End Credits", StartMs: 1000, EndMs: 2000}}, nil)
	if err := svc.GenerateForChapter(ctx, "b2", 1, nil); err != nil {
		t.Fatal(err)
	}
	if len(gen.prompts) != 3 {
		t.Fatal("drew art for a silent chapter")
	}
}
