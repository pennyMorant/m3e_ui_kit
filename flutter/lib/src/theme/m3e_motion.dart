import 'package:material_ui/material_ui.dart';

import 'm3e_tokens.g.dart';

/// Easing curves with the exact control points of Jetpack Compose's
/// `androidx.compose.animation.core` constants, which the KMP kit uses.
///
/// Flutter's [Curves.easeOutCubic] and [Curves.easeInCubic] share these names
/// but use different control points, so the same duration would feel
/// different on the two kits. Use these instead.
abstract final class M3EEasing {
  /// Compose `EaseOutCubic`: `CubicBezierEasing(0.33f, 1f, 0.68f, 1f)`.
  static const Curve easeOutCubic = M3ETokens.easingEaseOutCubic;

  /// Compose `EaseInCubic`: `CubicBezierEasing(0.32f, 0f, 0.67f, 0f)`.
  static const Curve easeInCubic = M3ETokens.easingEaseInCubic;
}
