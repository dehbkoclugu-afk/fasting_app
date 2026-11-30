import 'package:fasting_app/services/review_prompt_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 1);
  bool ask(int done, int asks, DateTime? last) => ReviewPromptService.shouldAsk(
        completedFasts: done, askCount: asks, lastAskedAt: last, now: now);

  test('waits for the third successful fast', () {
    expect(ask(2, 0, null), isFalse);
    expect(ask(3, 0, null), isTrue);
  });
  test('asks at most three times, sixty days apart', () {
    expect(ask(5, 1, now.subtract(const Duration(days: 59))), isFalse);
    expect(ask(5, 1, now.subtract(const Duration(days: 60))), isTrue);
    expect(ask(9, 3, now.subtract(const Duration(days: 400))), isFalse);
  });
}
