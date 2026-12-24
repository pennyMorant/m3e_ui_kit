/*
 * Copyright 2025 Google LLC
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
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/dynamiccolor/DynamicScheme.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

// ignore_for_file: constant_identifier_names

import 'dart:math' as math;

import '../hct/hct.dart';
import '../palettes/tonal_palette.dart';
import '../utils/kmp_compat.dart';
import '../utils/math_utils.dart';
import 'color_spec.dart';
import 'dynamic_color.dart';
import 'material_dynamic_colors.dart';
import 'variant.dart';

/// Provides important settings for creating colors dynamically, and 6 color palettes. Requires: 1. A
/// color. (source color) 2. A theme. (Variant) 3. Whether or not its dark mode. 4. Contrast level.
/// (-1 to 1, currently contrast ratio 3.0 and 7.0)
class DynamicScheme {
  /// The Kotlin primary constructor, taking a list of source colors.
  DynamicScheme(
    this.sourceColorHctList,
    this.variant,
    this.isDark,
    this.contrastLevel,
    this.primaryPalette,
    this.secondaryPalette,
    this.tertiaryPalette,
    this.neutralPalette,
    this.neutralVariantPalette,
    this.errorPalette, {
    this.platform = DEFAULT_PLATFORM,
    SpecVersion specVersion = DEFAULT_SPEC_VERSION,
  }) : specVersion = sourceColorHctList.isNotEmpty
           ? _maybeFallbackSpecVersion(specVersion, variant, platform)
           : throw ArgumentError('sourceColorHctList cannot be empty'),
       sourceColorHct = sourceColorHctList.first,
       sourceColorArgb = sourceColorHctList.first.toInt(),
       _dynamicColors = MaterialDynamicColors();

  /// The Kotlin secondary constructor, taking a single source color.
  DynamicScheme.fromHct(
    Hct sourceColorHct,
    Variant variant,
    bool isDark,
    double contrastLevel,
    TonalPalette primaryPalette,
    TonalPalette secondaryPalette,
    TonalPalette tertiaryPalette,
    TonalPalette neutralPalette,
    TonalPalette neutralVariantPalette,
    TonalPalette errorPalette, {
    Platform platform = DEFAULT_PLATFORM,
    SpecVersion specVersion = DEFAULT_SPEC_VERSION,
  }) : this(
         [sourceColorHct],
         variant,
         isDark,
         contrastLevel,
         primaryPalette,
         secondaryPalette,
         tertiaryPalette,
         neutralPalette,
         neutralVariantPalette,
         errorPalette,
         platform: platform,
         specVersion: specVersion,
       );

  /// The source color of the scheme in HCT format.
  final List<Hct> sourceColorHctList;

  /// The variant of the scheme.
  final Variant variant;

  /// Whether or not the scheme is dark mode.
  final bool isDark;

  /// Value from -1 to 1. -1 represents minimum contrast. 0 represents standard (i.e. the design as
  /// spec'd), and 1 represents maximum contrast.
  final double contrastLevel;

  /// The platform on which this scheme is intended to be used.
  final Platform platform;

  final TonalPalette primaryPalette;
  final TonalPalette secondaryPalette;
  final TonalPalette tertiaryPalette;
  final TonalPalette neutralPalette;
  final TonalPalette neutralVariantPalette;
  final TonalPalette errorPalette;

  /// The spec version of the scheme.
  final SpecVersion specVersion;

  /// The source color of the scheme in HCT format.
  final Hct sourceColorHct;

  /// The source color of the scheme in ARGB format.
  final int sourceColorArgb;

  Hct getHct(DynamicColor dynamicColor) {
    return dynamicColor.getHct(this);
  }

  int getArgb(DynamicColor dynamicColor) {
    return dynamicColor.getArgb(this);
  }

  @override
  String toString() {
    final mode = isDark ? 'dark' : 'light';
    final platformName = platform.name.toLowerCase();
    final contrast = formatOneDecimal(contrastLevel);
    final extraColors = sourceColorHctList.length <= 1
        ? ''
        : 'sourceColorHctList=[${sourceColorHctList.map((it) => it.toString()).join(", ")}], ';
    return 'Scheme: variant=${variant.name}, mode=$mode, platform=$platformName, '
        'contrastLevel=$contrast, seed=$sourceColorHct, ${extraColors}specVersion=${specVersion.name}';
  }

  final MaterialDynamicColors _dynamicColors;

  int get primaryPaletteKeyColor =>
      getArgb(_dynamicColors.primaryPaletteKeyColor);

  int get secondaryPaletteKeyColor =>
      getArgb(_dynamicColors.secondaryPaletteKeyColor);

  int get tertiaryPaletteKeyColor =>
      getArgb(_dynamicColors.tertiaryPaletteKeyColor);

  int get neutralPaletteKeyColor =>
      getArgb(_dynamicColors.neutralPaletteKeyColor);

  int get neutralVariantPaletteKeyColor =>
      getArgb(_dynamicColors.neutralVariantPaletteKeyColor);

  int get background => getArgb(_dynamicColors.background);

  int get onBackground => getArgb(_dynamicColors.onBackground);

  int get surface => getArgb(_dynamicColors.surface);

  int get surfaceDim => getArgb(_dynamicColors.surfaceDim);

  int get surfaceBright => getArgb(_dynamicColors.surfaceBright);

  int get surfaceContainerLowest =>
      getArgb(_dynamicColors.surfaceContainerLowest);

  int get surfaceContainerLow => getArgb(_dynamicColors.surfaceContainerLow);

  int get surfaceContainer => getArgb(_dynamicColors.surfaceContainer);

  int get surfaceContainerHigh => getArgb(_dynamicColors.surfaceContainerHigh);

  int get surfaceContainerHighest =>
      getArgb(_dynamicColors.surfaceContainerHighest);

  int get onSurface => getArgb(_dynamicColors.onSurface);

  int get surfaceVariant => getArgb(_dynamicColors.surfaceVariant);

  int get onSurfaceVariant => getArgb(_dynamicColors.onSurfaceVariant);

  int get inverseSurface => getArgb(_dynamicColors.inverseSurface);

  int get inverseOnSurface => getArgb(_dynamicColors.inverseOnSurface);

  int get outline => getArgb(_dynamicColors.outline);

  int get outlineVariant => getArgb(_dynamicColors.outlineVariant);

  int get shadow => getArgb(_dynamicColors.shadow);

  int get scrim => getArgb(_dynamicColors.scrim);

  int get surfaceTint => getArgb(_dynamicColors.surfaceTint);

  int get primary => getArgb(_dynamicColors.primary);

  int get onPrimary => getArgb(_dynamicColors.onPrimary);

  int get primaryContainer => getArgb(_dynamicColors.primaryContainer);

  int get onPrimaryContainer => getArgb(_dynamicColors.onPrimaryContainer);

  int get inversePrimary => getArgb(_dynamicColors.inversePrimary);

  int get secondary => getArgb(_dynamicColors.secondary);

  int get onSecondary => getArgb(_dynamicColors.onSecondary);

  int get secondaryContainer => getArgb(_dynamicColors.secondaryContainer);

  int get onSecondaryContainer => getArgb(_dynamicColors.onSecondaryContainer);

  int get tertiary => getArgb(_dynamicColors.tertiary);

  int get onTertiary => getArgb(_dynamicColors.onTertiary);

  int get tertiaryContainer => getArgb(_dynamicColors.tertiaryContainer);

  int get onTertiaryContainer => getArgb(_dynamicColors.onTertiaryContainer);

  int get error => getArgb(_dynamicColors.error);

  int get onError => getArgb(_dynamicColors.onError);

  int get errorContainer => getArgb(_dynamicColors.errorContainer);

  int get onErrorContainer => getArgb(_dynamicColors.onErrorContainer);

  int get primaryFixed => getArgb(_dynamicColors.primaryFixed);

  int get primaryFixedDim => getArgb(_dynamicColors.primaryFixedDim);

  int get onPrimaryFixed => getArgb(_dynamicColors.onPrimaryFixed);

  int get onPrimaryFixedVariant =>
      getArgb(_dynamicColors.onPrimaryFixedVariant);

  int get secondaryFixed => getArgb(_dynamicColors.secondaryFixed);

  int get secondaryFixedDim => getArgb(_dynamicColors.secondaryFixedDim);

  int get onSecondaryFixed => getArgb(_dynamicColors.onSecondaryFixed);

  int get onSecondaryFixedVariant =>
      getArgb(_dynamicColors.onSecondaryFixedVariant);

  int get tertiaryFixed => getArgb(_dynamicColors.tertiaryFixed);

  int get tertiaryFixedDim => getArgb(_dynamicColors.tertiaryFixedDim);

  int get onTertiaryFixed => getArgb(_dynamicColors.onTertiaryFixed);

  int get onTertiaryFixedVariant =>
      getArgb(_dynamicColors.onTertiaryFixedVariant);

  static const SpecVersion DEFAULT_SPEC_VERSION = SpecVersion.SPEC_2021;
  static const Platform DEFAULT_PLATFORM = Platform.PHONE;

  /// Kotlin overloads `from(other, isDark)` and `from(other, isDark, contrastLevel)`; a
  /// [contrastLevel] left out takes `other.contrastLevel`, as the two-argument overload does.
  static DynamicScheme from(
    DynamicScheme other,
    bool isDark, [
    double? contrastLevel,
  ]) {
    return DynamicScheme(
      other.sourceColorHctList,
      other.variant,
      isDark,
      contrastLevel ?? other.contrastLevel,
      other.primaryPalette,
      other.secondaryPalette,
      other.tertiaryPalette,
      other.neutralPalette,
      other.neutralVariantPalette,
      other.errorPalette,
      platform: other.platform,
      specVersion: other.specVersion,
    );
  }

  /// Returns a new hue based on a piecewise function and input color hue.
  ///
  /// For example, for the following function:
  /// ```
  /// result = 26, if 0 <= hue < 101;
  /// result = 39, if 101 <= hue < 210;
  /// result = 28, if 210 <= hue < 360.
  /// ```
  ///
  /// call the function as:
  /// ```
  /// double[] hueBreakpoints = {0, 101, 210, 360};
  /// double[] hues = {26, 39, 28};
  /// double result = scheme.piecewise(sourceColor, hueBreakpoints, hues);
  /// ```
  ///
  /// [sourceColorHct] The input value.
  /// [hueBreakpoints] The breakpoints, in sorted order. No default lower or upper bounds are
  ///   assumed.
  /// [hues] The hues that should be applied when source color's hue is >= the same index in
  ///   hueBreakpoints array, and < the hue at the next index in hueBreakpoints array. Otherwise,
  ///   the source color's hue is returned.
  static double getPiecewiseValue(
    Hct sourceColorHct,
    List<double> hueBreakpoints,
    List<double> hues,
  ) {
    final size = math.min(hueBreakpoints.length - 1, hues.length);
    final sourceHue = sourceColorHct.hue;
    for (var i = 0; i < size; i++) {
      if (sourceHue >= hueBreakpoints[i] && sourceHue < hueBreakpoints[i + 1]) {
        return MathUtils.sanitizeDegreesDouble(hues[i]);
      }
    }
    // No condition matched, return the source value.
    return sourceHue;
  }

  /// Returns a shifted hue based on a piecewise function and input color hue.
  ///
  /// For example, for the following function:
  /// ```
  /// result = hue + 26, if 0 <= hue < 101;
  /// result = hue - 39, if 101 <= hue < 210;
  /// result = hue + 28, if 210 <= hue < 360.
  /// ```
  ///
  /// call the function as:
  /// ```
  /// double[] hueBreakpoints = {0, 101, 210, 360};
  /// double[] rotations = {26, -39, 28};
  /// double result = scheme.getRotatedHue(sourceColor, hueBreakpoints, rotations);
  /// ```
  ///
  /// [sourceColorHct] the source color of the theme, in HCT.
  /// [hueBreakpoints] The "breakpoints", i.e. the hues at which a rotation should be apply.
  ///   No default lower or upper bounds are assumed.
  /// [rotations] The rotation that should be applied when source color's hue is >= the same
  ///   index in hues array, and < the hue at the next index in hues array. Otherwise, the source
  ///   color's hue is returned.
  static double getRotatedHue(
    Hct sourceColorHct,
    List<double> hueBreakpoints,
    List<double> rotations,
  ) {
    var rotation = getPiecewiseValue(sourceColorHct, hueBreakpoints, rotations);
    if (math.min(hueBreakpoints.length - 1, rotations.length) <= 0) {
      // No condition matched, return the source hue.
      rotation = 0.0;
    }
    return MathUtils.sanitizeDegreesDouble(sourceColorHct.hue + rotation);
  }

  /// Returns the spec version to use for the given variant. If the variant is not supported by the
  /// given spec version, the fallback spec version is returned.
  static SpecVersion _maybeFallbackSpecVersion(
    SpecVersion specVersion,
    Variant variant,
    Platform platform,
  ) {
    if (variant == Variant.CMF) {
      return specVersion;
    }
    if (variant == Variant.EXPRESSIVE ||
        variant == Variant.VIBRANT ||
        variant == Variant.TONAL_SPOT ||
        variant == Variant.NEUTRAL ||
        (platform == Platform.WATCH && variant == Variant.CONTENT)) {
      return specVersion == SpecVersion.SPEC_2026
          ? SpecVersion.SPEC_2025
          : specVersion;
    }
    return SpecVersion.SPEC_2021;
  }
}

/// The platform on which this scheme is intended to be used.
enum Platform { PHONE, WATCH }
