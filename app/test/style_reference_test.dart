import 'package:audiobook_companion/features/ai/style_reference.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('orderStyleReferences', () {
    test('own cover leads, siblings sorted by series proximity', () {
      final out = orderStyleReferences<(String, int?)>(
        own: ('own', 3),
        siblings: [('b5', 5), ('b1', 1), ('b4', 4), ('b2', 2)],
        ownSeriesNum: 3,
        seriesNumOf: (e) => e.$2,
      );
      // Distance from 3: b4/b2 (1 away, earlier wins tie), b1/b5 (2 away).
      // Capped at 4 total.
      expect(out.map((e) => e.$1), ['own', 'b2', 'b4', 'b1']);
    });

    test('unknown numbers sort last; cap respected', () {
      final out = orderStyleReferences<(String, int?)>(
        own: ('own', 1),
        siblings: [('x', null), ('b2', 2)],
        ownSeriesNum: 1,
        seriesNumOf: (e) => e.$2,
        max: 2,
      );
      expect(out.map((e) => e.$1), ['own', 'b2']);
    });

    test('no series numbers at all keeps stable numeric-null order', () {
      final out = orderStyleReferences<(String, int?)>(
        own: ('own', null),
        siblings: [('a', null), ('b', null)],
        ownSeriesNum: null,
        seriesNumOf: (e) => e.$2,
      );
      expect(out.first.$1, 'own');
      expect(out, hasLength(3));
    });
  });
}
