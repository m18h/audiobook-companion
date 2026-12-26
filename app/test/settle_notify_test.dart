import 'package:audiobook_companion/features/pipeline/application/pipeline_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('shouldNotifySettle', () {
    test('notifies on active → terminal transitions', () {
      expect(shouldNotifySettle('processing', 'ready'), isTrue);
      expect(shouldNotifySettle('processing', 'failed'), isTrue);
      expect(shouldNotifySettle('queued', 'ready'), isTrue);
      expect(shouldNotifySettle(null, 'ready'), isTrue);
    });

    test('stays quiet on repeated settles', () {
      expect(shouldNotifySettle('ready', 'ready'), isFalse);
      expect(shouldNotifySettle('failed', 'failed'), isFalse);
      expect(shouldNotifySettle('failed', 'ready'), isFalse);
      expect(shouldNotifySettle('ready', 'failed'), isFalse);
    });

    test('never notifies into a non-terminal status', () {
      expect(shouldNotifySettle('queued', 'processing'), isFalse);
      expect(shouldNotifySettle(null, 'processing'), isFalse);
    });
  });
}
