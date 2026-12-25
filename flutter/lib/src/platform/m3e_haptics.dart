import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../theme/m3e_tokens.g.dart';

/// Strength of a kit haptic, matching the KMP kit's `M3EHapticStyle`.
///
/// On Android each is a `VibrationEffect.Composition` primitive at a set
/// scale where the vibrator has it; elsewhere, the matching [HapticFeedback]
/// call. [M3EHaptics] describes the fallbacks.
enum M3EHapticStyle {
  /// A selection change: a low tick at 0.45 on Android, else
  /// [HapticFeedback.selectionClick].
  selection,

  /// A light impact: a tick at 0.55 on Android, else
  /// [HapticFeedback.lightImpact].
  light,

  /// A medium impact: a click at 0.72 on Android, else
  /// [HapticFeedback.mediumImpact].
  medium,

  /// A heavy impact: a thud at 0.85 on Android, else
  /// [HapticFeedback.heavyImpact].
  heavy,
}

/// Single gateway for every haptic the kit plays, matching the KMP kit's
/// `M3EHapticFeedback` / `M3EHapticsConfig`.
///
/// On Android the kit's plugin plays them the way the KMP kit does: a
/// `VibrationEffect.Composition` primitive (low tick, tick, click or thud) at
/// a set scale, or the matching `View.performHapticFeedback` constant where
/// the vibrator lacks the primitive. Elsewhere, and if the plugin is missing,
/// Flutter's [HapticFeedback] plays them.
///
/// - [enabled] silences all kit haptics at once (wire it to a Settings switch).
/// - Haptics closer together than [minInterval] are dropped, so rapid taps or
///   a fast drag across items do not buzz continuously. The throttle is
///   app-wide here; the KMP kit keeps one per `rememberM3EHaptics()` call
///   site. Like the KMP kit's, it runs on a monotonic clock, so a change of
///   the system time cannot silence haptics.
abstract final class M3EHaptics {
  /// Global switch for kit haptics.
  static bool enabled = true;

  /// Minimum time between two haptics; later ones inside it are dropped.
  static const Duration minInterval = Duration(
    milliseconds: M3ETokens.hapticsMinIntervalMs,
  );

  /// Monotonic time source for the throttle (time since the kit first
  /// asked); tests replace it to control time.
  @visibleForTesting
  static Duration Function() clock = _elapsed;

  static final Stopwatch _stopwatch = Stopwatch()..start();
  static Duration _elapsed() => _stopwatch.elapsed;

  static Duration? _lastTrigger;

  static const MethodChannel _channel = MethodChannel('m3e_ui_kit/haptics');

  /// Plays [M3EHapticStyle.selection]; see [perform].
  static void selectionClick() => perform(M3EHapticStyle.selection);

  /// Plays [M3EHapticStyle.light]; see [perform].
  static void lightImpact() => perform(M3EHapticStyle.light);

  /// Plays [M3EHapticStyle.medium]; see [perform].
  static void mediumImpact() => perform(M3EHapticStyle.medium);

  /// Plays [M3EHapticStyle.heavy]; see [perform].
  static void heavyImpact() => perform(M3EHapticStyle.heavy);

  /// Plays [style] unless haptics are disabled or the last one was too recent.
  static void perform(M3EHapticStyle style) {
    if (!enabled) return;
    final now = clock();
    final last = _lastTrigger;
    if (last != null && now - last < minInterval) return;
    _lastTrigger = now;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      unawaited(_performNative(style));
    } else {
      _performFlutter(style);
    }
  }

  /// Plays [style] through the plugin, or through Flutter when the plugin is
  /// missing or had nothing to play it on.
  static Future<void> _performNative(M3EHapticStyle style) async {
    bool? played;
    try {
      played = await _channel.invokeMethod<bool>('perform', style.name);
    } on MissingPluginException {
      // The plugin is not registered (in tests, for example).
    } on PlatformException {
      // Fall back to Flutter below.
    }
    if (played != true) _performFlutter(style);
  }

  static void _performFlutter(M3EHapticStyle style) {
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

  /// Puts back the monotonic [clock] after a test replaced it.
  @visibleForTesting
  static void resetClock() => clock = _elapsed;
}
