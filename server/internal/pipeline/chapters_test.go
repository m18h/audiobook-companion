package pipeline

import (
	"context"
	"fmt"
	"os"
	"path/filepath"
	"reflect"
	"strings"
	"testing"

	"companion/server/internal/abs"
	"companion/server/internal/media"
	"companion/server/internal/store"
	"companion/server/internal/transcribe"
)

func plan(chapters []abs.Chapter, files ...abs.AudioFile) []store.Chapter {
	return ChaptersFromItem(abs.ItemDetail{Chapters: chapters, AudioFiles: files})
}

func TestChaptersShareOneFile(t *testing.T) {
	got := plan([]abs.Chapter{
		{Title: "Opening Credits", StartMs: 0, EndMs: 16924},
		{Title: "Part 1", StartMs: 16924, EndMs: 4398161},
		{Title: "Part 2", StartMs: 4398161, EndMs: 9000000},
	}, abs.AudioFile{Ino: "m4b", DurationMs: 9000000})
	want := []store.AudioPieces{
		{{Ino: "m4b", AtMs: 0, EndMs: 16924}},
		{{Ino: "m4b", AtMs: 16924, StartMs: 16924, EndMs: 4398161}},
		{{Ino: "m4b", AtMs: 4398161, StartMs: 4398161}},
	}
	if len(got) != 3 || got[1].Title != "Part 1" || got[1].StartMs != 16924 || got[1].EndMs != 4398161 {
		t.Fatalf("chapters %+v", got)
	}
	for i, c := range got {
		if !reflect.DeepEqual(c.Audio, want[i]) {
			t.Errorf("chapter %d audio %+v, want %+v", i, c.Audio, want[i])
		}
	}
}

func TestChapterPerFileUsesWholeFilesDespiteRounding(t *testing.T) {
	got := plan([]abs.Chapter{{Title: "One", EndMs: 60010}, {Title: "Two", StartMs: 60010, EndMs: 120000}},
		abs.AudioFile{Ino: "a", DurationMs: 60000}, abs.AudioFile{Ino: "b", DurationMs: 60000})
	if !reflect.DeepEqual(got[0].Audio, store.AudioPieces{{Ino: "a"}}) ||
		!reflect.DeepEqual(got[1].Audio, store.AudioPieces{{Ino: "b", AtMs: 60000}}) {
		t.Fatalf("audio %+v / %+v", got[0].Audio, got[1].Audio)
	}
}

func TestChapterSpansFilesAndGaps(t *testing.T) {
	got := plan([]abs.Chapter{{Title: "One", StartMs: 5000, EndMs: 80000}, {Title: "Two", StartMs: 90000, EndMs: 110000}},
		abs.AudioFile{Ino: "a", DurationMs: 60000}, abs.AudioFile{Ino: "b", DurationMs: 60000})
	// Audio before the first mark, between marks and after the last is kept.
	if !reflect.DeepEqual(got[0].Audio, store.AudioPieces{{Ino: "a"}, {Ino: "b", AtMs: 60000, EndMs: 30000}}) ||
		!reflect.DeepEqual(got[1].Audio, store.AudioPieces{{Ino: "b", AtMs: 90000, StartMs: 30000}}) {
		t.Fatalf("audio %+v / %+v", got[0].Audio, got[1].Audio)
	}
}

func TestNoChaptersMeansOnePerFile(t *testing.T) {
	got := plan(nil, abs.AudioFile{Ino: "a", DurationMs: 1000}, abs.AudioFile{Ino: "b", DurationMs: 2000})
	if len(got) != 2 || got[1].Title != "Part 2" || got[1].StartMs != 1000 || got[1].EndMs != 3000 ||
		!reflect.DeepEqual(got[1].Audio, store.AudioPieces{{Ino: "b", AtMs: 1000}}) {
		t.Fatalf("%+v", got)
	}
	// Files without durations can't be cut by time.
	got = plan([]abs.Chapter{{Title: "One", EndMs: 5000}, {Title: "Two", StartMs: 5000, EndMs: 9000}}, abs.AudioFile{Ino: "a"})
	if len(got) != 1 || got[0].Audio[0].Ino != "a" {
		t.Fatalf("no durations: %+v", got)
	}
}

type fakeABS struct{ downloads []string }

func (f *fakeABS) Download(_ context.Context, _, ino, dst string, _ func(int64, int64)) error {
	f.downloads = append(f.downloads, ino)
	os.MkdirAll(filepath.Dir(dst), 0o755)
	return os.WriteFile(dst, []byte("audio"), 0o644)
}

// clipTranscriber says one line per clip, 100 ms in; the clips
// named silent yield nothing.
type clipTranscriber struct {
	clips  []string
	hints  []transcribe.Hints
	silent map[string]bool
}

func (c *clipTranscriber) Name() string { return "fake" }

func (c *clipTranscriber) Transcribe(_ context.Context, clip media.Clip, hints transcribe.Hints, _ string, progress func(int)) ([]transcribe.Segment, error) {
	c.hints = append(c.hints, hints)
	if _, err := os.Stat(clip.Path); err != nil {
		return nil, err
	}
	name := fmt.Sprintf("%s[%d-%d]", strings.TrimSuffix(filepath.Base(clip.Path), ".audio"), clip.StartMs, clip.EndMs)
	c.clips = append(c.clips, name)
	progress(100)
	if c.silent[name] {
		return nil, nil
	}
	return []transcribe.Segment{{StartMs: 100, EndMs: 200, Text: name}}, nil
}

// End to end over the real steps: an M4B whose credits have no speech.
func TestSharedFileBookTranscribesPerChapter(t *testing.T) {
	ctx := context.Background()
	s, st, _ := newTestService(t, false, false)
	dir := t.TempDir()
	dl := &fakeABS{}
	tr := &clipTranscriber{silent: map[string]bool{"x[0-17000]": true}}
	steps := &RealSteps{Store: st, ABS: dl, Transcriber: tr, DataDir: dir}
	s.steps = steps
	s.items = fakeItems{abs.ItemDetail{
		ItemSummary: abs.ItemSummary{ID: "b1", Title: "Book"},
		Chapters: []abs.Chapter{
			{Title: "Credits", EndMs: 17000}, {Title: "One", StartMs: 17000, EndMs: 60000}, {Title: "Two", StartMs: 60000, EndMs: 130000},
		},
		AudioFiles: []abs.AudioFile{{Ino: "x", DurationMs: 90000}, {Ino: "y", DurationMs: 40000}},
	}}
	if err := s.Process(ctx, "b1", ""); err != nil {
		t.Fatal(err)
	}
	s.drain(ctx)

	for k, v := range states(t, st) {
		if strings.HasPrefix(k, "transcribe") && v != store.JobDone {
			t.Errorf("%s is %s", k, v)
		}
	}
	if want := []string{"x", "y"}; !reflect.DeepEqual(dl.downloads, want) {
		t.Errorf("downloads %v, want each file once %v", dl.downloads, want)
	}
	if want := []string{"x[0-17000]", "x[17000-60000]", "x[60000-0]", "y[0-0]"}; !reflect.DeepEqual(tr.clips, want) {
		t.Errorf("clips %v, want %v", tr.clips, want)
	}
	var starts []int64
	for idx := range 3 {
		for _, sg := range must(st.SegmentsOfChapter(ctx, "b1", idx)) {
			starts = append(starts, sg.StartMs)
		}
	}
	if want := []int64{17100, 60100, 90100}; !reflect.DeepEqual(starts, want) {
		t.Errorf("segment starts %v, want %v on the book timeline", starts, want)
	}
	if left, _ := filepath.Glob(filepath.Join(dir, "books", "b1", "audio", "*")); len(left) != 0 {
		t.Errorf("audio left behind: %v", left)
	}
}

func TestAudioKeptUntilLastChapterUsingIt(t *testing.T) {
	ctx := context.Background()
	s, st, _ := newTestService(t, false, false)
	dir := t.TempDir()
	tr := &clipTranscriber{}
	defer func() {
		want := []transcribe.Hints{{Title: "Book", Author: "Ann"}, {Title: "Book", Author: "Ann", Names: []string{"Wren"}}}
		if !reflect.DeepEqual(tr.hints, want) {
			t.Errorf("hints %+v, want %+v", tr.hints, want)
		}
	}()
	steps := &RealSteps{Store: st, ABS: &fakeABS{}, Transcriber: tr, DataDir: dir}
	s.items = fakeItems{abs.ItemDetail{
		ItemSummary: abs.ItemSummary{ID: "b1", Title: "Book", Author: "Ann"},
		Chapters:    []abs.Chapter{{Title: "One", EndMs: 50000}, {Title: "Two", StartMs: 50000, EndMs: 90000}},
		AudioFiles:  []abs.AudioFile{{Ino: "x", DurationMs: 90000}},
	}}
	if err := s.Process(ctx, "b1", ""); err != nil {
		t.Fatal(err)
	}
	for _, j := range must(st.JobsOf(ctx, "b1")) {
		if j.Type != store.JobTranscribe {
			continue
		}
		if err := steps.Transcribe(ctx, j, func(string) {}); err != nil {
			t.Fatal(err)
		}
		_, err := os.Stat(steps.audioPath("b1", "x"))
		if kept := err == nil; kept != (j.ChapterIdx == 0) {
			t.Errorf("after chapter %d: audio kept=%v", j.ChapterIdx, kept)
		}
		st.SetJobState(ctx, j.ID, store.JobDone, nil, nil)
		// What extraction finds in a chapter helps spell the next one.
		st.ApplyExtraction(ctx, "b1", j.ChapterIdx, "s", []store.Entity{{ID: fmt.Sprint(j.ChapterIdx), Kind: "character", Name: "Wren"}}, nil)
	}
}

func TestLongChapterWithoutTextFails(t *testing.T) {
	ctx := context.Background()
	s, st, _ := newTestService(t, false, false)
	s.items = fakeItems{abs.ItemDetail{ItemSummary: abs.ItemSummary{ID: "b1"},
		AudioFiles: []abs.AudioFile{{Ino: "x", DurationMs: maxSilentMs + 1}}}}
	if err := s.Process(ctx, "b1", ""); err != nil {
		t.Fatal(err)
	}
	steps := &RealSteps{Store: st, ABS: &fakeABS{}, Transcriber: &clipTranscriber{silent: map[string]bool{"x[0-0]": true}}, DataDir: t.TempDir()}
	for _, j := range must(st.JobsOf(ctx, "b1")) {
		if j.Type == store.JobTranscribe {
			if err := steps.Transcribe(ctx, j, func(string) {}); err == nil {
				t.Fatal("a long chapter without any text must fail")
			}
		}
	}
}
