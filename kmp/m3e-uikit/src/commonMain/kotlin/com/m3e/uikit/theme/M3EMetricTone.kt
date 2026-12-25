package com.m3e.uikit.theme

import androidx.compose.material3.ColorScheme
import androidx.compose.ui.graphics.Color

/** The accent of a [com.m3e.uikit.primitives.M3EStatBentoCard]: the colour of its icon badge. */
enum class M3EMetricTone {
    /** The scheme's `primary`. */
    Primary,

    /** The scheme's `tertiary`, for a good figure. */
    Positive,

    /** The scheme's `secondary`. */
    Secondary,

    /** The scheme's `onSurfaceVariant`: no accent, for a figure that is neither good nor bad. */
    Neutral,
}

internal object M3EMetricTileStyle {
    fun accent(scheme: ColorScheme, tone: M3EMetricTone): Color = when (tone) {
        M3EMetricTone.Primary -> scheme.primary
        M3EMetricTone.Positive -> scheme.tertiary
        M3EMetricTone.Secondary -> scheme.secondary
        M3EMetricTone.Neutral -> scheme.onSurfaceVariant
    }
}
