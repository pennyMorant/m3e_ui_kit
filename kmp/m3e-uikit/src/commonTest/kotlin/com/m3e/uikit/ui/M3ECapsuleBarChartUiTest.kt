package com.m3e.uikit.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.wrapContentWidth
import androidx.compose.material3.ColorScheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PixelMap
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.toSize
import com.m3e.uikit.primitives.M3EBarDatum
import com.m3e.uikit.primitives.M3ECapsuleBarChart
import com.m3e.uikit.primitives.capsuleBarColor
import com.m3e.uikit.primitives.capsuleLabelShown
import com.m3e.uikit.primitives.capsuleLabelStep
import com.m3e.uikit.primitives.capsuleTrackColor
import com.m3e.uikit.theme.M3ETheme
import com.m3e.uikit.theme.M3EThemeTokens
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/**
 * [M3ECapsuleBarChart] as drawn: how high its bars reach, and which of its
 * labels show when they do not all fit side by side.
 */
@OptIn(ExperimentalTestApi::class)
class M3ECapsuleBarChartUiTest : UiTest() {

    private val days = List(31) { M3EBarDatum("${it + 1}", (it % 7 + 1).toFloat(), "${it + 1}") }

    private val months = listOf("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec")
        .mapIndexed { index, month -> M3EBarDatum(month, (index + 1).toFloat(), month) }

    /** The theme's colours and the bar label's line height, in pixels, read while composing. */
    private class Theme(val scheme: ColorScheme, val card: Color, val lineHeight: Float) {
        val track = capsuleTrackColor(scheme).compositeOver(card)
        val unselectedBar = capsuleBarColor(scheme, selected = false).compositeOver(track)
    }

    /**
     * Shows a chart of [data] [width] wide, wider than the test's window if
     * it must be, with the bar at [selected] selected.
     */
    private fun ComposeUiTest.showChart(data: List<M3EBarDatum>, selected: Int, width: Dp): Theme {
        var theme: Theme? = null
        setContent {
            M3ETheme(useDynamicColor = false) {
                val typography = M3EThemeTokens.typography
                theme = Theme(
                    scheme = MaterialTheme.colorScheme,
                    card = M3EThemeTokens.extendedColors.tintedCardColor,
                    lineHeight = with(density) { typography.chipLabel.lineHeight.toPx() },
                )
                Box(Modifier.wrapContentWidth(Alignment.Start, unbounded = true).width(width)) {
                    M3ECapsuleBarChart(
                        data = data,
                        selectedIndex = selected,
                        onSelectIndex = {},
                        modifier = Modifier.testTag("chart"),
                    )
                }
            }
        }
        waitForIdle()
        return theme!!
    }

    private fun ComposeUiTest.chartOrigin(): Offset = onNodeWithTag("chart").fetchSemanticsNode().boundsInRoot.topLeft

    /** Each bar's slot (its radio button), from the first bar, in the chart's pixels. */
    private fun ComposeUiTest.slots(): List<Rect> {
        val origin = chartOrigin()
        return onAllNodes(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.RadioButton))
            .fetchSemanticsNodes()
            .map { it.boundsInRoot.translate(-origin) }
    }

    /**
     * Each bar's label as laid out, from the first bar, in the chart's
     * pixels: whole, where its node's bounds would be cut to its bar's
     * column.
     */
    private fun ComposeUiTest.labels(data: List<M3EBarDatum>): List<Rect> {
        val origin = chartOrigin()
        val slots = slots()
        return data.mapIndexed { index, datum ->
            // The bar's label: the text of that name under its slot (the
            // readout, which shows the selected bar's too, is one
            // description).
            onAllNodes(hasText(datum.label), useUnmergedTree = true)
                .fetchSemanticsNodes()
                .map { Rect(it.positionInRoot - origin, it.size.toSize()) }
                .single { it.top >= slots[index].top }
        }
    }

    /** The bar's track in [slot]: 4dp below its top, as high as the chart's 132dp. */
    private fun ComposeUiTest.track(slot: Rect): Rect {
        val top = slot.top + with(density) { 4.dp.toPx() }
        return Rect(slot.left, top, slot.right, top + with(density) { 132.dp.toPx() })
    }

    /** The width of the bar (and its track) in [slot]: 62% of its column, 10 to 32dp. */
    private fun ComposeUiTest.barWidth(slot: Rect): Float = with(density) {
        ((slot.width - 8.dp.toPx()) * 0.62f).coerceIn(10.dp.toPx(), 32.dp.toPx())
    }

    private fun PixelMap.at(x: Float, y: Float) = this[x.toInt(), y.toInt()]

    @Test
    fun theLargestBarReachesTheTopHoweverSmallTheValues() = runComposeUiTest {
        val theme = showChart(
            listOf(M3EBarDatum("a", 0.002f, "0.002"), M3EBarDatum("b", 0.004f, "0.004")),
            selected = 1,
            width = 300.dp,
        )
        val pixels = onNodeWithTag("chart").captureToImage().toPixelMap()
        val slots = slots()
        val largest = track(slots[1])
        // The top of the largest bar's capsule: the bar's, not the track's.
        val top = pixels.at(largest.center.x, largest.top + barWidth(slots[1]) / 2)
        assertTrue(top.isNear(theme.scheme.primary), "the top of the largest bar is $top, not primary")
        // The other bar, half as high: drawn in its lower half only.
        val half = track(slots[0])
        assertTrue(pixels.at(half.center.x, half.top + half.height * 0.75f).isNear(theme.unselectedBar))
        assertTrue(pixels.at(half.center.x, half.top + half.height * 0.25f).isNear(theme.track))
    }

    @Test
    fun aNanValueTakesOnlyItsOwnBarAway() = runComposeUiTest {
        val theme = showChart(
            listOf(M3EBarDatum("a", 10f, "10"), M3EBarDatum("b", Float.NaN, "?"), M3EBarDatum("c", 20f, "20")),
            selected = 2,
            width = 300.dp,
        )
        val pixels = onNodeWithTag("chart").captureToImage().toPixelMap()
        val slots = slots()
        val largest = track(slots[2])
        val top = pixels.at(largest.center.x, largest.top + barWidth(slots[2]) / 2)
        assertTrue(top.isNear(theme.scheme.primary), "the top of the largest bar is $top, not primary")
        val half = track(slots[0])
        assertTrue(pixels.at(half.center.x, half.top + half.height * 0.75f).isNear(theme.unselectedBar))
        assertTrue(pixels.at(half.center.x, half.top + half.height * 0.25f).isNear(theme.track))
        // The NaN bar's track is empty, down to its bottom.
        val none = track(slots[1])
        assertTrue(pixels.at(none.center.x, none.bottom - barWidth(slots[1]) / 2).isNear(theme.track))
    }

    @Test
    fun labelsStayOnOneLineWhereverTheyDoNotFit() {
        // A month by day and a year by month on a 360dp phone, and a week
        // whose day names are long for its bars.
        val week = listOf("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")
            .map { M3EBarDatum(it, 1f, it) }
        for (data in listOf(days, months, week)) runComposeUiTest {
            val theme = showChart(data, selected = 4, width = 360.dp)
            for ((index, label) in labels(data).withIndex()) {
                assertEquals(
                    theme.lineHeight,
                    label.height,
                    0.5f,
                    "\"${data[index].label}\" is ${label.height}px high, not one ${theme.lineHeight}px line",
                )
            }
        }
    }

    @Test
    fun labelsThatDoNotFitShowEveryNthAndTheSelectedOnesWithoutTouching() {
        // 300dp: all of the chart inside the test's window, for its pixels.
        for ((data, selected) in listOf(days to 14, days to 0, days to 30, months to 4)) runComposeUiTest {
            val theme = showChart(data, selected, width = 300.dp)
            val pixels = onNodeWithTag("chart").captureToImage().toPixelMap()
            val slots = slots()
            val labels = labels(data)
            val spacing = with(density) { 4.dp.toPx() }
            val step = capsuleLabelStep(slots[0].width, labels.maxOf { it.width }, spacing, data.size)
            val shown = data.indices.filter { capsuleLabelShown(it, selected, step) }
            assertTrue(selected in shown)
            // Shown labels keep their distance from each other.
            for ((a, b) in shown.zipWithNext()) {
                assertTrue(
                    labels[b].left - labels[a].right >= spacing - 0.5f,
                    "\"${data[a].label}\" ends at ${labels[a].right}, \"${data[b].label}\" starts at ${labels[b].left}",
                )
            }
            // Each shown label is drawn whole, and nothing else in the
            // labels' row: the other labels are not drawn.
            val band = labels[0].top.toInt() until labels[0].bottom.toInt()
            fun ink(x: Int) = band.any { y -> !pixels[x, y].isNear(theme.card, 0.02f) }
            for (index in shown) {
                val label = labels[index]
                val middle = label.center.x.toInt()
                assertTrue(
                    (label.left.toInt() until middle).any(::ink) && (middle until label.right.toInt()).any(::ink),
                    "\"${data[index].label}\" (selected $selected, every $step) is not drawn whole",
                )
            }
            // Clear of the card's rounded corners, which the labels' row
            // just reaches.
            val inset = with(density) { 4.dp.roundToPx() }
            for (x in inset until pixels.width - inset) {
                if (shown.none { x >= labels[it].left.toInt() - 1 && x <= labels[it].right.toInt() + 1 }) {
                    assertTrue(!ink(x), "ink at x=$x, outside the shown labels (selected $selected, every $step)")
                }
            }
        }
    }
}
