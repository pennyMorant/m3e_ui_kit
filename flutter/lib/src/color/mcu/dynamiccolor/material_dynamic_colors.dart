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
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/dynamiccolor/MaterialDynamicColors.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

import 'color_spec.dart';
import 'color_spec_2026.dart';
import 'dynamic_color.dart';
import 'dynamic_scheme.dart';

/// Named colors, otherwise known as tokens, or roles, in the Material Design system.
class MaterialDynamicColors {
  final ColorSpec _colorSpec = ColorSpec2026();

  DynamicColor highestSurface(DynamicScheme scheme) =>
      _colorSpec.highestSurface(scheme);

  // ////////////////////////////////////////////////////////////////
  // Main Palettes //
  // ////////////////////////////////////////////////////////////////
  DynamicColor get primaryPaletteKeyColor => _colorSpec.primaryPaletteKeyColor;

  DynamicColor get secondaryPaletteKeyColor =>
      _colorSpec.secondaryPaletteKeyColor;

  DynamicColor get tertiaryPaletteKeyColor =>
      _colorSpec.tertiaryPaletteKeyColor;

  DynamicColor get neutralPaletteKeyColor => _colorSpec.neutralPaletteKeyColor;

  DynamicColor get neutralVariantPaletteKeyColor =>
      _colorSpec.neutralVariantPaletteKeyColor;

  DynamicColor get errorPaletteKeyColor => _colorSpec.errorPaletteKeyColor;

  // ////////////////////////////////////////////////////////////////
  // Surfaces [S] //
  // ////////////////////////////////////////////////////////////////
  DynamicColor get background => _colorSpec.background;

  DynamicColor get onBackground => _colorSpec.onBackground;

  DynamicColor get surface => _colorSpec.surface;

  DynamicColor get surfaceDim => _colorSpec.surfaceDim;

  DynamicColor get surfaceBright => _colorSpec.surfaceBright;

  DynamicColor get surfaceContainerLowest => _colorSpec.surfaceContainerLowest;

  DynamicColor get surfaceContainerLow => _colorSpec.surfaceContainerLow;

  DynamicColor get surfaceContainer => _colorSpec.surfaceContainer;

  DynamicColor get surfaceContainerHigh => _colorSpec.surfaceContainerHigh;

  DynamicColor get surfaceContainerHighest =>
      _colorSpec.surfaceContainerHighest;

  DynamicColor get onSurface => _colorSpec.onSurface;

  DynamicColor get surfaceVariant => _colorSpec.surfaceVariant;

  DynamicColor get onSurfaceVariant => _colorSpec.onSurfaceVariant;

  DynamicColor get inverseSurface => _colorSpec.inverseSurface;

  DynamicColor get inverseOnSurface => _colorSpec.inverseOnSurface;

  DynamicColor get outline => _colorSpec.outline;

  DynamicColor get outlineVariant => _colorSpec.outlineVariant;

  DynamicColor get shadow => _colorSpec.shadow;

  DynamicColor get scrim => _colorSpec.scrim;

  DynamicColor get surfaceTint => _colorSpec.surfaceTint;

  // ////////////////////////////////////////////////////////////////
  // Primaries [P] //
  // ////////////////////////////////////////////////////////////////
  DynamicColor get primary => _colorSpec.primary;

  DynamicColor? get primaryDim => _colorSpec.primaryDim;

  DynamicColor get onPrimary => _colorSpec.onPrimary;

  DynamicColor get primaryContainer => _colorSpec.primaryContainer;

  DynamicColor get onPrimaryContainer => _colorSpec.onPrimaryContainer;

  DynamicColor get inversePrimary => _colorSpec.inversePrimary;

  // ///////////////////////////////////////////////////////////////
  // Primary Fixed Colors [PF] //
  // ///////////////////////////////////////////////////////////////
  DynamicColor get primaryFixed => _colorSpec.primaryFixed;

  DynamicColor get primaryFixedDim => _colorSpec.primaryFixedDim;

  DynamicColor get onPrimaryFixed => _colorSpec.onPrimaryFixed;

  DynamicColor get onPrimaryFixedVariant => _colorSpec.onPrimaryFixedVariant;

  // ////////////////////////////////////////////////////////////////
  // Secondaries [Q] //
  // ////////////////////////////////////////////////////////////////
  DynamicColor get secondary => _colorSpec.secondary;

  DynamicColor? get secondaryDim => _colorSpec.secondaryDim;

  DynamicColor get onSecondary => _colorSpec.onSecondary;

  DynamicColor get secondaryContainer => _colorSpec.secondaryContainer;

  DynamicColor get onSecondaryContainer => _colorSpec.onSecondaryContainer;

  // ///////////////////////////////////////////////////////////////
  // Secondary Fixed Colors [QF] //
  // ///////////////////////////////////////////////////////////////
  DynamicColor get secondaryFixed => _colorSpec.secondaryFixed;

  DynamicColor get secondaryFixedDim => _colorSpec.secondaryFixedDim;

  DynamicColor get onSecondaryFixed => _colorSpec.onSecondaryFixed;

  DynamicColor get onSecondaryFixedVariant =>
      _colorSpec.onSecondaryFixedVariant;

  // ////////////////////////////////////////////////////////////////
  // Tertiaries [T] //
  // ////////////////////////////////////////////////////////////////
  DynamicColor get tertiary => _colorSpec.tertiary;

  DynamicColor? get tertiaryDim => _colorSpec.tertiaryDim;

  DynamicColor get onTertiary => _colorSpec.onTertiary;

  DynamicColor get tertiaryContainer => _colorSpec.tertiaryContainer;

  DynamicColor get onTertiaryContainer => _colorSpec.onTertiaryContainer;

  // ///////////////////////////////////////////////////////////////
  // Tertiary Fixed Colors [TF] //
  // ///////////////////////////////////////////////////////////////
  DynamicColor get tertiaryFixed => _colorSpec.tertiaryFixed;

  DynamicColor get tertiaryFixedDim => _colorSpec.tertiaryFixedDim;

  DynamicColor get onTertiaryFixed => _colorSpec.onTertiaryFixed;

  DynamicColor get onTertiaryFixedVariant => _colorSpec.onTertiaryFixedVariant;

  // ////////////////////////////////////////////////////////////////
  // Errors [E] //
  // ////////////////////////////////////////////////////////////////
  DynamicColor get error => _colorSpec.error;

  DynamicColor? get errorDim => _colorSpec.errorDim;

  DynamicColor get onError => _colorSpec.onError;

  DynamicColor get errorContainer => _colorSpec.errorContainer;

  DynamicColor get onErrorContainer => _colorSpec.onErrorContainer;

  // ////////////////////////////////////////////////////////////////
  // All Colors //
  // ////////////////////////////////////////////////////////////////
  /// All dynamic colors in Material Design system.
  late final List<DynamicColor? Function()> allDynamicColors =
      <DynamicColor? Function()>[
        () => primaryPaletteKeyColor,
        () => secondaryPaletteKeyColor,
        () => tertiaryPaletteKeyColor,
        () => neutralPaletteKeyColor,
        () => neutralVariantPaletteKeyColor,
        () => errorPaletteKeyColor,
        () => background,
        () => onBackground,
        () => surface,
        () => surfaceDim,
        () => surfaceBright,
        () => surfaceContainerLowest,
        () => surfaceContainerLow,
        () => surfaceContainer,
        () => surfaceContainerHigh,
        () => surfaceContainerHighest,
        () => onSurface,
        () => surfaceVariant,
        () => onSurfaceVariant,
        () => outline,
        () => outlineVariant,
        () => inverseSurface,
        () => inverseOnSurface,
        () => shadow,
        () => scrim,
        () => surfaceTint,
        () => primary,
        () => primaryDim,
        () => onPrimary,
        () => primaryContainer,
        () => onPrimaryContainer,
        () => primaryFixed,
        () => primaryFixedDim,
        () => onPrimaryFixed,
        () => onPrimaryFixedVariant,
        () => inversePrimary,
        () => secondary,
        () => secondaryDim,
        () => onSecondary,
        () => secondaryContainer,
        () => onSecondaryContainer,
        () => secondaryFixed,
        () => secondaryFixedDim,
        () => onSecondaryFixed,
        () => onSecondaryFixedVariant,
        () => tertiary,
        () => tertiaryDim,
        () => onTertiary,
        () => tertiaryContainer,
        () => onTertiaryContainer,
        () => tertiaryFixed,
        () => tertiaryFixedDim,
        () => onTertiaryFixed,
        () => onTertiaryFixedVariant,
        () => error,
        () => errorDim,
        () => onError,
        () => errorContainer,
        () => onErrorContainer,
      ];
}
