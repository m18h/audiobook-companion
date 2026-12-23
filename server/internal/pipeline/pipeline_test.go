package pipeline

import (
	"context"
	"errors"
	"fmt"
	"io"
	"log/slog"
	"path/filepath"
	"reflect"
	"testing"
	"time"

	"diorama/server/internal/abs"
	"diorama/server/internal/gemini"
	"diorama/server/internal/store"
)

type fakeSteps struct {
	ran  []string
	errs map[string][]error // "type/ch" → errors returned on successive runs
}

func (f *fakeSteps) run(job store.Job) error {
	k := fmt.Sprintf("%s/%d", job.Type, job.ChapterIdx)
	f.ran = append(f.ran, k)
	if q := f.errs[k]; len(q) > 0 {
		f.errs[k] = q[1:]
		return q[0]
	}
	return nil
}

func (f *fakeSteps) Download(_ context.Context, j store.Job, _ func(string)) error   { return f.run(j) }
func (f *fakeSteps) Transcribe(_ context.Context, j store.Job, _ func(string)) error { return f.run(j) }
func (f *fakeSteps) Extract(_ context.Context, j store.Job, _ func(string)) error    { return f.run(j) }
func (f *fakeSteps) Images(_ context.Context, j store.Job, _ func(string)) error     { return f.run(j) }

type fakeItems struct{ detail abs.ItemDetail }

func (f fakeItems) Item(context.Context, string) (abs.ItemDetail, error) { return f.detail, nil }

func twoFileBook() abs.ItemDetail {
	return abs.ItemDetail{
		ItemSummary: abs.ItemSummary{ID: "b1", Title: "Book"},
		AudioFiles:  []abs.AudioFile{{Ino: "a", Index: 1, DurationMs: 1000}, {Ino: "b", Index: 2, DurationMs: 2000}},
	}
}

func newTestService(t *testing.T, hasKey, imagesOn bool) (*Service, *store.Store, *fakeSteps) {
	t.Helper()
	st, err := store.Open(context.Background(), filepath.Join(t.TempDir(), "t.db"))
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { st.Close() })
	steps := &fakeSteps{errs: map[string][]error{}}
	s := New(Options{
		Store: st, Steps: steps, Items: fakeItems{twoFileBook()}, HasGeminiKey: hasKey, ImagesEnabled: imagesOn,
		DataDir: t.TempDir(), Log: slog.New(slog.NewTextHandler(io.Discard, nil)),
	})
	s.Sleep = func(context.Context, time.Duration) error { return nil }
	return s, st, steps
}

func states(t *testing.T, st *store.Store) map[string]string {
	t.Helper()
	jobs, _ := st.JobsOf(context.Background(), "b1")
	out := map[string]string{}
	for _, j := range jobs {
		out[fmt.Sprintf("%s/%d", j.Type, j.ChapterIdx)] = j.State
	}
	return out
}

func TestRunOrderPrioritiesAndPredecessors(t *testing.T) {
	ctx := context.Background()
	s, st, steps := newTestService(t, true, true)
	if err := s.Process(ctx, "b1", ""); err != nil {
		t.Fatal(err)
	}
	s.drain(ctx)
	// Extraction jumps ahead of the next download/transcription as soon as
	// its predecessor is done; images run last.
	want := []string{
		"downloadFile/0", "downloadFile/1",
		"transcribeChapter/0", "extractEntities/0",
		"transcribeChapter/1", "extractEntities/1",
		"generateImages/0", "generateImages/1",
	}
	if !reflect.DeepEqual(steps.ran, want) {
		t.Fatalf("run order\n got %v\nwant %v", steps.ran, want)
	}
	if b, _ := st.Book(ctx, "b1"); b.Status != store.StatusReady {
		t.Fatalf("book status %s, want ready", b.Status)
	}
	if s.Activity() != nil {
		t.Fatal("activity should clear when idle")
	}
}

func TestSortJobs(t *testing.T) {
	jobs := []store.Job{
		{ID: "i0", Type: store.JobImages, ChapterIdx: 0},
		{ID: "t1", Type: store.JobTranscribe, ChapterIdx: 1},
		{ID: "d2", Type: store.JobDownload, ChapterIdx: 2, UpdatedAt: 5},
		{ID: "d2b", Type: store.JobDownload, ChapterIdx: 2, UpdatedAt: 1},
		{ID: "e3", Type: store.JobExtract, ChapterIdx: 3},
	}
	SortJobs(jobs)
	var got []string
	for _, j := range jobs {
		got = append(got, j.ID)
	}
	if want := []string{"e3", "d2b", "d2", "t1", "i0"}; !reflect.DeepEqual(got, want) {
		t.Fatalf("got %v want %v", got, want)
	}
}

func TestNoKeyParksGeminiJobs(t *testing.T) {
	ctx := context.Background()
	s, st, steps := newTestService(t, false, true)
	if err := s.Process(ctx, "b1", ""); err != nil {
		t.Fatal(err)
	}
	s.drain(ctx)
	for _, r := range steps.ran {
		if r[:len("extract")] == "extract" || r[:len("generate")] == "generate" {
			t.Fatalf("ran %s without a key", r)
		}
	}
	got := states(t, st)
	if got["extractEntities/0"] != store.JobWaitingKey || got["generateImages/1"] != store.JobWaitingKey {
		t.Fatalf("states %v", got)
	}
	if b, _ := st.Book(ctx, "b1"); b.Status != store.StatusProcessing {
		t.Fatalf("waiting book status %s", b.Status)
	}
}

func TestRetryThenFailSettlesWithCascade(t *testing.T) {
	ctx := context.Background()
	s, st, steps := newTestService(t, true, false)
	boom := errors.New("boom")
	steps.errs["transcribeChapter/1"] = []error{boom, boom, boom}
	if err := s.Process(ctx, "b1", ""); err != nil {
		t.Fatal(err)
	}
	s.drain(ctx)

	got := states(t, st)
	want := map[string]string{
		"downloadFile/0": "done", "transcribeChapter/0": "done", "extractEntities/0": "done",
		"downloadFile/1": "done", "transcribeChapter/1": "failed", "extractEntities/1": "failed",
	}
	if !reflect.DeepEqual(got, want) {
		t.Fatalf("states\n got %v\nwant %v", got, want)
	}
	jobs, _ := st.JobsOf(ctx, "b1")
	for _, j := range jobs {
		if j.Type == store.JobTranscribe && j.ChapterIdx == 1 && (j.Attempt != 3 || j.Error == nil || *j.Error != "boom") {
			t.Fatalf("failed job: %+v", j)
		}
	}
	b, _ := st.Book(ctx, "b1")
	if b.Status != store.StatusFailed || b.Error == nil || *b.Error != "boom" {
		t.Fatalf("book %+v", b)
	}

	// Process again re-arms the failed jobs; the second time it works.
	if err := s.Process(ctx, "b1", ""); err != nil {
		t.Fatal(err)
	}
	if b, _ := st.Book(ctx, "b1"); b.Status != store.StatusQueued {
		t.Fatalf("re-armed book status %s", b.Status)
	}
	s.drain(ctx)
	if b, _ := st.Book(ctx, "b1"); b.Status != store.StatusReady {
		t.Fatalf("book status %s after rerun", b.Status)
	}
}

func TestGeminiErrorHandling(t *testing.T) {
	ctx := context.Background()
	s, st, steps := newTestService(t, true, true)
	steps.errs["extractEntities/0"] = []error{&gemini.Error{Msg: "rate", Rate: true}} // retried, attempt untouched
	steps.errs["extractEntities/1"] = []error{&gemini.Error{Msg: "key rejected", Auth: true}}
	steps.errs["generateImages/0"] = []error{&gemini.Error{Msg: "blocked", Safety: true}}
	if err := s.Process(ctx, "b1", ""); err != nil {
		t.Fatal(err)
	}
	s.drain(ctx)

	got := states(t, st)
	if got["extractEntities/0"] != "done" || got["extractEntities/1"] != "waitingKey" ||
		got["generateImages/0"] != "failed" || got["generateImages/1"] != "pending" {
		t.Fatalf("states %v", got)
	}
	jobs, _ := st.JobsOf(ctx, "b1")
	for _, j := range jobs {
		if j.Type == store.JobExtract && j.ChapterIdx == 0 && j.Attempt != 0 {
			t.Fatal("rate limit must not burn an attempt")
		}
		if j.Type == store.JobImages && j.ChapterIdx == 0 && j.Attempt != 0 {
			t.Fatal("terminal failure is never retried")
		}
	}
	n := 0
	for _, r := range steps.ran {
		if r == "generateImages/0" {
			n++
		}
	}
	if n != 1 {
		t.Fatalf("terminal job ran %d times", n)
	}
}

func TestBootRecovery(t *testing.T) {
	ctx := context.Background()
	s, st, _ := newTestService(t, true, false)
	if err := s.Process(ctx, "b1", ""); err != nil {
		t.Fatal(err)
	}
	jobs, _ := st.JobsOf(ctx, "b1")
	msg := "x"
	st.SetJobState(ctx, jobs[0].ID, store.JobRunning, nil, nil)
	st.SetJobState(ctx, jobs[1].ID, store.JobFailed, &msg, new(3))
	st.SetJobState(ctx, jobs[2].ID, store.JobWaitingKey, nil, nil)
	if err := s.Boot(ctx); err != nil {
		t.Fatal(err)
	}
	for _, j := range must(st.JobsOf(ctx, "b1")) {
		if j.State != store.JobPending {
			t.Fatalf("job %s still %s after boot", j.Type, j.State)
		}
	}
}

func TestPauseStopsBetweenJobs(t *testing.T) {
	ctx := context.Background()
	s, _, steps := newTestService(t, true, false)
	if err := s.Process(ctx, "b1", ""); err != nil {
		t.Fatal(err)
	}
	if err := s.SetPaused(ctx, true); err != nil {
		t.Fatal(err)
	}
	s.drain(ctx)
	if len(steps.ran) != 0 {
		t.Fatalf("ran %v while paused", steps.ran)
	}
	s.SetPaused(ctx, false)
	s.drain(ctx)
	if len(steps.ran) != 6 {
		t.Fatalf("ran %d jobs after resume", len(steps.ran))
	}
}

func TestChaptersFromItem(t *testing.T) {
	d := twoFileBook()
	got := ChaptersFromItem(d)
	if len(got) != 2 || got[1].Title != "Part 2" || got[1].StartMs != 1000 || got[1].EndMs != 3000 || *got[1].AudioIno != "b" {
		t.Fatalf("synthesized: %+v", got)
	}
	d.Chapters = []abs.Chapter{{Title: "One", StartMs: 0, EndMs: 1000}, {Title: "Two", StartMs: 1000, EndMs: 3000}}
	got = ChaptersFromItem(d)
	if got[0].Title != "One" || got[1].Title != "Two" || *got[0].AudioIno != "a" {
		t.Fatalf("chapter==file: %+v", got)
	}
	// Mismatched counts fall back to one chapter per file.
	d.Chapters = d.Chapters[:1]
	if got = ChaptersFromItem(d); got[0].Title != "Part 1" {
		t.Fatalf("mismatch fallback: %+v", got)
	}
}

func must[T any](v T, err error) T {
	if err != nil {
		panic(err)
	}
	return v
}

type blockingSteps struct {
	fakeSteps
	started chan struct{}
}

func (b *blockingSteps) Download(ctx context.Context, j store.Job, _ func(string)) error {
	if j.ChapterIdx == 0 && b.started != nil {
		close(b.started)
		b.started = nil
		<-ctx.Done() // a long download, interrupted
		return ctx.Err()
	}
	return b.run(j)
}

func TestReprocessAllHaltsRunningJobOfBook(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	s, st, _ := newTestService(t, true, false)
	steps := &blockingSteps{fakeSteps: fakeSteps{errs: map[string][]error{}}, started: make(chan struct{})}
	s.steps = steps
	if err := s.Process(ctx, "b1", ""); err != nil {
		t.Fatal(err)
	}
	before, _ := st.Book(ctx, "b1")
	started := steps.started
	done := make(chan struct{})
	go func() { s.Run(ctx); close(done) }()
	<-started

	if err := s.ReprocessAll(ctx, "b1", "painterly"); err != nil {
		t.Fatal(err)
	}
	after, _ := st.Book(ctx, "b1")
	if after.Epoch == before.Epoch || after.ArtStyle != "painterly" {
		t.Fatalf("book after reprocess: %+v", after)
	}
	// Wait for the loop to finish the fresh queue.
	deadline := time.After(5 * time.Second)
	for {
		if b, _ := st.Book(ctx, "b1"); b.Status == store.StatusReady {
			break
		}
		select {
		case <-deadline:
			t.Fatalf("book never settled: %v", states(t, st))
		case <-time.After(10 * time.Millisecond):
		}
	}
	cancel()
	<-done
}
