package com.m3e.uikit.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Star
import androidx.compose.material3.LocalTextStyle
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PixelMap
import androidx.compose.ui.graphics.luminance
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.text.TextLayoutResult
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.IntSize
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.m3e.uikit.components.M3ESettingRow
import com.m3e.uikit.primitives.M3ECurrencyText
import com.m3e.uikit.primitives.M3EStatBentoCard
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

/**
 * K6: the value is not clipped while it changes. The size follows the new
 * value at once and nothing is clipped to it, so a longer new value shows
 * whole while it fades and slides in, and a longer old one while it fades
 * out.
 */
@OptIn(ExperimentalTestApi::class)
class M3ECurrencyTextUiTest : UiTest() {

    private val short = "9.00"
    private val long = "1,234,567.00"

    /** Shows [from], switches to [to] and returns the pixels three frames in. */
    private fun ComposeUiTest.switchAndCapture(from: String, to: String): PixelMap {
        var value by mutableStateOf(from)
        setContent {
            M3ETheme(useDynamicColor = false) {
                Box(Modifier.fillMaxWidth().height(80.dp).background(Color.White).testTag("frame")) {
                    M3ECurrencyText(
                        formatted = value,
                        style = TextStyle(fontSize = 32.sp),
                        color = Color.Black,
                        modifier = Modifier.padding(8.dp),
                    )
                }
            }
        }
        waitForIdle()
        mainClock.autoAdvance = false
        value = to
        // The switch's first frame, the transition's start, then one step in.
        repeat(3) {
            waitForIdle()
            mainClock.advanceTimeByFrame()
        }
        return onNodeWithTag("frame").captureToImage().toPixelMap()
    }

    /** The horizontal span a text node takes in the frame, as laid out (no clipping), in pixels. */
    private fun ComposeUiTest.span(text: String): ClosedFloatingPointRange<Float> {
        val frameX = onNodeWithTag("frame").fetchSemanticsNode().positionInRoot.x
        val node = onNodeWithText(text).fetchSemanticsNode()
        val start = node.positionInRoot.x - frameX
        return start..(start + node.size.width)
    }

    private fun PixelMap.inkBetween(fromX: Float, toX: Float): Int =
        count(fromX.toInt(), 0, toX.toInt(), height) { it.luminance() < 0.8f }

    @Test
    fun aLongerNewValueShowsWholeAsItComesIn() = runComposeUiTest {
        val pixels = switchAndCapture(from = short, to = long)
        val newValue = span(long)
        val oldValue = span(short)
        val tail = newValue.endInclusive - newValue.start
        // The end of the new value, well past where the old one ended.
        val ink = pixels.inkBetween(
            maxOf(oldValue.endInclusive + 8f, newValue.endInclusive - tail * 0.3f),
            newValue.endInclusive,
        )
        assertTrue(ink > 0, "the new value's end is drawn")
    }

    @Test
    fun aLongerOldValueShowsWholeAsItGoesOut() = runComposeUiTest {
        val pixels = switchAndCapture(from = long, to = short)
        val newValue = span(short)
        val oldValue = span(long)
        val ink = pixels.inkBetween(newValue.endInclusive + 8f, oldValue.endInclusive)
        assertTrue(ink > 0, "the old value's end is drawn past the new value's size")
    }

    /**
     * Shows [value] in a box [width] wide, at [fontScale]. Returns its text
     * layout, and the size the value takes laid out whole at the style's size.
     */
    private fun ComposeUiTest.layoutIn(
        width: Int,
        value: String,
        fontScale: Float,
    ): Pair<TextLayoutResult, IntSize> {
        var fullSize = IntSize.Zero
        setContent {
            M3ETheme(useDynamicColor = false) {
                val density = LocalDensity.current.density
                CompositionLocalProvider(LocalDensity provides Density(density, fontScale)) {
                    val measurer = rememberTextMeasurer()
                    // The style the component's Text draws with: the one it
                    // is given, not merged into LocalTextStyle.
                    fullSize = measurer.measure(
                        value,
                        TextStyle(fontSize = 32.sp, fontFeatureSettings = "tnum"),
                    ).size
                    Box(Modifier.width(width.dp)) {
                        M3ECurrencyText(
                            formatted = value,
                            style = TextStyle(fontSize = 32.sp),
                            color = Color.Black,
                        )
                    }
                }
            }
        }
        waitForIdle()
        val layouts = mutableListOf<TextLayoutResult>()
        val _ = onNodeWithText(value).fetchSemanticsNode()
            .config[SemanticsActions.GetTextLayoutResult].action!!(layouts)
        return layouts.single() to fullSize
    }

    /**
     * At a large font scale an amount wider than its space is drawn smaller,
     * whole: an ellipsized one ("1,23…") would read as a different number.
     */
    @Test
    fun aValueTooWideForItsSpaceShrinksInsteadOfLosingDigits() = runComposeUiTest {
        val (layout, fullSize) = layoutIn(width = 120, value = long, fontScale = 2f)
        assertFalse(layout.isLineEllipsized(0), "no digits are cut off")
        assertFalse(layout.hasVisualOverflow, "the value fits its space")
        assertTrue(fullSize.width > layout.size.width, "too wide at the style's size")
        assertTrue(layout.size.height < fullSize.height, "drawn smaller than the style's size")
    }

    /** A value that fits keeps the style's size. */
    @Test
    fun aValueThatFitsKeepsItsSize() = runComposeUiTest {
        val (layout, fullSize) = layoutIn(width = 300, value = short, fontScale = 1f)
        assertEquals(fullSize, layout.size)
    }

    /** Right to left, a figure's sign stays before its digits, in an amount, a trend and a row's value. */
    @Test
    fun aSignStaysBeforeItsDigitsRightToLeft() = runComposeUiTest {
        setContent {
            M3ETheme(useDynamicColor = false) {
                CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
                    Column {
                        M3EStatBentoCard("Spent", "-$12.50", Icons.Rounded.Star, trendLabel = "+4%")
                        M3ESettingRow("Limit", onClick = null, trailingText = "-7")
                    }
                }
            }
        }
        for (figure in listOf("-$12.50", "+4%", "-7")) {
            val layouts = mutableListOf<TextLayoutResult>()
            val _ = onNodeWithText(figure, substring = true, useUnmergedTree = true).fetchSemanticsNode()
                .config[SemanticsActions.GetTextLayoutResult].action!!(layouts)
            val layout = layouts.single()
            val start = layout.layoutInput.text.text.indexOf(figure)
            assertTrue(
                layout.getBoundingBox(start).left < layout.getBoundingBox(start + figure.lastIndex).left,
                "$figure is drawn from its sign on",
            )
        }
    }
}
