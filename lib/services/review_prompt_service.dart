import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Asks for a store rating after a fast reaches its target, when the user
/// closes the celebration. Never before the third successful fast, at most
/// three times, sixty days apart. The store throttles further on its own.
class ReviewPromptService {
  static const _completedKey = 'review_completed_fasts';
  static const _askCountKey = 'review_ask_count';
  static const _askedAtKey = 'review_asked_at_ms';
  static const _minCompleted = 3;
  static const _maxAsks = 3;
  static const _gap = Duration(days: 60);

  static bool shouldAsk({
    required int completedFasts,
    required int askCount,
    required DateTime? lastAskedAt,
    required DateTime now,
  }) {
    if (completedFasts < _minCompleted || askCount >= _maxAsks) return false;
    return lastAskedAt == null || now.difference(lastAskedAt) >= _gap;
  }

  static Future<void> onTargetReached() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final completed = (prefs.getInt(_completedKey) ?? 0) + 1;
      await prefs.setInt(_completedKey, completed);
      final askedMs = prefs.getInt(_askedAtKey);
      final askCount = prefs.getInt(_askCountKey) ?? 0;
      final now = DateTime.now();
      if (!shouldAsk(
        completedFasts: completed,
        askCount: askCount,
        lastAskedAt:
            askedMs == null ? null : DateTime.fromMillisecondsSinceEpoch(askedMs),
        now: now,
      )) {
        return;
      }
      final review = InAppReview.instance;
      if (!await review.isAvailable()) return;
      await prefs.setInt(_askCountKey, askCount + 1);
      await prefs.setInt(_askedAtKey, now.millisecondsSinceEpoch);
      await review.requestReview();
    } catch (_) {
      // A missing store or a failed prompt must never affect the app.
    }
  }
}
