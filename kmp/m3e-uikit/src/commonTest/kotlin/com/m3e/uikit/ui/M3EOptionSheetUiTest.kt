package com.m3e.uikit.ui

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertIsNotSelected
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.v2.runComposeUiTest
import com.m3e.uikit.components.M3EOptionSheet
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals

@OptIn(ExperimentalTestApi::class)
class M3EOptionSheetUiTest : UiTest() {

    @Test
    fun choosingCallsBackAndThenClosesTheSheet() = runComposeUiTest {
        val calls = mutableListOf<String>()
        setContent {
            M3ETheme(useDynamicColor = false) {
                var open by remember { mutableStateOf(true) }
                if (open) {
                    M3EOptionSheet(
                        title = "Sort by",
                        items = listOf("Date", "Amount"),
                        selected = "Date",
                        labelOf = { it },
                        onSelect = { calls += it },
                        onDismissRequest = {
                            calls += "dismissed"
                            open = false
                        },
                        supportingOf = { if (it == "Date") "Newest first" else " " },
                    )
                }
            }
        }
        onNodeWithText("Date")
            .assertIsSelected()
            .assert(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.RadioButton))
        onNodeWithText("Newest first").assertExists()
        onNodeWithText("Amount").assertIsNotSelected().performClick()
        waitForIdle()
        assertEquals(listOf("Amount", "dismissed"), calls)
        onNodeWithText("Sort by").assertDoesNotExist()
    }

    @Test
    fun aLongListOpensAtTheSelectedItem() = runComposeUiTest {
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3EOptionSheet(
                    title = "Year",
                    items = List(80) { it },
                    selected = 50,
                    labelOf = { "Y$it" },
                    onSelect = {},
                    onDismissRequest = {},
                )
            }
        }
        waitForIdle()
        onNodeWithText("Y50").assertIsDisplayed()
        onNodeWithText("Year").assertIsDisplayed()
    }
}
