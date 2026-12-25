package com.m3e.uikit.ui

import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Star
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
import com.m3e.uikit.platform.M3EHapticStyle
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

    @Test
    fun reTappingTheSelectedPillCallsOnReselectWithItsChoiceAndNoHaptic() = runComposeUiTest {
        // The hook M3EExpandablePillTile closes itself with.
        val haptics = RecordingM3EHaptics()
        val reselected = mutableListOf<String>()
        showKit(haptics) {
            M3ESelectablePillGroup(
                items = listOf("Food", "Rent"),
                selected = "Rent",
                labelOf = { it },
                onSelect = {},
                onReselect = { reselected += it },
            )
        }
        onNodeWithText("Rent").performClick()
        assertEquals(listOf("Rent"), reselected)
        assertEquals(emptyList(), haptics.played)
        onNodeWithText("Food").performClick()
        assertEquals(listOf(M3EHapticStyle.Selection), haptics.played)
    }

    @Test
    fun withoutItsHapticsTheGroupStillSelects() = runComposeUiTest {
        val haptics = RecordingM3EHaptics()
        val picks = mutableListOf<String>()
        showKit(haptics) {
            M3ESelectablePillGroup(
                items = listOf("A", "B"),
                selected = "A",
                labelOf = { it },
                onSelect = { picks += it },
                enableHaptics = false,
            )
        }
        onNodeWithText("B").performClick()
        assertEquals(listOf("B"), picks)
        assertEquals(emptyList(), haptics.played)
    }

    @Test
    fun eachPillGetsItsChoicesIcon() = runComposeUiTest {
        // An icon (18dp + 7dp) pushes the label further from the start.
        showKit {
            M3ESelectablePillGroup(
                items = listOf("Plain", "Iconic"),
                selected = "Plain",
                labelOf = { it },
                onSelect = {},
                iconOf = { if (it == "Iconic") Icons.Rounded.Star else null },
            )
        }
        fun inset(label: String): Float {
            val pill = onNodeWithText(label).fetchSemanticsNode().boundsInRoot
            return onNodeWithText(label, useUnmergedTree = true).fetchSemanticsNode().boundsInRoot.left - pill.left
        }
        assertEquals(with(density) { 14.dp.toPx() }, inset("Plain"), 1f)
        assertEquals(with(density) { 36.dp.toPx() }, inset("Iconic"), 1f)
    }
}

