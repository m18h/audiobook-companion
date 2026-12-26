package store

import (
	"database/sql/driver"
	"encoding/json"
	"fmt"
)

// AudioPiece is a stretch of one ABS audio file belonging to a chapter.
type AudioPiece struct {
	Ino     string `json:"ino"`             // ABS audio file
	AtMs    int64  `json:"atMs"`            // where the piece starts on the book timeline
	StartMs int64  `json:"startMs"`         // range within the file
	EndMs   int64  `json:"endMs,omitempty"` // 0 = up to the end of the file
}

// AudioPieces is stored as a JSON array.
type AudioPieces []AudioPiece

func (p AudioPieces) Value() (driver.Value, error) {
	if p == nil {
		return "[]", nil
	}
	b, err := json.Marshal([]AudioPiece(p))
	return string(b), err
}

func (p *AudioPieces) Scan(v any) error {
	s, ok := v.(string)
	if !ok {
		return fmt.Errorf("audio pieces: unexpected column type %T", v)
	}
	return json.Unmarshal([]byte(s), (*[]AudioPiece)(p))
}
