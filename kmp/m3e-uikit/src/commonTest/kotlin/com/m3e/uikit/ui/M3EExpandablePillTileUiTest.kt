package com.m3e.uikit.ui

import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Language
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertHasClickAction
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performSemanticsAction
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.LayoutDirection
import com.m3e.uikit.components.M3EExpandablePillTile
import com.m3e.uikit.platform.M3EHapticStyle
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/** The Flutter kit's `M3EExpandablePillTile`, ported (parity round, part 3). */
@OptIn(ExperimentalTestApi::class)
class M3EExpandablePillTileUiTest : UiTest() {

    private val expandable = SemanticsMatcher.keyIsDefined(SemanticsActions.Expand)
    private val collapsible = SemanticsMatcher.keyIsDefined(SemanticsActions.Collapse)

    /** A language tile on English; returns the languages the user picked. */
    private fun ComposeUiTest.showTile(
        haptics: RecordingM3EHaptics = RecordingM3EHaptics(),
        enableHaptics: Boolean = true,
        reducedMotion: Boolean = false,
        direction: LayoutDirection = LayoutDirection.Ltr,
    ): List<String> {
        val picks = mutableListOf<String>()
        var selected by mutableStateOf("English")
        showKit(haptics, reducedMotion, direction) {
            M3EExpandablePillTile(
                icon = Icons.Rounded.Language,
                title = "Language",
                subtitle = "For the whole app",
                items = listOf("English", "French"),
                selected = selected,
                labelOf = { it },
                selectedBadgeLabel = selected.take(2).uppercase(),
                onSelect = {
                    picks += it
                    selected = it
                },
                modifier = Modifier.testTag("tile"),
                enableHaptics = enableHaptics,
            )
        }
        return picks
    }

    @Test
    fun theRowOpensAndClosesAndSaysWhichItWouldDo() = runComposeUiTest {
        showTile()
        onNodeWithText("French").assertDoesNotExist()
        val row = onNodeWithText("Language")
        row.assertHasClickAction().assert(expandable).assert(collapsible.not())

        row.performClick()
        waitForIdle()
        onNodeWithText("French").assertExists()
        row.assert(collapsible).assert(expandable.not())

        // A screen reader's collapse action closes it, as a tap does.
        row.performSemanticsAction(SemanticsActions.Collapse)
        waitForIdle()
        onNodeWithText("French").assertDoesNotExist()
        row.assert(expandable)
    }

    @Test
    fun pickingAChoiceReportsItAndCloses() = runComposeUiTest {
        val picks = showTile()
        onNodeWithText("Language").performClick()
        onNodeWithText("French").performClick()
        waitForIdle()
        assertEquals(listOf("French"), picks)
        onNodeWithText("French").assertDoesNotExist()
        onNodeWithText("FR").assertExists()
    }

    @Test
    fun tappingTheCurrentChoiceOnlyCloses() = runComposeUiTest {
        val haptics = RecordingM3EHaptics()
        val picks = showTile(haptics)
        onNodeWithText("Language").performClick()
        waitForIdle()
        haptics.played.clear()
        onNodeWithText("English").performClick()
        waitForIdle()
        assertEquals(emptyList(), picks)
        assertEquals(emptyList(), haptics.played)
        onNodeWithText("French").assertDoesNotExist()
    }

    @Test
    fun theRowAndAChoiceEachPlayASelectionHaptic() = runComposeUiTest {
        val haptics = RecordingM3EHaptics()
        showTile(haptics)
        onNodeWithText("Language").performClick()
        onNodeWithText("French").performClick()
        waitForIdle()
        assertEquals(listOf(M3EHapticStyle.Selection, M3EHapticStyle.Selection), haptics.played)
    }

    @Test
    fun withoutItsHapticsNeitherPlays() = runComposeUiTest {
        val haptics = RecordingM3EHaptics()
        val picks = showTile(haptics, enableHaptics = false)
        onNodeWithText("Language").performClick()
        onNodeWithText("French").performClick()
        waitForIdle()
        assertEquals(listOf("French"), picks)
        assertEquals(emptyList(), haptics.played)
    }

    @Test
    fun theBadgeAndChevronEndTheRowInRightToLeft() = runComposeUiTest {
        showTile(direction = LayoutDirection.Rtl)
        val title = onNodeWithText("Language", useUnmergedTree = true).fetchSemanticsNode().boundsInRoot
        val badge = onNodeWithText("EN", useUnmergedTree = true).fetchSemanticsNode().boundsInRoot
        assertTrue(badge.right < title.left, "the badge ($badge) is left of the title ($title)")
    }

    /** The tile's height on the first frames after the row is tapped, then settled. */
    private fun ComposeUiTest.heightsAfterOpening(reducedMotion: Boolean): Pair<Float, Float> {
        showTile(reducedMotion = reducedMotion)
        waitForIdle()
        val closed = onNodeWithTag("tile").fetchSemanticsNode().boundsInRoot.height
        mainClock.autoAdvance = false
        onNodeWithText("Language").performClick()
        repeat(3) {
            waitForIdle()
            mainClock.advanceTimeByFrame()
        }
        val early = onNodeWithTag("tile").fetchSemanticsNode().boundsInRoot.height
        mainClock.autoAdvance = true
        waitForIdle()
        val open = onNodeWithTag("tile").fetchSemanticsNode().boundsInRoot.height
        assertTrue(open > closed, "opens: $closed to $open")
        return early to open
    }

    @Test
    fun underReducedMotionTheChoicesAppearAtOnce() = runComposeUiTest {
        val (early, open) = heightsAfterOpening(reducedMotion = true)
        assertEquals(open, early, 0.5f)
    }

    @Test
    fun otherwiseTheChoicesSlideOpen() = runComposeUiTest {
        val (early, open) = heightsAfterOpening(reducedMotion = false)
        assertTrue(early < open - 1f, "still opening: $early of $open")
    }
}
