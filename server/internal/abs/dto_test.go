package abs

import (
	"encoding/json"
	"testing"
)

func TestParseItemDetail(t *testing.T) {
	var j map[string]any
	json.Unmarshal([]byte(`{"id":"li_1","libraryId":"lib","updatedAt":1700,
	  "media":{"duration":12.5,"metadata":{"title":"T","authors":[{"name":"A"},{"name":"B"}],
	    "series":[{"id":"s1","name":"Saga","sequence":"2.5"}]},
	  "chapters":[{"id":0,"start":0,"end":5.25,"title":"One"},{"id":1,"start":5.25,"end":12.5}],
	  "audioFiles":[{"ino":"200","index":2,"duration":7.25},{"ino":"100","index":1,"duration":5.25},
	    {"ino":"300","index":3,"duration":9,"exclude":true}]}}`), &j)
	d, err := ParseItemDetail(j)
	if err != nil {
		t.Fatal(err)
	}
	if d.Author != "A, B" || d.SeriesID != "s1" || d.SeriesName != "Saga" || *d.SeriesNum != 2 || d.LibraryID != "lib" || d.UpdatedAt != 1700 {
		t.Fatalf("%+v", d.ItemSummary)
	}
	if len(d.AudioFiles) != 2 || d.AudioFiles[0].Ino != "100" || d.AudioFiles[1].DurationMs != 7250 {
		t.Fatalf("files not sorted by index, or an excluded one kept: %+v", d.AudioFiles)
	}
	if d.Chapters[0].EndMs != 5250 || d.Chapters[1].Title != "Chapter 2" {
		t.Fatalf("chapters %+v", d.Chapters)
	}
}

func TestParseSeriesName(t *testing.T) {
	name, num := ParseSeriesName("The Expanse #3.6, Other #1")
	if name != "The Expanse" || num == nil || *num != 4 {
		t.Fatalf("%q %v", name, num)
	}
	if name, num := ParseSeriesName("Solo"); name != "Solo" || num != nil {
		t.Fatalf("%q %v", name, num)
	}
}

func TestParseSeriesMember(t *testing.T) {
	var j map[string]any
	json.Unmarshal([]byte(`{"id":"li_2","updatedAt":5,"media":{"metadata":{"title":"T2",
	  "series":[{"id":"other","name":"X","sequence":"9"},{"id":"s1","name":"Saga","sequence":"3"}]}}}`), &j)
	s, ok := parseSeriesMember(j, "s1")
	if !ok || s.SeriesName != "Saga" || *s.SeriesNum != 3 {
		t.Fatalf("%+v", s)
	}
	json.Unmarshal([]byte(`{"id":"li_3","media":{"metadata":{"seriesName":"Saga #4"}}}`), &j)
	if s, _ := parseSeriesMember(j, "s1"); s.SeriesName != "Saga" || *s.SeriesNum != 4 {
		t.Fatalf("fallback %+v", s)
	}
}
