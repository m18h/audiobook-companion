package store

import (
	"context"
	"database/sql"
	"path/filepath"
	"reflect"
	"testing"
)

func TestMigrateWholeFileChaptersToPieces(t *testing.T) {
	ctx := context.Background()
	path := filepath.Join(t.TempDir(), "t.db")
	db, err := sql.Open("sqlite", path)
	if err != nil {
		t.Fatal(err)
	}
	for _, q := range []string{migrations[0], `PRAGMA user_version = 1`,
		`INSERT INTO chapters (book_id, idx, title, start_ms, end_ms, audio_ino, rev) VALUES
		 ('b', 0, 'One', 0, 1000, 'a', 1), ('b', 1, 'Two', 1000, 3000, 'b', 1), ('b', 2, 'None', 3000, 3000, NULL, 1)`} {
		if _, err := db.Exec(q); err != nil {
			t.Fatal(err)
		}
	}
	db.Close()

	s, err := Open(ctx, path)
	if err != nil {
		t.Fatal(err)
	}
	defer s.Close()
	chapters, err := s.Chapters(ctx, "b")
	if err != nil {
		t.Fatal(err)
	}
	want := []AudioPieces{{{Ino: "a"}}, {{Ino: "b", AtMs: 1000}}, {}}
	for i, c := range chapters {
		if !reflect.DeepEqual(c.Audio, want[i]) {
			t.Errorf("chapter %d: %+v, want %+v", i, c.Audio, want[i])
		}
	}
}
