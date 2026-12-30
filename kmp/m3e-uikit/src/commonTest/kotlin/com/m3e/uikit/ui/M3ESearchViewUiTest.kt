package com.m3e.uikit.ui

import androidx.compose.foundation.clickable
import androidx.compose.material3.Text
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.hasAnyAncestor
import androidx.compose.ui.test.hasContentDescription
import androidx.compose.ui.test.hasSetTextAction
import androidx.compose.ui.test.isDialog
import androidx.compose.ui.test.isFocused
import androidx.compose.ui.test.isPopup
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.test.v2.runComposeUiTest
import com.m3e.uikit.components.M3ESearchView
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals

@OptIn(ExperimentalTestApi::class)
class M3ESearchViewUiTest : UiTest() {
    private val places = listOf("Berlin", "Bern", "Vienna")
    private var query by mutableStateOf("")
    private var expanded by mutableStateOf(false)
    private var docked by mutableStateOf(false)

    /** Whether the app follows what the user asks. */
    private var follows = true

    /** What opened is a layer of its own: the closed bar is still under it. */
    private val inLayer = hasAnyAncestor(isDialog() or isPopup())

    private fun ComposeUiTest.show() = setContent {
        M3ETheme(useDynamicColor = false) {
            M3ESearchView(
                query = query,
                onQueryChange = { query = it },
                expanded = expanded,
                onExpandedChange = { if (follows) expanded = it },
                placeholder = "Places",
                docked = docked,
            ) {
                places.filter { it.contains(query, ignoreCase = true) }.forEach { place ->
                    Text(
                        place,
                        Modifier.clickable {
                            query = place
                            expanded = false
                        },
                    )
                }
            }
        }
    }

    private fun ComposeUiTest.searchAndChoose() {
        onNodeWithText("Vienna").assertDoesNotExist()
        onNode(hasSetTextAction()).performClick()
        waitForIdle()
        assertEquals(true, expanded)
        onNodeWithText("Vienna").assertExists()
        // The field that opened has the focus.
        onNode(hasSetTextAction() and isFocused() and inLayer).performTextInput("ber")
        waitForIdle()
        assertEquals("ber", query)
        onNodeWithText("Vienna").assertDoesNotExist()
        onNodeWithText("Berlin").performClick()
        waitForIdle()
        assertEquals("Berlin", query)
        onNodeWithText("Bern").assertDoesNotExist()
        onNodeWithContentDescription("Back").assertDoesNotExist()
    }

    @Test
    fun itOpensOverThePageAndClosesOnAChoice() = runComposeUiTest {
        show()
        searchAndChoose()
    }

    @Test
    fun itDropsDownFromTheBar() = runComposeUiTest {
        docked = true
        show()
        searchAndChoose()
    }

    @Test
    fun theAppOpensItAndBackClosesItAndClearEmptiesIt() = runComposeUiTest {
        query = "ber"
        show()
        expanded = true
        waitForIdle()
        onNodeWithText("Bern").assertExists()
        onNode(hasContentDescription("Clear") and inLayer).performClick()
        waitForIdle()
        assertEquals("", query)
        onNodeWithText("Vienna").assertExists()
        onNode(hasContentDescription("Back") and inLayer).performClick()
        waitForIdle()
        assertEquals(false, expanded)
        onNodeWithText("Vienna").assertDoesNotExist()
    }

    @Test
    fun anAppThatKeepsItClosedHasItClosed() = runComposeUiTest {
        follows = false
        show()
        onNode(hasSetTextAction()).performClick()
        waitForIdle()
        onNodeWithText("Vienna").assertDoesNotExist()
    }

    @Test
    fun itStaysOpenAsTheWindowBecomesWide() = runComposeUiTest {
        show()
        expanded = true
        waitForIdle()
        docked = true
        waitForIdle()
        onNodeWithText("Vienna").assertExists()
        assertEquals(true, expanded)
    }
}
