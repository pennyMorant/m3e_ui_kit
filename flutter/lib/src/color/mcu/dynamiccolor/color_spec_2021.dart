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
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/dynamiccolor/ColorSpec2021.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

// ignore_for_file: recursive_getters

import 'dart:math' as math;

import '../contrast/contrast.dart';
import '../dislike/dislike_analyzer.dart';
import '../hct/hct.dart';
import '../palettes/tonal_palette.dart';
import '../temperature/temperature_cache.dart';
import '../utils/math_utils.dart';
import 'color_spec.dart';
import 'contrast_curve.dart';
import 'dynamic_color.dart';
import 'dynamic_scheme.dart';
import 'tone_delta_pair.dart';
import 'variant.dart';

/// [ColorSpec] implementation for the 2021 spec.
class ColorSpec2021 implements ColorSpec {
  // ////////////////////////////////////////////////////////////////
  // Main Palettes //
  // ////////////////////////////////////////////////////////////////
  @override
  DynamicColor get primaryPaletteKeyColor => DynamicColor(
    'primary_palette_key_color',
    (scheme) => scheme.primaryPalette,
    tone: (scheme) => scheme.primaryPalette.keyColor.tone,
  );

  @override
  DynamicColor get secondaryPaletteKeyColor => DynamicColor(
    'secondary_palette_key_color',
    (scheme) => scheme.secondaryPalette,
    tone: (scheme) => scheme.secondaryPalette.keyColor.tone,
  );

  @override
  DynamicColor get tertiaryPaletteKeyColor => DynamicColor(
    'tertiary_palette_key_color',
    (scheme) => scheme.tertiaryPalette,
    tone: (scheme) => scheme.tertiaryPalette.keyColor.tone,
  );

  @override
  DynamicColor get neutralPaletteKeyColor => DynamicColor(
    'neutral_palette_key_color',
    (scheme) => scheme.neutralPalette,
    tone: (scheme) => scheme.neutralPalette.keyColor.tone,
  );

  @override
  DynamicColor get neutralVariantPaletteKeyColor => DynamicColor(
    'neutral_variant_palette_key_color',
    (scheme) => scheme.neutralVariantPalette,
    tone: (scheme) => scheme.neutralVariantPalette.keyColor.tone,
  );

  @override
  DynamicColor get errorPaletteKeyColor => DynamicColor(
    'error_palette_key_color',
    (scheme) => scheme.errorPalette,
    tone: (scheme) => scheme.errorPalette.keyColor.tone,
  );

  // ////////////////////////////////////////////////////////////////
  // Surfaces [S] //
  // ////////////////////////////////////////////////////////////////
  @override
  DynamicColor get background => DynamicColor(
    'background',
    (scheme) => scheme.neutralPalette,
    tone: (scheme) => scheme.isDark ? 6.0 : 98.0,
    isBackground: true,
  );

  @override
  DynamicColor get onBackground => DynamicColor(
    'on_background',
    (scheme) => scheme.neutralPalette,
    tone: (scheme) => scheme.isDark ? 90.0 : 10.0,
    background: (_) => background,
    contrastCurve: (_) => ContrastCurve(3.0, 3.0, 4.5, 7.0),
  );

  @override
  DynamicColor get surface => DynamicColor(
    'surface',
    (scheme) => scheme.neutralPalette,
    tone: (scheme) => scheme.isDark ? 6.0 : 98.0,
    isBackground: true,
  );

  @override
  DynamicColor get surfaceDim => DynamicColor(
    'surface_dim',
    (scheme) => scheme.neutralPalette,
    tone: (scheme) {
      if (scheme.isDark) {
        return 6.0;
      } else {
        return ContrastCurve(87.0, 87.0, 80.0, 75.0).get(scheme.contrastLevel);
      }
    },
    isBackground: true,
  );

  @override
  DynamicColor get surfaceBright => DynamicColor(
    'surface_bright',
    (scheme) => scheme.neutralPalette,
    tone: (scheme) {
      if (scheme.isDark) {
        return ContrastCurve(24.0, 24.0, 29.0, 34.0).get(scheme.contrastLevel);
      } else {
        return 98.0;
      }
    },
    isBackground: true,
  );

  @override
  DynamicColor get surfaceContainerLowest => DynamicColor(
    'surface_container_lowest',
    (scheme) => scheme.neutralPalette,
    tone: (scheme) => scheme.isDark
        ? ContrastCurve(4.0, 4.0, 2.0, 0.0).get(scheme.contrastLevel)
        : 100.0,
    isBackground: true,
  );

  @override
  DynamicColor get surfaceContainerLow => DynamicColor(
    'surface_container_low',
    (scheme) => scheme.neutralPalette,
    tone: (scheme) {
      if (scheme.isDark) {
        return ContrastCurve(10.0, 10.0, 11.0, 12.0).get(scheme.contrastLevel);
      } else {
        return ContrastCurve(96.0, 96.0, 96.0, 95.0).get(scheme.contrastLevel);
      }
    },
    isBackground: true,
  );

  @override
  DynamicColor get surfaceContainer => DynamicColor(
    'surface_container',
    (scheme) => scheme.neutralPalette,
    tone: (scheme) {
      if (scheme.isDark) {
        return ContrastCurve(12.0, 12.0, 16.0, 20.0).get(scheme.contrastLevel);
      } else {
        return ContrastCurve(94.0, 94.0, 92.0, 90.0).get(scheme.contrastLevel);
      }
    },
    isBackground: true,
  );

  @override
  DynamicColor get surfaceContainerHigh => DynamicColor(
    'surface_container_high',
    (scheme) => scheme.neutralPalette,
    tone: (scheme) {
      if (scheme.isDark) {
        return ContrastCurve(17.0, 17.0, 21.0, 25.0).get(scheme.contrastLevel);
      } else {
        return ContrastCurve(92.0, 92.0, 88.0, 85.0).get(scheme.contrastLevel);
      }
    },
    isBackground: true,
  );

  @override
  DynamicColor get surfaceContainerHighest => DynamicColor(
    'surface_container_highest',
    (scheme) => scheme.neutralPalette,
    tone: (scheme) {
      if (scheme.isDark) {
        return ContrastCurve(22.0, 22.0, 26.0, 30.0).get(scheme.contrastLevel);
      } else {
        return ContrastCurve(90.0, 90.0, 84.0, 80.0).get(scheme.contrastLevel);
      }
    },
    isBackground: true,
  );

  @override
  DynamicColor get onSurface => DynamicColor(
    'on_surface',
    (scheme) => scheme.neutralPalette,
    tone: (scheme) => scheme.isDark ? 90.0 : 10.0,
    background: highestSurface,
    contrastCurve: (_) => ContrastCurve(4.5, 7.0, 11.0, 21.0),
  );

  @override
  DynamicColor get surfaceVariant => DynamicColor(
    'surface_variant',
    (scheme) => scheme.neutralVariantPalette,
    tone: (scheme) => scheme.isDark ? 30.0 : 90.0,
    isBackground: true,
  );

  @override
  DynamicColor get onSurfaceVariant => DynamicColor(
    'on_surface_variant',
    (scheme) => scheme.neutralVariantPalette,
    tone: (scheme) => scheme.isDark ? 80.0 : 30.0,
    background: highestSurface,
    contrastCurve: (_) => ContrastCurve(3.0, 4.5, 7.0, 11.0),
  );

  @override
  DynamicColor get inverseSurface => DynamicColor(
    'inverse_surface',
    (scheme) => scheme.neutralPalette,
    tone: (scheme) => scheme.isDark ? 90.0 : 20.0,
    isBackground: true,
  );

  @override
  DynamicColor get inverseOnSurface => DynamicColor(
    'inverse_on_surface',
    (scheme) => scheme.neutralPalette,
    tone: (scheme) => scheme.isDark ? 20.0 : 95.0,
    background: (_) => inverseSurface,
    contrastCurve: (_) => ContrastCurve(4.5, 7.0, 11.0, 21.0),
  );

  @override
  DynamicColor get outline => DynamicColor(
    'outline',
    (scheme) => scheme.neutralVariantPalette,
    tone: (scheme) => scheme.isDark ? 60.0 : 50.0,
    background: highestSurface,
    contrastCurve: (_) => ContrastCurve(1.5, 3.0, 4.5, 7.0),
  );

  @override
  DynamicColor get outlineVariant => DynamicColor(
    'outline_variant',
    (scheme) => scheme.neutralVariantPalette,
    tone: (scheme) => scheme.isDark ? 30.0 : 80.0,
    background: highestSurface,
    contrastCurve: (_) => ContrastCurve(1.0, 1.0, 3.0, 4.5),
  );

  @override
  DynamicColor get shadow => DynamicColor(
    'shadow',
    (scheme) => scheme.neutralPalette,
    tone: (_) => 0.0,
  );

  @override
  DynamicColor get scrim => DynamicColor(
    'scrim',
    (scheme) => scheme.neutralPalette,
    tone: (_) => 0.0,
  );

  @override
  DynamicColor get surfaceTint => DynamicColor(
    'surface_tint',
    (scheme) => scheme.primaryPalette,
    tone: (scheme) => scheme.isDark ? 80.0 : 40.0,
    isBackground: true,
  );

  // ////////////////////////////////////////////////////////////////
  // Primaries [P] //
  // ////////////////////////////////////////////////////////////////
  @override
  DynamicColor get primary => DynamicColor(
    'primary',
    (scheme) => scheme.primaryPalette,
    tone: (scheme) {
      if (_isMonochrome(scheme)) {
        return scheme.isDark ? 100.0 : 0.0;
      } else {
        return scheme.isDark ? 80.0 : 40.0;
      }
    },
    isBackground: true,
    background: highestSurface,
    contrastCurve: (_) => ContrastCurve(3.0, 4.5, 7.0, 7.0),
    toneDeltaPair: (_) => ToneDeltaPair(
      primaryContainer,
      primary,
      10.0,
      TonePolarity.RELATIVE_LIGHTER,
      stayTogether: false,
      constraint: DeltaConstraint.NEARER,
    ),
  );

  @override
  DynamicColor? get primaryDim => null;

  @override
  DynamicColor get onPrimary => DynamicColor(
    'on_primary',
    (scheme) => scheme.primaryPalette,
    tone: (scheme) {
      if (_isMonochrome(scheme)) {
        return scheme.isDark ? 10.0 : 90.0;
      } else {
        return scheme.isDark ? 20.0 : 100.0;
      }
    },
    background: (_) => primary,
    contrastCurve: (_) => ContrastCurve(4.5, 7.0, 11.0, 21.0),
  );

  @override
  DynamicColor get primaryContainer => DynamicColor(
    'primary_container',
    (scheme) => scheme.primaryPalette,
    tone: (scheme) {
      if (_isFidelity(scheme)) {
        return scheme.sourceColorHct.tone;
      } else if (_isMonochrome(scheme)) {
        return scheme.isDark ? 85.0 : 25.0;
      } else {
        return scheme.isDark ? 30.0 : 90.0;
      }
    },
    isBackground: true,
    background: highestSurface,
    contrastCurve: (_) => ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair: (_) => ToneDeltaPair(
      primaryContainer,
      primary,
      10.0,
      TonePolarity.RELATIVE_LIGHTER,
      stayTogether: false,
      constraint: DeltaConstraint.NEARER,
    ),
  );

  @override
  DynamicColor get onPrimaryContainer => DynamicColor(
    'on_primary_container',
    (scheme) => scheme.primaryPalette,
    tone: (scheme) {
      if (_isFidelity(scheme)) {
        return DynamicColor.foregroundTone(primaryContainer.tone(scheme), 4.5);
      } else if (_isMonochrome(scheme)) {
        return scheme.isDark ? 0.0 : 100.0;
      } else {
        return scheme.isDark ? 90.0 : 30.0;
      }
    },
    background: (_) => primaryContainer,
    contrastCurve: (_) => ContrastCurve(3.0, 4.5, 7.0, 11.0),
  );

  @override
  DynamicColor get inversePrimary => DynamicColor(
    'inverse_primary',
    (scheme) => scheme.primaryPalette,
    tone: (scheme) => scheme.isDark ? 40.0 : 80.0,
    background: (_) => inverseSurface,
    contrastCurve: (_) => ContrastCurve(3.0, 4.5, 7.0, 7.0),
  );

  // ////////////////////////////////////////////////////////////////
  // Secondaries [Q] //
  // ////////////////////////////////////////////////////////////////
  @override
  DynamicColor get secondary => DynamicColor(
    'secondary',
    (scheme) => scheme.secondaryPalette,
    tone: (scheme) => scheme.isDark ? 80.0 : 40.0,
    isBackground: true,
    background: highestSurface,
    contrastCurve: (_) => ContrastCurve(3.0, 4.5, 7.0, 7.0),
    toneDeltaPair: (_) => ToneDeltaPair(
      secondaryContainer,
      secondary,
      10.0,
      TonePolarity.RELATIVE_LIGHTER,
      stayTogether: false,
      constraint: DeltaConstraint.NEARER,
    ),
  );

  @override
  DynamicColor? get secondaryDim => null;

  @override
  DynamicColor get onSecondary => DynamicColor(
    'on_secondary',
    (scheme) => scheme.secondaryPalette,
    tone: (scheme) {
      if (_isMonochrome(scheme)) {
        return scheme.isDark ? 10.0 : 100.0;
      } else {
        return scheme.isDark ? 20.0 : 100.0;
      }
    },
    background: (_) => secondary,
    contrastCurve: (_) => ContrastCurve(4.5, 7.0, 11.0, 21.0),
  );

  @override
  DynamicColor get secondaryContainer => DynamicColor(
    'secondary_container',
    (scheme) => scheme.secondaryPalette,
    tone: (scheme) {
      final initialTone = scheme.isDark ? 30.0 : 90.0;
      if (_isMonochrome(scheme)) {
        return scheme.isDark ? 30.0 : 85.0;
      } else if (!_isFidelity(scheme)) {
        return initialTone;
      } else {
        return _findDesiredChromaByTone(
          scheme.secondaryPalette.hue,
          scheme.secondaryPalette.chroma,
          initialTone,
          !scheme.isDark,
        );
      }
    },
    isBackground: true,
    background: highestSurface,
    contrastCurve: (_) => ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair: (_) => ToneDeltaPair(
      secondaryContainer,
      secondary,
      10.0,
      TonePolarity.RELATIVE_LIGHTER,
      stayTogether: false,
      constraint: DeltaConstraint.NEARER,
    ),
  );

  @override
  DynamicColor get onSecondaryContainer => DynamicColor(
    'on_secondary_container',
    (scheme) => scheme.secondaryPalette,
    tone: (scheme) {
      if (_isMonochrome(scheme)) {
        return scheme.isDark ? 90.0 : 10.0;
      } else if (!_isFidelity(scheme)) {
        return scheme.isDark ? 90.0 : 30.0;
      } else {
        return DynamicColor.foregroundTone(
          secondaryContainer.tone(scheme),
          4.5,
        );
      }
    },
    background: (_) => secondaryContainer,
    contrastCurve: (_) => ContrastCurve(3.0, 4.5, 7.0, 11.0),
  );

  // ////////////////////////////////////////////////////////////////
  // Tertiaries [T] //
  // ////////////////////////////////////////////////////////////////
  @override
  DynamicColor get tertiary => DynamicColor(
    'tertiary',
    (scheme) => scheme.tertiaryPalette,
    tone: (scheme) {
      if (_isMonochrome(scheme)) {
        return scheme.isDark ? 90.0 : 25.0;
      } else {
        return scheme.isDark ? 80.0 : 40.0;
      }
    },
    isBackground: true,
    background: highestSurface,
    contrastCurve: (_) => ContrastCurve(3.0, 4.5, 7.0, 7.0),
    toneDeltaPair: (_) => ToneDeltaPair(
      tertiaryContainer,
      tertiary,
      10.0,
      TonePolarity.RELATIVE_LIGHTER,
      stayTogether: false,
      constraint: DeltaConstraint.NEARER,
    ),
  );

  @override
  DynamicColor? get tertiaryDim => null;

  @override
  DynamicColor get onTertiary => DynamicColor(
    'on_tertiary',
    (scheme) => scheme.tertiaryPalette,
    tone: (scheme) {
      if (_isMonochrome(scheme)) {
        return scheme.isDark ? 10.0 : 90.0;
      } else {
        return scheme.isDark ? 20.0 : 100.0;
      }
    },
    background: (_) => tertiary,
    contrastCurve: (_) => ContrastCurve(4.5, 7.0, 11.0, 21.0),
  );

  @override
  DynamicColor get tertiaryContainer => DynamicColor(
    'tertiary_container',
    (scheme) => scheme.tertiaryPalette,
    tone: (scheme) {
      if (_isMonochrome(scheme)) {
        return scheme.isDark ? 60.0 : 49.0;
      } else if (!_isFidelity(scheme)) {
        return scheme.isDark ? 30.0 : 90.0;
      } else {
        final proposedHct = scheme.tertiaryPalette.getHct(
          scheme.sourceColorHct.tone,
        );
        return DislikeAnalyzer.fixIfDisliked(proposedHct).tone;
      }
    },
    isBackground: true,
    background: highestSurface,
    contrastCurve: (_) => ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair: (_) => ToneDeltaPair(
      tertiaryContainer,
      tertiary,
      10.0,
      TonePolarity.RELATIVE_LIGHTER,
      stayTogether: false,
      constraint: DeltaConstraint.NEARER,
    ),
  );

  @override
  DynamicColor get onTertiaryContainer => DynamicColor(
    'on_tertiary_container',
    (scheme) => scheme.tertiaryPalette,
    tone: (scheme) {
      if (_isMonochrome(scheme)) {
        return scheme.isDark ? 0.0 : 100.0;
      } else if (!_isFidelity(scheme)) {
        return scheme.isDark ? 90.0 : 30.0;
      } else {
        return DynamicColor.foregroundTone(tertiaryContainer.tone(scheme), 4.5);
      }
    },
    background: (_) => tertiaryContainer,
    contrastCurve: (_) => ContrastCurve(3.0, 4.5, 7.0, 11.0),
  );

  // ////////////////////////////////////////////////////////////////
  // Errors [E] //
  // ////////////////////////////////////////////////////////////////
  @override
  DynamicColor get error => DynamicColor(
    'error',
    (scheme) => scheme.errorPalette,
    tone: (scheme) => scheme.isDark ? 80.0 : 40.0,
    isBackground: true,
    background: highestSurface,
    contrastCurve: (_) => ContrastCurve(3.0, 4.5, 7.0, 7.0),
    toneDeltaPair: (_) => ToneDeltaPair(
      errorContainer,
      error,
      10.0,
      TonePolarity.RELATIVE_LIGHTER,
      stayTogether: false,
      constraint: DeltaConstraint.NEARER,
    ),
  );

  @override
  DynamicColor? get errorDim => null;

  @override
  DynamicColor get onError => DynamicColor(
    'on_error',
    (scheme) => scheme.errorPalette,
    tone: (scheme) => scheme.isDark ? 20.0 : 100.0,
    background: (_) => error,
    contrastCurve: (_) => ContrastCurve(4.5, 7.0, 11.0, 21.0),
  );

  @override
  DynamicColor get errorContainer => DynamicColor(
    'error_container',
    (scheme) => scheme.errorPalette,
    tone: (scheme) => scheme.isDark ? 30.0 : 90.0,
    isBackground: true,
    background: highestSurface,
    contrastCurve: (_) => ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair: (_) => ToneDeltaPair(
      errorContainer,
      error,
      10.0,
      TonePolarity.RELATIVE_LIGHTER,
      stayTogether: false,
      constraint: DeltaConstraint.NEARER,
    ),
  );

  @override
  DynamicColor get onErrorContainer => DynamicColor(
    'on_error_container',
    (scheme) => scheme.errorPalette,
    tone: (scheme) {
      if (_isMonochrome(scheme)) {
        return scheme.isDark ? 90.0 : 10.0;
      } else {
        return scheme.isDark ? 90.0 : 30.0;
      }
    },
    background: (_) => errorContainer,
    contrastCurve: (_) => ContrastCurve(3.0, 4.5, 7.0, 11.0),
  );

  // ////////////////////////////////////////////////////////////////
  // Primary Fixed Colors [PF] //
  // ////////////////////////////////////////////////////////////////
  @override
  DynamicColor get primaryFixed => DynamicColor(
    'primary_fixed',
    (scheme) => scheme.primaryPalette,
    tone: (scheme) => _isMonochrome(scheme) ? 40.0 : 90.0,
    isBackground: true,
    background: highestSurface,
    contrastCurve: (_) => ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair: (_) => ToneDeltaPair(
      primaryFixed,
      primaryFixedDim,
      10.0,
      TonePolarity.LIGHTER,
      stayTogether: true,
    ),
  );

  @override
  DynamicColor get primaryFixedDim => DynamicColor(
    'primary_fixed_dim',
    (scheme) => scheme.primaryPalette,
    tone: (scheme) => _isMonochrome(scheme) ? 30.0 : 80.0,
    isBackground: true,
    background: highestSurface,
    contrastCurve: (_) => ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair: (_) => ToneDeltaPair(
      primaryFixed,
      primaryFixedDim,
      10.0,
      TonePolarity.LIGHTER,
      stayTogether: true,
    ),
  );

  @override
  DynamicColor get onPrimaryFixed => DynamicColor(
    'on_primary_fixed',
    (scheme) => scheme.primaryPalette,
    tone: (scheme) => _isMonochrome(scheme) ? 100.0 : 10.0,
    background: (_) => primaryFixedDim,
    secondBackground: (_) => primaryFixed,
    contrastCurve: (_) => ContrastCurve(4.5, 7.0, 11.0, 21.0),
  );

  @override
  DynamicColor get onPrimaryFixedVariant => DynamicColor(
    'on_primary_fixed_variant',
    (scheme) => scheme.primaryPalette,
    tone: (scheme) => _isMonochrome(scheme) ? 90.0 : 30.0,
    background: (_) => primaryFixedDim,
    secondBackground: (_) => primaryFixed,
    contrastCurve: (_) => ContrastCurve(3.0, 4.5, 7.0, 11.0),
  );

  // ////////////////////////////////////////////////////////////////
  // Secondary Fixed Colors [QF] //
  // ////////////////////////////////////////////////////////////////
  @override
  DynamicColor get secondaryFixed => DynamicColor(
    'secondary_fixed',
    (scheme) => scheme.secondaryPalette,
    tone: (scheme) => _isMonochrome(scheme) ? 80.0 : 90.0,
    isBackground: true,
    background: highestSurface,
    contrastCurve: (_) => ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair: (_) => ToneDeltaPair(
      secondaryFixed,
      secondaryFixedDim,
      10.0,
      TonePolarity.LIGHTER,
      stayTogether: true,
    ),
  );

  @override
  DynamicColor get secondaryFixedDim => DynamicColor(
    'secondary_fixed_dim',
    (scheme) => scheme.secondaryPalette,
    tone: (scheme) => _isMonochrome(scheme) ? 70.0 : 80.0,
    isBackground: true,
    background: highestSurface,
    contrastCurve: (_) => ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair: (_) => ToneDeltaPair(
      secondaryFixed,
      secondaryFixedDim,
      10.0,
      TonePolarity.LIGHTER,
      stayTogether: true,
    ),
  );

  @override
  DynamicColor get onSecondaryFixed => DynamicColor(
    'on_secondary_fixed',
    (scheme) => scheme.secondaryPalette,
    tone: (_) => 10.0,
    background: (_) => secondaryFixedDim,
    secondBackground: (_) => secondaryFixed,
    contrastCurve: (_) => ContrastCurve(4.5, 7.0, 11.0, 21.0),
  );

  @override
  DynamicColor get onSecondaryFixedVariant => DynamicColor(
    'on_secondary_fixed_variant',
    (scheme) => scheme.secondaryPalette,
    tone: (scheme) => _isMonochrome(scheme) ? 25.0 : 30.0,
    background: (_) => secondaryFixedDim,
    secondBackground: (_) => secondaryFixed,
    contrastCurve: (_) => ContrastCurve(3.0, 4.5, 7.0, 11.0),
  );

  // ////////////////////////////////////////////////////////////////
  // Tertiary Fixed Colors [TF] //
  // ////////////////////////////////////////////////////////////////
  @override
  DynamicColor get tertiaryFixed => DynamicColor(
    'tertiary_fixed',
    (scheme) => scheme.tertiaryPalette,
    tone: (scheme) => _isMonochrome(scheme) ? 40.0 : 90.0,
    isBackground: true,
    background: highestSurface,
    contrastCurve: (_) => ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair: (_) => ToneDeltaPair(
      tertiaryFixed,
      tertiaryFixedDim,
      10.0,
      TonePolarity.LIGHTER,
      stayTogether: true,
    ),
  );

  @override
  DynamicColor get tertiaryFixedDim => DynamicColor(
    'tertiary_fixed_dim',
    (scheme) => scheme.tertiaryPalette,
    tone: (scheme) => _isMonochrome(scheme) ? 30.0 : 80.0,
    isBackground: true,
    background: highestSurface,
    contrastCurve: (_) => ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair: (_) => ToneDeltaPair(
      tertiaryFixed,
      tertiaryFixedDim,
      10.0,
      TonePolarity.LIGHTER,
      stayTogether: true,
    ),
  );

  @override
  DynamicColor get onTertiaryFixed => DynamicColor(
    'on_tertiary_fixed',
    (scheme) => scheme.tertiaryPalette,
    tone: (scheme) => _isMonochrome(scheme) ? 100.0 : 10.0,
    background: (_) => tertiaryFixedDim,
    secondBackground: (_) => tertiaryFixed,
    contrastCurve: (_) => ContrastCurve(4.5, 7.0, 11.0, 21.0),
  );

  @override
  DynamicColor get onTertiaryFixedVariant => DynamicColor(
    'on_tertiary_fixed_variant',
    (scheme) => scheme.tertiaryPalette,
    tone: (scheme) => _isMonochrome(scheme) ? 90.0 : 30.0,
    background: (_) => tertiaryFixedDim,
    secondBackground: (_) => tertiaryFixed,
    contrastCurve: (_) => ContrastCurve(3.0, 4.5, 7.0, 11.0),
  );

  // ////////////////////////////////////////////////////////////////
  // Other //
  // ////////////////////////////////////////////////////////////////
  @override
  DynamicColor highestSurface(DynamicScheme scheme) {
    return scheme.isDark ? surfaceBright : surfaceDim;
  }

  // ///////////////////////////////////////////////////////////////
  // Color value calculations //
  // ///////////////////////////////////////////////////////////////
  @override
  Hct getHct(DynamicScheme scheme, DynamicColor color) {
    // This is crucial for aesthetics: we aren't simply taking the standard color
    // and changing its tone for contrast. Rather, we find the tone for contrast, then
    // use the specified chroma from the palette to construct a new color.
    //
    // For example, this enables colors with standard tone of T90, which has limited chroma, to
    // "recover" intended chroma as contrast increases.
    final tone = getTone(scheme, color);
    return color.palette(scheme).getHct(tone);
  }

  @override
  double getTone(DynamicScheme scheme, DynamicColor color) {
    final decreasingContrast = scheme.contrastLevel < 0;
    final toneDeltaPair = color.toneDeltaPair?.call(scheme);

    // Case 1: dual foreground, pair of colors with delta constraint.
    if (toneDeltaPair != null) {
      final roleA = toneDeltaPair.roleA;
      final roleB = toneDeltaPair.roleB;
      final delta = toneDeltaPair.delta;
      final polarity = toneDeltaPair.polarity;
      final stayTogether = toneDeltaPair.stayTogether;
      final aIsNearer =
          (toneDeltaPair.constraint == DeltaConstraint.NEARER ||
          (polarity == TonePolarity.LIGHTER && !scheme.isDark) ||
          (polarity == TonePolarity.DARKER && !scheme.isDark));
      final nearer = aIsNearer ? roleA : roleB;
      final farther = aIsNearer ? roleB : roleA;
      final amNearer = color.name == nearer.name;
      final expansionDir = scheme.isDark ? 1 : -1;
      var nTone = nearer.tone(scheme);
      var fTone = farther.tone(scheme);

      // 1st round: solve to min, each
      final background = color.background;
      final nContrastCurve = nearer.contrastCurve?.call(scheme);
      final fContrastCurve = farther.contrastCurve?.call(scheme);
      if (background != null &&
          nearer.contrastCurve != null &&
          farther.contrastCurve != null &&
          nContrastCurve != null &&
          fContrastCurve != null) {
        final bg = background(scheme);
        if (bg != null) {
          final nContrast = nContrastCurve.get(scheme.contrastLevel);
          final fContrast = fContrastCurve.get(scheme.contrastLevel);
          final bgTone = bg.getTone(scheme);

          // If a color is good enough, it is not adjusted.
          // Initial and adjusted tones for `nearer`
          if (Contrast.ratioOfTones(bgTone, nTone) < nContrast) {
            nTone = DynamicColor.foregroundTone(bgTone, nContrast);
          }
          // Initial and adjusted tones for `farther`
          if (Contrast.ratioOfTones(bgTone, fTone) < fContrast) {
            fTone = DynamicColor.foregroundTone(bgTone, fContrast);
          }
          if (decreasingContrast) {
            // If decreasing contrast, adjust color to the "bare minimum"
            // that satisfies contrast.
            nTone = DynamicColor.foregroundTone(bgTone, nContrast);
            fTone = DynamicColor.foregroundTone(bgTone, fContrast);
          }
        }
      }

      // If constraint is not satisfied, try another round.
      if ((fTone - nTone) * expansionDir < delta) {
        // 2nd round: expand farther to match delta.
        fTone = (nTone + delta * expansionDir).clamp(0.0, 100.0).toDouble();
        // If constraint is not satisfied, try another round.
        if ((fTone - nTone) * expansionDir < delta) {
          // 3rd round: contract nearer to match delta.
          nTone = (fTone - delta * expansionDir).clamp(0.0, 100.0).toDouble();
        }
      }

      // Avoids the 50-59 awkward zone.
      if (50 <= nTone && nTone < 60) {
        // If `nearer` is in the awkward zone, move it away, together with
        // `farther`.
        if (expansionDir > 0) {
          nTone = 60.0;
          fTone = math.max(fTone, nTone + delta * expansionDir);
        } else {
          nTone = 49.0;
          fTone = math.min(fTone, nTone + delta * expansionDir);
        }
      } else if (50 <= fTone && fTone < 60) {
        if (stayTogether) {
          // Fixes both, to avoid two colors on opposite sides of the "awkward
          // zone".
          if (expansionDir > 0) {
            nTone = 60.0;
            fTone = math.max(fTone, nTone + delta * expansionDir);
          } else {
            nTone = 49.0;
            fTone = math.min(fTone, nTone + delta * expansionDir);
          }
        } else {
          // Not required to stay together; fixes just one.
          if (expansionDir > 0) {
            fTone = 60.0;
          } else {
            fTone = 49.0;
          }
        }
      }

      // Returns `nTone` if this color is `nearer`, otherwise `fTone`.
      return amNearer ? nTone : fTone;
    } else {
      // Case 2: No contrast pair; just solve for itself.
      var answer = color.tone(scheme);
      final background = color.background?.call(scheme);
      final contrastCurve = color.contrastCurve?.call(scheme);
      if (background == null || contrastCurve == null) {
        return answer; // No adjustment for colors with no background.
      }
      final bgTone = background.getTone(scheme);
      final desiredRatio = contrastCurve.get(scheme.contrastLevel);
      if (Contrast.ratioOfTones(bgTone, answer) >= desiredRatio) {
        // Don't "improve" what's good enough.
      } else {
        // Rough improvement.
        answer = DynamicColor.foregroundTone(bgTone, desiredRatio);
      }
      if (decreasingContrast) {
        answer = DynamicColor.foregroundTone(bgTone, desiredRatio);
      }
      if (color.isBackground && 50 <= answer && answer < 60) {
        // Must adjust
        answer = Contrast.ratioOfTones(49.0, bgTone) >= desiredRatio
            ? 49.0
            : 60.0;
      }
      final secondBackground = color.secondBackground?.call(scheme);
      if (secondBackground == null) {
        return answer;
      }

      // Case 3: Adjust for dual backgrounds.
      final bgTone1 = background.getTone(scheme);
      final bgTone2 = secondBackground.getTone(scheme);
      final upper = math.max(bgTone1, bgTone2);
      final lower = math.min(bgTone1, bgTone2);
      if (Contrast.ratioOfTones(upper, answer) >= desiredRatio &&
          Contrast.ratioOfTones(lower, answer) >= desiredRatio) {
        return answer;
      }

      // The darkest light tone that satisfies the desired ratio,
      // or -1 if such ratio cannot be reached.
      final lightOption = Contrast.lighter(upper, desiredRatio);

      // The lightest dark tone that satisfies the desired ratio,
      // or -1 if such ratio cannot be reached.
      final darkOption = Contrast.darker(lower, desiredRatio);

      // Tones suitable for the foreground.
      final availables = <double>[];
      if (lightOption != null) {
        availables.add(lightOption);
      }
      if (darkOption != null) {
        availables.add(darkOption);
      }
      final prefersLight =
          DynamicColor.tonePrefersLightForeground(bgTone1) ||
          DynamicColor.tonePrefersLightForeground(bgTone2);
      if (prefersLight) {
        return lightOption ?? 100.0;
      }
      if (availables.length == 1) {
        return availables[0];
      } else if (darkOption == null) {
        return 0.0;
      } else {
        return darkOption;
      }
    }
  }

  // ////////////////////////////////////////////////////////////////
  // Scheme Palettes //
  // ////////////////////////////////////////////////////////////////
  @override
  TonalPalette getPrimaryPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    return switch (variant) {
      Variant.CONTENT || Variant.FIDELITY => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        sourceColorHct.chroma,
      ),
      Variant.FRUIT_SALAD => TonalPalette.fromHueAndChroma(
        MathUtils.sanitizeDegreesDouble(sourceColorHct.hue - 50.0),
        48.0,
      ),
      Variant.MONOCHROME => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        0.0,
      ),
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        12.0,
      ),
      Variant.RAINBOW => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        48.0,
      ),
      Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        36.0,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        MathUtils.sanitizeDegreesDouble(sourceColorHct.hue + 240),
        40.0,
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        200.0,
      ),
      _ => throw ArgumentError(
        '${variant.name} variant is not supported in current spec.',
      ),
    };
  }

  @override
  TonalPalette getSecondaryPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    return switch (variant) {
      Variant.CONTENT || Variant.FIDELITY => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        math.max(sourceColorHct.chroma - 32.0, sourceColorHct.chroma * 0.5),
      ),
      Variant.FRUIT_SALAD => TonalPalette.fromHueAndChroma(
        MathUtils.sanitizeDegreesDouble(sourceColorHct.hue - 50.0),
        36.0,
      ),
      Variant.MONOCHROME => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        0.0,
      ),
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(sourceColorHct.hue, 8.0),
      Variant.RAINBOW => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        16.0,
      ),
      Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        16.0,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        DynamicScheme.getRotatedHue(
          sourceColorHct,
          [0.0, 21.0, 51.0, 121.0, 151.0, 191.0, 271.0, 321.0, 360.0],
          [45.0, 95.0, 45.0, 20.0, 45.0, 90.0, 45.0, 45.0, 45.0],
        ),
        24.0,
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(
        DynamicScheme.getRotatedHue(
          sourceColorHct,
          [0.0, 41.0, 61.0, 101.0, 131.0, 181.0, 251.0, 301.0, 360.0],
          [18.0, 15.0, 10.0, 12.0, 15.0, 18.0, 15.0, 12.0, 12.0],
        ),
        24.0,
      ),
      _ => throw ArgumentError(
        '${variant.name} variant is not supported in current spec.',
      ),
    };
  }

  @override
  TonalPalette getTertiaryPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    return switch (variant) {
      Variant.CONTENT => TonalPalette.fromHct(
        DislikeAnalyzer.fixIfDisliked(
          TemperatureCache(sourceColorHct).getAnalogousColors(3, 6)[2],
        ),
      ),
      Variant.FIDELITY => TonalPalette.fromHct(
        DislikeAnalyzer.fixIfDisliked(
          TemperatureCache(sourceColorHct).complement,
        ),
      ),
      Variant.FRUIT_SALAD => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        36.0,
      ),
      Variant.MONOCHROME => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        0.0,
      ),
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        16.0,
      ),
      Variant.RAINBOW || Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        MathUtils.sanitizeDegreesDouble(sourceColorHct.hue + 60.0),
        24.0,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        DynamicScheme.getRotatedHue(
          sourceColorHct,
          [0.0, 21.0, 51.0, 121.0, 151.0, 191.0, 271.0, 321.0, 360.0],
          [120.0, 120.0, 20.0, 45.0, 20.0, 15.0, 20.0, 120.0, 120.0],
        ),
        32.0,
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(
        DynamicScheme.getRotatedHue(
          sourceColorHct,
          [0.0, 41.0, 61.0, 101.0, 131.0, 181.0, 251.0, 301.0, 360.0],
          [35.0, 30.0, 20.0, 25.0, 30.0, 35.0, 30.0, 25.0, 25.0],
        ),
        32.0,
      ),
      _ => throw ArgumentError(
        '${variant.name} variant is not supported in current spec.',
      ),
    };
  }

  @override
  TonalPalette getNeutralPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    return switch (variant) {
      Variant.CONTENT || Variant.FIDELITY => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        sourceColorHct.chroma / 8.0,
      ),
      Variant.FRUIT_SALAD => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        10.0,
      ),
      Variant.MONOCHROME => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        0.0,
      ),
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(sourceColorHct.hue, 2.0),
      Variant.RAINBOW => TonalPalette.fromHueAndChroma(sourceColorHct.hue, 0.0),
      Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        6.0,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        MathUtils.sanitizeDegreesDouble(sourceColorHct.hue + 15),
        8.0,
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        10.0,
      ),
      _ => throw ArgumentError(
        '${variant.name} variant is not supported in current spec.',
      ),
    };
  }

  @override
  TonalPalette getNeutralVariantPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    return switch (variant) {
      Variant.CONTENT || Variant.FIDELITY => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        (sourceColorHct.chroma / 8.0) + 4.0,
      ),
      Variant.FRUIT_SALAD => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        16.0,
      ),
      Variant.MONOCHROME => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        0.0,
      ),
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(sourceColorHct.hue, 2.0),
      Variant.RAINBOW => TonalPalette.fromHueAndChroma(sourceColorHct.hue, 0.0),
      Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        8.0,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        MathUtils.sanitizeDegreesDouble(sourceColorHct.hue + 15),
        12.0,
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        12.0,
      ),
      _ => throw ArgumentError(
        '${variant.name} variant is not supported in current spec.',
      ),
    };
  }

  @override
  TonalPalette getErrorPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    return TonalPalette.fromHueAndChroma(25.0, 84.0);
  }

  bool _isFidelity(DynamicScheme scheme) {
    return scheme.variant == Variant.FIDELITY ||
        scheme.variant == Variant.CONTENT;
  }

  bool _isMonochrome(DynamicScheme scheme) {
    return scheme.variant == Variant.MONOCHROME;
  }

  double _findDesiredChromaByTone(
    double hue,
    double chroma,
    double tone,
    bool byDecreasingTone,
  ) {
    var answer = tone;
    var closestToChroma = Hct.from(hue, chroma, tone);
    if (closestToChroma.chroma < chroma) {
      var chromaPeak = closestToChroma.chroma;
      while (closestToChroma.chroma < chroma) {
        answer += byDecreasingTone ? -1.0 : 1.0;
        final potentialSolution = Hct.from(hue, chroma, answer);
        if (chromaPeak > potentialSolution.chroma) {
          break;
        }
        if ((potentialSolution.chroma - chroma).abs() < 0.4) {
          break;
        }
        final potentialDelta = (potentialSolution.chroma - chroma).abs();
        final currentDelta = (closestToChroma.chroma - chroma).abs();
        if (potentialDelta < currentDelta) {
          closestToChroma = potentialSolution;
        }
        chromaPeak = math.max(chromaPeak, potentialSolution.chroma);
      }
    }
    return answer;
  }
}
