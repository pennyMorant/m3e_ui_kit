package com.m3e.uikit.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertAll
import androidx.compose.ui.test.assertCountEquals
import androidx.compose.ui.test.assertIsNotSelected
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.isSelectable
import androidx.compose.ui.test.onChildren
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.dp
import com.m3e.uikit.components.M3EPillSegmentItem
import com.m3e.uikit.components.M3EPillSegmentedControl
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

@OptIn(ExperimentalTestApi::class)
class M3EPillSegmentedControlUiTest : UiTest() {

    private val items = listOf(
        M3EPillSegmentItem("week", "Week"),
        M3EPillSegmentItem("month", "Month"),
        M3EPillSegmentItem("year", "Year"),
    )

    private val group = SemanticsMatcher.keyIsDefined(SemanticsProperties.SelectableGroup)

    @Test
    fun cornersAreHalfTheHeightAtAnyHeight() = runComposeUiTest {
        // K5: an 80dp control is a pill (40dp corners), not 20dp corners.
        setContent {
            M3ETheme(useDynamicColor = false) {
                Box(Modifier.background(Color.White).padding(8.dp)) {
                    M3EPillSegmentedControl(
                        value = "week",
                        items = items.take(2),
                        onValueChange = {},
                        modifier = Modifier.width(240.dp),
                        height = 80.dp,
                        selectedColor = Color.Red,
                        unselectedColor = Color.Blue,
                        selectedForegroundColor = Color.Red,
                        unselectedForegroundColor = Color.Blue,
                    )
                }
            }
        }
        val pixels = onNode(group).captureToImage().toPixelMap()
        val px = { dp: Float -> with(density) { dp.dp.toPx() } }
        assertEquals(px(240f).toInt(), pixels.width, "captured the 240dp control")
        // 8dp in from a corner is 5dp outside a 40dp corner, 3dp inside a 20dp one.
        assertTrue(pixels[px(8f), px(8f)].isNear(Color.White), "selected segment's outer corner")
        assertTrue(pixels[px(232f), px(72f)].isNear(Color.White), "unselected end segment's outer corner")
        // Along the straight edges, the segments are filled.
        assertTrue(pixels[px(40f), px(2f)].isNear(Color.Red))
        assertTrue(pixels[px(200f), px(78f)].isNear(Color.Blue))
    }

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
