package com.m3e.uikit.ui

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertHeightIsEqualTo
import androidx.compose.ui.test.assertIsNotSelected
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.hasParent
import androidx.compose.ui.test.isSelectable
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.dp
import com.m3e.uikit.components.M3ESelectablePillGroup
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals

@OptIn(ExperimentalTestApi::class)
class M3ESelectablePillGroupUiTest : UiTest() {

    @Test
    fun pillsAreRadioButtonsInAGroup() = runComposeUiTest {
        // One choice of several: Role.RadioButton in a selectableGroup, as
        // Compose's single-choice SegmentedButtonRow (round 4, S2).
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
        val radio = SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.RadioButton)
        val inGroup = hasParent(SemanticsMatcher.keyIsDefined(SemanticsProperties.SelectableGroup))
        onNodeWithText("Rent").assert(radio).assert(isSelectable()).assert(inGroup).assertIsSelected()
        onNodeWithText("Food").assert(radio).assert(isSelectable()).assertIsNotSelected()
        onNodeWithText("Travel").assert(radio).assertIsNotSelected()
    }

    @Test
    fun aRowOfPillsKeepsTheMinimumTouchHeight() = runComposeUiTest {
        // Drawn 32dp, laid out 48dp, as Compose's chips (round 4, S1).
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3ESelectablePillGroup(
                    items = listOf("Food", "Rent"),
                    selected = "Rent",
                    labelOf = { it },
                    onSelect = {},
                    modifier = Modifier.testTag("group"),
                )
            }
        }
        onNodeWithTag("group").assertHeightIsEqualTo(48.dp)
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
