package store

import (
	"context"
	"path/filepath"
	"testing"
)

func openTest(t *testing.T) *Store {
	t.Helper()
	s, err := Open(context.Background(), filepath.Join(t.TempDir(), "t.db"))
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { s.Close() })
	return s
}

func seedBook(t *testing.T, s *Store, id string) {
	t.Helper()
	ctx := context.Background()
	if _, err := s.EnsureBook(ctx, id, "ink"); err != nil {
		t.Fatal(err)
	}
	if err := s.EnqueueChapters(ctx, id, []Chapter{
		{Idx: 0, Title: "One", StartMs: 0, EndMs: 1000, Audio: AudioPieces{{Ino: "1", EndMs: 1000}}},
		{Idx: 1, Title: "Two", StartMs: 1000, EndMs: 2000, Audio: AudioPieces{{Ino: "1", AtMs: 1000, StartMs: 1000}}},
	}, JobOrder); err != nil {
		t.Fatal(err)
	}
}

func TestDeltaSyncRevAndEpoch(t *testing.T) {
	ctx := context.Background()
	s := openTest(t)
	seedBook(t, s, "b1")
	seedBook(t, s, "b2")

	full, err := s.CompanionSince(ctx, "b1", "", nil)
	if err != nil {
		t.Fatal(err)
	}
	if !full.Full || len(full.Chapters) != 2 {
		t.Fatalf("first sync: full=%v chapters=%d", full.Full, len(full.Chapters))
	}
	epoch, rev := full.Book.Epoch, full.Book.Rev
	if rev == 0 {
		t.Fatal("book rev not stamped")
	}

	// Nothing changed → empty delta.
	d, _ := s.CompanionSince(ctx, "b1", epoch, new(rev))
	if d.Full || len(d.Chapters)+len(d.Segments)+len(d.Entities) != 0 {
		t.Fatalf("expected empty delta, got %+v", d)
	}

	// Writes to another book don't leak into b1's delta.
	if err := s.InsertSegments(ctx, "b2", []Segment{{ChapterIdx: 0, StartMs: 0, EndMs: 5, Text: "other"}}); err != nil {
		t.Fatal(err)
	}
	if err := s.InsertSegments(ctx, "b1", []Segment{
		{ChapterIdx: 0, StartMs: 0, EndMs: 500, Text: "hello"},
		{ChapterIdx: 0, StartMs: 500, EndMs: 900, Text: "world"},
	}); err != nil {
		t.Fatal(err)
	}
	if err := s.ApplyExtraction(ctx, "b1", 0, "A summary.", []Entity{
		{ID: "e1", Kind: "character", Name: "Orlando", FirstHeardMs: 500, FirstChapterIdx: 0, ChapterIdxs: []int{0}},
	}, []EntityVersion{{EntityID: "e1", AsOfChapter: 0, Descriptor: "d", Description: "v"}}); err != nil {
		t.Fatal(err)
	}

	d, _ = s.CompanionSince(ctx, "b1", epoch, new(rev))
	if d.Full {
		t.Fatal("delta flagged full")
	}
	if len(d.Segments) != 2 || len(d.Entities) != 1 || len(d.Versions) != 1 {
		t.Fatalf("delta rows: segs=%d ents=%d vers=%d", len(d.Segments), len(d.Entities), len(d.Versions))
	}
	if len(d.Chapters) != 1 || d.Chapters[0].Summary != "A summary." {
		t.Fatalf("summary update not in delta: %+v", d.Chapters)
	}
	if d.Entities[0].Aliases == nil || len(d.Entities[0].ChapterIdxs) != 1 {
		t.Fatalf("entity arrays: %+v", d.Entities[0])
	}
	if d.Book.Rev <= rev {
		t.Fatal("book rev did not advance")
	}

	// A delta from the new rev is empty again.
	d2, _ := s.CompanionSince(ctx, "b1", epoch, new(d.Book.Rev))
	if len(d2.Segments)+len(d2.Chapters)+len(d2.Entities)+len(d2.Versions) != 0 {
		t.Fatal("delta from latest rev not empty")
	}

	// Wrong epoch → full.
	f, _ := s.CompanionSince(ctx, "b1", "stale", new(d.Book.Rev))
	if !f.Full || len(f.Segments) != 2 {
		t.Fatal("mismatched epoch must return a full snapshot")
	}
}

func TestWipeAndImageResetChangeEpoch(t *testing.T) {
	ctx := context.Background()
	s := openTest(t)
	seedBook(t, s, "b1")
	b0, _ := s.Book(ctx, "b1")
	if err := s.UpsertImage(ctx, Image{ID: "i1", BookID: "b1", Kind: "chapterArt", TargetID: "ch0", FilePath: "x.png", MimeType: "image/png", CacheKey: "k"}); err != nil {
		t.Fatal(err)
	}

	if _, err := s.ResetImages(ctx, "b1", "ink"); err != nil {
		t.Fatal(err)
	}
	b1, _ := s.Book(ctx, "b1")
	if b1.Epoch == b0.Epoch {
		t.Fatal("images reset must bump the epoch")
	}
	c, _ := s.CompanionSince(ctx, "b1", b0.Epoch, new(b0.Rev))
	if !c.Full || len(c.Images) != 0 || len(c.Chapters) != 2 {
		t.Fatalf("after image reset: full=%v images=%d chapters=%d", c.Full, len(c.Images), len(c.Chapters))
	}

	if err := s.WipeBook(ctx, "b1", "ink"); err != nil {
		t.Fatal(err)
	}
	b2, _ := s.Book(ctx, "b1")
	if b2.Epoch == b1.Epoch || b2.Status != StatusQueued {
		t.Fatal("wipe must bump epoch and requeue")
	}
	c, _ = s.CompanionSince(ctx, "b1", b2.Epoch, nil)
	if len(c.Chapters)+len(c.Images)+len(c.Segments) != 0 {
		t.Fatal("wipe left rows behind")
	}
	if jobs, _ := s.JobsOf(ctx, "b1"); len(jobs) != 0 {
		t.Fatal("wipe left jobs behind")
	}
}

func TestEnqueueIsIdempotentAndRearms(t *testing.T) {
	ctx := context.Background()
	s := openTest(t)
	seedBook(t, s, "b1")
	seedBook(t, s, "b1")
	jobs, _ := s.JobsOf(ctx, "b1")
	if len(jobs) != 8 {
		t.Fatalf("want 8 jobs, got %d", len(jobs))
	}
	// DAG order within a chapter.
	for i, typ := range JobOrder {
		if jobs[i].Type != typ || jobs[i].ChapterIdx != 0 {
			t.Fatalf("job %d = %s ch%d", i, jobs[i].Type, jobs[i].ChapterIdx)
		}
	}
	msg := "boom"
	one := 3
	s.SetJobState(ctx, jobs[0].ID, JobFailed, &msg, &one)
	s.SetBookStatus(ctx, "b1", StatusFailed, &msg)
	if n, _ := s.RearmFailedJobs(ctx, "b1"); n != 1 {
		t.Fatalf("rearmed %d", n)
	}
	jobs, _ = s.JobsOf(ctx, "b1")
	if jobs[0].State != JobPending || jobs[0].Attempt != 0 || jobs[0].Error != nil {
		t.Fatalf("rearmed job: %+v", jobs[0])
	}
	if b, _ := s.Book(ctx, "b1"); b.Status != StatusQueued || b.Error != nil {
		t.Fatalf("book after rearm: %+v", b)
	}
}
