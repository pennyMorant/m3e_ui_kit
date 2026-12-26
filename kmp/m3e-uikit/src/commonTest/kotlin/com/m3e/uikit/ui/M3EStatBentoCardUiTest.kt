package com.m3e.uikit.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.width
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Shield
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.SemanticsNode
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.hasClickAction
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.platform.LocalLayoutDirection
import com.m3e.uikit.primitives.M3EStatBentoCard
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/**
 * [M3EStatBentoCard]: where its parts are drawn, and the order assistive
 * tech reads them in, which is not the order they are drawn in: the label,
 * the figure, then the trend chip above them. The order TalkBack moves
 * through a plain card in is M3EStatBentoCardTraversalUiTest's, on Android.
 */
@OptIn(ExperimentalTestApi::class)
class M3EStatBentoCardUiTest : UiTest() {

    private fun ComposeUiTest.showCard(
        onClick: (() -> Unit)? = null,
        layoutDirection: LayoutDirection = LayoutDirection.Ltr,
        cardModifier: Modifier = Modifier,
    ) {
        setContent {
            M3ETheme(useDynamicColor = false) {
                CompositionLocalProvider(LocalLayoutDirection provides layoutDirection) {
                    Box(Modifier.width(240.dp)) {
                        M3EStatBentoCard(
                            label = "Spent",
                            value = "\$820.50",
                            icon = Icons.Rounded.Shield,
                            modifier = cardModifier.testTag("card"),
                            trendLabel = "+12%",
                            isNegativeTrend = true,
                            onClick = onClick,
                        )
                    }
                }
            }
        }
        waitForIdle()
    }

    private fun ComposeUiTest.bounds(text: String): Rect =
        onNodeWithText(text, useUnmergedTree = true).fetchSemanticsNode().boundsInRoot

    private fun SemanticsNode.traversalIndex(): Float =
        config.getOrElse(SemanticsProperties.TraversalIndex) { 0f }

    @Test
    fun aPressableCardReadsItsLabelThenItsFigureThenItsTrend() = runComposeUiTest {
        showCard(onClick = {})
        val card = onNode(hasClickAction()).fetchSemanticsNode()
        assertEquals(listOf("Spent", "\$820.50", "+12%"), card.config[SemanticsProperties.Text].map { it.text })
        // The trend's traversal index stays its own: the card is not moved
        // after its neighbours.
        assertEquals(0f, card.traversalIndex())
    }

    @Test
    fun aPlainCardPutsItsTrendAfterItsLabelAndFigure() = runComposeUiTest {
        showCard()
        // Three nodes in the card's group: the trend, drawn above the
        // others, has the higher traversal index, so a screen reader that
        // goes top to bottom still comes to it last.
        val label = onNodeWithText("Spent", useUnmergedTree = true).fetchSemanticsNode()
        val value = onNodeWithText("\$820.50", useUnmergedTree = true).fetchSemanticsNode()
        val trend = onNodeWithText("+12%", useUnmergedTree = true).fetchSemanticsNode()
        assertEquals(label.traversalIndex(), value.traversalIndex())
        assertTrue(trend.traversalIndex() > label.traversalIndex(), "the trend's traversal index")
    }

    @Test
    fun theBadgeAndTrendAreOnTopThenTheLabelThenTheFigure() {
        for (direction in LayoutDirection.entries) runComposeUiTest {
            showCard(layoutDirection = direction)
            val card = onNodeWithTag("card").fetchSemanticsNode().boundsInRoot
            val padding = with(density) { 16.dp.toPx() }
            val badge = with(density) { 38.dp.toPx() }
            val trend = bounds("+12%")
            val label = bounds("Spent")
            val value = bounds("\$820.50")
            // The chip's label sits 8dp in from the chip's end, the chip at
            // the card's end, centred on the 38dp badge at its start.
            val chipEnd = padding + with(density) { 8.dp.toPx() }
            if (direction == LayoutDirection.Ltr) {
                assertEquals(card.right - chipEnd, trend.right, 1f)
                assertEquals(card.left + padding, label.left, 1f)
                assertEquals(card.left + padding, value.left, 1f)
            } else {
                assertEquals(card.left + chipEnd, trend.left, 1f)
                assertEquals(card.right - padding, label.right, 1f)
            }
            assertEquals(card.top + padding + badge / 2, trend.center.y, 1f)
            assertEquals(card.top + padding + badge + with(density) { 14.dp.toPx() }, label.top, 1f)
            assertEquals(label.bottom + with(density) { 4.dp.toPx() }, value.top, 1f)
            assertEquals(value.bottom + padding, card.bottom, 1f)
        }
    }

    @Test
    fun givenMoreHeightThanItNeedsItKeepsItsLayoutFromTheTop() {
        val texts = listOf("+12%", "Spent", "\$820.50")
        for (onClick in listOf(null, {})) {
            var parts = emptyList<Rect>()
            runComposeUiTest {
                showCard(onClick = onClick)
                parts = texts.map { bounds(it) }
            }
            // As a cell of a grid: the room is left under the figure.
            runComposeUiTest {
                showCard(onClick = onClick, cardModifier = Modifier.height(300.dp))
                val card = onNodeWithTag("card").fetchSemanticsNode()
                assertEquals(with(density) { 300.dp.roundToPx() }, card.size.height)
                assertEquals(parts, texts.map { bounds(it) })
            }
        }
    }
}
