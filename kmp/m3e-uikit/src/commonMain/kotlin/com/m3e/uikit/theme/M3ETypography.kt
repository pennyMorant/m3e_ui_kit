package com.m3e.uikit.theme

import androidx.compose.material3.Typography
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp

/**
 * Base Material 3 15-slot typography scale with letterSpacing = 0.sp
 * for clean CJK / Latin mixed rendering.
 */
val M3EBaseTypography = Typography(
    displayLarge = TextStyle(
        fontSize = 57.sp,
        lineHeight = 64.sp,
        fontWeight = FontWeight.Normal,
        letterSpacing = 0.sp,
    ),
    displayMedium = TextStyle(
        fontSize = 45.sp,
        lineHeight = 52.sp,
        fontWeight = FontWeight.Normal,
        letterSpacing = 0.sp,
    ),
    displaySmall = TextStyle(
        fontSize = 36.sp,
        lineHeight = 44.sp,
        fontWeight = FontWeight.Bold,
        letterSpacing = 0.sp,
    ),
    headlineLarge = TextStyle(
        fontSize = 32.sp,
        lineHeight = 40.sp,
        fontWeight = FontWeight.Bold,
        letterSpacing = 0.sp,
    ),
    headlineMedium = TextStyle(
        fontSize = 28.sp,
        lineHeight = 36.sp,
        fontWeight = FontWeight.Bold,
        letterSpacing = 0.sp,
    ),
    headlineSmall = TextStyle(
        fontSize = 24.sp,
        lineHeight = 32.sp,
        fontWeight = FontWeight.SemiBold,
        letterSpacing = 0.sp,
    ),
    titleLarge = TextStyle(
        fontSize = 22.sp,
        lineHeight = 28.sp,
        fontWeight = FontWeight.SemiBold,
        letterSpacing = 0.sp,
    ),
    titleMedium = TextStyle(
        fontSize = 16.sp,
        lineHeight = 24.sp,
        fontWeight = FontWeight.SemiBold,
        letterSpacing = 0.sp,
    ),
    titleSmall = TextStyle(
        fontSize = 14.sp,
        lineHeight = 20.sp,
        fontWeight = FontWeight.SemiBold,
        letterSpacing = 0.sp,
    ),
    bodyLarge = TextStyle(
        fontSize = 16.sp,
        lineHeight = 24.sp,
        fontWeight = FontWeight.Normal,
        letterSpacing = 0.sp,
    ),
    bodyMedium = TextStyle(
        fontSize = 14.sp,
        lineHeight = 20.sp,
        fontWeight = FontWeight.Normal,
        letterSpacing = 0.sp,
    ),
    bodySmall = TextStyle(
        fontSize = 12.sp,
        lineHeight = 16.sp,
        fontWeight = FontWeight.Normal,
        letterSpacing = 0.sp,
    ),
    labelLarge = TextStyle(
        fontSize = 14.sp,
        lineHeight = 20.sp,
        fontWeight = FontWeight.SemiBold,
        letterSpacing = 0.sp,
    ),
    labelMedium = TextStyle(
        fontSize = 12.sp,
        lineHeight = 16.sp,
        fontWeight = FontWeight.SemiBold,
        letterSpacing = 0.sp,
    ),
    labelSmall = TextStyle(
        fontSize = 11.sp,
        lineHeight = 16.sp,
        fontWeight = FontWeight.SemiBold,
        letterSpacing = 0.sp,
    ),
)

/**
 * 18 semantic typography roles matching Flutter's `AppTypography`.
 * All metric / financial roles enable OpenType tabular figures (`tnum`).
 */
@Immutable
data class M3ETypography(
    val pageTitle: TextStyle,
    val secondaryPageTitle: TextStyle,
    val amountInput: TextStyle,
    val heroMetric: TextStyle,
    val featuredMetric: TextStyle,
    val supportingMetric: TextStyle,
    val sectionTitle: TextStyle,
    val cardTitle: TextStyle,
    val compactMetric: TextStyle,
    val listTitle: TextStyle,
    val prominentBody: TextStyle,
    val body: TextStyle,
    val supporting: TextStyle,
    val label: TextStyle,
    val supportingLabel: TextStyle,
    val chipLabel: TextStyle,
    val segmentLabel: TextStyle,
    val actionLabel: TextStyle,
) {
    companion object {
        private const val TABULAR_FIGURES = "tnum"

        fun from(base: Typography = M3EBaseTypography): M3ETypography = M3ETypography(
            pageTitle = base.headlineMedium,
            secondaryPageTitle = base.titleLarge,
            amountInput = base.displaySmall.copy(fontFeatureSettings = TABULAR_FIGURES),
            heroMetric = base.headlineLarge.copy(fontFeatureSettings = TABULAR_FIGURES),
            featuredMetric = base.headlineMedium.copy(fontFeatureSettings = TABULAR_FIGURES),
            supportingMetric = base.headlineSmall.copy(
                fontWeight = FontWeight.Bold,
                fontFeatureSettings = TABULAR_FIGURES,
            ),
            sectionTitle = base.titleMedium.copy(
                fontSize = 18.sp,
                lineHeight = 24.sp,
                fontWeight = FontWeight.SemiBold,
            ),
            cardTitle = base.titleMedium,
            compactMetric = base.titleMedium.copy(fontFeatureSettings = TABULAR_FIGURES),
            listTitle = base.titleSmall,
            prominentBody = base.bodyLarge,
            body = base.bodyMedium,
            supporting = base.bodySmall,
            label = base.labelLarge,
            supportingLabel = base.labelMedium,
            chipLabel = base.labelSmall,
            segmentLabel = base.labelMedium,
            actionLabel = base.labelLarge,
        )
    }
}

val LocalM3ETypography = staticCompositionLocalOf { M3ETypography.from() }
