package com.m3e.uikit.ui

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertIsNotSelected
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.isSelectable
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.v2.runComposeUiTest
import com.m3e.uikit.components.M3ESelectablePillGroup
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals

@OptIn(ExperimentalTestApi::class)
class M3ESelectablePillGroupUiTest : UiTest() {

    @Test
    fun pillsAreSelectableButtons() = runComposeUiTest {
        // KM6: selectable(selected, Role.Button), as the Flutter kit's chips.
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3ESelectablePillGroup(
                    items = listOf("Food", "Rent", "Travel"),
                    selected = "Rent",
                    labelOf = { it },
                    onSelect = {},
                )
            }
        }
        val button = SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Button)
        onNodeWithText("Rent").assert(button).assert(isSelectable()).assertIsSelected()
        onNodeWithText("Food").assert(button).assert(isSelectable()).assertIsNotSelected()
        onNodeWithText("Travel").assert(button).assertIsNotSelected()
    }

    @Test
    fun reTappingTheSelectedPillDoesNothing() = runComposeUiTest {
        val picks = mutableListOf<String>()
        var selected by mutableStateOf("Rent")
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3ESelectablePillGroup(
                    items = listOf("Food", "Rent", "Travel"),
                    selected = selected,
                    labelOf = { it },
                    onSelect = {
                        picks += it
                        selected = it
                    },
                )
            }
        }
        onNodeWithText("Rent").performClick()
        assertEquals(emptyList(), picks)
        onNodeWithText("Food").performClick()
        onNodeWithText("Food").assertIsSelected().performClick()
        assertEquals(listOf("Food"), picks)
    }
}
