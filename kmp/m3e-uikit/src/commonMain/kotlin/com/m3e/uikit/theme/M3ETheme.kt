package com.m3e.uikit.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialExpressiveTheme
import androidx.compose.material3.MotionScheme
import androidx.compose.material3.Typography
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.ReadOnlyComposable
import androidx.compose.runtime.remember
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontFamily
import com.m3e.uikit.color.M3ESchemeVariant
import com.m3e.uikit.color.seedColorScheme
import com.m3e.uikit.platform.M3ESystemBarsAppearance
import com.m3e.uikit.platform.rememberNativeDynamicColorScheme

/** Whether [M3ETheme] is light, dark, or follows the system. */
enum class M3EThemeMode {
    /** Light or dark as the system is (`isSystemInDarkTheme()`), following its changes. */
    System,

    /** Always light. */
    Light,

    /** Always dark. */
    Dark,
}

/**
 * Root theme entrypoint for the M3 Expressive UI Kit.
 *
 * - On Android 13+ (minSdk = 33), natively uses Material You dynamic colors when
 *   [useDynamicColor] is true.
 * - On iOS (or when [useDynamicColor] is false), generates a scheme from
 *   [seedColor] with [schemeVariant] through Google's Material Color
 *   Utilities (spec 2025), as the Flutter kit's `seedColorScheme` does.
 *
 * It is Material's own `MaterialExpressiveTheme`, so components get its
 * spring [MotionScheme] (`MaterialTheme.motionScheme`): the expressive one
 * unless [motionScheme] says otherwise. The kit's own components move with
 * the same springs, so they follow it too. They keep
 * Compose's colours, shapes, sizes and, unless [typography] says otherwise,
 * type scale. The kit's own components take their text from the kit's type
 * roles ([M3EThemeTokens.typography]), built from [M3EBaseTypography] either
 * way. [fontFamily], when set, is the font of every style, Material's and
 * the kit's.
 *
 * On Android it also sets the system bars' icons to suit the theme (dark on
 * light, light on dark), as the Flutter kit's theme does.
 *
 * Inside it, [M3EThemeTokens] gives the kit's extended colours and type roles,
 * derived from the same scheme and type scale.
 *
 * @param themeMode light, dark, or the system's mode ([M3EThemeMode.System],
 *   the default).
 * @param useDynamicColor whether to use the system's dynamic colours where
 *   there are any (Android). When true on Android, [seedColor] and
 *   [schemeVariant] are not used.
 * @param seedColor the colour the scheme is generated from when dynamic
 *   colour is off or not available (iOS). The kit's brand seed,
 *   [M3EBrandPrimary], by default.
 * @param schemeVariant how [seedColor] is spread into palettes;
 *   [M3ESchemeVariant.Expressive] by default.
 * @param typography the type scale of Material's components: Compose's
 *   own, `Typography()`, by default. Pass [M3EBaseTypography] for the kit's,
 *   with 0 letter spacing for mixed CJK and Latin text and heavier titles.
 * @param fontFamily the font of every text style, Material's and the kit's,
 *   or `null` to keep the font the styles have.
 * @param motionScheme the springs that Material's components and the kit's
 *   own animate with: `MotionScheme.expressive()`, which overshoots a
 *   little, by default, or `MotionScheme.standard()`, which hardly
 *   does.
 * @param content the app's content, composed inside the theme.
 */
@Composable
fun M3ETheme(
    themeMode: M3EThemeMode = M3EThemeMode.System,
    useDynamicColor: Boolean = true,
    seedColor: Color = M3EBrandPrimary,
    schemeVariant: M3ESchemeVariant = M3ESchemeVariant.Expressive,
    typography: Typography = Typography(),
    fontFamily: FontFamily? = null,
    motionScheme: MotionScheme = MotionScheme.expressive(),
    content: @Composable () -> Unit,
) {
    val systemDark = isSystemInDarkTheme()
    val isDark = when (themeMode) {
        M3EThemeMode.System -> systemDark
        M3EThemeMode.Light -> false
        M3EThemeMode.Dark -> true
    }

    val dynamicScheme = if (useDynamicColor) {
        rememberNativeDynamicColorScheme(isDark = isDark)
    } else {
        null
    }

    val colorScheme = remember(dynamicScheme, seedColor, schemeVariant, isDark) {
        dynamicScheme ?: seedColorScheme(seedColor, isDark, schemeVariant)
    }

    val extendedColors = remember(colorScheme, isDark) {
        M3EExtendedColors.from(scheme = colorScheme, isLight = !isDark)
    }

    val materialTypography = remember(typography, fontFamily) {
        if (fontFamily == null) typography else typography.withFontFamily(fontFamily)
    }
    val kitTypography = remember(fontFamily) {
        M3ETypography.from(
            if (fontFamily == null) M3EBaseTypography else M3EBaseTypography.withFontFamily(fontFamily),
        )
    }

    M3ESystemBarsAppearance(isDark = isDark)

    CompositionLocalProvider(
        LocalM3EExtendedColors provides extendedColors,
        LocalM3ETypography provides kitTypography,
    ) {
        MaterialExpressiveTheme(
            colorScheme = colorScheme,
            motionScheme = motionScheme,
            typography = materialTypography,
            // Material's own shape scale (Shapes()), as Compose gives it.
            content = content,
        )
    }
}

/**
 * Ergonomic accessor for M3E design tokens inside any Composable.
 */
object M3EThemeTokens {
    /** The current [M3EExtendedColors]: [LocalM3EExtendedColors]'s value. */
    val extendedColors: M3EExtendedColors
        @Composable
        @ReadOnlyComposable
        get() = LocalM3EExtendedColors.current

    /** The current [M3ETypography]: [LocalM3ETypography]'s value. */
    val typography: M3ETypography
        @Composable
        @ReadOnlyComposable
        get() = LocalM3ETypography.current

    /** The kit's corner radii, [M3ERadius]: constants, which the theme does not change. */
    val radius: M3ERadius = M3ERadius
}
