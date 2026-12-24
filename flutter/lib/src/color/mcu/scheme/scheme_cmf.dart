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
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/scheme/SchemeCmf.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

import 'dart:math' as math;

import '../dynamiccolor/color_spec.dart';
import '../dynamiccolor/dynamic_scheme.dart';
import '../dynamiccolor/variant.dart';
import '../hct/hct.dart';
import '../palettes/tonal_palette.dart';

/// A Dynamic Color theme with 2 source colors.
class SchemeCmf extends DynamicScheme {
  /// The Kotlin primary constructor, taking a list of source colors.
  SchemeCmf(
    List<Hct> sourceColorHctList,
    bool isDark,
    double contrastLevel, {
    SpecVersion specVersion = SpecVersion.SPEC_2026,
    super.platform = DynamicScheme.DEFAULT_PLATFORM,
  }) : super(
         sourceColorHctList,
         Variant.CMF,
         isDark,
         contrastLevel,
         TonalPalette.fromHueAndChroma(
           sourceColorHctList.first.hue,
           sourceColorHctList.first.chroma,
         ),
         TonalPalette.fromHueAndChroma(
           sourceColorHctList.first.hue,
           sourceColorHctList.first.chroma * 0.5,
         ),
         _tertiaryPalette(sourceColorHctList),
         TonalPalette.fromHueAndChroma(
           sourceColorHctList.first.hue,
           sourceColorHctList.first.chroma * 0.2,
         ),
         TonalPalette.fromHueAndChroma(
           sourceColorHctList.first.hue,
           sourceColorHctList.first.chroma * 0.2,
         ),
         TonalPalette.fromHueAndChroma(
           _getErrorHue(
             sourceColorHctList.first.hue,
             _tertiaryPalette(sourceColorHctList).hue,
           ),
           // Kotlin `coerceAtLeast(50.0)`.
           math.max(sourceColorHctList.first.chroma, 50.0),
         ),
         specVersion: specVersion,
       ) {
    if (!(specVersion == SpecVersion.SPEC_2026)) {
      throw ArgumentError('SchemeCmf can only be used with spec version 2026.');
    }
  }

  /// The Kotlin secondary constructor, taking a single source color.
  SchemeCmf.fromHct(
    Hct sourceColorHct,
    bool isDark,
    double contrastLevel, {
    SpecVersion specVersion = SpecVersion.SPEC_2026,
    Platform platform = DynamicScheme.DEFAULT_PLATFORM,
  }) : this(
         [sourceColorHct],
         isDark,
         contrastLevel,
         specVersion: specVersion,
         platform: platform,
       );
}

double _getErrorHue(double primaryHue, double tertiaryHue) {
  if (primaryHue <= 8) {
    return tertiaryHue <= 24
        ? 28.0
        : tertiaryHue <= 32
        ? 16.0
        : 20.0;
  } else if (primaryHue <= 16) {
    return tertiaryHue <= 24
        ? 32.0
        : tertiaryHue <= 32
        ? 20.0
        : 24.0;
  } else if (primaryHue <= 20) {
    return tertiaryHue <= 28
        ? 32.0
        : tertiaryHue <= 32
        ? 24.0
        : 28.0;
  } else if (primaryHue <= 28) {
    return tertiaryHue <= 24 ? 32.0 : 16.0;
  } else if (primaryHue <= 32) {
    return tertiaryHue <= 20
        ? 24.0
        : tertiaryHue <= 28
        ? 16.0
        : 20.0;
  } else if (primaryHue <= 40) {
    return tertiaryHue > 20 && tertiaryHue <= 28 ? 16.0 : 24.0;
  } else if (primaryHue <= 152) {
    return tertiaryHue > 24 && tertiaryHue <= 36 ? 20.0 : 32.0;
  } else if (primaryHue <= 272) {
    return tertiaryHue > 20 && tertiaryHue <= 28 ? 16.0 : 24.0;
  } else {
    return tertiaryHue > 12 && tertiaryHue <= 28 ? 32.0 : 16.0;
  }
}

TonalPalette _tertiaryPalette(List<Hct> sourceColorHctList) {
  final sourceColorHct = sourceColorHctList.first;
  final secondarySourceColorHct = sourceColorHctList.length > 1
      ? sourceColorHctList[1]
      : sourceColorHct;
  if (sourceColorHct.toInt() == secondarySourceColorHct.toInt()) {
    return TonalPalette.fromHueAndChroma(
      sourceColorHct.hue,
      sourceColorHct.chroma * 0.75,
    );
  } else {
    return TonalPalette.fromHueAndChroma(
      secondarySourceColorHct.hue,
      secondarySourceColorHct.chroma,
    );
  }
}
