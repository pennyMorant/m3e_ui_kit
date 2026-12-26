import 'dart:math' as math;

import 'package:flutter/foundation.dart' show clampDouble;
import 'package:material_ui/material_ui.dart';

import 'm3e_theme.dart';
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

/// The springs that the kit's widgets animate with: Material's spring
/// tokens, in two schemes, as Compose's `MotionScheme`
/// (`MaterialTheme.motionScheme`), which the KMP kit's components read.
///
/// [M3ETheme.build] puts [expressive] in the theme, or the scheme it is
/// given; [M3EMotionScheme.of] reads it. The kit's own widgets and its ports
/// of Compose's components take their springs from it, so a theme with
/// [standard] calms them all, as `MaterialTheme(motionScheme =
/// MotionScheme.standard())` does in Compose.
///
/// Spatial springs move things, resize them, turn them and change their
/// corners; the expressive scheme's overshoot a little. Effects springs
/// change colour, opacity and figures, and never overshoot. The fast ones
/// suit small parts and presses, the slow ones large surfaces. The values
/// are material_ui's [Springs].
@immutable
class M3EMotionScheme extends ThemeExtension<M3EMotionScheme> {
  /// Creates a motion scheme from six springs.
  const M3EMotionScheme({
    required this.fastSpatial,
    required this.defaultSpatial,
    required this.slowSpatial,
    required this.fastEffects,
    required this.defaultEffects,
    required this.slowEffects,
  });

  /// Material's expressive scheme, Compose's `MotionScheme.expressive()`:
  /// spatial springs that overshoot and settle, for the kit's default
  /// feel.
  static const M3EMotionScheme expressive = M3EMotionScheme(
    fastSpatial: Springs.expressiveFastSpatial,
    defaultSpatial: Springs.expressiveDefaultSpatial,
    slowSpatial: Springs.expressiveSlowSpatial,
    fastEffects: Springs.expressiveFastEffects,
    defaultEffects: Springs.expressiveDefaultEffects,
    slowEffects: Springs.expressiveSlowEffects,
  );

  /// Material's standard scheme, Compose's `MotionScheme.standard()`:
  /// spatial springs that ease into place with almost no overshoot.
  static const M3EMotionScheme standard = M3EMotionScheme(
    fastSpatial: Springs.standardFastSpatial,
    defaultSpatial: Springs.standardDefaultSpatial,
    slowSpatial: Springs.standardSlowSpatial,
    fastEffects: Springs.standardFastEffects,
    defaultEffects: Springs.standardDefaultEffects,
    slowEffects: Springs.standardSlowEffects,
  );

  /// The scheme in [context]'s theme, or [expressive] when the theme has
  /// none.
  static M3EMotionScheme of(BuildContext context) =>
      Theme.of(context).extension<M3EMotionScheme>() ?? expressive;

  /// The spatial spring for small parts and presses.
  final SpringDescription fastSpatial;

  /// The spatial spring for most movement.
  final SpringDescription defaultSpatial;

  /// The spatial spring for large surfaces.
  final SpringDescription slowSpatial;

  /// The effects spring for small parts.
  final SpringDescription fastEffects;

  /// The effects spring for most changes of colour and opacity.
  final SpringDescription defaultEffects;

  /// The effects spring for large surfaces.
  final SpringDescription slowEffects;

  @override
  M3EMotionScheme copyWith({
    SpringDescription? fastSpatial,
    SpringDescription? defaultSpatial,
    SpringDescription? slowSpatial,
    SpringDescription? fastEffects,
    SpringDescription? defaultEffects,
    SpringDescription? slowEffects,
  }) => M3EMotionScheme(
    fastSpatial: fastSpatial ?? this.fastSpatial,
    defaultSpatial: defaultSpatial ?? this.defaultSpatial,
    slowSpatial: slowSpatial ?? this.slowSpatial,
    fastEffects: fastEffects ?? this.fastEffects,
    defaultEffects: defaultEffects ?? this.defaultEffects,
    slowEffects: slowEffects ?? this.slowEffects,
  );

  /// Springs do not blend: a theme animating between two schemes takes
  /// the other one halfway.
  @override
  M3EMotionScheme lerp(M3EMotionScheme? other, double t) =>
      other == null || t < 0.5 ? this : other;

  List<SpringDescription> get _springs => [
    fastSpatial,
    defaultSpatial,
    slowSpatial,
    fastEffects,
    defaultEffects,
    slowEffects,
  ];

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! M3EMotionScheme) return false;
    final mine = _springs;
    final theirs = other._springs;
    for (var i = 0; i < mine.length; i++) {
      if (mine[i].mass != theirs[i].mass ||
          mine[i].stiffness != theirs[i].stiffness ||
          mine[i].damping != theirs[i].damping) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode =>
      Object.hashAll(_springs.expand((s) => [s.mass, s.stiffness, s.damping]));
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

/// A color tween that interpolates as Compose animates colors
/// (`animateColorAsState`, `Animatable<Color>`): in Oklab, packed back into
/// 8-bit sRGB. Flutter's [ColorTween] interpolates the sRGB components, which
/// differs midway by up to about 12/255 per channel between the kit's
/// surface roles; the kit's color animations use this one, as the KMP kit's
/// use Compose's.
class M3EColorTween extends Tween<Color?> {
  /// Creates a color tween from [begin] to [end].
  ///
  /// When either is null, it interpolates as [Color.lerp] does.
  M3EColorTween({super.begin, super.end});

  @override
  Color? lerp(double t) {
    final begin = this.begin;
    final end = this.end;
    if (begin == null || end == null) return Color.lerp(begin, end, t);
    return lerpOklab(begin, end, t);
  }

  /// Interpolates [start] to [stop] in Oklab, as Compose's
  /// `ColorVectorConverter` does: the lightness, a, b and alpha components
  /// lerp linearly and are clamped to their ranges on the way back.
  static Color lerpOklab(Color start, Color stop, double t) {
    final from = _toOklab(start);
    final to = _toOklab(stop);
    double mix(double a, double b) => a + (b - a) * t;
    return _fromOklab(
      mix(from.l, to.l),
      mix(from.a, to.a),
      mix(from.b, to.b),
      mix(start.a, stop.a),
    );
  }
}

({double l, double a, double b}) _toOklab(Color color) {
  final r = _srgbToLinear(color.r);
  final g = _srgbToLinear(color.g);
  final b = _srgbToLinear(color.b);
  final l = _cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = _cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = _cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return (
    l: 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    a: 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    b: 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  );
}

Color _fromOklab(double lightness, double a, double b, double alpha) {
  // Oklab.toXyz clamps the components to the color space's range.
  final ll = clampDouble(lightness, 0, 1);
  final aa = clampDouble(a, -0.5, 0.5);
  final bb = clampDouble(b, -0.5, 0.5);
  final l1 = ll + 0.3963377774 * aa + 0.2158037573 * bb;
  final m1 = ll - 0.1055613458 * aa - 0.0638541728 * bb;
  final s1 = ll - 0.0894841775 * aa - 1.2914855480 * bb;
  final l = l1 * l1 * l1;
  final m = m1 * m1 * m1;
  final s = s1 * s1 * s1;
  // Converting back to sRGB packs the channels into 8 bits, as Compose's
  // sRGB colors are.
  int channel(double value) => (value * 255 + 0.5).floor();
  return Color.fromARGB(
    channel(clampDouble(alpha, 0, 1)),
    channel(
      _linearToSrgb(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
    ),
    channel(
      _linearToSrgb(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
    ),
    channel(
      _linearToSrgb(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s),
    ),
  );
}

double _srgbToLinear(double c) =>
    c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _linearToSrgb(double c) => clampDouble(
  c <= 0.0031308 ? c * 12.92 : 1.055 * math.pow(c, 1 / 2.4) - 0.055,
  0,
  1,
);

double _cbrt(double x) =>
    x < 0 ? -math.pow(-x, 1 / 3).toDouble() : math.pow(x, 1 / 3).toDouble();
