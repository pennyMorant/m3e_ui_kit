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
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/dislike/DislikeAnalyzer.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

import '../hct/hct.dart';
import '../utils/kotlin_math.dart';

/// Check and/or fix universally disliked colors.
///
/// Color science studies of color preference indicate universal distaste for dark yellow-greens, and
/// also show this is correlated to distate for biological waste and rotting food.
///
/// See Palmer and Schloss, 2010 or Schloss and Palmer's Chapter 21 in Handbook of Color Psychology
/// (2015).
abstract final class DislikeAnalyzer {
  /// Returns true if color is disliked.
  ///
  /// Disliked is defined as a dark yellow-green that is not neutral.
  static bool isDisliked(Hct hct) {
    final huePasses =
        kotlinRound(hct.hue) >= 90.0 && kotlinRound(hct.hue) <= 111.0;
    final chromaPasses = kotlinRound(hct.chroma) > 16.0;
    final tonePasses = kotlinRound(hct.tone) < 65.0;
    return huePasses && chromaPasses && tonePasses;
  }

  /// If color is disliked, lighten it to make it likable.
  static Hct fixIfDisliked(Hct hct) =>
      isDisliked(hct) ? Hct.from(hct.hue, hct.chroma, 70.0) : hct;
}
