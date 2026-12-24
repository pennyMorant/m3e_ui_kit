/*
 * Copyright 2026 Google LLC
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
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/dynamiccolor/ColorSpec2026.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

// Getters refer to themselves only inside closures that DynamicColor calls later,
// as the Kotlin getters do; there is no recursion at access time.
// ignore_for_file: recursive_getters

import '../hct/hct.dart';
import '../palettes/tonal_palette.dart';
import 'color_spec.dart';
import 'color_spec_2025.dart';
import 'contrast_curve.dart';
import 'dynamic_color.dart';
import 'dynamic_scheme.dart';
import 'tone_delta_pair.dart';
import 'variant.dart';

class ColorSpec2026 extends ColorSpec2025 {
  ColorSpec2026();

  double _findBestToneForChroma(
    double hue,
    double chroma,
    double tone,
    bool byDecreasingTone,
  ) {
    // Kotlin shadows the parameter with `var tone = tone`; Dart reassigns it.
    var answer = tone;
    var bestCandidate = Hct.from(hue, chroma, answer);
    while (bestCandidate.chroma < chroma) {
      if (tone < 0 || tone > 100) {
        break;
      }
      tone += byDecreasingTone ? -1.0 : 1.0;
      final newCandidate = Hct.from(hue, chroma, tone);
      if (bestCandidate.chroma < newCandidate.chroma) {
        bestCandidate = newCandidate;
        answer = tone;
      }
    }
    return answer;
  }

  double _tMaxC(
    TonalPalette palette, {
    double lowerBound = 0.0,
    double upperBound = 100.0,
    double chromaMultiplier = 1.0,
  }) {
    final answer = _findBestToneForChroma(
      palette.hue,
      palette.chroma * chromaMultiplier,
      100.0,
      true,
    );
    return answer.clamp(lowerBound, upperBound).toDouble();
  }

  double _tMinC(
    TonalPalette palette, {
    double lowerBound = 0.0,
    double upperBound = 100.0,
  }) {
    final answer = _findBestToneForChroma(
      palette.hue,
      palette.chroma,
      0.0,
      false,
    );
    return answer.clamp(lowerBound, upperBound).toDouble();
  }

  ContrastCurve _getContrastCurve(double defaultContrast) {
    return switch (defaultContrast) {
      1.5 => ContrastCurve(1.5, 1.5, 3.0, 5.5),
      3.0 => ContrastCurve(3.0, 3.0, 4.5, 7.0),
      4.5 => ContrastCurve(4.5, 4.5, 7.0, 11.0),
      6.0 => ContrastCurve(6.0, 6.0, 7.0, 11.0),
      7.0 => ContrastCurve(7.0, 7.0, 11.0, 21.0),
      9.0 => ContrastCurve(9.0, 9.0, 11.0, 21.0),
      11.0 => ContrastCurve(11.0, 11.0, 21.0, 21.0),
      21.0 => ContrastCurve(21.0, 21.0, 21.0, 21.0),
      _ => ContrastCurve(defaultContrast, defaultContrast, 7.0, 21.0),
    };
  }

  @override
  DynamicColor get surface {
    final color2026 = DynamicColor(
      'surface',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) =>
          scheme.variant == Variant.CMF ? (scheme.isDark ? 4.0 : 98.0) : 0.0,
      isBackground: true,
    );
    return super.surface.extendSpecVersion(SpecVersion.SPEC_2026, color2026);
  }

  @override
  DynamicColor get surfaceDim {
    final color2026 = DynamicColor(
      'surface_dim',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) =>
          scheme.variant == Variant.CMF ? (scheme.isDark ? 4.0 : 87.0) : 0.0,
      isBackground: true,
      chromaMultiplier: (scheme) {
        return scheme.variant == Variant.CMF
            ? (scheme.isDark ? 1.0 : 1.7)
            : 0.0;
      },
    );
    return super.surfaceDim.extendSpecVersion(SpecVersion.SPEC_2026, color2026);
  }

  @override
  DynamicColor get surfaceBright {
    final color2026 = DynamicColor(
      'surface_bright',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) =>
          scheme.variant == Variant.CMF ? (scheme.isDark ? 18.0 : 98.0) : 0.0,
      isBackground: true,
      chromaMultiplier: (scheme) {
        return scheme.variant == Variant.CMF
            ? (scheme.isDark ? 1.7 : 1.0)
            : 0.0;
      },
    );
    return super.surfaceBright.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get surfaceContainerLowest {
    final color2026 = DynamicColor(
      'surface_container_lowest',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) =>
          scheme.variant == Variant.CMF ? (scheme.isDark ? 0.0 : 100.0) : 0.0,
      isBackground: true,
    );
    return super.surfaceContainerLowest.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get surfaceContainerLow {
    final color2026 = DynamicColor(
      'surface_container_low',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) =>
          scheme.variant == Variant.CMF ? (scheme.isDark ? 6.0 : 96.0) : 0.0,
      isBackground: true,
      chromaMultiplier: (scheme) => scheme.variant == Variant.CMF ? 1.25 : 0.0,
    );
    return super.surfaceContainerLow.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get surfaceContainer {
    final color2026 = DynamicColor(
      'surface_container',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) =>
          scheme.variant == Variant.CMF ? (scheme.isDark ? 9.0 : 94.0) : 0.0,
      isBackground: true,
      chromaMultiplier: (scheme) => scheme.variant == Variant.CMF ? 1.4 : 0.0,
    );
    return super.surfaceContainer.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get surfaceContainerHigh {
    final color2026 = DynamicColor(
      'surface_container_high',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) =>
          scheme.variant == Variant.CMF ? (scheme.isDark ? 12.0 : 92.0) : 0.0,
      isBackground: true,
      chromaMultiplier: (scheme) => scheme.variant == Variant.CMF ? 1.5 : 0.0,
    );
    return super.surfaceContainerHigh.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get surfaceContainerHighest {
    final color2026 = DynamicColor(
      'surface_container_highest',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) =>
          scheme.variant == Variant.CMF ? (scheme.isDark ? 15.0 : 90.0) : 0.0,
      isBackground: true,
      chromaMultiplier: (scheme) => scheme.variant == Variant.CMF ? 1.7 : 0.0,
    );
    return super.surfaceContainerHighest.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get onSurface {
    final color2026 = DynamicColor(
      'on_surface',
      (scheme) => scheme.neutralPalette,
      chromaMultiplier: (scheme) => scheme.variant == Variant.CMF ? 1.7 : 0.0,
      background: (scheme) => highestSurface(scheme),
      contrastCurve: (scheme) => _getContrastCurve(scheme.isDark ? 11.0 : 9.0),
    );
    return super.onSurface.extendSpecVersion(SpecVersion.SPEC_2026, color2026);
  }

  @override
  DynamicColor get onSurfaceVariant {
    final color2026 = DynamicColor(
      'on_surface_variant',
      (scheme) => scheme.neutralPalette,
      chromaMultiplier: (scheme) => scheme.variant == Variant.CMF ? 1.7 : 0.0,
      background: (scheme) => highestSurface(scheme),
      contrastCurve: (scheme) => _getContrastCurve(scheme.isDark ? 6.0 : 4.5),
    );
    return super.onSurfaceVariant.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get outline {
    final color2026 = DynamicColor(
      'outline',
      (scheme) => scheme.neutralPalette,
      chromaMultiplier: (scheme) => scheme.variant == Variant.CMF ? 1.7 : 0.0,
      background: (scheme) => highestSurface(scheme),
      contrastCurve: (_) => _getContrastCurve(3.0),
    );
    return super.outline.extendSpecVersion(SpecVersion.SPEC_2026, color2026);
  }

  @override
  DynamicColor get outlineVariant {
    final color2026 = DynamicColor(
      'outline_variant',
      (scheme) => scheme.neutralPalette,
      chromaMultiplier: (scheme) => scheme.variant == Variant.CMF ? 1.7 : 0.0,
      background: (scheme) => highestSurface(scheme),
      contrastCurve: (_) => _getContrastCurve(1.5),
    );
    return super.outlineVariant.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get inverseSurface {
    final color2026 = DynamicColor(
      'inverse_surface',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) => scheme.isDark ? 98.0 : 4.0,
      isBackground: true,
      chromaMultiplier: (scheme) => scheme.variant == Variant.CMF ? 1.7 : 0.0,
    );
    return super.inverseSurface.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get inverseOnSurface {
    final color2026 = DynamicColor(
      'inverse_on_surface',
      (scheme) => scheme.neutralPalette,
      background: (_) => inverseSurface,
      contrastCurve: (_) => _getContrastCurve(7.0),
    );
    return super.inverseOnSurface.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get primary {
    final color2026 = DynamicColor(
      'primary',
      (scheme) => scheme.primaryPalette,
      tone: (scheme) {
        if (scheme.sourceColorHct.chroma <= 12) {
          return (scheme.isDark ? 80.0 : 40.0);
        } else {
          return scheme.sourceColorHct.tone;
        }
      },
      isBackground: true,
      background: (scheme) => highestSurface(scheme),
      contrastCurve: (_) => _getContrastCurve(4.5),
      toneDeltaPair: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return ToneDeltaPair(
            primaryContainer,
            primary,
            5.0,
            TonePolarity.RELATIVE_LIGHTER,
            constraint: DeltaConstraint.FARTHER,
          );
        } else {
          return null;
        }
      },
    );
    return super.primary.extendSpecVersion(SpecVersion.SPEC_2026, color2026);
  }

  @override
  DynamicColor get primaryDim {
    // Remapped to primary in 2026 spec.
    final color2026 = primary.copyWith(name: 'primary_dim');
    return super.primaryDim.extendSpecVersion(SpecVersion.SPEC_2026, color2026);
  }

  @override
  DynamicColor get onPrimary {
    final color2026 = DynamicColor(
      'on_primary',
      (scheme) => scheme.primaryPalette,
      background: (_) => primary,
      contrastCurve: (_) => _getContrastCurve(6.0),
    );
    return super.onPrimary.extendSpecVersion(SpecVersion.SPEC_2026, color2026);
  }

  @override
  DynamicColor get primaryContainer {
    final color2026 = DynamicColor(
      'primary_container',
      (scheme) => scheme.primaryPalette,
      tone: (scheme) {
        if (!scheme.isDark && scheme.sourceColorHct.chroma <= 12) {
          return 90.0;
        } else if (scheme.sourceColorHct.tone > 55) {
          return scheme.sourceColorHct.tone.clamp(61.0, 90.0).toDouble();
        } else {
          return scheme.sourceColorHct.tone.clamp(30.0, 49.0).toDouble();
        }
      },
      isBackground: true,
      background: (scheme) => highestSurface(scheme),
      contrastCurve: (scheme) =>
          scheme.contrastLevel > 0 ? _getContrastCurve(1.5) : null,
    );
    return super.primaryContainer.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get onPrimaryContainer {
    final color2026 = DynamicColor(
      'on_primary_container',
      (scheme) => scheme.primaryPalette,
      background: (_) => primaryContainer,
      contrastCurve: (_) => _getContrastCurve(6.0),
    );
    return super.onPrimaryContainer.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get primaryFixed {
    final color2026 = DynamicColor(
      'primary_fixed',
      (scheme) => scheme.primaryPalette,
      tone: (scheme) {
        final tempS = DynamicScheme.from(scheme, false, 0.0);
        return primaryContainer.getTone(tempS);
      },
      isBackground: true,
      background: (scheme) => highestSurface(scheme),
      contrastCurve: (scheme) =>
          scheme.contrastLevel > 0 ? _getContrastCurve(1.5) : null,
    );
    return super.primaryFixed.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get primaryFixedDim {
    final color2026 = DynamicColor(
      'primary_fixed_dim',
      (scheme) => scheme.primaryPalette,
      tone: (scheme) => primaryFixed.getTone(scheme),
      isBackground: true,
      background: (scheme) => highestSurface(scheme),
      toneDeltaPair: (_) {
        return ToneDeltaPair(
          primaryFixedDim,
          primaryFixed,
          5.0,
          TonePolarity.DARKER,
          constraint: DeltaConstraint.EXACT,
        );
      },
      contrastCurve: (scheme) =>
          scheme.contrastLevel > 0 ? _getContrastCurve(1.5) : null,
    );
    return super.primaryFixedDim.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get onPrimaryFixed {
    final color2026 = DynamicColor(
      'on_primary_fixed',
      (scheme) => scheme.primaryPalette,
      background: (scheme) =>
          primaryFixed.getTone(scheme) > 57 ? primaryFixedDim : primaryFixed,
      contrastCurve: (_) => _getContrastCurve(7.0),
    );
    return super.onPrimaryFixed.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get onPrimaryFixedVariant {
    final color2026 = DynamicColor(
      'on_primary_fixed_variant',
      (scheme) => scheme.primaryPalette,
      background: (scheme) =>
          primaryFixed.getTone(scheme) > 57 ? primaryFixedDim : primaryFixed,
      contrastCurve: (_) => _getContrastCurve(4.5),
    );
    return super.onPrimaryFixedVariant.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get secondary {
    final color2026 = DynamicColor(
      'secondary',
      (scheme) => scheme.secondaryPalette,
      tone: (scheme) => scheme.isDark
          ? _tMinC(scheme.secondaryPalette)
          : _tMaxC(scheme.secondaryPalette),
      isBackground: true,
      background: (scheme) => highestSurface(scheme),
      contrastCurve: (_) => _getContrastCurve(4.5),
      toneDeltaPair: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return ToneDeltaPair(
            secondaryContainer,
            secondary,
            5.0,
            TonePolarity.RELATIVE_LIGHTER,
            constraint: DeltaConstraint.FARTHER,
          );
        } else {
          return null;
        }
      },
    );
    return super.secondary.extendSpecVersion(SpecVersion.SPEC_2026, color2026);
  }

  @override
  DynamicColor get secondaryDim {
    // Remapped to secondary in 2026 spec.
    final color2026 = secondary.copyWith(name: 'secondary_dim');
    return super.secondaryDim.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get onSecondary {
    final color2026 = DynamicColor(
      'on_secondary',
      (scheme) => scheme.secondaryPalette,
      background: (_) => secondary,
      contrastCurve: (_) => _getContrastCurve(6.0),
    );
    return super.onSecondary.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get secondaryContainer {
    final color2026 = DynamicColor(
      'secondary_container',
      (scheme) => scheme.secondaryPalette,
      tone: (scheme) {
        if (scheme.isDark) {
          return _tMinC(
            scheme.secondaryPalette,
            lowerBound: 20.0,
            upperBound: 49.0,
          );
        } else {
          return _tMaxC(
            scheme.secondaryPalette,
            lowerBound: 61.0,
            upperBound: 90.0,
          );
        }
      },
      isBackground: true,
      background: (scheme) => highestSurface(scheme),
      contrastCurve: (scheme) =>
          scheme.contrastLevel > 0 ? _getContrastCurve(1.5) : null,
    );
    return super.secondaryContainer.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get onSecondaryContainer {
    final color2026 = DynamicColor(
      'on_secondary_container',
      (scheme) => scheme.secondaryPalette,
      background: (_) => secondaryContainer,
      contrastCurve: (_) => _getContrastCurve(6.0),
    );
    return super.onSecondaryContainer.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get secondaryFixed {
    final color2026 = DynamicColor(
      'secondary_fixed',
      (scheme) => scheme.secondaryPalette,
      tone: (scheme) {
        final tempS = DynamicScheme.from(scheme, false, 0.0);
        return secondaryContainer.getTone(tempS);
      },
      isBackground: true,
      background: (scheme) => highestSurface(scheme),
      contrastCurve: (scheme) =>
          scheme.contrastLevel > 0 ? _getContrastCurve(1.5) : null,
    );
    return super.secondaryFixed.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get secondaryFixedDim {
    final color2026 = DynamicColor(
      'secondary_fixed_dim',
      (scheme) => scheme.secondaryPalette,
      tone: (scheme) => secondaryFixed.getTone(scheme),
      isBackground: true,
      background: (scheme) => highestSurface(scheme),
      toneDeltaPair: (_) {
        return ToneDeltaPair(
          secondaryFixedDim,
          secondaryFixed,
          5.0,
          TonePolarity.DARKER,
          constraint: DeltaConstraint.EXACT,
        );
      },
      contrastCurve: (scheme) =>
          scheme.contrastLevel > 0 ? _getContrastCurve(1.5) : null,
    );
    return super.secondaryFixedDim.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get onSecondaryFixed {
    final color2026 = DynamicColor(
      'on_secondary_fixed',
      (scheme) => scheme.secondaryPalette,
      background: (scheme) {
        return secondaryFixed.getTone(scheme) > 57
            ? secondaryFixedDim
            : secondaryFixed;
      },
      contrastCurve: (_) => _getContrastCurve(7.0),
    );
    return super.onSecondaryFixed.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get onSecondaryFixedVariant {
    final color2026 = DynamicColor(
      'on_secondary_fixed_variant',
      (scheme) => scheme.secondaryPalette,
      background: (scheme) {
        return secondaryFixed.getTone(scheme) > 57
            ? secondaryFixedDim
            : secondaryFixed;
      },
      contrastCurve: (_) => _getContrastCurve(4.5),
    );
    return super.onSecondaryFixedVariant.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get tertiary {
    final color2026 = DynamicColor(
      'tertiary',
      (scheme) => scheme.tertiaryPalette,
      tone: (scheme) =>
          scheme.sourceColorHctList.elementAtOrNull(1)?.tone ??
          scheme.sourceColorHct.tone,
      isBackground: true,
      background: (scheme) => highestSurface(scheme),
      contrastCurve: (_) => _getContrastCurve(4.5),
      toneDeltaPair: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return ToneDeltaPair(
            tertiaryContainer,
            tertiary,
            5.0,
            TonePolarity.RELATIVE_LIGHTER,
            constraint: DeltaConstraint.FARTHER,
          );
        } else {
          return null;
        }
      },
    );
    return super.tertiary.extendSpecVersion(SpecVersion.SPEC_2026, color2026);
  }

  @override
  DynamicColor get tertiaryDim {
    // Remapped to tertiary in 2026 spec.
    final color2026 = tertiary.copyWith(name: 'tertiary_dim');
    return super.tertiaryDim.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get onTertiary {
    final color2026 = DynamicColor(
      'on_tertiary',
      (scheme) => scheme.tertiaryPalette,
      background: (_) => tertiary,
      contrastCurve: (_) => _getContrastCurve(6.0),
    );
    return super.onTertiary.extendSpecVersion(SpecVersion.SPEC_2026, color2026);
  }

  @override
  DynamicColor get tertiaryContainer {
    final color2026 = DynamicColor(
      'tertiary_container',
      (scheme) => scheme.tertiaryPalette,
      tone: (scheme) {
        final secondarySourceColorHct =
            scheme.sourceColorHctList.elementAtOrNull(1) ??
            scheme.sourceColorHct;
        if (secondarySourceColorHct.tone > 55) {
          return secondarySourceColorHct.tone.clamp(61.0, 90.0).toDouble();
        } else {
          return secondarySourceColorHct.tone.clamp(20.0, 49.0).toDouble();
        }
      },
      isBackground: true,
      background: (scheme) => highestSurface(scheme),
      contrastCurve: (scheme) =>
          scheme.contrastLevel > 0 ? _getContrastCurve(1.5) : null,
    );
    return super.tertiaryContainer.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get onTertiaryContainer {
    final color2026 = DynamicColor(
      'on_tertiary_container',
      (scheme) => scheme.tertiaryPalette,
      background: (_) => tertiaryContainer,
      contrastCurve: (_) => _getContrastCurve(6.0),
    );
    return super.onTertiaryContainer.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get tertiaryFixed {
    final color2026 = DynamicColor(
      'tertiary_fixed',
      (scheme) => scheme.tertiaryPalette,
      tone: (scheme) {
        final tempS = DynamicScheme.from(scheme, false, 0.0);
        return tertiaryContainer.getTone(tempS);
      },
      isBackground: true,
      background: (scheme) => highestSurface(scheme),
      contrastCurve: (scheme) =>
          scheme.contrastLevel > 0 ? _getContrastCurve(1.5) : null,
    );
    return super.tertiaryFixed.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get tertiaryFixedDim {
    final color2026 = DynamicColor(
      'tertiary_fixed_dim',
      (scheme) => scheme.tertiaryPalette,
      tone: (scheme) => tertiaryFixed.getTone(scheme),
      isBackground: true,
      background: (scheme) => highestSurface(scheme),
      toneDeltaPair: (_) {
        return ToneDeltaPair(
          tertiaryFixedDim,
          tertiaryFixed,
          5.0,
          TonePolarity.DARKER,
          constraint: DeltaConstraint.EXACT,
        );
      },
      contrastCurve: (scheme) =>
          scheme.contrastLevel > 0 ? _getContrastCurve(1.5) : null,
    );
    return super.tertiaryFixedDim.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get onTertiaryFixed {
    final color2026 = DynamicColor(
      'on_tertiary_fixed',
      (scheme) => scheme.tertiaryPalette,
      background: (scheme) =>
          tertiaryFixed.getTone(scheme) > 57 ? tertiaryFixedDim : tertiaryFixed,
      contrastCurve: (_) => _getContrastCurve(7.0),
    );
    return super.onTertiaryFixed.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get onTertiaryFixedVariant {
    final color2026 = DynamicColor(
      'on_tertiary_fixed_variant',
      (scheme) => scheme.tertiaryPalette,
      background: (scheme) =>
          tertiaryFixed.getTone(scheme) > 57 ? tertiaryFixedDim : tertiaryFixed,
      contrastCurve: (_) => _getContrastCurve(4.5),
    );
    return super.onTertiaryFixedVariant.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get error {
    final color2026 = DynamicColor(
      'error',
      (scheme) => scheme.errorPalette,
      tone: (scheme) => _tMaxC(scheme.errorPalette),
      isBackground: true,
      background: (scheme) => highestSurface(scheme),
      contrastCurve: (_) => _getContrastCurve(4.5),
      toneDeltaPair: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return ToneDeltaPair(
            errorContainer,
            error,
            5.0,
            TonePolarity.RELATIVE_LIGHTER,
            constraint: DeltaConstraint.FARTHER,
          );
        } else {
          return null;
        }
      },
    );
    return super.error.extendSpecVersion(SpecVersion.SPEC_2026, color2026);
  }

  @override
  DynamicColor get errorDim {
    // Remapped to error in 2026 spec.
    final color2026 = error.copyWith(name: 'error_dim');
    return super.errorDim.extendSpecVersion(SpecVersion.SPEC_2026, color2026);
  }

  @override
  DynamicColor get onError {
    final color2026 = DynamicColor(
      'on_error',
      (scheme) => scheme.errorPalette,
      background: (_) => error,
      contrastCurve: (_) => _getContrastCurve(6.0),
    );
    return super.onError.extendSpecVersion(SpecVersion.SPEC_2026, color2026);
  }

  @override
  DynamicColor get errorContainer {
    final color2026 = DynamicColor(
      'error_container',
      (scheme) => scheme.errorPalette,
      tone: (scheme) => scheme.isDark
          ? _tMinC(scheme.errorPalette)
          : _tMaxC(scheme.errorPalette),
      isBackground: true,
      background: (scheme) => highestSurface(scheme),
      contrastCurve: (scheme) =>
          scheme.contrastLevel > 0 ? _getContrastCurve(1.5) : null,
    );
    return super.errorContainer.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }

  @override
  DynamicColor get onErrorContainer {
    final color2026 = DynamicColor(
      'on_error_container',
      (scheme) => scheme.errorPalette,
      background: (_) => errorContainer,
      contrastCurve: (_) => _getContrastCurve(6.0),
    );
    return super.onErrorContainer.extendSpecVersion(
      SpecVersion.SPEC_2026,
      color2026,
    );
  }
}
