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
 * Modified for m3e_ui_kit: vendored from material-color-utilities
 * e7dd2e6b54aa (kotlin/dynamiccolor/ColorSpecs.kt); package moved under com.m3e.uikit.color.mcu,
 * top-level declarations made internal, JVM-only calls replaced for
 * Kotlin Multiplatform (see utils/KmpCompat.kt).
 */
package com.m3e.uikit.color.mcu.dynamiccolor

import com.m3e.uikit.color.mcu.dynamiccolor.ColorSpec.SpecVersion

/** A utility class to get the correct color spec for a given spec version. */
internal object ColorSpecs {
  private val SPEC_2021: ColorSpec = ColorSpec2021()
  private val SPEC_2025: ColorSpec = ColorSpec2025()
  private val SPEC_2026: ColorSpec = ColorSpec2026()

  fun get(): ColorSpec {
    return get(SpecVersion.SPEC_2021)
  }

  fun get(specVersion: SpecVersion): ColorSpec {
    return get(specVersion, false)
  }

  fun get(specVersion: SpecVersion, isExtendedFidelity: Boolean): ColorSpec {
    return when (specVersion) {
      SpecVersion.SPEC_2025 -> SPEC_2025
      SpecVersion.SPEC_2026 -> SPEC_2026
      else -> SPEC_2021
    }
  }
}
