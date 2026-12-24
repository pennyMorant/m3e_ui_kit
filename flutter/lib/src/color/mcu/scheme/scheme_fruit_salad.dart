/*
 * Copyright 2023 Google LLC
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
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/scheme/SchemeFruitSalad.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

import '../dynamiccolor/color_spec.dart';
import '../dynamiccolor/color_specs.dart';
import '../dynamiccolor/dynamic_scheme.dart';
import '../dynamiccolor/variant.dart';
import '../hct/hct.dart';

/// A playful theme - the source color's hue does not appear in the theme.
class SchemeFruitSalad extends DynamicScheme {
  /// The Kotlin primary constructor, taking a list of source colors.
  SchemeFruitSalad(
    List<Hct> sourceColorHctList,
    bool isDark,
    double contrastLevel, {
    super.specVersion = DynamicScheme.DEFAULT_SPEC_VERSION,
    super.platform = DynamicScheme.DEFAULT_PLATFORM,
  }) : super(
         sourceColorHctList,
         Variant.FRUIT_SALAD,
         isDark,
         contrastLevel,
         ColorSpecs.get(specVersion).getPrimaryPalette(
           Variant.FRUIT_SALAD,
           sourceColorHctList.first,
           isDark,
           platform,
           contrastLevel,
         ),
         ColorSpecs.get(specVersion).getSecondaryPalette(
           Variant.FRUIT_SALAD,
           sourceColorHctList.first,
           isDark,
           platform,
           contrastLevel,
         ),
         ColorSpecs.get(specVersion).getTertiaryPalette(
           Variant.FRUIT_SALAD,
           sourceColorHctList.first,
           isDark,
           platform,
           contrastLevel,
         ),
         ColorSpecs.get(specVersion).getNeutralPalette(
           Variant.FRUIT_SALAD,
           sourceColorHctList.first,
           isDark,
           platform,
           contrastLevel,
         ),
         ColorSpecs.get(specVersion).getNeutralVariantPalette(
           Variant.FRUIT_SALAD,
           sourceColorHctList.first,
           isDark,
           platform,
           contrastLevel,
         ),
         ColorSpecs.get(specVersion).getErrorPalette(
           Variant.FRUIT_SALAD,
           sourceColorHctList.first,
           isDark,
           platform,
           contrastLevel,
         ),
       );

  /// The Kotlin secondary constructor, taking a single source color.
  SchemeFruitSalad.fromHct(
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
