package com.m3e.uikit.ui

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveableStateHolder
import androidx.compose.runtime.setValue
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertTouchHeightIsEqualTo
import androidx.compose.ui.test.assertTouchWidthIsEqualTo
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.dp
import com.m3e.uikit.components.M3ESearchBar
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals

@OptIn(ExperimentalTestApi::class)
class M3ESearchBarUiTest : UiTest() {

    private fun shownText(node: androidx.compose.ui.test.SemanticsNodeInteraction): String =
        node.fetchSemanticsNode().config[SemanticsProperties.EditableText].text

    @Test
    fun theFieldShowsTheQueryNotARejectedEdit() = runComposeUiTest {
        val asked = mutableListOf<String>()
        setContent {
            M3ETheme(useDynamicColor = false) {
                // The app keeps the query empty: it rejects every edit.
                M3ESearchBar(query = "", onQueryChange = { asked += it }, placeholder = "Search")
            }
        }
        onNodeWithContentDescription("Search").performTextInput("abc")
        waitForIdle()
        assertEquals(listOf("abc"), asked)
        assertEquals("", shownText(onNodeWithContentDescription("Search")))
    }

    @Test
    fun anAcceptedEditShowsAndTheClearButtonEmptiesIt() = runComposeUiTest {
        var query by mutableStateOf("")
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3ESearchBar(
                    query = query,
                    onQueryChange = { query = it },
                    placeholder = "Search",
                    clearContentDescription = "Leeren",
                )
            }
        }
        onNodeWithContentDescription("Search").performTextInput("abc")
        waitForIdle()
        assertEquals("abc", shownText(onNodeWithContentDescription("Search")))
        val clear = onNodeWithContentDescription("Leeren")
            .assert(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Button))
            // Drawn at 28dp, touched at 48dp, as an IconButton.
            .assertTouchWidthIsEqualTo(48.dp)
            .assertTouchHeightIsEqualTo(48.dp)
        // And laid out at 48dp: the touch target takes its room in the row.
        val slot = clear.fetchSemanticsNode().layoutInfo
        with(density) {
            assertEquals(48.dp.roundToPx(), slot.width)
            assertEquals(48.dp.roundToPx(), slot.height)
        }
        clear.performClick()
        waitForIdle()
        assertEquals("", query)
        assertEquals("", shownText(onNodeWithContentDescription("Search")))
    }

    @Test
    fun aLetterTypedBeforeTheAppHasTheLastOneIsKept() = runComposeUiTest {
        var query by mutableStateOf("")
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3ESearchBar(query = query, onQueryChange = { query = it }, placeholder = "Search")
            }
        }
        val field = onNodeWithContentDescription("Search")
        mainClock.autoAdvance = false
        // A letter between any two frames.
        "berlin".forEach {
            field.performTextInput(it.toString())
            mainClock.advanceTimeByFrame()
        }
        mainClock.autoAdvance = true
        waitForIdle()
        assertEquals("berlin", query)
        assertEquals("berlin", shownText(field))
    }

    @Test
    fun aBarThatComesBackShowsWhatTheAppHasNow() = runComposeUiTest {
        var query by mutableStateOf("")
        var shown by mutableStateOf(true)
        val asked = mutableListOf<String>()
        setContent {
            // As a list's, a pager's or a navigator's: what leaves is saved.
            val saved = rememberSaveableStateHolder()
            M3ETheme(useDynamicColor = false) {
                if (shown) {
                    saved.SaveableStateProvider("bar") {
                        M3ESearchBar(
                            query = query,
                            onQueryChange = {
                                asked += it
                                query = it
                            },
                            placeholder = "Search",
                        )
                    }
                }
            }
        }
        onNodeWithContentDescription("Search").performTextInput("abc")
        waitForIdle()
        shown = false
        waitForIdle()
        query = "new"
        shown = true
        waitForIdle()
        assertEquals("new", shownText(onNodeWithContentDescription("Search")))
        assertEquals("new", query)
        assertEquals(listOf("abc"), asked)
    }
}
