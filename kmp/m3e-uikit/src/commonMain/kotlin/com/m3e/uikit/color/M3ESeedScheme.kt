package com.m3e.uikit.color

import androidx.compose.material3.ColorScheme
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toArgb
import com.m3e.uikit.color.mcu.dynamiccolor.ColorSpec.SpecVersion
import com.m3e.uikit.color.mcu.dynamiccolor.DynamicColor
import com.m3e.uikit.color.mcu.dynamiccolor.DynamicScheme
import com.m3e.uikit.color.mcu.dynamiccolor.DynamicScheme.Platform
import com.m3e.uikit.color.mcu.dynamiccolor.MaterialDynamicColors
import com.m3e.uikit.color.mcu.hct.Hct
import com.m3e.uikit.color.mcu.scheme.SchemeContent
import com.m3e.uikit.color.mcu.scheme.SchemeExpressive
import com.m3e.uikit.color.mcu.scheme.SchemeFidelity
import com.m3e.uikit.color.mcu.scheme.SchemeFruitSalad
import com.m3e.uikit.color.mcu.scheme.SchemeMonochrome
import com.m3e.uikit.color.mcu.scheme.SchemeNeutral
import com.m3e.uikit.color.mcu.scheme.SchemeRainbow
import com.m3e.uikit.color.mcu.scheme.SchemeTonalSpot
import com.m3e.uikit.color.mcu.scheme.SchemeVibrant

/**
 * How a seed colour is spread into palettes. The same variants, in the same
 * order and with the same descriptions, as Flutter's `DynamicSchemeVariant`,
 * which the Flutter kit maps onto its port of the same algorithm.
 */
enum class M3ESchemeVariant {
    /** Default for Material theme colors. Builds pastel palettes with a low chroma. */
    TonalSpot,

    /** The resulting color palettes match seed color, even if the seed color is very bright (high chroma). */
    Fidelity,

    /** All colors are grayscale, no chroma. */
    Monochrome,

    /** Close to grayscale, a hint of chroma. */
    Neutral,

    /**
     * Pastel colors, high chroma palettes. The primary palette's chroma is at
     * maximum. Use [Fidelity] instead if tokens should alter their tone to
     * match the palette vibrancy.
     */
    Vibrant,

    /** Pastel colors, medium chroma palettes. The primary palette's hue is different from the seed color, for variety. */
    Expressive,

    /**
     * Almost identical to [Fidelity]. Tokens and palettes match the seed color.
     * primaryContainer is the seed color, adjusted to ensure contrast with
     * surfaces. The tertiary palette is analogue of the seed color.
     */
    Content,

    /** A playful theme - the seed color's hue does not appear in the theme. */
    Rainbow,

    /** A playful theme - the seed color's hue does not appear in the theme. */
    FruitSalad,
}

/** The Material Color Utilities spec revision the kit generates schemes with. */
internal val M3E_SPEC_VERSION = SpecVersion.SPEC_2025

/** The Material Color Utilities scheme behind [seedColorScheme]. */
internal fun seedDynamicScheme(seed: Color, isDark: Boolean, variant: M3ESchemeVariant): DynamicScheme {
    val source = Hct.fromInt(seed.toArgb())
    val contrast = 0.0
    val spec = M3E_SPEC_VERSION
    val platform = Platform.PHONE
    return when (variant) {
        M3ESchemeVariant.TonalSpot -> SchemeTonalSpot(source, isDark, contrast, spec, platform)
        M3ESchemeVariant.Fidelity -> SchemeFidelity(source, isDark, contrast, spec, platform)
        M3ESchemeVariant.Monochrome -> SchemeMonochrome(source, isDark, contrast, spec, platform)
        M3ESchemeVariant.Neutral -> SchemeNeutral(source, isDark, contrast, spec, platform)
        M3ESchemeVariant.Vibrant -> SchemeVibrant(source, isDark, contrast, spec, platform)
        M3ESchemeVariant.Expressive -> SchemeExpressive(source, isDark, contrast, spec, platform)
        M3ESchemeVariant.Content -> SchemeContent(source, isDark, contrast, spec, platform)
        M3ESchemeVariant.Rainbow -> SchemeRainbow(source, isDark, contrast, spec, platform)
        M3ESchemeVariant.FruitSalad -> SchemeFruitSalad(source, isDark, contrast, spec, platform)
    }
}

/**
 * The [ColorScheme] Material Color Utilities generates from [seedColor] with
 * [variant], spec 2025, using Google's own Kotlin implementation (vendored in
 * `mcu/`). The Flutter kit's seed schemes are checked against this one.
 *
 * The scheme is at standard contrast, for the phone platform.
 * [M3ETheme][com.m3e.uikit.theme.M3ETheme] uses it when dynamic colour is off
 * or not available.
 *
 * @param seedColor the colour the palettes are generated from.
 * @param isDark whether to generate the dark scheme instead of the light one.
 * @param variant how [seedColor] is spread into palettes;
 *   [M3ESchemeVariant.Expressive] by default.
 */
fun seedColorScheme(
    seedColor: Color,
    isDark: Boolean,
    variant: M3ESchemeVariant = M3ESchemeVariant.Expressive,
): ColorScheme {
    val scheme = seedDynamicScheme(seedColor, isDark, variant)
    val d = MaterialDynamicColors()
    fun role(color: DynamicColor) = Color(color.getArgb(scheme))
    return ColorScheme(
        primary = role(d.primary),
        onPrimary = role(d.onPrimary),
        primaryContainer = role(d.primaryContainer),
        onPrimaryContainer = role(d.onPrimaryContainer),
        inversePrimary = role(d.inversePrimary),
        secondary = role(d.secondary),
        onSecondary = role(d.onSecondary),
        secondaryContainer = role(d.secondaryContainer),
        onSecondaryContainer = role(d.onSecondaryContainer),
        tertiary = role(d.tertiary),
        onTertiary = role(d.onTertiary),
        tertiaryContainer = role(d.tertiaryContainer),
        onTertiaryContainer = role(d.onTertiaryContainer),
        background = role(d.background),
        onBackground = role(d.onBackground),
        surface = role(d.surface),
        onSurface = role(d.onSurface),
        surfaceVariant = role(d.surfaceVariant),
        onSurfaceVariant = role(d.onSurfaceVariant),
        // As Compose's own schemes do (lightColorScheme's default, and the
        // dynamic schemes): the tint is the primary colour.
        surfaceTint = role(d.primary),
        inverseSurface = role(d.inverseSurface),
        inverseOnSurface = role(d.inverseOnSurface),
        error = role(d.error),
        onError = role(d.onError),
        errorContainer = role(d.errorContainer),
        onErrorContainer = role(d.onErrorContainer),
        outline = role(d.outline),
        outlineVariant = role(d.outlineVariant),
        scrim = role(d.scrim),
        surfaceBright = role(d.surfaceBright),
        surfaceContainer = role(d.surfaceContainer),
        surfaceContainerHigh = role(d.surfaceContainerHigh),
        surfaceContainerHighest = role(d.surfaceContainerHighest),
        surfaceContainerLow = role(d.surfaceContainerLow),
        surfaceContainerLowest = role(d.surfaceContainerLowest),
        surfaceDim = role(d.surfaceDim),
        primaryFixed = role(d.primaryFixed),
        primaryFixedDim = role(d.primaryFixedDim),
        onPrimaryFixed = role(d.onPrimaryFixed),
        onPrimaryFixedVariant = role(d.onPrimaryFixedVariant),
        secondaryFixed = role(d.secondaryFixed),
        secondaryFixedDim = role(d.secondaryFixedDim),
        onSecondaryFixed = role(d.onSecondaryFixed),
        onSecondaryFixedVariant = role(d.onSecondaryFixedVariant),
        tertiaryFixed = role(d.tertiaryFixed),
        tertiaryFixedDim = role(d.tertiaryFixedDim),
        onTertiaryFixed = role(d.onTertiaryFixed),
        onTertiaryFixedVariant = role(d.onTertiaryFixedVariant),
    )
}
