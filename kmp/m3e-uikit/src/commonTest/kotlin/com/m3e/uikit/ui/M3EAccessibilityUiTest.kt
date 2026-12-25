package com.m3e.uikit.ui

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.width
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Home
import androidx.compose.material.icons.rounded.Settings
import androidx.compose.material.icons.rounded.Shield
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertCountEquals
import androidx.compose.ui.test.assertHeightIsEqualTo
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.assertIsOff
import androidx.compose.ui.test.assertIsOn
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.click
import androidx.compose.ui.test.hasClickAction
import androidx.compose.ui.test.hasNoClickAction
import androidx.compose.ui.test.hasParent
import androidx.compose.ui.test.hasSetTextAction
import androidx.compose.ui.test.isToggleable
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.dp
import com.m3e.uikit.components.M3EConfirmButton
import com.m3e.uikit.components.M3EConfirmDialog
import com.m3e.uikit.components.M3EInputField
import com.m3e.uikit.components.M3EPillSegmentItem
import com.m3e.uikit.components.M3EPillSegmentedControl
import com.m3e.uikit.components.M3EToggleRow
import com.m3e.uikit.primitives.M3EBarDatum
import com.m3e.uikit.primitives.M3ECapsuleBarChart
import com.m3e.uikit.primitives.M3EStatBentoCard
import com.m3e.uikit.shell.M3ENavDestination
import com.m3e.uikit.shell.M3ESecondaryAppBar
import com.m3e.uikit.shell.M3EShellNavBar
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals

/** What the kit's components tell assistive tech (review round 4). */
@OptIn(ExperimentalTestApi::class)
class M3EAccessibilityUiTest : UiTest() {

    private fun role(role: Role) = SemanticsMatcher.expectValue(SemanticsProperties.Role, role)

    private val inSelectableGroup =
        hasParent(SemanticsMatcher.keyIsDefined(SemanticsProperties.SelectableGroup))

    @Test
    fun aLoadingConfirmButtonKeepsItsName() = runComposeUiTest {
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3EConfirmButton(label = "Save", onClick = {}, loading = true)
            }
        }
        onNodeWithContentDescription("Save").assert(role(Role.Button)).assertIsNotEnabled()
    }

    @Test
    fun aLongMessageScrollsAndTheButtonsStayOnScreen() = runComposeUiTest {
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3EConfirmDialog(
                    title = "Delete account?",
                    message = List(200) { "Everything you saved goes." }.joinToString(" "),
                    confirmLabel = "Delete account",
                    onConfirm = {},
                    onDismiss = {},
                    isDestructive = true,
                )
            }
        }
        onNode(SemanticsMatcher.expectValue(SemanticsProperties.PaneTitle, "Delete account?"))
            .assertExists()
        onNodeWithText("Delete account").assertIsDisplayed()
        onNodeWithText("Cancel").assertIsDisplayed()
    }

    @Test
    fun aToggleRowIsOneSwitchWithItsTitle() = runComposeUiTest {
        var checked by mutableStateOf(true)
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3EToggleRow(title = "Haptics", checked = checked, onCheckedChange = { checked = it })
            }
        }
        onAllNodes(isToggleable()).assertCountEquals(1)
        onNodeWithText("Haptics").assert(role(Role.Switch)).assertIsOn().performClick()
        onNodeWithText("Haptics").assertIsOff()
    }

    @Test
    fun anInputFieldIsNamedByItsLabel() = runComposeUiTest {
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3EInputField(value = "12.50", onValueChange = {}, label = "Amount")
            }
        }
        onNodeWithContentDescription("Amount").assert(hasSetTextAction())
        // The label above the field is not read a second time.
        onAllNodesWithText("Amount").assertCountEquals(0)
    }

    @Test
    fun chartBarsAreChoicesAndTheReadoutIsALiveRegion() = runComposeUiTest {
        var selected by mutableStateOf(1)
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3ECapsuleBarChart(
                    data = listOf(
                        M3EBarDatum("Mon", 10f, "$10.00"),
                        M3EBarDatum("Tue", 20f, "$20.00"),
                    ),
                    selectedIndex = selected,
                    onSelectIndex = { selected = it },
                )
            }
        }
        onNodeWithText("Tue").assert(role(Role.RadioButton)).assert(inSelectableGroup).assertIsSelected()
        onNode(SemanticsMatcher.expectValue(SemanticsProperties.LiveRegion, LiveRegionMode.Polite))
            .assert(SemanticsMatcher.expectValue(SemanticsProperties.ContentDescription, listOf("Tue, $20.00")))
    }

    @Test
    fun aTapBetweenTwoBarsPicksTheNearer() = runComposeUiTest {
        var selected by mutableStateOf(1)
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3ECapsuleBarChart(
                    data = listOf(
                        M3EBarDatum("Mon", 10f, "$10.00"),
                        M3EBarDatum("Tue", 20f, "$20.00"),
                    ),
                    selectedIndex = selected,
                    onSelectIndex = { selected = it },
                    modifier = Modifier.width(300.dp).testTag("chart"),
                )
            }
        }
        // Halfway between the two bars' centres is the middle of the 8dp gap
        // between the bars; 2dp toward Mon is still in it, nearer Mon.
        val chart = onNodeWithTag("chart").fetchSemanticsNode().boundsInRoot
        val mon = onNodeWithText("Mon").fetchSemanticsNode().boundsInRoot.center
        val tue = onNodeWithText("Tue").fetchSemanticsNode().boundsInRoot.center
        val x = (mon.x + tue.x) / 2 - with(density) { 2.dp.toPx() }
        onNodeWithTag("chart").performTouchInput { click(Offset(x - chart.left, mon.y - chart.top)) }
        assertEquals(0, selected)
    }

    @Test
    fun aStatCardIsActionableOnlyWithAnOnClick() = runComposeUiTest {
        setContent {
            M3ETheme(useDynamicColor = false) {
                Column {
                    M3EStatBentoCard(label = "Income", value = "$1.00", icon = Icons.Rounded.Shield)
                    M3EStatBentoCard(label = "Spent", value = "$2.00", icon = Icons.Rounded.Shield, onClick = {})
                }
            }
        }
        onNodeWithText("Income").assert(hasNoClickAction())
        onNodeWithText("Spent").assert(hasClickAction())
    }

    @Test
    fun theBackButtonIsAButton() = runComposeUiTest {
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3ESecondaryAppBar(title = "Settings", onBackClick = {})
            }
        }
        onNodeWithContentDescription("Back").assert(role(Role.Button))
    }

    @Test
    fun theSegmentedControlKeepsTheMinimumTouchHeight() = runComposeUiTest {
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3EPillSegmentedControl(
                    value = "week",
                    items = listOf(M3EPillSegmentItem("week", "Week"), M3EPillSegmentItem("month", "Month")),
                    onValueChange = {},
                    modifier = Modifier.testTag("control"),
                )
            }
        }
        onNodeWithTag("control").assertHeightIsEqualTo(48.dp)
    }

    @Test
    fun theNavBarsItemsAreTabsInASelectableGroup() = runComposeUiTest {
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3EShellNavBar(
                    currentIndex = 0,
                    destinations = listOf(
                        M3ENavDestination("Home", Icons.Rounded.Home),
                        M3ENavDestination("Settings", Icons.Rounded.Settings),
                    ),
                    onDestinationSelected = {},
                )
            }
        }
        // One node per item, a tab in the group, with the tooltip's long press.
        onNodeWithContentDescription("Settings")
            .assert(role(Role.Tab))
            .assert(inSelectableGroup)
            .assert(SemanticsMatcher.keyIsDefined(SemanticsActions.OnLongClick))
        onAllNodes(SemanticsMatcher.keyIsDefined(SemanticsActions.OnLongClick)).assertCountEquals(2)
    }
}
