package images

import "sort"

// MaxStyleReferences: the book's own cover plus its nearest series siblings
// (input-image limits; close numbers share the most art direction).
const MaxStyleReferences = 4

// OrderStyleReferences: own first, then siblings by distance of their
// series number from ownSeriesNum (ties go to the earlier book); unknown
// numbers sort last. Capped at max.
func OrderStyleReferences[T any](own T, siblings []T, ownSeriesNum *int, seriesNumOf func(T) *int, max int) []T {
	sorted := append([]T(nil), siblings...)
	const unknown = 1 << 30
	val := func(p *int) int {
		if p == nil {
			return unknown
		}
		return *p
	}
	sort.SliceStable(sorted, func(i, j int) bool {
		an, bn := seriesNumOf(sorted[i]), seriesNumOf(sorted[j])
		if ownSeriesNum == nil || an == nil || bn == nil {
			return val(an) < val(bn)
		}
		da, db := absInt(*an-*ownSeriesNum), absInt(*bn-*ownSeriesNum)
		if da != db {
			return da < db
		}
		return *an < *bn
	})
	out := append([]T{own}, sorted...)
	if len(out) > max {
		out = out[:max]
	}
	return out
}

func absInt(n int) int {
	if n < 0 {
		return -n
	}
	return n
}
