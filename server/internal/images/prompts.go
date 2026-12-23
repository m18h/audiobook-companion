// Package images generates companion art with the book's cover (and its
// nearest series siblings' covers) as style references.
package images

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"strings"
)

// PromptVersion: bump when any template below changes — it is part of every
// image cache key, so a bump regenerates art instead of serving stale pixels.
const PromptVersion = 1

// Kind values match the contract's image kinds.
type Kind string

const (
	ChapterArt Kind = "chapterArt"
	Portrait   Kind = "portrait"
	PlaceArt   Kind = "placeArt"
	AltLook    Kind = "altLook"
)

// AspectRatio matches the UI slot the art lands in.
func (k Kind) AspectRatio() string {
	switch k {
	case Portrait:
		return "4:5"
	case AltLook:
		return "3:4"
	default:
		return "3:2"
	}
}

func (k Kind) Slug() string {
	switch k {
	case Portrait:
		return "portrait"
	case PlaceArt:
		return "place"
	case AltLook:
		return "altlook"
	default:
		return "chapter"
	}
}

// Art styles (contract `artStyle`).
const (
	StyleStorybook = "storybook"
	StylePainterly = "painterly"
	StyleInk       = "ink"
)

// ValidStyle reports whether s is a known art style.
func ValidStyle(s string) bool {
	return s == StyleStorybook || s == StylePainterly || s == StyleInk
}

// styleDirection: medium and technique, not subject.
func styleDirection(style string) string {
	switch style {
	case StylePainterly:
		return "Illustration style: painterly digital illustration — visible brush " +
			"strokes, soft edges, rich atmospheric light, layered colour. " +
			"Evocative and cinematic rather than photoreal."
	case StyleInk:
		return "Illustration style: ink and wash — bold black ink linework, " +
			"cross-hatching for shadow, restrained washes of one or two muted " +
			"colours over a paper-white ground. Graphic and high-contrast."
	default:
		return "Illustration style: modern storybook illustration — clean confident " +
			"linework, flat layered shapes, warm limited palette, gentle " +
			"paper-grain texture. Picture-book craft for adults, not cartoonish."
	}
}

// The explicit "do not copy" clauses matter: covers carry title text,
// author names and logos the model would otherwise reproduce.
const referenceDirection = "The attached images are the cover art for this audiobook (and, when " +
	"present, other covers from the same series). Use them ONLY as a style " +
	"reference: match their palette, lighting, level of stylisation and " +
	"illustration technique so the artwork feels like it belongs on the same " +
	"shelf. Do NOT copy their composition, and do NOT reproduce any text, " +
	"title lettering, author names, logos, badges or borders from them."

const constraints = "Hard requirements: no text, lettering, captions, watermarks, signatures " +
	"or UI of any kind anywhere in the image. No collage, no panels, no " +
	"frames. A single coherent illustrated scene."

// PromptInput carries only story facts the listener has already reached:
// chapter art uses that chapter's own summary; portraits use the
// description as of the chapter the subject is first heard in.
type PromptInput struct {
	Kind      Kind
	Style     string
	BookTitle string
	Author    string // "" = unknown

	ChapterNumber  int
	ChapterTitle   string
	ChapterSummary string

	EntityName        string
	EntityRole        string
	EntityDescription string

	VariantIndex int
}

// BuildPrompt builds the prompt sent alongside the reference covers.
func BuildPrompt(in PromptInput) string {
	var b strings.Builder
	line := func(format string, a ...any) { fmt.Fprintf(&b, format+"\n", a...) }
	by := ""
	if in.Author != "" {
		by = " by " + in.Author
	}

	switch in.Kind {
	case ChapterArt:
		line(`Create a single key-scene illustration for one chapter of the audiobook "%s"%s.`, in.BookTitle, by)
	case Portrait:
		line(`Create a single character portrait for the audiobook "%s"%s.`, in.BookTitle, by)
	case PlaceArt:
		line(`Create a single establishing illustration of a location from the audiobook "%s"%s.`, in.BookTitle, by)
	case AltLook:
		line(`Create an alternative character portrait (variant %d) for the audiobook "%s"%s.`, in.VariantIndex+1, in.BookTitle, by)
	}
	b.WriteString("\n")

	switch in.Kind {
	case ChapterArt:
		n := in.ChapterNumber
		if n == 0 {
			n = 1
		}
		if in.ChapterTitle != "" {
			line("Chapter %d: %s", n, in.ChapterTitle)
		} else {
			line("Chapter %d", n)
		}
		if in.ChapterSummary != "" {
			line("What happens in this chapter: %s", in.ChapterSummary)
		}
		line("%s", "Illustrate the single most visually striking moment implied by "+
			"that summary. Favour atmosphere, place and action over faces; if "+
			"people appear, keep them small in frame or turned away.")
	case Portrait, AltLook:
		name := in.EntityName
		if name == "" {
			name = "an unnamed figure"
		}
		line("Character: %s", name)
		if in.EntityRole != "" {
			line("Role in the story: %s", in.EntityRole)
		}
		if in.EntityDescription != "" {
			line("What is known about them so far: %s", in.EntityDescription)
		}
		line("%s", "A waist-up portrait of this fictional character, facing the "+
			"viewer, in a setting that suits them. Invent a plausible "+
			"appearance from the description — this is an imagined fictional "+
			"person, not a real individual, and must not resemble any real "+
			"person or celebrity.")
		if in.Kind == AltLook {
			line("%s", "This is an alternative interpretation: keep the same character, "+
				"wardrobe register and mood, but vary the pose, angle and "+
				"lighting from a straightforward front-facing portrait.")
		}
	case PlaceArt:
		name := in.EntityName
		if name == "" {
			name = "an unnamed location"
		}
		line("Place: %s", name)
		if in.EntityRole != "" {
			line("Its role in the story: %s", in.EntityRole)
		}
		if in.EntityDescription != "" {
			line("What is known about it so far: %s", in.EntityDescription)
		}
		line("%s", "An establishing view of this location with no people in frame.")
	}

	b.WriteString("\n")
	line("%s", styleDirection(in.Style))
	b.WriteString("\n")
	line("%s", referenceDirection)
	b.WriteString("\n")
	line("%s", constraints)
	line("Composition: %s aspect ratio.", in.Kind.AspectRatio())
	return strings.TrimSpace(b.String())
}

// CacheKey hashes prompt + style + the WHOLE reference set + model + prompt
// version. Adding a series sibling changes the key, so art regenerates with
// the richer reference set instead of serving stale-styled images.
func CacheKey(prompt, artStyle string, referenceIDs []string, model string) string {
	if referenceIDs == nil {
		referenceIDs = []string{}
	}
	payload, _ := json.Marshal(struct {
		P string   `json:"p"`
		S string   `json:"s"`
		R []string `json:"r"`
		M string   `json:"m"`
		V int      `json:"v"`
	}{prompt, artStyle, referenceIDs, model, PromptVersion})
	sum := sha256.Sum256(payload)
	return hex.EncodeToString(sum[:])
}
