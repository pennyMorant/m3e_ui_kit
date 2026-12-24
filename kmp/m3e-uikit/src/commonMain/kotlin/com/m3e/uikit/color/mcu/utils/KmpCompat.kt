/*
 * The JVM-only calls the vendored Material Color Utilities makes, for Kotlin
 * Multiplatform common code. Results match the JVM's (and Android's), so
 * every target computes the same colours.
 */
package com.m3e.uikit.color.mcu.utils

import kotlin.math.abs
import kotlin.math.round

/** `java.lang.Math.toRadians`: the same constant and operation as OpenJDK. */
internal fun toRadians(angdeg: Double): Double = angdeg * 0.017453292519943295

/** `java.lang.Math.toDegrees`: the same constant and operation as OpenJDK. */
internal fun toDegrees(angrad: Double): Double = angrad * 57.29577951308232

/** `DecimalFormat("0.0").format(value)` (half-even), for `toString`s only. */
internal fun formatOneDecimal(value: Double): String {
    val tenths = round(abs(value) * 10.0).toLong()
    val sign = if (value < 0.0 && tenths != 0L) "-" else ""
    return "$sign${tenths / 10}.${tenths % 10}"
}
