package com.m3e.uikit.ui

import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Check
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.SnackbarResult
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assertCountEquals
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.v2.runComposeUiTest
import com.m3e.uikit.components.M3ESnackBarHost
import com.m3e.uikit.components.showM3ESnackBar
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals

@OptIn(ExperimentalTestApi::class)
class M3ESnackBarHostUiTest : UiTest() {

    @Test
    fun showsOneAtATimeAndReportsHowEachEnded() = runComposeUiTest {
        val state = SnackbarHostState()
        val results = mutableListOf<SnackbarResult>()
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3ESnackBarHost(state)
                LaunchedEffect(Unit) {
                    results += state.showM3ESnackBar("One", Icons.Rounded.Check, actionLabel = "Undo")
                    results += state.showM3ESnackBar("Two")
                }
            }
        }
        onNodeWithText("One").assertExists()
        onNodeWithText("Two").assertDoesNotExist()
        // One live region: the host's, not the card's own as well.
        onAllNodes(
            SemanticsMatcher.expectValue(SemanticsProperties.LiveRegion, LiveRegionMode.Polite),
        ).assertCountEquals(1)
        onNodeWithText("Undo").performClick()
        waitForIdle()
        assertEquals(listOf(SnackbarResult.ActionPerformed), results)
        // Without an action it leaves by itself.
        mainClock.advanceTimeBy(5_000)
        waitForIdle()
        assertEquals(listOf(SnackbarResult.ActionPerformed, SnackbarResult.Dismissed), results)
        onNodeWithText("Two").assertDoesNotExist()
    }
}
