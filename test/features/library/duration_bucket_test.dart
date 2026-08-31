import 'package:flutter_test/flutter_test.dart';
import 'package:talia_story/features/library/domain/duration_bucket.dart';

void main() {
  group('DurationBucket.matches', () {
    test('short covers 3-5 minutes', () {
      expect(DurationBucket.short.matches(const Duration(minutes: 4)), isTrue);
      expect(DurationBucket.short.matches(const Duration(minutes: 6)), isFalse);
    });

    test('standard covers 6-8 minutes', () {
      expect(DurationBucket.standard.matches(const Duration(minutes: 7)), isTrue);
      expect(DurationBucket.standard.matches(const Duration(minutes: 5)), isFalse);
      expect(DurationBucket.standard.matches(const Duration(minutes: 9)), isFalse);
    });

    test('long covers 9+ minutes', () {
      expect(DurationBucket.long.matches(const Duration(minutes: 12)), isTrue);
      expect(DurationBucket.long.matches(const Duration(minutes: 8)), isFalse);
    });
  });
}
