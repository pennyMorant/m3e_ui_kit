package com.m3e.uikit.theme

import androidx.compose.material3.Typography
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp

/** Material's own styles, which the kit's start from. */
private val MaterialDefaults = Typography()

/**
 * Base Material 3 15-slot typography scale with letterSpacing = 0.sp
 * for clean CJK / Latin mixed rendering.
 *
 * Each slot is Material's style with the kit's size, line height, weight and
 * letter spacing, so it keeps what Material's styles carry besides: the line
 * height centred and not trimmed (`LineHeightStyle(Center, Trim.None)`) and
 * the platform text style. A bare TextStyle has neither, and Compose then
 * trims the line height above the first line and below the last, so a
 * one-line 14/20 body measured about 16sp instead of 20 (Flutter's is 20).
 */
val M3EBaseTypography = Typography(
    displayLarge = MaterialDefaults.displayLarge.copy(
        fontSize = 57.sp,
        lineHeight = 64.sp,
        fontWeight = FontWeight.Normal,
        letterSpacing = 0.sp,
    ),
    displayMedium = MaterialDefaults.displayMedium.copy(
        fontSize = 45.sp,
        lineHeight = 52.sp,
        fontWeight = FontWeight.Normal,
        letterSpacing = 0.sp,
    ),
    displaySmall = MaterialDefaults.displaySmall.copy(
        fontSize = 36.sp,
        lineHeight = 44.sp,
        fontWeight = FontWeight.Bold,
        letterSpacing = 0.sp,
    ),
    headlineLarge = MaterialDefaults.headlineLarge.copy(
        fontSize = 32.sp,
        lineHeight = 40.sp,
        fontWeight = FontWeight.Bold,
        letterSpacing = 0.sp,
    ),
    headlineMedium = MaterialDefaults.headlineMedium.copy(
        fontSize = 28.sp,
        lineHeight = 36.sp,
        fontWeight = FontWeight.Bold,
        letterSpacing = 0.sp,
    ),
    headlineSmall = MaterialDefaults.headlineSmall.copy(
        fontSize = 24.sp,
        lineHeight = 32.sp,
        fontWeight = FontWeight.SemiBold,
        letterSpacing = 0.sp,
    ),
    titleLarge = MaterialDefaults.titleLarge.copy(
        fontSize = 22.sp,
        lineHeight = 28.sp,
        fontWeight = FontWeight.SemiBold,
        letterSpacing = 0.sp,
    ),
    titleMedium = MaterialDefaults.titleMedium.copy(
        fontSize = 16.sp,
        lineHeight = 24.sp,
        fontWeight = FontWeight.SemiBold,
        letterSpacing = 0.sp,
    ),
    titleSmall = MaterialDefaults.titleSmall.copy(
        fontSize = 14.sp,
        lineHeight = 20.sp,
        fontWeight = FontWeight.SemiBold,
        letterSpacing = 0.sp,
    ),
    bodyLarge = MaterialDefaults.bodyLarge.copy(
        fontSize = 16.sp,
        lineHeight = 24.sp,
        fontWeight = FontWeight.Normal,
        letterSpacing = 0.sp,
    ),
    bodyMedium = MaterialDefaults.bodyMedium.copy(
        fontSize = 14.sp,
        lineHeight = 20.sp,
        fontWeight = FontWeight.Normal,
        letterSpacing = 0.sp,
    ),
    bodySmall = MaterialDefaults.bodySmall.copy(
        fontSize = 12.sp,
        lineHeight = 16.sp,
        fontWeight = FontWeight.Normal,
        letterSpacing = 0.sp,
    ),
    labelLarge = MaterialDefaults.labelLarge.copy(
        fontSize = 14.sp,
        lineHeight = 20.sp,
        fontWeight = FontWeight.SemiBold,
        letterSpacing = 0.sp,
    ),
    labelMedium = MaterialDefaults.labelMedium.copy(
        fontSize = 12.sp,
        lineHeight = 16.sp,
        fontWeight = FontWeight.SemiBold,
        letterSpacing = 0.sp,
    ),
    labelSmall = MaterialDefaults.labelSmall.copy(
        fontSize = 11.sp,
        lineHeight = 16.sp,
        fontWeight = FontWeight.SemiBold,
        letterSpacing = 0.sp,
    ),
)

/**
 * 18 semantic typography roles, as the Flutter kit's `M3ETypography`.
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
