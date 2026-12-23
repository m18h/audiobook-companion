package images

import (
	"reflect"
	"strings"
	"testing"
)

func TestChapterPromptCarriesOnlyThatChapter(t *testing.T) {
	p := BuildPrompt(PromptInput{
		Kind: ChapterArt, Style: StyleStorybook, BookTitle: "The Salt Cartographer", Author: "Marisol Vane",
		ChapterNumber: 3, ChapterTitle: "The Drowned Chart", ChapterSummary: "Ines finds a map that should not exist.",
	})
	for _, want := range []string{
		`"The Salt Cartographer" by Marisol Vane`, "Chapter 3: The Drowned Chart",
		"Ines finds a map that should not exist.", "do NOT reproduce any text", "no text, lettering", "3:2 aspect ratio",
	} {
		if !strings.Contains(p, want) {
			t.Errorf("chapter prompt missing %q", want)
		}
	}
}

func TestPortraitPlaceAltLook(t *testing.T) {
	p := BuildPrompt(PromptInput{Kind: Portrait, Style: StyleInk, BookTitle: "B", EntityName: "Wren Halloway",
		EntityRole: "Lighthouse keeper", EntityDescription: "Weathered, quiet, salt-bleached coat."})
	for _, want := range []string{"Wren Halloway", "Lighthouse keeper", "must not resemble any real person", "ink and wash", "4:5 aspect ratio"} {
		if !strings.Contains(p, want) {
			t.Errorf("portrait missing %q", want)
		}
	}
	if place := BuildPrompt(PromptInput{Kind: PlaceArt, Style: StylePainterly, BookTitle: "B", EntityName: "Harbourlight"}); !strings.Contains(place, "no people in frame") {
		t.Error("place art must exclude people")
	}
	alt := BuildPrompt(PromptInput{Kind: AltLook, Style: StylePainterly, BookTitle: "B", EntityName: "Wren", VariantIndex: 1})
	if !strings.Contains(alt, "variant 2") || !strings.Contains(alt, "vary the pose") {
		t.Error("alt look must vary the pose")
	}
}

func TestPromptDegradesWithoutEmptyLabels(t *testing.T) {
	p := BuildPrompt(PromptInput{Kind: ChapterArt, Style: StyleStorybook, BookTitle: "B", ChapterNumber: 1})
	if strings.Contains(p, "What happens in this chapter:") || strings.Contains(p, `"B" by`) || !strings.Contains(p, "Chapter 1\n") {
		t.Fatalf("prompt:\n%s", p)
	}
}

func TestCacheKey(t *testing.T) {
	refs := []string{"/a", "/b"}
	base := CacheKey("draw", StyleInk, refs, "m")
	if base != CacheKey("draw", StyleInk, []string{"/a", "/b"}, "m") {
		t.Fatal("not stable")
	}
	for name, other := range map[string]string{
		"new sibling": CacheKey("draw", StyleInk, []string{"/a", "/b", "/c"}, "m"),
		"style":       CacheKey("draw", StyleStorybook, refs, "m"),
		"model":       CacheKey("draw", StyleInk, refs, "m2"),
		"prompt":      CacheKey("draw2", StyleInk, refs, "m"),
	} {
		if other == base {
			t.Errorf("key unchanged by %s", name)
		}
	}
}

type ref struct {
	id  string
	num *int
}

func refNum(r ref) *int { return r.num }

func ids(rs []ref) []string {
	var out []string
	for _, r := range rs {
		out = append(out, r.id)
	}
	return out
}

func TestOrderStyleReferences(t *testing.T) {
	got := OrderStyleReferences(ref{"own", new(3)},
		[]ref{{"b5", new(5)}, {"b1", new(1)}, {"b4", new(4)}, {"b2", new(2)}}, new(3), refNum, MaxStyleReferences)
	if want := []string{"own", "b2", "b4", "b1"}; !reflect.DeepEqual(ids(got), want) {
		t.Fatalf("proximity order %v", ids(got))
	}
	got = OrderStyleReferences(ref{"own", new(1)}, []ref{{"x", nil}, {"b2", new(2)}}, new(1), refNum, 2)
	if want := []string{"own", "b2"}; !reflect.DeepEqual(ids(got), want) {
		t.Fatalf("unknown last + cap: %v", ids(got))
	}
	got = OrderStyleReferences(ref{"own", nil}, []ref{{"a", nil}, {"b", nil}}, nil, refNum, MaxStyleReferences)
	if len(got) != 3 || got[0].id != "own" {
		t.Fatalf("no numbers: %v", ids(got))
	}
}
