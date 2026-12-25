package com.m3e.uikit.theme

import androidx.compose.material3.Typography
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp

/** Material's own styles, which the kit's start from. */
private val MaterialDefaults = Typography()

/**
 * This typography with every style, emphasized ones included, in
 * [fontFamily]: what Flutter's `TextTheme.apply(fontFamily:)` does for the
 * Flutter kit's theme.
 */
internal fun Typography.withFontFamily(fontFamily: FontFamily): Typography = copy(
    displayLarge = displayLarge.copy(fontFamily = fontFamily),
    displayMedium = displayMedium.copy(fontFamily = fontFamily),
    displaySmall = displaySmall.copy(fontFamily = fontFamily),
    headlineLarge = headlineLarge.copy(fontFamily = fontFamily),
    headlineMedium = headlineMedium.copy(fontFamily = fontFamily),
    headlineSmall = headlineSmall.copy(fontFamily = fontFamily),
    titleLarge = titleLarge.copy(fontFamily = fontFamily),
    titleMedium = titleMedium.copy(fontFamily = fontFamily),
    titleSmall = titleSmall.copy(fontFamily = fontFamily),
    bodyLarge = bodyLarge.copy(fontFamily = fontFamily),
    bodyMedium = bodyMedium.copy(fontFamily = fontFamily),
    bodySmall = bodySmall.copy(fontFamily = fontFamily),
    labelLarge = labelLarge.copy(fontFamily = fontFamily),
    labelMedium = labelMedium.copy(fontFamily = fontFamily),
    labelSmall = labelSmall.copy(fontFamily = fontFamily),
    displayLargeEmphasized = displayLargeEmphasized.copy(fontFamily = fontFamily),
    displayMediumEmphasized = displayMediumEmphasized.copy(fontFamily = fontFamily),
    displaySmallEmphasized = displaySmallEmphasized.copy(fontFamily = fontFamily),
    headlineLargeEmphasized = headlineLargeEmphasized.copy(fontFamily = fontFamily),
    headlineMediumEmphasized = headlineMediumEmphasized.copy(fontFamily = fontFamily),
    headlineSmallEmphasized = headlineSmallEmphasized.copy(fontFamily = fontFamily),
    titleLargeEmphasized = titleLargeEmphasized.copy(fontFamily = fontFamily),
    titleMediumEmphasized = titleMediumEmphasized.copy(fontFamily = fontFamily),
    titleSmallEmphasized = titleSmallEmphasized.copy(fontFamily = fontFamily),
    bodyLargeEmphasized = bodyLargeEmphasized.copy(fontFamily = fontFamily),
    bodyMediumEmphasized = bodyMediumEmphasized.copy(fontFamily = fontFamily),
    bodySmallEmphasized = bodySmallEmphasized.copy(fontFamily = fontFamily),
    labelLargeEmphasized = labelLargeEmphasized.copy(fontFamily = fontFamily),
    labelMediumEmphasized = labelMediumEmphasized.copy(fontFamily = fontFamily),
    labelSmallEmphasized = labelSmallEmphasized.copy(fontFamily = fontFamily),
)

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
