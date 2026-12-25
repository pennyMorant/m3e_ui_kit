package com.m3e.uikit.color

import androidx.compose.ui.graphics.toArgb
import com.m3e.uikit.theme.M3EBrandPrimary
import com.m3e.uikit.theme.buildExpressiveFallbackColorScheme
import kotlin.test.Test
import kotlin.test.assertEquals

/**
 * The seed schemes against the committed goldens, on every target (JVM and
 * Kotlin/Native compute them with different math libraries). The goldens
 * are also what the Flutter kit's port is tested against; regenerate both
 * with `./gradlew :m3e-uikit:testAndroidHostTest -Pm3e.updateGoldens` after
 * updating the vendored Material Color Utilities. When the schemes change,
 * that first run fails: this test still checks the goldens compiled before
 * the writer rewrote them. Run it again to see it pass.
 */
class SeedSchemeGoldensTest {
    @Test
    fun extendedColorsMatchTheGoldens() {
        assertEquals(EXTENDED_COLOR_GOLDENS, extendedColorRows())
    }

    @Test
    fun everySeedVariantAndBrightnessMatchesTheGoldens() {
        val rows = seedSchemeRows()
        assertEquals(GOLDEN_SEEDS.size * M3ESchemeVariant.entries.size * 2, SEED_SCHEME_GOLDENS.size)
        val mismatches = mutableListOf<String>()
        for ((actual, expected) in rows.zip(SEED_SCHEME_GOLDENS)) {
            val a = actual.split(' ')
            val e = expected.split(' ')
            assertEquals(e.take(3), a.take(3))
            a[3].split(',').zip(e[3].split(',')).forEachIndexed { i, (got, want) ->
                if (got != want) mismatches += "${e.take(3).joinToString(" ")} ${GOLDEN_ROLES[i].first}: golden $want, got $got"
            }
        }
        assertEquals(emptyList(), mismatches.take(25), "${mismatches.size} colours differ")
    }

    @Test
    fun colorSchemeTakesEachRoleFromTheScheme() {
        for (isDark in listOf(true, false)) {
            val row = SEED_SCHEME_GOLDENS.single { it.startsWith("FF0B6C7E expressive ${if (isDark) "dark" else "light"} ") }
            val golden = GOLDEN_ROLES.map { it.first }.zip(row.substringAfterLast(' ').split(',')).toMap()
            val cs = buildExpressiveFallbackColorScheme(M3EBrandPrimary, isDark)
            val actual = mapOf(
                "primary" to cs.primary, "onPrimary" to cs.onPrimary, "primaryContainer" to cs.primaryContainer,
                "onPrimaryContainer" to cs.onPrimaryContainer, "inversePrimary" to cs.inversePrimary,
                "secondary" to cs.secondary, "onSecondary" to cs.onSecondary, "secondaryContainer" to cs.secondaryContainer,
                "onSecondaryContainer" to cs.onSecondaryContainer, "tertiary" to cs.tertiary, "onTertiary" to cs.onTertiary,
                "tertiaryContainer" to cs.tertiaryContainer, "onTertiaryContainer" to cs.onTertiaryContainer,
                "background" to cs.background, "onBackground" to cs.onBackground, "surface" to cs.surface,
                "onSurface" to cs.onSurface, "surfaceVariant" to cs.surfaceVariant, "onSurfaceVariant" to cs.onSurfaceVariant,
                "inverseSurface" to cs.inverseSurface, "inverseOnSurface" to cs.inverseOnSurface, "error" to cs.error,
                "onError" to cs.onError, "errorContainer" to cs.errorContainer, "onErrorContainer" to cs.onErrorContainer,
                "outline" to cs.outline, "outlineVariant" to cs.outlineVariant, "scrim" to cs.scrim,
                "surfaceBright" to cs.surfaceBright, "surfaceContainer" to cs.surfaceContainer,
                "surfaceContainerHigh" to cs.surfaceContainerHigh, "surfaceContainerHighest" to cs.surfaceContainerHighest,
                "surfaceContainerLow" to cs.surfaceContainerLow, "surfaceContainerLowest" to cs.surfaceContainerLowest,
                "surfaceDim" to cs.surfaceDim,
                "primaryFixed" to cs.primaryFixed, "primaryFixedDim" to cs.primaryFixedDim,
                "onPrimaryFixed" to cs.onPrimaryFixed, "onPrimaryFixedVariant" to cs.onPrimaryFixedVariant,
                "secondaryFixed" to cs.secondaryFixed, "secondaryFixedDim" to cs.secondaryFixedDim,
                "onSecondaryFixed" to cs.onSecondaryFixed, "onSecondaryFixedVariant" to cs.onSecondaryFixedVariant,
                "tertiaryFixed" to cs.tertiaryFixed, "tertiaryFixedDim" to cs.tertiaryFixedDim,
                "onTertiaryFixed" to cs.onTertiaryFixed, "onTertiaryFixedVariant" to cs.onTertiaryFixedVariant,
            )
            // Every golden role but shadow, which Compose's ColorScheme has no slot for.
            assertEquals(GOLDEN_ROLES.map { it.first }.toSet() - "shadow", actual.keys)
            for ((role, color) in actual) assertEquals(golden.getValue(role), hex(color.toArgb()), role)
            assertEquals(golden.getValue("primary"), hex(cs.surfaceTint.toArgb()), "surfaceTint")
        }
    }
}
