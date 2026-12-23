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
		chunks, err := ff.Split(context.Background(), in, filepath.Join(dir, f.Ext), 1, f)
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
	if _, err := ff.Split(context.Background(), filepath.Join(dir, "missing.mp3"), filepath.Join(dir, "x"), 1, WAV16k); err == nil {
		t.Fatal("missing input must fail")
	}
}
