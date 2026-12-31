package com.m3e.uikit.ui

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PixelMap
import kotlin.math.abs

/** Whether this pixel is [other], give or take [tolerance] per channel. */
internal fun Color.isNear(other: Color, tolerance: Float = 0.03f): Boolean =
    abs(red - other.red) <= tolerance &&
        abs(green - other.green) <= tolerance &&
        abs(blue - other.blue) <= tolerance &&
        abs(alpha - other.alpha) <= tolerance

/** How far this colour is from [other]: the sum of the channels' differences. */
internal fun Color.distanceTo(other: Color): Float =
    abs(red - other.red) + abs(green - other.green) + abs(blue - other.blue)

/** The pixel at ([x], [y]) in pixels, rounded down. */
internal operator fun PixelMap.get(x: Float, y: Float): Color = this[x.toInt(), y.toInt()]

/** How many pixels in the rectangle [left, right) x [top, bottom) [match]. */
internal fun PixelMap.count(left: Int, top: Int, right: Int, bottom: Int, match: (Color) -> Boolean): Int {
    var n = 0
    for (y in top.coerceAtLeast(0) until bottom.coerceAtMost(height)) {
        for (x in left.coerceAtLeast(0) until right.coerceAtMost(width)) {
            if (match(this[x, y])) n++
        }
    }
    return n
}
