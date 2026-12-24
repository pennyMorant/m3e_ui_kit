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
 * Modified for m3e_ui_kit: vendored from material-color-utilities
 * e7dd2e6b54aa (kotlin/dislike/DislikeAnalyzer.kt); package moved under com.m3e.uikit.color.mcu,
 * top-level declarations made internal, JVM-only calls replaced for
 * Kotlin Multiplatform (see utils/KmpCompat.kt).
 */
package com.m3e.uikit.color.mcu.dislike

import com.m3e.uikit.color.mcu.hct.Hct
import kotlin.math.round

/**
 * Check and/or fix universally disliked colors.
 *
 * Color science studies of color preference indicate universal distaste for dark yellow-greens, and
 * also show this is correlated to distate for biological waste and rotting food.
 *
 * See Palmer and Schloss, 2010 or Schloss and Palmer's Chapter 21 in Handbook of Color Psychology
 * (2015).
 */
internal object DislikeAnalyzer {
  /**
   * Returns true if color is disliked.
   *
   * Disliked is defined as a dark yellow-green that is not neutral.
   */
  fun isDisliked(hct: Hct): Boolean {
    val huePasses = round(hct.hue) >= 90.0 && round(hct.hue) <= 111.0
    val chromaPasses = round(hct.chroma) > 16.0
    val tonePasses = round(hct.tone) < 65.0
    return huePasses && chromaPasses && tonePasses
  }

  /** If color is disliked, lighten it to make it likable. */
  fun fixIfDisliked(hct: Hct): Hct =
    if (isDisliked(hct)) {
      Hct.from(hct.hue, hct.chroma, 70.0)
    } else {
      hct
    }
}
