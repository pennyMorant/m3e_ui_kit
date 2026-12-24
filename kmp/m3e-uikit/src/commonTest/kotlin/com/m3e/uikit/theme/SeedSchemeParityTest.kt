package com.m3e.uikit.theme

import androidx.compose.material3.ColorScheme
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toArgb
import kotlin.test.Test
import kotlin.test.assertEquals

/**
 * The seed scheme must match the Flutter kit's colour for colour. Expected
 * values are the Flutter kit's `ColorScheme.fromSeed(seedColor: 0xFF0B6C7E,
 * dynamicSchemeVariant: expressive)` output.
 */
class SeedSchemeParityTest {
    private val flutterLight = mapOf(
        "primary" to 0xFF705D00,
        "onPrimary" to 0xFFFFFFFF,
        "primaryContainer" to 0xFFFDE17B,
        "onPrimaryContainer" to 0xFF544600,
        "inversePrimary" to 0xFFDFC563,
        "secondary" to 0xFF67587A,
        "onSecondary" to 0xFFFFFFFF,
        "secondaryContainer" to 0xFFEDDCFF,
        "onSecondaryContainer" to 0xFF4F4061,
        "tertiary" to 0xFF2A657F,
        "onTertiary" to 0xFFFFFFFF,
        "tertiaryContainer" to 0xFFC1E8FF,
        "onTertiaryContainer" to 0xFF044D66,
        "background" to 0xFFF4FAFF,
        "onBackground" to 0xFF151D21,
        "surface" to 0xFFF4FAFF,
        "onSurface" to 0xFF151D21,
        "surfaceVariant" to 0xFFD7E4EE,
        "onSurfaceVariant" to 0xFF3C4950,
        "surfaceTint" to 0xFF705D00,
        "inverseSurface" to 0xFF2A3136,
        "inverseOnSurface" to 0xFFEAF2F7,
        "error" to 0xFFBA1A1A,
        "onError" to 0xFFFFFFFF,
        "errorContainer" to 0xFFFFDAD6,
        "onErrorContainer" to 0xFF93000A,
        "outline" to 0xFF6C7981,
        "outlineVariant" to 0xFFBBC8D2,
        "scrim" to 0xFF000000,
        "surfaceBright" to 0xFFF4FAFF,
        "surfaceContainer" to 0xFFE8EFF5,
        "surfaceContainerHigh" to 0xFFE2E9EF,
        "surfaceContainerHighest" to 0xFFDCE3E9,
        "surfaceContainerLow" to 0xFFEDF5FA,
        "surfaceContainerLowest" to 0xFFFFFFFF,
        "surfaceDim" to 0xFFD4DBE1,
    )

    private val flutterDark = mapOf(
        "primary" to 0xFFDFC563,
        "onPrimary" to 0xFF3A3000,
        "primaryContainer" to 0xFF544600,
        "onPrimaryContainer" to 0xFFFDE17B,
        "inversePrimary" to 0xFF705D00,
        "secondary" to 0xFFD2BFE7,
        "onSecondary" to 0xFF382A4A,
        "secondaryContainer" to 0xFF4F4061,
        "onSecondaryContainer" to 0xFFEDDCFF,
        "tertiary" to 0xFF97CEEC,
        "onTertiary" to 0xFF003548,
        "tertiaryContainer" to 0xFF044D66,
        "onTertiaryContainer" to 0xFFC1E8FF,
        "background" to 0xFF0D1418,
        "onBackground" to 0xFFDCE3E9,
        "surface" to 0xFF0D1418,
        "onSurface" to 0xFFDCE3E9,
        "surfaceVariant" to 0xFF3C4950,
        "onSurfaceVariant" to 0xFFBBC8D2,
        "surfaceTint" to 0xFFDFC563,
        "inverseSurface" to 0xFFDCE3E9,
        "inverseOnSurface" to 0xFF2A3136,
        "error" to 0xFFFFB4AB,
        "onError" to 0xFF690005,
        "errorContainer" to 0xFF93000A,
        "onErrorContainer" to 0xFFFFDAD6,
        "outline" to 0xFF85939B,
        "outlineVariant" to 0xFF3C4950,
        "scrim" to 0xFF000000,
        "surfaceBright" to 0xFF333A3F,
        "surfaceContainer" to 0xFF192125,
        "surfaceContainerHigh" to 0xFF242B2F,
        "surfaceContainerHighest" to 0xFF2E363A,
        "surfaceContainerLow" to 0xFF151D21,
        "surfaceContainerLowest" to 0xFF080F13,
        "surfaceDim" to 0xFF0D1418,
    )

    private fun ColorScheme.roles(): Map<String, Color> = mapOf(
        "primary" to primary, "onPrimary" to onPrimary,
        "primaryContainer" to primaryContainer, "onPrimaryContainer" to onPrimaryContainer,
        "inversePrimary" to inversePrimary,
        "secondary" to secondary, "onSecondary" to onSecondary,
        "secondaryContainer" to secondaryContainer, "onSecondaryContainer" to onSecondaryContainer,
        "tertiary" to tertiary, "onTertiary" to onTertiary,
        "tertiaryContainer" to tertiaryContainer, "onTertiaryContainer" to onTertiaryContainer,
        "background" to background, "onBackground" to onBackground,
        "surface" to surface, "onSurface" to onSurface,
        "surfaceVariant" to surfaceVariant, "onSurfaceVariant" to onSurfaceVariant,
        "surfaceTint" to surfaceTint,
        "inverseSurface" to inverseSurface, "inverseOnSurface" to inverseOnSurface,
        "error" to error, "onError" to onError,
        "errorContainer" to errorContainer, "onErrorContainer" to onErrorContainer,
        "outline" to outline, "outlineVariant" to outlineVariant, "scrim" to scrim,
        "surfaceBright" to surfaceBright, "surfaceContainer" to surfaceContainer,
        "surfaceContainerHigh" to surfaceContainerHigh, "surfaceContainerHighest" to surfaceContainerHighest,
        "surfaceContainerLow" to surfaceContainerLow, "surfaceContainerLowest" to surfaceContainerLowest,
        "surfaceDim" to surfaceDim,
    )

    private fun hex(argb: Int) = "0x" + argb.toUInt().toString(16).uppercase().padStart(8, '0')

    private fun assertMatchesFlutter(expected: Map<String, Long>, isDark: Boolean) {
        val actual = buildExpressiveFallbackColorScheme(M3EBrandPrimary, isDark).roles()
        val mismatches = expected.mapNotNull { (role, argb) ->
            val got = actual.getValue(role).toArgb()
            if (got == argb.toInt()) null else "$role: flutter ${hex(argb.toInt())}, kmp ${hex(got)}"
        }
        assertEquals(emptyList(), mismatches)
    }

    @Test
    fun lightSchemeMatchesFlutter() = assertMatchesFlutter(flutterLight, isDark = false)

    @Test
    fun darkSchemeMatchesFlutter() = assertMatchesFlutter(flutterDark, isDark = true)
}
