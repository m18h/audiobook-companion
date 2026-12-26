import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:audiobook_companion/app/app.dart';

void main() {
  testWidgets('boots to the connect screen when not signed in',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AudiobookCompanionApp()));
    await tester.pumpAndSettle();

    expect(find.text('Connect server'), findsOneWidget);
    expect(find.text('See the story you’re hearing.'), findsOneWidget);
  });
}
