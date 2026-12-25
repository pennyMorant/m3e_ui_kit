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

/// Whether the platform asks for reduced motion: Android's "Remove
/// animations" ([MediaQueryData.disableAnimations]) or iOS's Reduce Motion
/// ([MediaQueryData.reduceMotion], which does not set the other flag). The
/// KMP kit's `rememberReducedMotionEnabled()` reads the same two settings.
///
/// The kit's animations jump to their end state when this is true.
bool m3eReducedMotionOf(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ||
    MediaQuery.reduceMotionOf(context);
