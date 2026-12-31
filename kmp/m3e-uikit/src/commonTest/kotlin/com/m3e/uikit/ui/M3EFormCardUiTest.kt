package com.m3e.uikit.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.width
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Edit
import androidx.compose.material3.Icon
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.m3e.uikit.components.M3EFormCard
import kotlin.test.Test
import kotlin.test.assertEquals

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
}
