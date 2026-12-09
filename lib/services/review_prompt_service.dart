import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Asks for a store rating after a new shot is logged. Never before the third
/// logged shot, at most three times, sixty days apart. The store throttles
/// further on its own. (Ported from FastTrack 1.3.2, where it followed fasts.)
class ReviewPromptService {
  static const _completedKey = 'review_logged_shots';
  static const _askCountKey = 'review_ask_count';
  static const _askedAtKey = 'review_asked_at_ms';
  static const _minCompleted = 3;
  static const _maxAsks = 3;
  static const _gap = Duration(days: 60);

  static bool shouldAsk({
    required int loggedShots,
    required int askCount,
    required DateTime? lastAskedAt,
    required DateTime now,
  }) {
    if (loggedShots < _minCompleted || askCount >= _maxAsks) return false;
    return lastAskedAt == null || now.difference(lastAskedAt) >= _gap;
  }

  static Future<void> onShotLogged() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final completed = (prefs.getInt(_completedKey) ?? 0) + 1;
      await prefs.setInt(_completedKey, completed);
      final askedMs = prefs.getInt(_askedAtKey);
      final askCount = prefs.getInt(_askCountKey) ?? 0;
      final now = DateTime.now();
      if (!shouldAsk(
        loggedShots: completed,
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
