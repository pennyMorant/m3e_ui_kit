package com.m3e.uikit.platform

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.DrawScope

/**
 * Fills a stadium (pill) over the whole draw area with [fill] and casts a
 * soft drop shadow behind it, like a Flutter `BoxShadow`: [shadowColor]
 * blurred by [blurRadius] and moved down by [offsetY], both in pixels.
 *
 * Compose's common drawing API has no blur, so each platform draws it.
 */
internal expect fun DrawScope.drawStadiumWithShadow(
    fill: Color,
    shadowColor: Color,
    blurRadius: Float,
    offsetY: Float,
)

/** Skia's (and Flutter's) conversion from a blur radius to a Gaussian sigma. */
internal fun blurRadiusToSigma(radius: Float): Float = if (radius > 0f) radius * 0.57735f + 0.5f else 0f
