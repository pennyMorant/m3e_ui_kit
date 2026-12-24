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
 * e7dd2e6b54aa (kotlin/dynamiccolor/Variant.kt); package moved under com.m3e.uikit.color.mcu,
 * top-level declarations made internal, JVM-only calls replaced for
 * Kotlin Multiplatform (see utils/KmpCompat.kt).
 */
package com.m3e.uikit.color.mcu.dynamiccolor

/** Themes for Dynamic Color. */
internal enum class Variant {
  MONOCHROME,
  NEUTRAL,
  TONAL_SPOT,
  VIBRANT,
  EXPRESSIVE,
  FIDELITY,
  CONTENT,
  RAINBOW,
  FRUIT_SALAD,
  CMF,
}
