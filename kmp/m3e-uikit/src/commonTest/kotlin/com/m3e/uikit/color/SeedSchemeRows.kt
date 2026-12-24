package com.m3e.uikit.color

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toArgb
import com.m3e.uikit.color.mcu.dynamiccolor.DynamicColor
import com.m3e.uikit.color.mcu.dynamiccolor.MaterialDynamicColors
import com.m3e.uikit.theme.M3EExtendedColors

/** Seeds the goldens cover: the kit's brand colour, primaries, extremes. */
internal val GOLDEN_SEEDS = listOf(
    0xFF0B6C7E, // kit brand
    0xFFFF0000,
    0xFF4285F4,
    0xFFFBBC05,
    0xFF34A853,
    0xFF9C27B0,
    0xFF6750A4, // Material baseline
    0xFF000000,
    0xFFFFFFFF,
)

/**
 * The Material Color Utilities roles in each golden row, in order: every
 * role a Flutter ColorScheme takes from a seed, named as in
 * MaterialDynamicColors.
 */
internal val GOLDEN_ROLES: List<Pair<String, (MaterialDynamicColors) -> DynamicColor>> = listOf(
    "primary" to { it.primary },
    "onPrimary" to { it.onPrimary },
    "primaryContainer" to { it.primaryContainer },
    "onPrimaryContainer" to { it.onPrimaryContainer },
    "inversePrimary" to { it.inversePrimary },
    "primaryFixed" to { it.primaryFixed },
    "primaryFixedDim" to { it.primaryFixedDim },
    "onPrimaryFixed" to { it.onPrimaryFixed },
    "onPrimaryFixedVariant" to { it.onPrimaryFixedVariant },
    "secondary" to { it.secondary },
    "onSecondary" to { it.onSecondary },
    "secondaryContainer" to { it.secondaryContainer },
    "onSecondaryContainer" to { it.onSecondaryContainer },
    "secondaryFixed" to { it.secondaryFixed },
    "secondaryFixedDim" to { it.secondaryFixedDim },
    "onSecondaryFixed" to { it.onSecondaryFixed },
    "onSecondaryFixedVariant" to { it.onSecondaryFixedVariant },
    "tertiary" to { it.tertiary },
    "onTertiary" to { it.onTertiary },
    "tertiaryContainer" to { it.tertiaryContainer },
    "onTertiaryContainer" to { it.onTertiaryContainer },
    "tertiaryFixed" to { it.tertiaryFixed },
    "tertiaryFixedDim" to { it.tertiaryFixedDim },
    "onTertiaryFixed" to { it.onTertiaryFixed },
    "onTertiaryFixedVariant" to { it.onTertiaryFixedVariant },
    "error" to { it.error },
    "onError" to { it.onError },
    "errorContainer" to { it.errorContainer },
    "onErrorContainer" to { it.onErrorContainer },
    "background" to { it.background },
    "onBackground" to { it.onBackground },
    "surface" to { it.surface },
    "onSurface" to { it.onSurface },
    "surfaceVariant" to { it.surfaceVariant },
    "onSurfaceVariant" to { it.onSurfaceVariant },
    "inverseSurface" to { it.inverseSurface },
    "inverseOnSurface" to { it.inverseOnSurface },
    "outline" to { it.outline },
    "outlineVariant" to { it.outlineVariant },
    "shadow" to { it.shadow },
    "scrim" to { it.scrim },
    "surfaceBright" to { it.surfaceBright },
    "surfaceContainer" to { it.surfaceContainer },
    "surfaceContainerHigh" to { it.surfaceContainerHigh },
    "surfaceContainerHighest" to { it.surfaceContainerHighest },
    "surfaceContainerLow" to { it.surfaceContainerLow },
    "surfaceContainerLowest" to { it.surfaceContainerLowest },
    "surfaceDim" to { it.surfaceDim },
)

/** Variant names as in Flutter's DynamicSchemeVariant (tonalSpot, …). */
internal val M3ESchemeVariant.goldenName: String get() = name.replaceFirstChar { it.lowercase() }

internal fun hex(argb: Int) = argb.toUInt().toString(16).uppercase().padStart(8, '0')

/**
 * One row per seed, variant and brightness:
 * `SEED variant brightness ARGB,ARGB,...` with the colours of [GOLDEN_ROLES].
 */
internal fun seedSchemeRows(): List<String> {
    val colors = MaterialDynamicColors()
    return buildList {
        for (seed in GOLDEN_SEEDS) for (variant in M3ESchemeVariant.entries) for (isDark in listOf(true, false)) {
            val scheme = seedDynamicScheme(Color(seed), isDark, variant)
            val argbs = GOLDEN_ROLES.joinToString(",") { (_, role) -> hex(role(colors).getArgb(scheme)) }
            add("${hex(seed.toInt())} ${variant.goldenName} ${if (isDark) "dark" else "light"} $argbs")
        }
    }
}

/** The kit's extended colours the goldens pin, in the Flutter kit's getter names. */
internal val EXTENDED_GOLDEN_ROLES: List<Pair<String, (M3EExtendedColors) -> Color>> = listOf(
    "scaffoldBg" to { it.scaffoldBg },
    "navigationBg" to { it.navigationBg },
    "tintedCardColor" to { it.tintedCardColor },
    "insetSurfaceColor" to { it.insetSurfaceColor },
    "heroSurface" to { it.heroSurface },
    "onHeroSurface" to { it.onHeroSurface },
    "accentCardSurface" to { it.accentCardSurface },
    "onAccentCardSurface" to { it.onAccentCardSurface },
    "subtleOutline" to { it.subtleOutline },
    "negativeAccent" to { it.negativeAccent },
    "onNegativeAccent" to { it.onNegativeAccent },
    "negativeWash" to { it.negativeWash },
    "negativeTrack" to { it.negativeTrack },
)

/**
 * One row per seed and brightness, from the Expressive seed scheme: "SEED
 * brightness ARGB,ARGB,..." with the [EXTENDED_GOLDEN_ROLES] colours.
 */
internal fun extendedColorRows(): List<String> = buildList {
    for (seed in GOLDEN_SEEDS) for (isDark in listOf(true, false)) {
        val extended = M3EExtendedColors.from(seedColorScheme(Color(seed), isDark), isLight = !isDark)
        val argbs = EXTENDED_GOLDEN_ROLES.joinToString(",") { (_, role) -> hex(role(extended).toArgb()) }
        add("${hex(seed.toInt())} ${if (isDark) "dark" else "light"} $argbs")
    }
}
