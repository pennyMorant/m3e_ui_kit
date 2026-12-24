package com.m3e.uikit.theme

import androidx.compose.material3.ColorScheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.graphics.Color
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min

/**
 * Extended semantic M3 Expressive colors derived directly from the active [ColorScheme].
 *
 * Four-tier surface ladder:
 * - Light: canvas (`surface`, T98) > card (`surfaceContainer`, T94)
 *          > inset (`surfaceContainerHigh`, T92) > track (`surfaceContainerHighest`, T90)
 * - Dark:  canvas (`surface`, T6) < card (`surfaceContainer`, T12)
 *          < inset (`surfaceContainerHigh`, T17) < track (`surfaceContainerHighest`, T22)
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
            val negative = harmonizeNegativeAccent(scheme, isLight)
            val heroBg = if (isLight) {
                pastelFixedTone(scheme.primary, lightness = 0.90f, maxSaturation = 0.44f)
            } else {
                scheme.surfaceContainerHigh
            }
            val onHero = if (isLight) {
                pastelFixedTone(scheme.primary, lightness = 0.14f, maxSaturation = 0.65f)
            } else {
                scheme.onSurface
            }
            val accentBg = if (isLight) {
                pastelFixedTone(scheme.tertiary, lightness = 0.91f, maxSaturation = 0.40f)
            } else {
                scheme.surfaceContainer
            }
            val onAccent = if (isLight) {
                pastelFixedTone(scheme.tertiary, lightness = 0.15f, maxSaturation = 0.62f)
            } else {
                scheme.onSurface
            }

            return M3EExtendedColors(
                isLight = isLight,
                scaffoldBg = scheme.surface,
                navigationBg = scheme.surfaceContainer,
                tintedCardColor = scheme.surfaceContainer,
                insetSurfaceColor = scheme.surfaceContainerHigh,
                heroSurface = heroBg,
                onHeroSurface = onHero,
                accentCardSurface = accentBg,
                onAccentCardSurface = onAccent,
                subtleOutline = scheme.outlineVariant.copy(alpha = if (isLight) 0.45f else 0.25f),
                negativeAccent = negative,
                onNegativeAccent = scheme.onError,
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

/** Brand seed color matching Flutter `AppTheme.brandPrimary = 0xFF0B6C7E`. */
val M3EBrandPrimary = Color(0xFF0B6C7E)

/**
 * Pure-Kotlin Material 3 Expressive fallback [ColorScheme] generator.
 * Used on iOS and when dynamic color is disabled on Android.
 */
fun buildExpressiveFallbackColorScheme(
    seedColor: Color,
    isDark: Boolean,
): ColorScheme {
    val seedHsl = rgbToHsl(seedColor)
    val primaryHue = seedHsl.h
    // Expressive variant shifts secondary slightly and tertiary noticeably along the wheel.
    val secondaryHue = (primaryHue + 28f) % 360f
    val tertiaryHue = (primaryHue + 132f) % 360f
    val neutralHue = primaryHue
    val primarySat = seedHsl.s.coerceIn(0.18f, 0.78f)
    val secondarySat = (primarySat * 0.42f).coerceIn(0.10f, 0.36f)
    val tertiarySat = (primarySat * 0.62f).coerceIn(0.18f, 0.56f)
    val neutralSat = (primarySat * 0.12f).coerceIn(0.03f, 0.09f)

    return if (!isDark) {
        lightColorScheme(
            primary = hslToColor(primaryHue, primarySat, 0.32f),
            onPrimary = Color.White,
            primaryContainer = hslToColor(primaryHue, (primarySat * 0.85f).coerceAtMost(0.70f), 0.88f),
            onPrimaryContainer = hslToColor(primaryHue, primarySat, 0.14f),
            secondary = hslToColor(secondaryHue, secondarySat, 0.36f),
            onSecondary = Color.White,
            secondaryContainer = hslToColor(secondaryHue, (secondarySat * 0.95f), 0.89f),
            onSecondaryContainer = hslToColor(secondaryHue, secondarySat, 0.16f),
            tertiary = hslToColor(tertiaryHue, tertiarySat, 0.34f),
            onTertiary = Color.White,
            tertiaryContainer = hslToColor(tertiaryHue, (tertiarySat * 0.82f), 0.90f),
            onTertiaryContainer = hslToColor(tertiaryHue, tertiarySat, 0.15f),
            error = Color(0xFFBA1A1A),
            onError = Color.White,
            errorContainer = Color(0xFFFFDAD6),
            onErrorContainer = Color(0xFF410002),
            background = hslToColor(neutralHue, neutralSat, 0.98f),
            onBackground = hslToColor(neutralHue, neutralSat, 0.11f),
            surface = hslToColor(neutralHue, neutralSat, 0.98f),
            onSurface = hslToColor(neutralHue, neutralSat, 0.11f),
            surfaceVariant = hslToColor(neutralHue, neutralSat * 1.4f, 0.90f),
            onSurfaceVariant = hslToColor(neutralHue, neutralSat * 1.4f, 0.30f),
            surfaceContainerLowest = Color.White,
            surfaceContainerLow = hslToColor(neutralHue, neutralSat, 0.96f),
            surfaceContainer = hslToColor(neutralHue, neutralSat * 1.1f, 0.94f),
            surfaceContainerHigh = hslToColor(neutralHue, neutralSat * 1.2f, 0.92f),
            surfaceContainerHighest = hslToColor(neutralHue, neutralSat * 1.3f, 0.90f),
            outline = hslToColor(neutralHue, neutralSat * 1.3f, 0.48f),
            outlineVariant = hslToColor(neutralHue, neutralSat * 1.2f, 0.78f),
            inverseSurface = hslToColor(neutralHue, neutralSat, 0.19f),
            inverseOnSurface = hslToColor(neutralHue, neutralSat, 0.95f),
            inversePrimary = hslToColor(primaryHue, primarySat, 0.76f),
            scrim = Color.Black,
        )
    } else {
        darkColorScheme(
            primary = hslToColor(primaryHue, (primarySat * 0.88f).coerceAtMost(0.74f), 0.74f),
            onPrimary = hslToColor(primaryHue, primarySat, 0.14f),
            primaryContainer = hslToColor(primaryHue, (primarySat * 0.80f), 0.26f),
            onPrimaryContainer = hslToColor(primaryHue, (primarySat * 0.85f), 0.90f),
            secondary = hslToColor(secondaryHue, secondarySat, 0.76f),
            onSecondary = hslToColor(secondaryHue, secondarySat, 0.16f),
            secondaryContainer = hslToColor(secondaryHue, secondarySat, 0.28f),
            onSecondaryContainer = hslToColor(secondaryHue, secondarySat, 0.90f),
            tertiary = hslToColor(tertiaryHue, tertiarySat, 0.76f),
            onTertiary = hslToColor(tertiaryHue, tertiarySat, 0.15f),
            tertiaryContainer = hslToColor(tertiaryHue, tertiarySat, 0.27f),
            onTertiaryContainer = hslToColor(tertiaryHue, tertiarySat, 0.91f),
            error = Color(0xFFFFB4AB),
            onError = Color(0xFF690005),
            errorContainer = Color(0xFF93000A),
            onErrorContainer = Color(0xFFFFDAD6),
            background = hslToColor(neutralHue, neutralSat, 0.06f),
            onBackground = hslToColor(neutralHue, neutralSat, 0.90f),
            surface = hslToColor(neutralHue, neutralSat, 0.06f),
            onSurface = hslToColor(neutralHue, neutralSat, 0.90f),
            surfaceVariant = hslToColor(neutralHue, neutralSat * 1.4f, 0.27f),
            onSurfaceVariant = hslToColor(neutralHue, neutralSat * 1.3f, 0.76f),
            surfaceContainerLowest = hslToColor(neutralHue, neutralSat, 0.04f),
            surfaceContainerLow = hslToColor(neutralHue, neutralSat, 0.10f),
            surfaceContainer = hslToColor(neutralHue, neutralSat * 1.1f, 0.12f),
            surfaceContainerHigh = hslToColor(neutralHue, neutralSat * 1.2f, 0.17f),
            surfaceContainerHighest = hslToColor(neutralHue, neutralSat * 1.3f, 0.22f),
            outline = hslToColor(neutralHue, neutralSat * 1.2f, 0.56f),
            outlineVariant = hslToColor(neutralHue, neutralSat * 1.2f, 0.28f),
            inverseSurface = hslToColor(neutralHue, neutralSat, 0.90f),
            inverseOnSurface = hslToColor(neutralHue, neutralSat, 0.18f),
            inversePrimary = hslToColor(primaryHue, primarySat, 0.34f),
            scrim = Color.Black,
        )
    }
}

private data class HslColor(val h: Float, val s: Float, val l: Float)

private fun pastelFixedTone(
    source: Color,
    lightness: Float,
    maxSaturation: Float,
): Color {
    val hsl = rgbToHsl(source)
    return hslToColor(hsl.h, min(hsl.s, maxSaturation), lightness)
}

/**
 * 1:1 port of Flutter `_harmonizeNegativeAccent`:
 * Shifts `error` toward active `primary` along the shortest hue arc (up to 20 deg,
 * weighted by `primary` saturation) and clamps lightness for WCAG AA contrast.
 */
private fun harmonizeNegativeAccent(scheme: ColorScheme, isLight: Boolean): Color {
    val err = rgbToHsl(scheme.error)
    val pri = rgbToHsl(scheme.primary)

    val delta = (pri.h - err.h + 540f) % 360f - 180f
    val satWeight = if (pri.s < 0.08f) {
        0f
    } else {
        ((pri.s - 0.08f) / 0.42f).coerceIn(0f, 1f)
    }
    val maxShift = 20f * satWeight
    val shift = (delta * 0.35f).coerceIn(-maxShift, maxShift)
    val hue = (err.h + shift + 360f) % 360f

    val saturation = if (satWeight == 0f) {
        (err.s * 0.62f).coerceIn(0.28f, 0.48f)
    } else {
        (err.s * 0.84f).coerceIn(0.38f, 0.72f)
    }

    val lightness = if (isLight) {
        (err.l * 0.7f + pri.l * 0.3f).coerceIn(0.32f, 0.41f)
    } else {
        (err.l * 0.7f + pri.l * 0.3f).coerceIn(0.76f, 0.84f)
    }

    return hslToColor(hue, saturation, lightness)
}

private fun rgbToHsl(color: Color): HslColor {
    val r = color.red
    val g = color.green
    val b = color.blue
    val maxC = max(r, max(g, b))
    val minC = min(r, min(g, b))
    val d = maxC - minC
    val l = (maxC + minC) / 2f
    if (d == 0f) return HslColor(0f, 0f, l)

    val s = if (l > 0.5f) d / (2f - maxC - minC) else d / (maxC + minC)
    val h = when (maxC) {
        r -> ((g - b) / d + if (g < b) 6f else 0f) * 60f
        g -> ((b - r) / d + 2f) * 60f
        else -> ((r - g) / d + 4f) * 60f
    }
    return HslColor((h % 360f + 360f) % 360f, s.coerceIn(0f, 1f), l.coerceIn(0f, 1f))
}

private fun hslToColor(h: Float, s: Float, l: Float): Color {
    val c = (1f - abs(2f * l - 1f)) * s
    val x = c * (1f - abs((h / 60f) % 2f - 1f))
    val m = l - c / 2f
    val (r1, g1, b1) = when {
        h < 60f -> Triple(c, x, 0f)
        h < 120f -> Triple(x, c, 0f)
        h < 180f -> Triple(0f, c, x)
        h < 240f -> Triple(0f, x, c)
        h < 300f -> Triple(x, 0f, c)
        else -> Triple(c, 0f, x)
    }
    return Color(
        red = (r1 + m).coerceIn(0f, 1f),
        green = (g1 + m).coerceIn(0f, 1f),
        blue = (b1 + m).coerceIn(0f, 1f),
        alpha = 1f,
    )
}
