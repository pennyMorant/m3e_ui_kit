package com.m3e.uikit.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.padding
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.graphics.luminance
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.m3e.uikit.components.M3EInlineErrorCard
import com.m3e.uikit.platform.M3EHapticStyle
import com.m3e.uikit.theme.M3ETypography
import kotlin.math.max
import kotlin.math.min
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/** The Flutter kit's `M3EInlineErrorCard`, ported (parity round, part 3). */
@OptIn(ExperimentalTestApi::class)
class M3EInlineErrorCardUiTest : UiTest() {

    private val button = SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Button)

    private fun ComposeUiTest.px(dp: Int): Float = with(density) { dp.dp.toPx() }

    private fun contrast(a: Color, b: Color): Float {
        val (hi, lo) = max(a.luminance(), b.luminance()) to min(a.luminance(), b.luminance())
        return (hi + 0.05f) / (lo + 0.05f)
    }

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

    @Test
    fun theCardIsErrorContainerAt45PercentAndTheRetryATonalPill() = runComposeUiTest {
        val cs by showKit {
            Box(Modifier.background(Color.White).padding(8.dp)) {
                M3EInlineErrorCard(message = "Couldn't load", onRetry = {}, modifier = Modifier.testTag("card"))
            }
        }
        val card = onNodeWithTag("card").fetchSemanticsNode().boundsInRoot
        val retry = onNode(button).fetchSemanticsNode().boundsInRoot
        val pixels = onRoot().captureToImage().toPixelMap()

        val wash = cs.errorContainer.copy(alpha = 0.45f).compositeOver(Color.White)
        val fill = pixels[card.left + px(6), card.center.y]
        assertTrue(fill.isNear(wash), "card $fill, expected $wash")

        val pill = pixels[retry.left + px(4), retry.center.y]
        assertTrue(pill.isNear(cs.secondaryContainer), "retry $pill, expected ${cs.secondaryContainer}")
        val label = onNodeWithText("Retry", useUnmergedTree = true).textLayout().layoutInput.style
        assertEquals(cs.onSecondaryContainer, label.color)
        assertEquals(M3ETypography.from().actionLabel.fontSize, label.fontSize)
        assertTrue(contrast(label.color, cs.secondaryContainer) >= 4.5f, "the label reads on the pill")

        val message = onNodeWithText("Couldn't load").textLayout().layoutInput.style
        assertEquals(cs.onSurface, message.color)
        assertEquals(M3ETypography.from().body.fontSize, message.fontSize)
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
