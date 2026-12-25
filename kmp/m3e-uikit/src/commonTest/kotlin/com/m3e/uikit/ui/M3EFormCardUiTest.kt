package com.m3e.uikit.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Edit
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.m3e.uikit.components.M3EFormCard
import com.m3e.uikit.theme.M3ETypography
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/** The Flutter kit's `M3EFormCard`, ported (parity round, part 3). */
@OptIn(ExperimentalTestApi::class)
class M3EFormCardUiTest : UiTest() {

    private fun ComposeUiTest.bounds(tag: String): Rect = onNodeWithTag(tag).fetchSemanticsNode().boundsInRoot

    private fun ComposeUiTest.px(dp: Int): Float = with(density) { dp.dp.toPx() }

    /** A 320dp card with an edit action and no title; returns (card, action). */
    private fun ComposeUiTest.cardWithAnActionOnly(direction: LayoutDirection): Pair<Rect, Rect> {
        showKit(direction = direction) {
            Box(Modifier.width(320.dp)) {
                M3EFormCard(
                    modifier = Modifier.testTag("card"),
                    trailing = { Icon(Icons.Rounded.Edit, contentDescription = "Edit") },
                ) { Box(Modifier.height(40.dp)) }
            }
        }
        return bounds("card") to onNodeWithContentDescription("Edit").fetchSemanticsNode().boundsInRoot
    }

    @Test
    fun withoutATitleTheTrailingStillEndsTheHeader() = runComposeUiTest {
        val (card, action) = cardWithAnActionOnly(LayoutDirection.Ltr)
        assertEquals(px(320), card.width, 0.5f)
        assertEquals(card.right - px(16), action.right, 0.5f)
    }

    @Test
    fun inRightToLeftTheTrailingIsOnTheLeft() = runComposeUiTest {
        val (card, action) = cardWithAnActionOnly(LayoutDirection.Rtl)
        assertEquals(card.left + px(16), action.left, 0.5f)
    }

    @Test
    fun theTitleIsACardTitleAndTheContentStarts12dpBelowTheHeader() = runComposeUiTest {
        showKit {
            M3EFormCard(
                modifier = Modifier.testTag("card"),
                title = "Details",
                trailing = {
                    IconButton(onClick = {}, modifier = Modifier.testTag("action")) {
                        Icon(Icons.Rounded.Edit, contentDescription = "Edit")
                    }
                },
            ) { Text("Body", Modifier.testTag("body")) }
        }
        val title = onNodeWithText("Details").textLayout().layoutInput.style
        val typography = M3ETypography.from()
        assertEquals(typography.cardTitle.fontSize, title.fontSize)
        assertEquals(typography.cardTitle.fontWeight, title.fontWeight)
        // The header is as tall as its tallest part: the action's 48dp touch
        // target, around its 40dp button.
        val card = bounds("card")
        val action = bounds("action")
        assertEquals(card.top + px(16 + 4), action.top, 0.5f)
        assertEquals(card.right - px(16 + 4), action.right, 0.5f)
        assertEquals(card.top + px(16 + 48 + 12), bounds("body").top, 0.5f)
        assertEquals(card.left + px(16), onNodeWithText("Details").fetchSemanticsNode().boundsInRoot.left, 0.5f)
    }

    @Test
    fun withoutAHeaderTheContentStartsAtThePadding() = runComposeUiTest {
        showKit {
            M3EFormCard(
                modifier = Modifier.testTag("card"),
                contentPadding = PaddingValues(horizontal = 20.dp, vertical = 10.dp),
            ) { Box(Modifier.size(40.dp).testTag("body")) }
        }
        val card = bounds("card")
        val body = bounds("body")
        assertEquals(card.top + px(10), body.top, 0.5f)
        assertEquals(card.left + px(20), body.left, 0.5f)
        assertEquals(body.bottom + px(10), card.bottom, 0.5f)
    }

    @Test
    fun itIsSurfaceContainerLowWithTheCardCorners() = runComposeUiTest {
        val cs by showKit {
            Box(Modifier.background(Color.White).padding(8.dp)) {
                M3EFormCard(modifier = Modifier.testTag("card")) { Box(Modifier.height(80.dp)) }
            }
        }
        val card = bounds("card")
        val pixels = onRoot().captureToImage().toPixelMap()
        val inside = pixels[card.center.x, card.center.y]
        assertTrue(inside.isNear(cs.surfaceContainerLow), "fill $inside, expected ${cs.surfaceContainerLow}")
        // 24dp corners: the page shows 5dp in from a corner, the fill 5dp in from the middle of an edge.
        val corner = pixels[card.left + px(5), card.top + px(5)]
        assertTrue(corner.isNear(Color.White), "corner $corner")
        val edge = pixels[card.left + px(5), card.center.y]
        assertTrue(edge.isNear(cs.surfaceContainerLow), "edge $edge")
    }

    @Test
    fun anotherContainerColourBringsItsContentColour() = runComposeUiTest {
        val cs by showKit {
            M3EFormCard(title = "Details", containerColor = MaterialTheme.colorScheme.primaryContainer) {}
        }
        assertEquals(cs.onPrimaryContainer, onNodeWithText("Details").textLayout().layoutInput.style.color)
    }
}
