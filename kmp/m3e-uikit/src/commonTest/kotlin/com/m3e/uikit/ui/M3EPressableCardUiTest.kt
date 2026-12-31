package com.m3e.uikit.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.size
import androidx.compose.material3.Text
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.assertHeightIsEqualTo
import androidx.compose.ui.test.assertLeftPositionInRootIsEqualTo
import androidx.compose.ui.test.assertTopPositionInRootIsEqualTo
import androidx.compose.ui.test.assertWidthIsEqualTo
import androidx.compose.ui.test.click
import androidx.compose.ui.test.getUnclippedBoundsInRoot
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.M3EHapticStyle
import com.m3e.uikit.primitives.M3EPressableCard
import kotlin.test.Test
import kotlin.test.assertEquals

/** [M3EPressableCard]'s padding and haptic, as the Flutter kit's m3e_pressable_card_test.dart. */
@OptIn(ExperimentalTestApi::class)
class M3EPressableCardUiTest : UiTest() {

    private val uneven = PaddingValues(start = 10.dp, top = 20.dp, end = 30.dp, bottom = 40.dp)

    @Test
    fun wrapsItsContentWithNoPaddingOfItsOwn() = runComposeUiTest {
        showKit {
            M3EPressableCard(onClick = {}, modifier = Modifier.testTag("card")) { Box(Modifier.size(50.dp, 30.dp)) }
        }
        onNodeWithTag("card").assertWidthIsEqualTo(50.dp).assertHeightIsEqualTo(30.dp)
    }

    @Test
    fun itsPaddingIsPartOfTheCardAndTakesClicks() = runComposeUiTest {
        var clicks = 0
        showKit {
            M3EPressableCard(
                onClick = { clicks++ },
                modifier = Modifier.testTag("card"),
                contentPadding = uneven,
            ) { Box(Modifier.size(50.dp, 30.dp).testTag("content")) }
        }
        onNodeWithTag("card").assertWidthIsEqualTo(90.dp).assertHeightIsEqualTo(90.dp)
        onNodeWithTag("content", useUnmergedTree = true)
            .assertLeftPositionInRootIsEqualTo(10.dp)
            .assertTopPositionInRootIsEqualTo(20.dp)
        onNodeWithTag("card").performTouchInput { click(Offset(centerX, height - 8.dp.toPx())) }
        waitForIdle()
        assertEquals(1, clicks)
    }

    @Test
    fun itsPaddingFollowsTheLayoutDirection() = runComposeUiTest {
        showKit(direction = LayoutDirection.Rtl) {
            M3EPressableCard(
                onClick = {},
                modifier = Modifier.size(90.dp).testTag("card"),
                contentPadding = uneven,
            ) { Box(Modifier.fillMaxSize().testTag("content")) }
        }
        val card = onNodeWithTag("card").getUnclippedBoundsInRoot()
        val content = onNodeWithTag("content", useUnmergedTree = true).getUnclippedBoundsInRoot()
        assertEquals(30.dp, content.left - card.left)
        assertEquals(10.dp, card.right - content.right)
    }

    @Test
    fun aClickPlaysItsHapticUnlessItHasNone() = runComposeUiTest {
        val haptics = RecordingM3EHaptics()
        val clicks = mutableListOf<String>()
        showKit(haptics) {
            Column {
                M3EPressableCard(onClick = { clicks += "with" }) { Text("With") }
                M3EPressableCard(onClick = { clicks += "without" }, enableHaptics = false) { Text("Without") }
            }
        }
        onNodeWithText("Without").performClick()
        waitForIdle()
        assertEquals(emptyList(), haptics.played)
        onNodeWithText("With").performClick()
        waitForIdle()
        assertEquals(listOf(M3EHapticStyle.Selection), haptics.played)
        assertEquals(listOf("without", "with"), clicks)
    }
}
