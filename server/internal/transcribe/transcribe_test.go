package transcribe

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"reflect"
	"testing"
	"time"

	"companion/server/internal/gemini"
	"companion/server/internal/media"
)

func TestParseClipTimestamp(t *testing.T) {
	ok := map[string]int64{"0:00": 0, "1:05": 65000, "12:34": 754000, "1:02:03": 3723000, "0:01.5": 1500, "42": 42000}
	for in, want := range ok {
		if got, valid := ParseClipTimestamp(in); !valid || got != want {
			t.Errorf("%q → %d,%v want %d", in, got, valid, want)
		}
	}
	for _, in := range []string{"", "abc", "1:2:3:4", "-1:00"} {
		if _, valid := ParseClipTimestamp(in); valid {
			t.Errorf("%q should be rejected", in)
		}
	}
}

func TestSegmentsFromClipJSON(t *testing.T) {
	var j map[string]any
	json.Unmarshal([]byte(`{"segments":[
	  {"start":"0:01","end":"0:04","text":"Hello there."},
	  {"start":"0:05","end":"0:09","text":"General Kenobi."},
	  {"start":"0:01","end":"0:04","text":"   "},
	  {"start":"nope","end":"0:04","text":"bad start"},
	  {"start":"0:10","end":"0:02","text":"end before start"},
	  {"start":"0:20","text":"missing end"}
	]}`), &j)
	got := SegmentsFromClipJSON(j, 600000)
	want := []Segment{
		{601000, 604000, "Hello there."},
		{605000, 609000, "General Kenobi."},
		{610000, 610000, "end before start"},
		{620000, 620000, "missing end"},
	}
	if !reflect.DeepEqual(got, want) {
		t.Fatalf("got %+v", got)
	}
	if len(SegmentsFromClipJSON(map[string]any{}, 0)) != 0 {
		t.Fatal("missing segments array must yield none")
	}
}

func TestParseVerboseJSON(t *testing.T) {
	got, err := ParseVerboseJSON([]byte(`{"task":"transcribe","segments":[
	  {"id":0,"text":" Chapter one.","start":0.0,"end":2.5},
	  {"id":1,"text":"  ","start":2.5,"end":3.0},
	  {"id":2,"text":" It was dark.","start":3.04,"end":2.0}
	]}`))
	if err != nil {
		t.Fatal(err)
	}
	want := []Segment{{0, 2500, "Chapter one."}, {3040, 3040, "It was dark."}}
	if !reflect.DeepEqual(got, want) {
		t.Fatalf("got %+v", got)
	}
}

// fakeSplitter writes n placeholder chunk files.
type fakeSplitter struct {
	n     int
	calls int
}

func (f *fakeSplitter) Split(_ context.Context, _ media.Clip, dir string, _ int, format media.Format) ([]string, error) {
	f.calls++
	os.MkdirAll(dir, 0o755)
	var out []string
	for i := range f.n {
		p := filepath.Join(dir, fmt.Sprintf("chunk_%04d.%s", i, format.Ext))
		os.WriteFile(p, []byte{byte(i)}, 0o644)
		out = append(out, p)
	}
	return out, nil
}

func TestWhisperServerOffsetsChunksAndResumes(t *testing.T) {
	var requests int
	failOn := 2 // the third chunk fails once
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/inference" || r.FormValue("response_format") != "verbose_json" {
			http.Error(w, `{"error":"bad request"}`, 400)
			return
		}
		f, _, err := r.FormFile("file")
		if err != nil {
			http.Error(w, `{"error":"no 'file' field in the request"}`, 400)
			return
		}
		b, _ := io.ReadAll(f)
		idx := int(b[0])
		requests++
		if idx == failOn {
			failOn = -1
			w.WriteHeader(500)
			io.WriteString(w, `{"error":"failed to process audio"}`)
			return
		}
		fmt.Fprintf(w, `{"segments":[{"text":" chunk %d","start":1.0,"end":2.0}]}`, idx)
	}))
	defer srv.Close()

	sp := &fakeSplitter{n: 3}
	w := NewWhisperServer(srv.URL, sp)
	work := t.TempDir()
	if _, err := w.Transcribe(context.Background(), media.Clip{Path: "in.mp3"}, Hints{}, work, nil); err == nil {
		t.Fatal("expected the failing chunk to fail the call")
	}
	var progress []int
	segs, err := w.Transcribe(context.Background(), media.Clip{Path: "in.mp3"}, Hints{}, work, func(p int) { progress = append(progress, p) })
	if err != nil {
		t.Fatal(err)
	}
	if sp.calls != 1 {
		t.Fatalf("resume re-split the audio (%d splits)", sp.calls)
	}
	if requests != 4 { // 0,1,2(fail) then only 2 again
		t.Fatalf("checkpoints not reused: %d requests", requests)
	}
	want := []Segment{{1000, 2000, "chunk 0"}, {601000, 602000, "chunk 1"}, {1201000, 1202000, "chunk 2"}}
	if !reflect.DeepEqual(segs, want) {
		t.Fatalf("got %+v", segs)
	}
	if !reflect.DeepEqual(progress, []int{33, 66, 100}) {
		t.Fatalf("progress %v", progress)
	}
}

type fakeAudioGen struct {
	errs  []error
	calls int
}

func (f *fakeAudioGen) GenerateJSONWithAudio(context.Context, string, gemini.InlineData, map[string]any) (json.RawMessage, error) {
	f.calls++
	if len(f.errs) > 0 {
		e := f.errs[0]
		f.errs = f.errs[1:]
		return nil, e
	}
	return json.RawMessage(`{"segments":[{"start":"0:03","end":"0:05","text":"Hi."}]}`), nil
}

func TestGeminiClipsOffsetAndRetry(t *testing.T) {
	gen := &fakeAudioGen{errs: []error{&gemini.Error{Msg: "overloaded", Rate: true}}}
	g := NewGemini(gen, &fakeSplitter{n: 2})
	var waits []time.Duration
	g.Sleep = func(_ context.Context, d time.Duration) error { waits = append(waits, d); return nil }
	segs, err := g.Transcribe(context.Background(), media.Clip{Path: "in.mp3"}, Hints{}, t.TempDir(), nil)
	if err != nil {
		t.Fatal(err)
	}
	if len(segs) != 2 || segs[1].StartMs != CloudClipSeconds*1000+3000 {
		t.Fatalf("segments %+v", segs)
	}
	if !reflect.DeepEqual(waits, []time.Duration{30 * time.Second}) {
		t.Fatalf("waits %v", waits)
	}

	// Auth errors are never retried.
	gen = &fakeAudioGen{errs: []error{&gemini.Error{Msg: "no key", Auth: true}}}
	g = NewGemini(gen, &fakeSplitter{n: 1})
	_, err = g.Transcribe(context.Background(), media.Clip{Path: "in.mp3"}, Hints{}, t.TempDir(), nil)
	if ge, ok := gemini.AsError(err); !ok || !ge.Auth || gen.calls != 1 {
		t.Fatalf("auth: %v after %d calls", err, gen.calls)
	}
	if !errors.As(err, new(*gemini.Error)) {
		t.Fatal("auth error must stay typed through the chunk runner")
	}
}
