package com.m3e.uikit.ui

import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.m3e.uikit.components.M3EInlineErrorCard
import com.m3e.uikit.platform.M3EHapticStyle
import kotlin.test.Test
import kotlin.test.assertEquals

/** The Flutter kit's `M3EInlineErrorCard`, ported (parity round, part 3). */
@OptIn(ExperimentalTestApi::class)
class M3EInlineErrorCardUiTest : UiTest() {

    private val button = SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Button)

    private fun ComposeUiTest.px(dp: Int): Float = with(density) { dp.dp.toPx() }

    @Test
    fun retryPlaysALightHapticThenCallsOnRetry() = runComposeUiTest {
        val haptics = RecordingM3EHaptics()
        val events = mutableListOf<String>()
        showKit(haptics) {
            M3EInlineErrorCard(message = "Couldn't load", onRetry = { events += "retry after ${haptics.played}" })
        }
        // "Retry" by default (the tests run in English).
        onNodeWithText("Retry").assert(button).performClick()
        assertEquals(listOf("retry after [Light]"), events)
        assertEquals(listOf(M3EHapticStyle.Light), haptics.played)
    }

    /** The message's distance from the card's start edge, and the button's from its end. */
    private fun ComposeUiTest.insets(direction: LayoutDirection): Pair<Float, Float> {
        showKit(direction = direction) {
            M3EInlineErrorCard(message = "Couldn't load", onRetry = {}, modifier = Modifier.testTag("card"))
        }
        val card: Rect = onNodeWithTag("card").fetchSemanticsNode().boundsInRoot
        val message = onNodeWithText("Couldn't load").fetchSemanticsNode().boundsInRoot
        val retry = onNode(button).fetchSemanticsNode().boundsInRoot
        return if (direction == LayoutDirection.Ltr) {
            (message.left - card.left) to (card.right - retry.right)
        } else {
            (card.right - message.right) to (retry.left - card.left)
        }
    }

    @Test
    fun theIconAndMessageLeadAndTheRetryEnds() = runComposeUiTest {
        // 16dp of padding, the 24dp icon and 12dp before the message.
        val (messageInset, retryInset) = insets(LayoutDirection.Ltr)
        assertEquals(px(52), messageInset, 0.5f)
        assertEquals(px(16), retryInset, 0.5f)
    }

    @Test
    fun inRightToLeftTheyMirror() = runComposeUiTest {
        val (messageInset, retryInset) = insets(LayoutDirection.Rtl)
        assertEquals(px(52), messageInset, 0.5f)
        assertEquals(px(16), retryInset, 0.5f)
    }
}
