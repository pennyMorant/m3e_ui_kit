/*
 * Copyright 2022 Google LLC
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Modified for m3e_ui_kit: translated to Dart from the kit's vendored Kotlin
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/dynamiccolor/DynamicColor.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

import '../contrast/contrast.dart';
import '../hct/hct.dart';
import '../palettes/tonal_palette.dart';
import '../utils/kotlin_math.dart';
import 'color_spec.dart';
import 'color_specs.dart';
import 'contrast_curve.dart';
import 'dynamic_scheme.dart';
import 'tone_delta_pair.dart';

/// A color that adjusts itself based on UI state, represented by DynamicScheme.
///
/// This color automatically adjusts to accommodate a desired contrast level, or other adjustments
/// such as differing in light mode versus dark mode, or what the theme is, or what the color that
/// produced the theme is, etc.
///
/// Colors without backgrounds do not change tone when contrast changes. Colors with backgrounds
/// become closer to their background as contrast lowers, and further when contrast increases.
///
/// For example, the default behavior of adjust tone at max contrast to be at a 7.0 ratio with its
/// background is principled and matches accessibility guidance. That does not mean it's the desired
/// approach for _every_ design system, and every color pairing, always, in every case.
///
/// Ultimately, each component necessary for calculating a color, adjusting it for a desired contrast
/// level, and ensuring it has a certain lightness/tone difference from another color, is provided by
/// a function that takes a DynamicScheme and returns a value. This ensures ultimate flexibility, any
/// desired behavior of a color for any design system, but is usually unnecessary.
///
/// [name] The name of the dynamic color.
/// [palette] Function that provides a TonalPalette given DynamicScheme. A TonalPalette is
///   defined by a hue and chroma, so this replaces the need to specify hue/chroma. By providing a
///   tonal palette, when contrast adjustments are made, intended chroma can be preserved.
/// [isBackground] Whether this dynamic color is a background, with some other color as the
///   foreground.
/// [chromaMultiplier] Function that provides a chroma multiplier, given a DynamicScheme.
/// [background] Function that provides a background color, given a DynamicScheme.
/// [tone] Function that provides a tone, given a DynamicScheme.
/// [secondBackground] Function that provides a second background color, given a DynamicScheme.
/// [contrastCurve] Function that provides a contrast curve, given a DynamicScheme.
/// [toneDeltaPair] Function that provides a tone delta pair, given a DynamicScheme.
/// [opacity] Function that provides an opacity percentage, given a DynamicScheme.
class DynamicColor {
  /// [tone] defaults, as in Kotlin, to `getInitialToneFromBackground(background)`.
  DynamicColor(
    this.name,
    this.palette, {
    this.isBackground = false,
    this.chromaMultiplier,
    this.background,
    double Function(DynamicScheme)? tone,
    this.secondBackground,
    this.contrastCurve,
    this.toneDeltaPair,
    this.opacity,
  }) : tone = tone ?? getInitialToneFromBackground(background) {
    if (background == null && secondBackground != null) {
      throw ArgumentError(
        'Color $name has secondBackground defined, but background is not defined.',
      );
    }
    if (background == null && contrastCurve != null) {
      throw ArgumentError(
        'Color $name has contrastCurve defined, but background is not defined.',
      );
    }
    if (background != null && contrastCurve == null) {
      throw ArgumentError(
        'Color $name has background defined, but contrastCurve is not defined.',
      );
    }
  }

  final String name;
  final TonalPalette Function(DynamicScheme) palette;
  final bool isBackground;
  final double Function(DynamicScheme)? chromaMultiplier;
  final DynamicColor? Function(DynamicScheme)? background;
  final double Function(DynamicScheme) tone;
  final DynamicColor? Function(DynamicScheme)? secondBackground;
  final ContrastCurve? Function(DynamicScheme)? contrastCurve;
  final ToneDeltaPair? Function(DynamicScheme)? toneDeltaPair;
  final double? Function(DynamicScheme)? opacity;

  final Map<DynamicScheme, Hct> _hctCache = <DynamicScheme, Hct>{};

  /// Returns an ARGB integer (i.e. a hex code).
  ///
  /// [scheme] Defines the conditions of the user interface, for example, whether or not it is
  ///   dark mode or light mode, and what the desired contrast level is.
  int getArgb(DynamicScheme scheme) {
    final argb = getHct(scheme).toInt();
    final opacityPercentage = opacity?.call(scheme);
    if (opacityPercentage == null) {
      return argb;
    } else {
      final alpha = kotlinRoundToInt(opacityPercentage * 255).clamp(0, 255);
      return ((argb & 0x00ffffff) | (alpha << 24)) & 0xFFFFFFFF;
    }
  }

  /// Returns an HCT object.
  ///
  /// [scheme] Defines the conditions of the user interface, for example, whether or not it is
  ///   dark mode or light mode, and what the desired contrast level is.
  Hct getHct(DynamicScheme scheme) {
    final cachedAnswer = _hctCache[scheme];
    if (cachedAnswer != null) {
      return cachedAnswer;
    }
    final answer = ColorSpecs.get(scheme.specVersion).getHct(scheme, this);
    // NOMUTANTS--trivial test with onerous dependency injection requirement.
    if (_hctCache.length > 4) {
      _hctCache.clear();
    }
    // NOMUTANTS--trivial test with onerous dependency injection requirement.
    _hctCache[scheme] = answer;
    return answer;
  }

  /// Returns the tone in HCT, ranging from 0 to 100, of the resolved color given scheme.
  double getTone(DynamicScheme scheme) {
    return ColorSpecs.get(scheme.specVersion).getTone(scheme, this);
  }

  /// Kotlin data class `copy`: a parameter left out (or null) keeps this color's value.
  DynamicColor copyWith({
    String? name,
    TonalPalette Function(DynamicScheme)? palette,
    bool? isBackground,
    double Function(DynamicScheme)? chromaMultiplier,
    DynamicColor? Function(DynamicScheme)? background,
    double Function(DynamicScheme)? tone,
    DynamicColor? Function(DynamicScheme)? secondBackground,
    ContrastCurve? Function(DynamicScheme)? contrastCurve,
    ToneDeltaPair? Function(DynamicScheme)? toneDeltaPair,
    double? Function(DynamicScheme)? opacity,
  }) {
    return DynamicColor(
      name ?? this.name,
      palette ?? this.palette,
      isBackground: isBackground ?? this.isBackground,
      chromaMultiplier: chromaMultiplier ?? this.chromaMultiplier,
      background: background ?? this.background,
      tone: tone ?? this.tone,
      secondBackground: secondBackground ?? this.secondBackground,
      contrastCurve: contrastCurve ?? this.contrastCurve,
      toneDeltaPair: toneDeltaPair ?? this.toneDeltaPair,
      opacity: opacity ?? this.opacity,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DynamicColor &&
        name == other.name &&
        palette == other.palette &&
        isBackground == other.isBackground &&
        chromaMultiplier == other.chromaMultiplier &&
        background == other.background &&
        tone == other.tone &&
        secondBackground == other.secondBackground &&
        contrastCurve == other.contrastCurve &&
        toneDeltaPair == other.toneDeltaPair &&
        opacity == other.opacity;
  }

  @override
  int get hashCode => Object.hash(
    name,
    palette,
    isBackground,
    chromaMultiplier,
    background,
    tone,
    secondBackground,
    contrastCurve,
    toneDeltaPair,
    opacity,
  );

  @override
  String toString() =>
      'DynamicColor(name=$name, palette=$palette, isBackground=$isBackground, '
      'chromaMultiplier=$chromaMultiplier, background=$background, tone=$tone, '
      'secondBackground=$secondBackground, contrastCurve=$contrastCurve, '
      'toneDeltaPair=$toneDeltaPair, opacity=$opacity)';

  /// Create a DynamicColor from a hex code.
  ///
  /// Result has no background; thus no support for increasing/decreasing contrast for a11y.
  ///
  /// [name] The name of the dynamic color.
  /// [argb] The source color from which to extract the hue and chroma.
  static DynamicColor fromArgb(String name, int argb) {
    final hct = Hct.fromInt(argb);
    final palette = TonalPalette.fromInt(argb);
    return DynamicColor(name, (_) => palette, tone: (_) => hct.tone);
  }

  /// Given a background tone, find a foreground tone, while ensuring they reach a contrast ratio
  /// that is as close to ratio as possible.
  static double foregroundTone(double bgTone, double ratio) {
    final lighterTone = Contrast.lighterUnsafe(bgTone, ratio);
    final darkerTone = Contrast.darkerUnsafe(bgTone, ratio);
    final lighterRatio = Contrast.ratioOfTones(lighterTone, bgTone);
    final darkerRatio = Contrast.ratioOfTones(darkerTone, bgTone);
    final preferLighter = tonePrefersLightForeground(bgTone);
    if (preferLighter) {
      // "Neglible difference" handles an edge case where the initial contrast ratio is high
      // (ex. 13.0), and the ratio passed to the function is that high ratio, and both the lighter
      // and darker ratio fails to pass that ratio.
      //
      // This was observed with Tonal Spot's On Primary Container turning black momentarily
      // between
      // high and max contrast in light mode. PC's standard tone was T90, OPC's was T10, it was
      // light mode, and the contrast level was 0.6568521221032331.
      final negligibleDifference =
          (lighterRatio - darkerRatio).abs() < 0.1 &&
          lighterRatio < ratio &&
          darkerRatio < ratio;
      return (lighterRatio >= ratio ||
              lighterRatio >= darkerRatio ||
              negligibleDifference)
          ? lighterTone
          : darkerTone;
    } else {
      return (darkerRatio >= ratio || darkerRatio >= lighterRatio)
          ? darkerTone
          : lighterTone;
    }
  }

  /// Adjust a tone down such that white has 4.5 contrast, if the tone is reasonably close to
  /// supporting it.
  static double enableLightForeground(double tone) {
    if (tonePrefersLightForeground(tone) && !toneAllowsLightForeground(tone)) {
      return 49.0;
    } else {
      return tone;
    }
  }

  /// People prefer white foregrounds on ~T60-70. Observed over time, and also by Andrew Somers
  /// during research for APCA.
  ///
  /// T60 used as to create the smallest discontinuity possible when skipping down to T49 in order
  /// to ensure light foregrounds.
  ///
  /// Since `tertiaryContainer` in dark monochrome scheme requires a tone of 60, it should not be
  /// adjusted. Therefore, 60 is excluded here.
  static bool tonePrefersLightForeground(double tone) {
    return kotlinRoundToInt(tone) < 60;
  }

  /// Tones less than ~T50 always permit white at 4.5 contrast.
  static bool toneAllowsLightForeground(double tone) {
    return kotlinRoundToInt(tone) <= 49;
  }

  static double Function(DynamicScheme) getInitialToneFromBackground(
    DynamicColor? Function(DynamicScheme)? background,
  ) {
    if (background == null) {
      return (_) => 50.0;
    }
    return (scheme) => background(scheme)?.getTone(scheme) ?? 50.0;
  }
}

/// Kotlin extension functions on [DynamicColor] from DynamicColor.kt.
extension DynamicColorExt on DynamicColor {
  DynamicColor extendSpecVersion(
    SpecVersion specVersion,
    DynamicColor extendedColor,
  ) {
    _validateExtendedColor(specVersion, extendedColor);
    return copyWith(
      palette: (scheme) {
        return (scheme.specVersion.index >= specVersion.index
            ? extendedColor.palette
            : palette)(scheme);
      },
      tone: (scheme) {
        return (scheme.specVersion.index >= specVersion.index
            ? extendedColor.tone
            : tone)(scheme);
      },
      chromaMultiplier: (scheme) {
        return (scheme.specVersion.index >= specVersion.index
                    ? extendedColor.chromaMultiplier
                    : chromaMultiplier)
                ?.call(scheme) ??
            1.0;
      },
      background: (scheme) {
        return (scheme.specVersion.index >= specVersion.index
                ? extendedColor.background
                : background)
            ?.call(scheme);
      },
      secondBackground: (scheme) {
        return (scheme.specVersion.index >= specVersion.index
                ? extendedColor.secondBackground
                : secondBackground)
            ?.call(scheme);
      },
      contrastCurve: (scheme) {
        return (scheme.specVersion.index >= specVersion.index
                ? extendedColor.contrastCurve
                : contrastCurve)
            ?.call(scheme);
      },
      toneDeltaPair: (scheme) {
        return (scheme.specVersion.index >= specVersion.index
                ? extendedColor.toneDeltaPair
                : toneDeltaPair)
            ?.call(scheme);
      },
      opacity: (scheme) {
        return (scheme.specVersion.index >= specVersion.index
                ? extendedColor.opacity
                : opacity)
            ?.call(scheme);
      },
    );
  }

  void _validateExtendedColor(
    SpecVersion specVersion,
    DynamicColor extendedColor,
  ) {
    if (!(name == extendedColor.name)) {
      throw ArgumentError(
        'Attempting to extend color $name with color ${extendedColor.name} of different name for spec version ${specVersion.name}.',
      );
    }
    if (!(isBackground == extendedColor.isBackground)) {
      throw ArgumentError(
        'Attempting to extend color $name as a ${isBackground ? "background" : "foreground"} with color ${extendedColor.name} as a ${extendedColor.isBackground ? "background" : "foreground"} for spec version ${specVersion.name}.',
      );
    }
  }
}
