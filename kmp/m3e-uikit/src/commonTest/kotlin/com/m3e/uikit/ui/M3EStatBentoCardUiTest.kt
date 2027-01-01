package com.m3e.uikit.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.IntrinsicSize
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Shield
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.SemanticsNode
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.hasClickAction
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.m3e.uikit.primitives.M3EStatBentoCard
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/**
 * [M3EStatBentoCard]: the order assistive tech reads its parts in, which
 * is not the order they are drawn in: the label, the figure, then the trend
 * chip above them. The order TalkBack moves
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
    fun aTrendTooLongForItsPlaceBesideTheBadgeGoesUnderIt() = runComposeUiTest {
        fun left(text: String) = onNodeWithText(text, useUnmergedTree = true).fetchSemanticsNode().boundsInRoot.left
        setContent {
            M3ETheme(useDynamicColor = false) {
                Column(Modifier.width(160.dp)) {
                    M3EStatBentoCard(label = "Short", value = "1", icon = Icons.Rounded.Shield, trendLabel = "+1%")
                    M3EStatBentoCard(label = "Long", value = "1", icon = Icons.Rounded.Shield, trendLabel = "+12% since May")
                }
            }
        }
        assertTrue(left("+1%") > left("Short") + 38, "beside the badge")
        // At the card's start, inside its own padding.
        assertTrue(left("+12% since May") < left("Long") + 38, "under the badge")
    }

    @Test
    fun aRowOfCardsAsHighAsEachOtherShowsThemWhole() = runComposeUiTest {
        val rows = listOf(
            "free" to Modifier,
            "min" to Modifier.height(IntrinsicSize.Min),
            "max" to Modifier.height(IntrinsicSize.Max),
        )
        val trends = listOf("+12.4%", "+12.4% since May")
        setContent {
            M3ETheme(useDynamicColor = false) {
                val density = LocalDensity.current.density
                CompositionLocalProvider(LocalDensity provides Density(density, fontScale = 2f)) {
                    Column(Modifier.verticalScroll(rememberScrollState())) {
                        for (trend in trends) for ((name, row) in rows) {
                            Row(row) {
                                M3EStatBentoCard(
                                    label = "Spent this month",
                                    value = "$12,480.00",
                                    icon = Icons.Rounded.Shield,
                                    modifier = Modifier.width(173.dp).testTag("$trend $name"),
                                    trendLabel = trend,
                                )
                            }
                        }
                    }
                }
            }
        }
        for (trend in trends) {
            fun height(name: String) = onNodeWithTag("$trend $name").fetchSemanticsNode().size.height
            assertTrue(height("min") >= height("free"), "$trend: ${height("min")} of ${height("free")}")
            assertTrue(height("max") >= height("free"), "$trend: ${height("max")} of ${height("free")}")
        }
    }
}
