/*
 * Copyright 2015 The Android Open Source Project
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
 * Modified for m3e_ui_kit: the parts of androidx.core 1.20.0 that material3's
 * colour code uses (androidx/core/graphics/ColorUtils.java and Color.kt),
 * translated to Kotlin. android.graphics.Color.rgb is written out as its bit
 * arithmetic, so this code also runs in JVM unit tests.
 */
package com.m3e.uikit.flutter.colorutil

import androidx.annotation.ColorInt

internal object ColorUtils {
    /**
     * Converts a color from CIE XYZ to its RGB representation.
     *
     * This method expects the XYZ representation to use the D65 illuminant and the CIE 2° Standard
     * Observer (1931).
     *
     * @param x X component value [0, 95.047)
     * @param y Y component value [0, 100)
     * @param z Z component value [0, 108.883)
     * @return int containing the RGB representation
     */
    @ColorInt
    fun XYZToColor(x: Double, y: Double, z: Double): Int {
        var r = (x * 3.2406 + y * -1.5372 + z * -0.4986) / 100
        var g = (x * -0.9689 + y * 1.8758 + z * 0.0415) / 100
        var b = (x * 0.0557 + y * -0.2040 + z * 1.0570) / 100

        r = if (r > 0.0031308) 1.055 * Math.pow(r, 1 / 2.4) - 0.055 else 12.92 * r
        g = if (g > 0.0031308) 1.055 * Math.pow(g, 1 / 2.4) - 0.055 else 12.92 * g
        b = if (b > 0.0031308) 1.055 * Math.pow(b, 1 / 2.4) - 0.055 else 12.92 * b

        return rgb(
            constrain(Math.round(r * 255).toInt(), 0, 255),
            constrain(Math.round(g * 255).toInt(), 0, 255),
            constrain(Math.round(b * 255).toInt(), 0, 255),
        )
    }

    private fun constrain(amount: Int, low: Int, high: Int): Int =
        if (amount < low) low else Math.min(amount, high)

    /** android.graphics.Color.rgb */
    @ColorInt
    private fun rgb(red: Int, green: Int, blue: Int): Int =
        (0xff shl 24) or (red shl 16) or (green shl 8) or blue
}

/** androidx.core.graphics.red */
internal inline val @receiver:ColorInt Int.red: Int
    get() = (this shr 16) and 0xff

/** androidx.core.graphics.green */
internal inline val @receiver:ColorInt Int.green: Int
    get() = (this shr 8) and 0xff

/** androidx.core.graphics.blue */
internal inline val @receiver:ColorInt Int.blue: Int
    get() = this and 0xff
