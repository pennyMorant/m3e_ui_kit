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

val LocalM3EExtendedColors = staticCompositionLocalOf {
    M3EExtendedColors.from(
        scheme = buildExpressiveFallbackColorScheme(M3EBrandPrimary, isDark = false),
        isLight = true,
    )
}

/** The brand seed colour, `0xFF0B6C7E`: the Flutter kit's `M3ETheme.defaultSeedColor`. */
val M3EBrandPrimary = Color(M3ETokens.BRAND_SEED_COLOR)

/**
 * Seed-generated [ColorScheme], used on iOS and when dynamic color is off on
 * Android: [seedColorScheme] with [variant] (Expressive by default). The
 * Flutter kit's `seedColorScheme` gives the same colours.
 */
fun buildExpressiveFallbackColorScheme(
    seedColor: Color,
    isDark: Boolean,
    variant: M3ESchemeVariant = M3ESchemeVariant.Expressive,
): ColorScheme = seedColorScheme(seedColor = seedColor, isDark = isDark, variant = variant)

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
