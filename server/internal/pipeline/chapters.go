package pipeline

import (
	"fmt"

	"companion/server/internal/abs"
	"companion/server/internal/store"
)

// edgeMs: chapter marks and file boundaries closer than this are the same
// boundary. Metadata rounding must not cut slivers off a neighbouring file.
const edgeMs = 1000

// ChaptersFromItem maps ABS item detail to chapters, each with the pieces of
// audio it covers: several chapters can share one file (M4B) and a chapter
// can span files. Without usable ABS chapters every file is one chapter.
// Same rules as the app's planChapters.
func ChaptersFromItem(d abs.ItemDetail) []store.Chapter {
	var total int64
	for _, f := range d.AudioFiles {
		total += f.DurationMs
	}
	out := make([]store.Chapter, 0, len(d.Chapters))
	hasAudio := false
	for i, c := range d.Chapters {
		// Audio runs up to the next chapter's start, so gaps between chapter
		// marks are transcribed too.
		start, end := c.StartMs, total
		if i == 0 {
			start = 0
		}
		if i+1 < len(d.Chapters) {
			end = d.Chapters[i+1].StartMs
		}
		pieces := audioPieces(d.AudioFiles, start, end)
		hasAudio = hasAudio || len(pieces) > 0
		out = append(out, store.Chapter{Idx: i, Title: c.Title, StartMs: c.StartMs, EndMs: c.EndMs, Audio: pieces})
	}
	if hasAudio {
		return out
	}

	out = out[:0]
	var offset int64
	for i, f := range d.AudioFiles {
		out = append(out, store.Chapter{Idx: i, Title: fmt.Sprintf("Part %d", i+1), StartMs: offset, EndMs: offset + f.DurationMs,
			Audio: store.AudioPieces{{Ino: f.Ino, AtMs: offset}}})
		offset += f.DurationMs
	}
	return out
}

// audioPieces cuts [start, end) of the book timeline out of its files.
func audioPieces(files []abs.AudioFile, start, end int64) store.AudioPieces {
	var out store.AudioPieces
	var fileStart int64
	for _, f := range files {
		fileEnd := fileStart + f.DurationMs
		from, to := max(start, fileStart), min(end, fileEnd)
		if to-from >= edgeMs || (to > from && to-from == end-start) {
			p := store.AudioPiece{Ino: f.Ino, AtMs: fileStart}
			if from-fileStart >= edgeMs {
				p.AtMs, p.StartMs = from, from-fileStart
			}
			if fileEnd-to >= edgeMs {
				p.EndMs = to - fileStart
			}
			out = append(out, p)
		}
		fileStart = fileEnd
	}
	return out
}
