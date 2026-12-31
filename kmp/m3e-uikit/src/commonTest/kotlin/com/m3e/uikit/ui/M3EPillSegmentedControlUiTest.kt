package com.m3e.uikit.ui

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertAll
import androidx.compose.ui.test.assertCountEquals
import androidx.compose.ui.test.assertIsNotSelected
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.isSelectable
import androidx.compose.ui.test.onChildren
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.v2.runComposeUiTest
import com.m3e.uikit.components.M3EPillSegmentItem
import com.m3e.uikit.components.M3EPillSegmentedControl
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals

@OptIn(ExperimentalTestApi::class)
class M3EPillSegmentedControlUiTest : UiTest() {

    private val items = listOf(
        M3EPillSegmentItem("week", "Week"),
        M3EPillSegmentItem("month", "Month"),
        M3EPillSegmentItem("year", "Year"),
    )

    private val group = SemanticsMatcher.keyIsDefined(SemanticsProperties.SelectableGroup)

    @Test
    fun segmentsAreSelectableTabsInAGroup() = runComposeUiTest {
        // Commit b0e2a95: selectableGroup + Role.Tab, as Compose's TabRow.
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3EPillSegmentedControl(value = "month", items = items, onValueChange = {})
            }
        }
        val tab = SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Tab)
        onNode(group).onChildren().assertCountEquals(3).assertAll(tab and isSelectable())
        onNodeWithText("Week").assert(tab).assert(isSelectable()).assertIsNotSelected()
        onNodeWithText("Month").assert(tab).assertIsSelected()
        onNodeWithText("Year").assert(tab).assertIsNotSelected()
    }

    @Test
    fun reTappingTheSelectedSegmentDoesNothing() = runComposeUiTest {
        val changes = mutableListOf<String>()
        var value by mutableStateOf("week")
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3EPillSegmentedControl(
                    value = value,
                    items = items,
                    onValueChange = {
                        changes += it
                        value = it
                    },
                )
            }
        }
        onNodeWithText("Week").performClick()
        assertEquals(emptyList(), changes)
        onNodeWithText("Year").performClick()
        onNodeWithText("Year").assertIsSelected().performClick()
        assertEquals(listOf("year"), changes)
    }
}
