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
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/dynamiccolor/ColorSpec.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

// ignore_for_file: constant_identifier_names

import '../hct/hct.dart';
import '../palettes/tonal_palette.dart';
import 'dynamic_color.dart';
import 'dynamic_scheme.dart';
import 'variant.dart';

/// All available spec versions.
enum SpecVersion { SPEC_2021, SPEC_2025, SPEC_2026 }

/// An interface defining all the necessary methods that could be different between specs.
abstract interface class ColorSpec {
  // ////////////////////////////////////////////////////////////////
  // Main Palettes //
  // ////////////////////////////////////////////////////////////////
  DynamicColor get primaryPaletteKeyColor;
  DynamicColor get secondaryPaletteKeyColor;
  DynamicColor get tertiaryPaletteKeyColor;
  DynamicColor get neutralPaletteKeyColor;
  DynamicColor get neutralVariantPaletteKeyColor;
  DynamicColor get errorPaletteKeyColor;

  // ////////////////////////////////////////////////////////////////
  // Surfaces [S] //
  // ////////////////////////////////////////////////////////////////
  DynamicColor get background;
  DynamicColor get onBackground;
  DynamicColor get surface;
  DynamicColor get surfaceDim;
  DynamicColor get surfaceBright;
  DynamicColor get surfaceContainerLowest;
  DynamicColor get surfaceContainerLow;
  DynamicColor get surfaceContainer;
  DynamicColor get surfaceContainerHigh;
  DynamicColor get surfaceContainerHighest;
  DynamicColor get onSurface;
  DynamicColor get surfaceVariant;
  DynamicColor get onSurfaceVariant;
  DynamicColor get inverseSurface;
  DynamicColor get inverseOnSurface;
  DynamicColor get outline;
  DynamicColor get outlineVariant;
  DynamicColor get shadow;
  DynamicColor get scrim;
  DynamicColor get surfaceTint;

  // ////////////////////////////////////////////////////////////////
  // Primaries [P] //
  // ////////////////////////////////////////////////////////////////
  DynamicColor get primary;
  DynamicColor? get primaryDim;
  DynamicColor get onPrimary;
  DynamicColor get primaryContainer;
  DynamicColor get onPrimaryContainer;
  DynamicColor get inversePrimary;

  // ////////////////////////////////////////////////////////////////
  // Secondaries [Q] //
  // ////////////////////////////////////////////////////////////////
  DynamicColor get secondary;
  DynamicColor? get secondaryDim;
  DynamicColor get onSecondary;
  DynamicColor get secondaryContainer;
  DynamicColor get onSecondaryContainer;

  // ////////////////////////////////////////////////////////////////
  // Tertiaries [T] //
  // ////////////////////////////////////////////////////////////////
  DynamicColor get tertiary;
  DynamicColor? get tertiaryDim;
  DynamicColor get onTertiary;
  DynamicColor get tertiaryContainer;
  DynamicColor get onTertiaryContainer;

  // ////////////////////////////////////////////////////////////////
  // Errors [E] //
  // ////////////////////////////////////////////////////////////////
  DynamicColor get error;
  DynamicColor? get errorDim;
  DynamicColor get onError;
  DynamicColor get errorContainer;
  DynamicColor get onErrorContainer;

  // ////////////////////////////////////////////////////////////////
  // Primary Fixed Colors [PF] //
  // ////////////////////////////////////////////////////////////////
  DynamicColor get primaryFixed;
  DynamicColor get primaryFixedDim;
  DynamicColor get onPrimaryFixed;
  DynamicColor get onPrimaryFixedVariant;

  // ////////////////////////////////////////////////////////////////
  // Secondary Fixed Colors [QF] //
  // ////////////////////////////////////////////////////////////////
  DynamicColor get secondaryFixed;
  DynamicColor get secondaryFixedDim;
  DynamicColor get onSecondaryFixed;
  DynamicColor get onSecondaryFixedVariant;

  // ////////////////////////////////////////////////////////////////
  // Tertiary Fixed Colors [TF] //
  // ////////////////////////////////////////////////////////////////
  DynamicColor get tertiaryFixed;
  DynamicColor get tertiaryFixedDim;
  DynamicColor get onTertiaryFixed;
  DynamicColor get onTertiaryFixedVariant;

  // ////////////////////////////////////////////////////////////////
  // Other //
  // ////////////////////////////////////////////////////////////////
  DynamicColor highestSurface(DynamicScheme scheme);

  // ////////////////////////////////////////////////////////////////
  // Color value calculations //
  // ////////////////////////////////////////////////////////////////
  Hct getHct(DynamicScheme scheme, DynamicColor color);

  double getTone(DynamicScheme scheme, DynamicColor color);

  // ////////////////////////////////////////////////////////////////
  // Scheme Palettes //
  // ////////////////////////////////////////////////////////////////
  TonalPalette getPrimaryPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  );

  TonalPalette getSecondaryPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  );

  TonalPalette getTertiaryPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  );

  TonalPalette getNeutralPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  );

  TonalPalette getNeutralVariantPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  );

  TonalPalette getErrorPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  );
}
