import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:wrattel/core/cache/shared_pref.dart';
import 'package:wrattel/core/cache/shared_pref_keys.dart';

/// Helper class to manage in-app review prompts cleanly and respectfully
/// without spamming users.
class AppReviewHelper {
  AppReviewHelper._();

  /// Apple App Store ID for Wartil (ورتّل)
  static const String _appStoreId = '6833256285';

  /// Minimum completed sessions before prompting automatically
  static const int _minSessionsBeforePrompt = 2;

  /// Minimum positive teacher rating that can trigger a review prompt immediately
  static const int _minPositiveTeacherRating = 4;

  /// Minimum days between review prompts
  static const int _cooldownDays = 30;

  /// Maximum times we attempt to show the prompt automatically
  static const int _maxPromptAttempts = 3;

  static final InAppReview _inAppReview = InAppReview.instance;

  /// Increment the completed sessions counter (call when a live session/call succeeds).
  static Future<int> recordCompletedSession() async {
    final current = _getInt(SharedPrefKeys.reviewCompletedSessionsCount);
    final updated = current + 1;
    await SharedPrefHelper.saveData(
      key: SharedPrefKeys.reviewCompletedSessionsCount,
      value: updated,
    );
    debugPrint('⭐ [AppReview] Completed sessions: $updated');
    return updated;
  }

  /// Checks eligibility and triggers the native OS review sheet if allowed.
  ///
  /// Pass [teacherRating] when calling right after the student rates a teacher.
  /// Pass [ignoreSessionCount] = true if you want to trigger strictly on a
  /// milestone event.
  static Future<void> maybeRequestReview({
    int? teacherRating,
    bool ignoreSessionCount = false,
  }) async {
    try {
      final promptCount = _getInt(SharedPrefKeys.reviewPromptCount);
      if (promptCount >= _maxPromptAttempts) {
        debugPrint('⭐ [AppReview] Skipped: max attempts ($promptCount) reached');
        return;
      }

      final lastPromptMs = _getInt(SharedPrefKeys.reviewLastPromptTimestamp);
      if (lastPromptMs > 0) {
        final lastPrompt = DateTime.fromMillisecondsSinceEpoch(lastPromptMs);
        final daysSinceLast = DateTime.now().difference(lastPrompt).inDays;
        if (daysSinceLast < _cooldownDays) {
          debugPrint(
            '⭐ [AppReview] Skipped: cooldown active ($daysSinceLast/$_cooldownDays days)',
          );
          return;
        }
      }

      final completedSessions =
          _getInt(SharedPrefKeys.reviewCompletedSessionsCount);
      final isPositiveRating = teacherRating != null &&
          teacherRating >= _minPositiveTeacherRating;

      if (!ignoreSessionCount &&
          !isPositiveRating &&
          completedSessions < _minSessionsBeforePrompt) {
        debugPrint(
          '⭐ [AppReview] Skipped: not enough sessions ($completedSessions/$_minSessionsBeforePrompt)',
        );
        return;
      }

      final isAvailable = await _inAppReview.isAvailable();
      if (!isAvailable) {
        debugPrint('⭐ [AppReview] Native review dialog is not available');
        return;
      }

      // Save state before requesting so rapid calls cannot double-trigger
      await SharedPrefHelper.saveData(
        key: SharedPrefKeys.reviewLastPromptTimestamp,
        value: DateTime.now().millisecondsSinceEpoch,
      );
      await SharedPrefHelper.saveData(
        key: SharedPrefKeys.reviewPromptCount,
        value: promptCount + 1,
      );

      // Small delay so any preceding dialog/snackbar settles smoothly
      await Future.delayed(const Duration(milliseconds: 500));
      await _inAppReview.requestReview();
      debugPrint('⭐ [AppReview] Requested native review dialog');
    } catch (e) {
      debugPrint('⚠️ [AppReview] Error requesting review: $e');
    }
  }

  /// Opens the app's store listing directly (ideal for "قيّم التطبيق" button in Settings).
  static Future<void> openStoreListing() async {
    try {
      await _inAppReview.openStoreListing(appStoreId: _appStoreId);
    } catch (e) {
      debugPrint('⚠️ [AppReview] Error opening store listing: $e');
    }
  }

  static int _getInt(String key) {
    final value = SharedPrefHelper.getData(key: key);
    if (value is int) return value;
    return 0;
  }
}
