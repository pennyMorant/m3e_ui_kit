import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Strength of a kit haptic, matching the KMP kit's `M3EHapticStyle`.
enum M3EHapticStyle { selection, light, medium, heavy }

/// Single gateway for every haptic the kit plays, matching the KMP kit's
/// `M3EHapticFeedback` / `M3EHapticsConfig`.
///
/// - [enabled] silences all kit haptics at once (wire it to a Settings switch).
/// - Haptics closer together than [minInterval] are dropped, so rapid taps or
///   a fast drag across items do not buzz continuously.
abstract final class M3EHaptics {
  /// Global switch for kit haptics.
  static bool enabled = true;

  /// Minimum time between two haptics; later ones inside it are dropped.
  static const Duration minInterval = Duration(milliseconds: 55);

  /// Time source for the throttle; tests replace it to control time.
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  static DateTime? _lastTrigger;

  static void selectionClick() => perform(M3EHapticStyle.selection);
  static void lightImpact() => perform(M3EHapticStyle.light);
  static void mediumImpact() => perform(M3EHapticStyle.medium);
  static void heavyImpact() => perform(M3EHapticStyle.heavy);

  /// Plays [style] unless haptics are disabled or the last one was too recent.
  static void perform(M3EHapticStyle style) {
    if (!enabled) return;
    final now = clock();
    final last = _lastTrigger;
    if (last != null && now.difference(last) < minInterval) return;
    _lastTrigger = now;
    switch (style) {
      case M3EHapticStyle.selection:
        HapticFeedback.selectionClick();
      case M3EHapticStyle.light:
        HapticFeedback.lightImpact();
      case M3EHapticStyle.medium:
        HapticFeedback.mediumImpact();
      case M3EHapticStyle.heavy:
        HapticFeedback.heavyImpact();
    }
  }

  /// Forgets the last haptic so the next one always plays; for tests.
  @visibleForTesting
  static void resetThrottle() => _lastTrigger = null;
}
