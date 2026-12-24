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
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/scheme/SchemeFidelity.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

import '../dynamiccolor/color_spec.dart';
import '../dynamiccolor/color_specs.dart';
import '../dynamiccolor/dynamic_scheme.dart';
import '../dynamiccolor/variant.dart';
import '../hct/hct.dart';

/// A scheme that places the source color in Scheme.primaryContainer.
///
/// Primary Container is the source color, adjusted for color relativity. It maintains constant
/// appearance in light mode and dark mode. This adds ~5 tone in light mode, and subtracts ~5 tone in
/// dark mode.
///
/// Tertiary Container is the complement to the source color, using TemperatureCache. It also
/// maintains constant appearance.
class SchemeFidelity extends DynamicScheme {
  /// The Kotlin primary constructor, taking a list of source colors.
  SchemeFidelity(
    List<Hct> sourceColorHctList,
    bool isDark,
    double contrastLevel, {
    super.specVersion = DynamicScheme.DEFAULT_SPEC_VERSION,
    super.platform = DynamicScheme.DEFAULT_PLATFORM,
  }) : super(
         sourceColorHctList,
         Variant.FIDELITY,
         isDark,
         contrastLevel,
         ColorSpecs.get(specVersion).getPrimaryPalette(
           Variant.FIDELITY,
           sourceColorHctList.first,
           isDark,
           platform,
           contrastLevel,
         ),
         ColorSpecs.get(specVersion).getSecondaryPalette(
           Variant.FIDELITY,
           sourceColorHctList.first,
           isDark,
           platform,
           contrastLevel,
         ),
         ColorSpecs.get(specVersion).getTertiaryPalette(
           Variant.FIDELITY,
           sourceColorHctList.first,
           isDark,
           platform,
           contrastLevel,
         ),
         ColorSpecs.get(specVersion).getNeutralPalette(
           Variant.FIDELITY,
           sourceColorHctList.first,
           isDark,
           platform,
           contrastLevel,
         ),
         ColorSpecs.get(specVersion).getNeutralVariantPalette(
           Variant.FIDELITY,
           sourceColorHctList.first,
           isDark,
           platform,
           contrastLevel,
         ),
         ColorSpecs.get(specVersion).getErrorPalette(
           Variant.FIDELITY,
           sourceColorHctList.first,
           isDark,
           platform,
           contrastLevel,
         ),
       );

  /// The Kotlin secondary constructor, taking a single source color.
  SchemeFidelity.fromHct(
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
