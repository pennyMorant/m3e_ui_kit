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
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/dynamiccolor/ColorSpecs.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

// ignore_for_file: non_constant_identifier_names

import 'color_spec.dart';
import 'color_spec_2021.dart';
import 'color_spec_2025.dart';
import 'color_spec_2026.dart';

/// A utility class to get the correct color spec for a given spec version.
abstract final class ColorSpecs {
  static final ColorSpec _SPEC_2021 = ColorSpec2021();
  static final ColorSpec _SPEC_2025 = ColorSpec2025();
  static final ColorSpec _SPEC_2026 = ColorSpec2026();

  /// Kotlin overloads `get()`, `get(specVersion)` and `get(specVersion, isExtendedFidelity)`,
  /// merged into optional positional parameters with the values those overloads pass.
  static ColorSpec get([
    SpecVersion specVersion = SpecVersion.SPEC_2021,
    bool isExtendedFidelity = false,
  ]) {
    return switch (specVersion) {
      SpecVersion.SPEC_2025 => _SPEC_2025,
      SpecVersion.SPEC_2026 => _SPEC_2026,
      _ => _SPEC_2021,
    };
  }
}
