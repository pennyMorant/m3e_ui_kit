package com.m3e.uikit.theme

import androidx.compose.material3.ColorScheme
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toArgb
import com.m3e.uikit.color.M3ESchemeVariant
import com.m3e.uikit.color.mcu.blend.Blend
import com.m3e.uikit.color.mcu.hct.Hct
import com.m3e.uikit.color.seedColorScheme

/**
 * Extended semantic M3 Expressive colors derived directly from the active [ColorScheme].
 *
 * Four-tier surface ladder: canvas (`surface`), card (`surfaceContainer`),
 * inset (`surfaceContainerHigh`) and track (`surfaceContainerHighest`),
 * each darker than the last in a light scheme and lighter in a dark one.
 * Their tones are the scheme's: the system's dynamic colors, or the seed
 * scheme's, whose spec and variant set them (a dark spec-2025 scheme's are
 * not the 6/12/17/22 of the 2021 spec).
 *
 * [M3ETheme] builds them with [from] and provides them through
 * [LocalM3EExtendedColors]; read them with [M3EThemeTokens.extendedColors].
 *
 * @property isLight whether these are a light scheme's colours.
 * @property scaffoldBg the page canvas: `surface`.
 * @property navigationBg the navigation bars' surface: `surfaceContainer`.
 * @property tintedCardColor the kit's own cards' surface (state cards,
 *   [M3ESegmentedCardList][com.m3e.uikit.components.M3ESegmentedCardList],
 *   bottom sheet, dialog): `surfaceContainer`. Material's `Card` keeps its
 *   own default.
 * @property insetSurfaceColor recessed surfaces inside cards (text fields,
 *   search bar, unselected pills): `surfaceContainerHigh`.
 * @property heroSurface a large hero card's surface: `primaryFixed` in a
 *   light scheme, `surfaceContainerHigh` in a dark one.
 * @property onHeroSurface the content colour on [heroSurface]:
 *   `onPrimaryFixed` light, `onSurface` dark.
 * @property accentCardSurface a secondary accent card's surface:
 *   `tertiaryFixed` light, `surfaceContainer` dark.
 * @property onAccentCardSurface the content colour on [accentCardSurface]:
 *   `onTertiaryFixed` light, `onSurface` dark.
 * @property subtleOutline a hairline for rare bordered elements:
 *   `outlineVariant` at 45% alpha light, 25% dark.
 * @property negativeAccent the accent for deficits and other negative,
 *   non-destructive states (a negative balance, an exceeded budget): the
 *   scheme's `error` harmonized toward `primary`, at tone 40 light and 80
 *   dark.
 * @property onNegativeAccent the content colour on [negativeAccent]: the same
 *   hue at tone 100 light, 20 dark.
 * @property negativeWash a soft wash of [negativeAccent] (16% alpha light,
 *   10% dark) for backgrounds and small warning icon containers.
 * @property negativeTrack a progress track for [negativeAccent] (24% alpha
 *   light, 22% dark).
 */
@Immutable
data class M3EExtendedColors(
    val isLight: Boolean,
    val scaffoldBg: Color,
    val navigationBg: Color,
    val tintedCardColor: Color,
    val insetSurfaceColor: Color,
    val heroSurface: Color,
    val onHeroSurface: Color,
    val accentCardSurface: Color,
    val onAccentCardSurface: Color,
    val subtleOutline: Color,
    val negativeAccent: Color,
    val onNegativeAccent: Color,
    val negativeWash: Color,
    val negativeTrack: Color,
) {
    companion object {
        /**
         * The extended colours of [scheme], as [M3ETheme] derives them.
         *
         * @param scheme the colour scheme the roles are taken from.
         * @param isLight whether [scheme] is a light scheme; it picks the
         *   light or dark mapping and alphas.
         */
        fun from(scheme: ColorScheme, isLight: Boolean): M3EExtendedColors {
            val (negative, onNegative) = negativeAccentRoles(scheme, isLight)
            return M3EExtendedColors(
                isLight = isLight,
                scaffoldBg = scheme.surface,
                navigationBg = scheme.surfaceContainer,
                tintedCardColor = scheme.surfaceContainer,
                insetSurfaceColor = scheme.surfaceContainerHigh,
                // Light: the fixed roles, which keep their tone in both themes.
                heroSurface = if (isLight) scheme.primaryFixed else scheme.surfaceContainerHigh,
                onHeroSurface = if (isLight) scheme.onPrimaryFixed else scheme.onSurface,
                accentCardSurface = if (isLight) scheme.tertiaryFixed else scheme.surfaceContainer,
                onAccentCardSurface = if (isLight) scheme.onTertiaryFixed else scheme.onSurface,
                subtleOutline = scheme.outlineVariant.copy(alpha = if (isLight) 0.45f else 0.25f),
                negativeAccent = negative,
                onNegativeAccent = onNegative,
                negativeWash = negative.copy(alpha = if (isLight) 0.16f else 0.10f),
                negativeTrack = negative.copy(alpha = if (isLight) 0.24f else 0.22f),
            )
        }
    }
}

/**
 * The [M3EExtendedColors] that [M3ETheme] provides; read it through
 * [M3EThemeTokens.extendedColors]. Outside an [M3ETheme] it holds the colours
 * of the light scheme generated from [M3EBrandPrimary]
 * ([M3ESchemeVariant.Expressive]).
 */
val LocalM3EExtendedColors = staticCompositionLocalOf {
    M3EExtendedColors.from(
        scheme = seedColorScheme(M3EBrandPrimary, isDark = false),
        isLight = true,
    )
}

/** The brand seed colour, `0xFF0B6C7E`: the Flutter kit's `M3ETheme.defaultSeedColor`. */
val M3EBrandPrimary = Color(M3ETokens.BRAND_SEED_COLOR)

/**
 * The accent and on-accent colours for deficits, the way Material Components
 * for Android colours a custom colour: `MaterialColors.harmonizeWithPrimary`
 * (Material Color Utilities' `Blend.harmonize`: the hue turns toward primary
 * by half the difference, at most 15 degrees) then `MaterialColors.getColorRoles`
 * (the accent roles' tones: 40 and 100 light, 80 and 20 dark).
 */
private fun negativeAccentRoles(scheme: ColorScheme, isLight: Boolean): Pair<Color, Color> {
    val harmonized = Blend.harmonize(scheme.error.toArgb(), scheme.primary.toArgb())
    fun tone(tone: Double) = Color(Hct.fromInt(harmonized).apply { setTone(tone) }.toInt())
    return if (isLight) tone(40.0) to tone(100.0) else tone(80.0) to tone(20.0)
}
