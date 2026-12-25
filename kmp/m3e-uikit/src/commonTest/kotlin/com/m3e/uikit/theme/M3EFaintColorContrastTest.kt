package com.m3e.uikit.theme

import androidx.compose.material3.ColorScheme
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.graphics.luminance
import com.m3e.uikit.color.GOLDEN_SEEDS
import com.m3e.uikit.color.seedColorScheme
import com.m3e.uikit.components.fieldPlaceholderColor
import com.m3e.uikit.primitives.CapsuleUnselectedBarAlpha
import com.m3e.uikit.primitives.CurrencyCentsAlpha
import com.m3e.uikit.primitives.capsuleBarColor
import com.m3e.uikit.primitives.capsuleTrackColor
import com.m3e.uikit.primitives.dimmedCentsColor
import kotlin.test.Test
import kotlin.test.assertTrue

/**
 * The colours the kit draws faint on purpose keep WCAG AA across the golden
 * seeds, light and dark, in the default (Expressive) scheme: 4.5:1 for text
 * below 24sp (18.66sp bold), 3:1 for larger text and for graphics. Where an
 * alpha was lowered to the edge, one step (0.01) lower fails.
 */
class M3EFaintColorContrastTest {

    private class Theme(val seed: Long, val isDark: Boolean) {
        val scheme: ColorScheme = seedColorScheme(Color(seed), isDark)
        val extended = M3EExtendedColors.from(scheme, isLight = !isDark)
        override fun toString() = "seed ${seed.toString(16)} dark=$isDark"
    }

    private val themes = GOLDEN_SEEDS.flatMap { seed -> listOf(false, true).map { Theme(seed, it) } }

    private fun contrastRatio(a: Color, b: Color): Float {
        val la = a.luminance()
        val lb = b.luminance()
        return (maxOf(la, lb) + 0.05f) / (minOf(la, lb) + 0.05f)
    }

    /** The contrast of [foreground], drawn with its alpha over [background]. */
    private fun drawnContrast(foreground: Color, background: Color): Float =
        contrastRatio(foreground.compositeOver(background), background)

    /** Whether cents at [alpha] pass on both surfaces the kits draw amounts on. */
    private fun centsPass(theme: Theme, dim: (Color) -> Color): Boolean {
        val card = theme.extended.tintedCardColor
        val hero = theme.extended.heroSurface
        // A card amount may be any size: small text. The hero's is 32sp bold.
        return drawnContrast(dim(theme.scheme.onSurface), card) >= 4.5f &&
            drawnContrast(dim(theme.extended.onHeroSurface), hero) >= 3f
    }

    @Test
    fun dimmedCentsKeepAa() {
        for (theme in themes) {
            assertTrue(centsPass(theme, ::dimmedCentsColor), "$theme: cents at $CurrencyCentsAlpha")
        }
    }

    @Test
    fun centsAlphaIsTheLowestThatKeepsAa() {
        val lower = CurrencyCentsAlpha - 0.01f
        assertTrue(
            themes.any { theme -> !centsPass(theme) { it.copy(alpha = lower) } },
            "cents at $lower still pass everywhere: $CurrencyCentsAlpha is not the lowest",
        )
    }

    @Test
    fun chartReadoutLeavesNoRoomForDimmedCents() {
        // M3ECapsuleBarChart's readout: 16sp primary on the card. Whole it
        // passes; dimmed it would not, so the chart turns the dimming off.
        for (theme in themes) {
            val ratio = contrastRatio(theme.scheme.primary, theme.extended.tintedCardColor)
            assertTrue(ratio >= 4.5f, "$theme: readout $ratio")
        }
        assertTrue(
            themes.any { theme ->
                drawnContrast(dimmedCentsColor(theme.scheme.primary), theme.extended.tintedCardColor) < 4.5f
            },
        )
    }

    @Test
    fun capsuleBarsKeepThreeToOneAgainstTheTrack() {
        for (theme in themes) {
            val track = capsuleTrackColor(theme.scheme).compositeOver(theme.extended.tintedCardColor)
            for (selected in listOf(false, true)) {
                val ratio = drawnContrast(capsuleBarColor(theme.scheme, selected), track)
                assertTrue(ratio >= 3f, "$theme selected=$selected: bar $ratio")
            }
        }
    }

    @Test
    fun unselectedBarAlphaIsTheLowestThatKeepsThreeToOne() {
        val lower = CapsuleUnselectedBarAlpha - 0.01f
        assertTrue(
            themes.any { theme ->
                val track = capsuleTrackColor(theme.scheme).compositeOver(theme.extended.tintedCardColor)
                drawnContrast(theme.scheme.primary.copy(alpha = lower), track) < 3f
            },
            "bars at $lower still pass everywhere: $CapsuleUnselectedBarAlpha is not the lowest",
        )
    }

    @Test
    fun fieldPlaceholdersKeepAa() {
        // M3EInputField, M3EAmountField and M3ESearchBar all sit on insetSurfaceColor.
        for (theme in themes) {
            val ratio = drawnContrast(fieldPlaceholderColor(theme.scheme), theme.extended.insetSurfaceColor)
            assertTrue(ratio >= 4.5f, "$theme: placeholder $ratio")
        }
    }
}
