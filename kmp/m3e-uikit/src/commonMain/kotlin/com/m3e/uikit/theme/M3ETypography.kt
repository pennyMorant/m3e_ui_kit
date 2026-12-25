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
 * The kit's type scale: Material's 15 styles at Material's sizes, with 0
 * letter spacing for mixed CJK and Latin text and heavier display, headline
 * and title weights. The kit's type roles ([M3ETypography]) are built from
 * it. Material's components keep Compose's own scale unless the app passes
 * this one to [M3ETheme]'s `typography`.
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
 *
 * [M3ETheme] builds them with [from] from its base typography and provides
 * them through [LocalM3ETypography]; read them with
 * [M3EThemeTokens.typography]. The sizes below are those [from] gives with
 * [M3EBaseTypography], as font size / line height in sp.
 *
 * @property pageTitle top-level page titles ([com.m3e.uikit.shell.M3EShellAppBar]):
 *   `headlineMedium`, 28/36 bold.
 * @property secondaryPageTitle secondary screen and dialog titles:
 *   `titleLarge`, 22/28 semibold.
 * @property amountInput the amount being typed ([com.m3e.uikit.components.M3EAmountField]):
 *   `displaySmall`, 36/44 bold, tabular figures.
 * @property heroMetric the main figure of a hero card: `headlineLarge`,
 *   32/40 bold, tabular figures.
 * @property featuredMetric a featured figure: `headlineMedium`, 28/36 bold,
 *   tabular figures.
 * @property supportingMetric a tile's figure ([com.m3e.uikit.primitives.M3EStatBentoCard]):
 *   `headlineSmall` in bold, 24/32, tabular figures.
 * @property sectionTitle section headers and bottom sheet titles:
 *   `titleMedium` at 18/24 semibold.
 * @property cardTitle card titles: `titleMedium`, 16/24 semibold.
 * @property compactMetric a small figure (slider and chart readouts):
 *   `titleMedium`, 16/24 semibold, tabular figures.
 * @property listTitle list row titles: `titleSmall`, 14/20 semibold.
 * @property prominentBody larger body text: `bodyLarge`, 16/24.
 * @property body body text: `bodyMedium`, 14/20.
 * @property supporting supporting text and row subtitles: `bodySmall`, 12/16.
 * @property label labels: `labelLarge`, 14/20 semibold.
 * @property supportingLabel field labels and small captions: `labelMedium`,
 *   12/16 semibold.
 * @property chipLabel chip and bar labels: `labelSmall`, 11/16 semibold.
 * @property segmentLabel segmented control and nav bar labels:
 *   `labelMedium`, 12/16 semibold.
 * @property actionLabel button labels: `labelLarge`, 14/20 semibold.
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

        /**
         * The roles taken from [base]'s styles, as listed on [M3ETypography].
         *
         * @param base the Material typography the roles start from;
         *   [M3EBaseTypography] by default.
         */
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

/**
 * The [M3ETypography] that [M3ETheme] provides; read it through
 * [M3EThemeTokens.typography]. Outside an [M3ETheme] it holds the roles of
 * [M3EBaseTypography].
 */
val LocalM3ETypography = staticCompositionLocalOf { M3ETypography.from() }
