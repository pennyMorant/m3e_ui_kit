package com.m3e.uikit.theme

import androidx.compose.material3.ColorScheme
import androidx.compose.ui.graphics.Color

/** The accent of a [com.m3e.uikit.primitives.M3EStatBentoCard]. */
enum class M3EMetricTone {
    Primary,
    Positive,
    Secondary,
    Neutral,
}

internal object M3EMetricTileStyle {
    fun accent(scheme: ColorScheme, tone: M3EMetricTone): Color = when (tone) {
        M3EMetricTone.Primary -> scheme.primary
        M3EMetricTone.Positive -> scheme.tertiary
        M3EMetricTone.Secondary, M3EMetricTone.Neutral -> scheme.secondary
    }
}
