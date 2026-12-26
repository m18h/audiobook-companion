package media

import (
	"context"
	"os"
	"os/exec"
	"path/filepath"
	"testing"
)

func TestSplit(t *testing.T) {
	path, err := exec.LookPath("ffmpeg")
	if err != nil {
		t.Skip("ffmpeg not installed")
	}
	dir := t.TempDir()
	in := filepath.Join(dir, "in.mp3")
	// 2.5 s of tone as a stand-in chapter file.
	if out, err := exec.Command(path, "-nostdin", "-loglevel", "error", "-f", "lavfi", "-i", "sine=frequency=440:duration=2.5",
		"-ar", "44100", in).CombinedOutput(); err != nil {
		t.Fatalf("make input: %v %s", err, out)
	}
	ff := FFmpeg{Path: path}
	for _, f := range []Format{WAV16k, AAC32k} {
		chunks, err := ff.Split(context.Background(), Clip{Path: in}, filepath.Join(dir, f.Ext), 1, f)
		if err != nil {
			t.Fatal(err)
		}
		if len(chunks) != 3 {
			t.Fatalf("%s: %d chunks, want 3", f.Ext, len(chunks))
		}
		if fi, err := os.Stat(chunks[0]); err != nil || fi.Size() == 0 {
			t.Fatalf("%s: empty chunk", f.Ext)
		}
	}
	// A 0.7 s range of the file: one chunk of exactly that much 16 kHz PCM16.
	chunks, err := ff.Split(context.Background(), Clip{Path: in, StartMs: 500, EndMs: 1200}, filepath.Join(dir, "range"), 1, WAV16k)
	if err != nil {
		t.Fatal(err)
	}
	fi, err := os.Stat(chunks[0])
	if err != nil {
		t.Fatal(err)
	}
	if ms := fi.Size() / 32; len(chunks) != 1 || ms < 690 || ms > 715 {
		t.Fatalf("range: %d chunks, first ≈%d ms", len(chunks), ms)
	}
	// Audio ending on a chunk boundary leaves no empty last chunk.
	for _, f := range []Format{WAV16k, AAC32k} {
		chunks, err := ff.Split(context.Background(), Clip{Path: in, EndMs: 2000}, filepath.Join(dir, "even"+f.Ext), 1, f)
		if err != nil || len(chunks) != 2 {
			t.Fatalf("%s: %d chunks of 2 s, want 2 (%v)", f.Ext, len(chunks), err)
		}
	}
	if _, err := ff.Split(context.Background(), Clip{Path: filepath.Join(dir, "missing.mp3")}, filepath.Join(dir, "x"), 1, WAV16k); err == nil {
		t.Fatal("missing input must fail")
	}
}
