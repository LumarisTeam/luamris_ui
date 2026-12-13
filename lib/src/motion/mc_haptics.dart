import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Unified four-tier Cupertino-style haptic feedback helper.
///
/// Mirrors the iOS HIG haptic hierarchy used across Flutter's Cupertino
/// widgets:
/// - [selection]: wheel ticks, detent snaps, menu/action slide-over selection.
/// - [light]: switch toggles, subtle long-press confirmation.
/// - [medium]: boundary hits, destructive confirmations, pull-to-refresh.
/// - [heavy]: deep press / context menu popups.
///
/// Calls are automatically gated to mobile touch platforms (iOS / Android) and
/// silently skipped on web/desktop or when [enabled] is `false`.
abstract final class McHaptics {
  McHaptics._();

  /// Global toggle allowing apps or tests to disable haptic output.
  static bool enabled = true;

  static bool get _shouldTrigger {
    if (!enabled || kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android;
  }

  /// Lightest tick — discrete selection changes (detents, menu items, ticks).
  static Future<void> selection() async {
    if (!_shouldTrigger) return;
    await HapticFeedback.selectionClick();
  }

  /// Soft tap — toggles, subtle press/long-press acknowledgements.
  static Future<void> light() async {
    if (!_shouldTrigger) return;
    await HapticFeedback.lightImpact();
  }

  /// Clear impact — limits, destructive actions, drag thresholds.
  static Future<void> medium() async {
    if (!_shouldTrigger) return;
    await HapticFeedback.mediumImpact();
  }

  /// Strong impact — context menu / deep preview triggers.
  static Future<void> heavy() async {
    if (!_shouldTrigger) return;
    await HapticFeedback.heavyImpact();
  }
}
