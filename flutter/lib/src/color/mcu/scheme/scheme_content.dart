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
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/scheme/SchemeContent.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

import '../dynamiccolor/color_spec.dart';
import '../dynamiccolor/color_specs.dart';
import '../dynamiccolor/dynamic_scheme.dart';
import '../dynamiccolor/variant.dart';
import '../hct/hct.dart';
import '../palettes/tonal_palette.dart';

/// A scheme that places the source color in Scheme.primaryContainer.
///
/// Primary Container is the source color, adjusted for color relativity. It maintains constant
/// appearance in light mode and dark mode. This adds ~5 tone in light mode, and subtracts ~5 tone in
/// dark mode.
///
/// Tertiary Container is an analogous color, specifically, the analog of a color wheel divided into
/// 6, and the precise analog is the one found by increasing hue. This is a scientifically grounded
/// equivalent to rotating hue clockwise by 60 degrees. It also maintains constant appearance.
class SchemeContent extends DynamicScheme {
  /// The Kotlin primary constructor, taking a list of source colors.
  SchemeContent(
    List<Hct> sourceColorHctList,
    bool isDark,
    double contrastLevel, {
    super.specVersion = DynamicScheme.DEFAULT_SPEC_VERSION,
    super.platform = DynamicScheme.DEFAULT_PLATFORM,
  }) : super(
         sourceColorHctList,
         Variant.CONTENT,
         isDark,
         contrastLevel,
         ColorSpecs.get(specVersion).getPrimaryPalette(
           Variant.CONTENT,
           sourceColorHctList.first,
           isDark,
           platform,
           contrastLevel,
         ),
         ColorSpecs.get(specVersion).getSecondaryPalette(
           Variant.CONTENT,
           sourceColorHctList.first,
           isDark,
           platform,
           contrastLevel,
         ),
         (sourceColorHctList.length > 1 &&
                 platform == Platform.WATCH &&
                 sourceColorHctList[0].toInt() != sourceColorHctList[1].toInt())
             ? TonalPalette.fromHueAndChroma(
                 sourceColorHctList[1].hue,
                 sourceColorHctList[1].chroma,
               )
             : ColorSpecs.get(specVersion).getTertiaryPalette(
                 Variant.CONTENT,
                 sourceColorHctList.first,
                 isDark,
                 platform,
                 contrastLevel,
               ),
         ColorSpecs.get(specVersion).getNeutralPalette(
           Variant.CONTENT,
           sourceColorHctList.first,
           isDark,
           platform,
           contrastLevel,
         ),
         ColorSpecs.get(specVersion).getNeutralVariantPalette(
           Variant.CONTENT,
           sourceColorHctList.first,
           isDark,
           platform,
           contrastLevel,
         ),
         ColorSpecs.get(specVersion).getErrorPalette(
           Variant.CONTENT,
           sourceColorHctList.first,
           isDark,
           platform,
           contrastLevel,
         ),
       );

  /// The Kotlin secondary constructor, taking a single source color.
  SchemeContent.fromHct(
    Hct sourceColorHct,
    bool isDark,
    double contrastLevel, {
    SpecVersion specVersion = DynamicScheme.DEFAULT_SPEC_VERSION,
    Platform platform = DynamicScheme.DEFAULT_PLATFORM,
  }) : this(
         [sourceColorHct],
         isDark,
         contrastLevel,
         specVersion: specVersion,
         platform: platform,
       );
}
