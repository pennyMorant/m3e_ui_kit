package com.m3e.uikit.theme

import androidx.compose.material3.ColorScheme
import androidx.compose.ui.graphics.Color

enum class M3EMetricTone {
    Primary,
    Positive,
    Secondary,
    Compliance,
    Neutral,
}

object M3EMetricTileStyle {
    fun accent(scheme: ColorScheme, tone: M3EMetricTone): Color = when (tone) {
        M3EMetricTone.Primary, M3EMetricTone.Compliance -> scheme.primary
        M3EMetricTone.Positive -> scheme.tertiary
        M3EMetricTone.Secondary, M3EMetricTone.Neutral -> scheme.secondary
    }

    fun background(
        scheme: ColorScheme,
        tone: M3EMetricTone,
        selected: Boolean = false,
    ): Color {
        if (!selected) return scheme.surfaceContainerLow
        return when (tone) {
            M3EMetricTone.Primary, M3EMetricTone.Compliance -> scheme.primaryContainer
            M3EMetricTone.Positive -> scheme.tertiaryContainer
            M3EMetricTone.Secondary, M3EMetricTone.Neutral -> scheme.secondaryContainer
        }
    }

    fun iconBackground(
        scheme: ColorScheme,
        tone: M3EMetricTone,
        selected: Boolean = false,
    ): Color = accent(scheme, tone).copy(alpha = if (selected) 0.20f else 0.14f)

    fun chipBackground(isDark: Boolean, color: Color): Color =
        color.copy(alpha = if (isDark) 0.18f else 0.12f)
}
