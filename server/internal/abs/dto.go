package abs

import (
	"errors"
	"fmt"
	"math"
	"regexp"
	"sort"
	"strconv"
	"strings"
)

// Media times are float seconds on the wire → int ms here; wall-clock
// timestamps are already ms.

type Chapter struct {
	Title   string
	StartMs int64
	EndMs   int64
}

type AudioFile struct {
	Ino        string // path segment for /api/items/{id}/file/{ino}
	Index      int    // 1-based track index
	DurationMs int64
}

type ItemSummary struct {
	ID         string
	LibraryID  string
	Title      string
	Author     string
	SeriesID   string
	SeriesName string
	SeriesNum  *int
	DurationMs int64
	UpdatedAt  int64
}

type ItemDetail struct {
	ItemSummary
	Chapters   []Chapter
	AudioFiles []AudioFile // sorted by track index
}

func secToMs(v any) int64 {
	f, _ := v.(float64)
	return int64(math.Round(f * 1000))
}

func str(m map[string]any, k string) string {
	s, _ := m[k].(string)
	return s
}

func obj(m map[string]any, k string) map[string]any {
	o, _ := m[k].(map[string]any)
	if o == nil {
		return map[string]any{}
	}
	return o
}

func arr(m map[string]any, k string) []any {
	a, _ := m[k].([]any)
	return a
}

var seriesRe = regexp.MustCompile(`^(.*?)(?:\s+#([\d.]+))?$`)

// ParseSeriesName splits ABS's flattened `"Name #sequence"` (multi-series
// joined by ", "); only the first series is used.
func ParseSeriesName(raw string) (string, *int) {
	if raw == "" {
		return "", nil
	}
	first := strings.TrimSpace(strings.Split(raw, ", ")[0])
	m := seriesRe.FindStringSubmatch(first)
	if m == nil || strings.TrimSpace(m[1]) == "" {
		return "", nil
	}
	return strings.TrimSpace(m[1]), parseSequence(m[2])
}

// parseSequence rounds a numeric sequence ("2", "2.5"); nil if absent.
func parseSequence(s string) *int {
	s = strings.TrimSpace(s)
	if s == "" {
		return nil
	}
	f, err := strconv.ParseFloat(s, 64)
	if err != nil {
		return nil
	}
	return new(int(math.Round(f)))
}

// truncSequence takes the integer part ("2.5" → 2), as the app does for
// item detail `series[0].sequence`.
func truncSequence(v any) *int {
	s := strings.TrimSpace(fmt.Sprint(v))
	if v == nil || s == "" {
		return nil
	}
	n, err := strconv.Atoi(strings.Split(s, ".")[0])
	if err != nil {
		return nil
	}
	return new(n)
}

func authorName(meta map[string]any) string {
	if flat := str(meta, "authorName"); flat != "" {
		return flat
	}
	var names []string
	for _, a := range arr(meta, "authors") {
		if am, ok := a.(map[string]any); ok {
			if n := str(am, "name"); n != "" {
				names = append(names, n)
			}
		}
	}
	return strings.Join(names, ", ")
}

// ParseItemDetail parses GET /api/items/{id}?expanded=1.
func ParseItemDetail(j map[string]any) (ItemDetail, error) {
	id := str(j, "id")
	if id == "" {
		return ItemDetail{}, &Error{Kind: Invalid, Msg: "item without id"}
	}
	media := obj(j, "media")
	meta := obj(media, "metadata")
	d := ItemDetail{ItemSummary: ItemSummary{
		ID:         id,
		LibraryID:  str(j, "libraryId"),
		Title:      str(meta, "title"),
		Author:     authorName(meta),
		DurationMs: secToMs(media["duration"]),
	}}
	if d.Title == "" {
		d.Title = "Untitled"
	}
	if u, ok := j["updatedAt"].(float64); ok {
		d.UpdatedAt = int64(u)
	}
	if series := arr(meta, "series"); len(series) > 0 {
		if s, ok := series[0].(map[string]any); ok {
			d.SeriesID = str(s, "id")
			d.SeriesName = str(s, "name")
			d.SeriesNum = truncSequence(s["sequence"])
		}
	}
	if d.SeriesName == "" {
		d.SeriesName, d.SeriesNum = ParseSeriesName(str(meta, "seriesName"))
	}
	for i, c := range arr(media, "chapters") {
		cm, ok := c.(map[string]any)
		if !ok {
			continue
		}
		title := str(cm, "title")
		if title == "" {
			title = fmt.Sprintf("Chapter %d", i+1)
		}
		d.Chapters = append(d.Chapters, Chapter{Title: title, StartMs: secToMs(cm["start"]), EndMs: secToMs(cm["end"])})
	}
	for _, f := range arr(media, "audioFiles") {
		fm, ok := f.(map[string]any)
		// Files excluded in ABS are not part of the book's timeline.
		if !ok || fm["exclude"] == true {
			continue
		}
		ino := fmt.Sprint(fm["ino"])
		if fm["ino"] == nil || ino == "" {
			return ItemDetail{}, errors.New("abs: audio file without ino")
		}
		idx, _ := fm["index"].(float64)
		d.AudioFiles = append(d.AudioFiles, AudioFile{Ino: ino, Index: int(idx), DurationMs: secToMs(fm["duration"])})
	}
	sort.SliceStable(d.AudioFiles, func(a, b int) bool { return d.AudioFiles[a].Index < d.AudioFiles[b].Index })
	return d, nil
}

// parseSeriesMember parses one minified library item from a series-filtered
// listing. The series number comes from the matching `series` entry when
// present, else from the flattened seriesName.
func parseSeriesMember(j map[string]any, seriesID string) (ItemSummary, bool) {
	id := str(j, "id")
	if id == "" {
		return ItemSummary{}, false
	}
	media := obj(j, "media")
	meta := obj(media, "metadata")
	s := ItemSummary{
		ID:         id,
		LibraryID:  str(j, "libraryId"),
		Title:      str(meta, "title"),
		Author:     authorName(meta),
		SeriesID:   seriesID,
		DurationMs: secToMs(media["duration"]),
	}
	if u, ok := j["updatedAt"].(float64); ok {
		s.UpdatedAt = int64(u)
	}
	matchSeries := func(m map[string]any) bool {
		if str(m, "id") != seriesID {
			return false
		}
		s.SeriesName = str(m, "name")
		s.SeriesNum = parseSequence(fmt.Sprint(m["sequence"]))
		return true
	}
	switch v := meta["series"].(type) {
	case map[string]any:
		matchSeries(v)
	case []any:
		for _, x := range v {
			if m, ok := x.(map[string]any); ok && matchSeries(m) {
				break
			}
		}
	}
	if s.SeriesName == "" {
		s.SeriesName, s.SeriesNum = ParseSeriesName(str(meta, "seriesName"))
	}
	return s, true
}
