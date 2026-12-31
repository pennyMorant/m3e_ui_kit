package com.m3e.uikit.docs

import androidx.compose.foundation.layout.Column
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.BarChart
import androidx.compose.material.icons.outlined.Home
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.luminance
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.assertIsNotSelected
import androidx.compose.ui.test.assertIsOff
import androidx.compose.ui.test.assertIsOn
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.hasContentDescription
import androidx.compose.ui.test.hasStateDescription
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performImeAction
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.text.AnnotatedString
import com.m3e.uikit.platform.M3EHapticsConfig
import com.m3e.uikit.shell.M3ENavDestination
import com.m3e.uikit.theme.M3ETheme
import com.m3e.uikit.ui.UiTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

/**
 * Renders each example of the guide in docs/ (DocSnippets.kt) and works it once, so
 * the guide shows code that compiles and does what the text says.
 */
@OptIn(ExperimentalTestApi::class)
class DocSnippetsUiTest : UiTest() {

    private fun show(content: @Composable () -> Unit) = runComposeUiTest {
        setContent { M3ETheme(useDynamicColor = false) { content() } }
        waitForIdle()
    }

    // ------------------------------------------------------------- theming

    @Test
    fun theApp() = runComposeUiTest {
        setContent { MyApp() }
        onNodeWithText("Overview").assertExists()
        onNodeWithText("Hello").assertExists()
    }

    @Test
    fun themeOptions() = runComposeUiTest {
        setContent { ThemeOptionsSnippet() }
        onNodeWithText("Themed").assertExists()
    }

    @Test
    fun kitTypeScale() = runComposeUiTest {
        setContent { KitTypeScaleSnippet() }
        onNodeWithText("Themed").assertExists()
    }

    @Test
    fun motionScheme() = runComposeUiTest {
        setContent { MotionSchemeSnippet() }
        onNodeWithText("Themed").assertExists()
    }

    @Test
    fun seedScheme() {
        val scheme = seedSchemeSnippet()
        assertTrue(scheme.surface.luminance() > 0.5f, "a light scheme: ${scheme.surface}")
    }

    @Test
    fun extendedColorsTypographyAndRadius() = runComposeUiTest {
        setContent {
            M3ETheme(useDynamicColor = false) {
                Column {
                    ExtendedColorsSnippet()
                    TypographySnippet()
                    RadiusSnippet()
                    ReducedMotionSnippet(selected = true)
                }
            }
        }
        onNodeWithText("This month").assertExists()
        onNodeWithText("Overview").assertExists()
        onNodeWithText("12 entries").assertExists()
    }

    @Test
    fun haptics() = runComposeUiTest {
        var saved = 0
        setContent { M3ETheme(useDynamicColor = false) { HapticsSnippet(save = { saved++ }) } }
        onNodeWithText("Save").performClick()
        assertEquals(1, saved)
    }

    @Test
    fun hapticsSetting() {
        try {
            hapticsSettingSnippet(hapticsOn = false)
            assertFalse(M3EHapticsConfig.enabled)
        } finally {
            M3EHapticsConfig.enabled = true
        }
    }

    // ------------------------------------------------------------ controls

    @Test
    fun confirmButton() = runComposeUiTest {
        setContent { M3ETheme(useDynamicColor = false) { ConfirmButtonSnippet() } }
        val button = onNode(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Button))
        button.performClick()
        waitForIdle()
        button.assertIsNotEnabled() // loading
    }

    @Test
    fun pillSegmentedControl() = runComposeUiTest {
        setContent { M3ETheme(useDynamicColor = false) { PillSegmentedControlSnippet() } }
        onNodeWithText("Year").performClick()
        onNodeWithText("Year").assertIsSelected()
    }

    @Test
    fun selectablePillGroup() = runComposeUiTest {
        setContent { M3ETheme(useDynamicColor = false) { SelectablePillGroupSnippet() } }
        onNodeWithText("Rent").performClick()
        onNodeWithText("Rent").assertIsSelected()
    }

    @Test
    fun selectablePillChip() = runComposeUiTest {
        setContent { M3ETheme(useDynamicColor = false) { SelectablePillChipSnippet() } }
        onNodeWithText("Month").assertIsSelected()
        onNodeWithText("Year").performClick()
        onNodeWithText("Year").assertIsSelected()
        onNodeWithText("Month").assertIsNotSelected()
    }

    @Test
    fun expandablePillTile() = runComposeUiTest {
        setContent { M3ETheme(useDynamicColor = false) { ExpandablePillTileSnippet() } }
        onNodeWithText("EUR").assertDoesNotExist()
        onNodeWithText("Currency").performClick()
        waitForIdle()
        onNodeWithText("EUR").performClick()
        waitForIdle()
        // Closed again, with the new choice on its badge.
        onNodeWithText("USD").assertDoesNotExist()
        onNodeWithText("EUR").assertExists()
    }

    @Test
    fun segmentedCardList() = runComposeUiTest {
        var opened = 0
        setContent {
            M3ETheme(useDynamicColor = false) { SegmentedCardListSnippet(openCurrencyPicker = { opened++ }) }
        }
        onNodeWithText("Currency").performClick()
        assertEquals(1, opened)
        onNodeWithText("Daily reminder").assertIsOn().performClick()
        onNodeWithText("Daily reminder").assertIsOff()
    }

    @Test
    fun stepSliderCard() = runComposeUiTest {
        setContent { M3ETheme(useDynamicColor = false) { StepSliderCardSnippet() } }
        // The slider is named by the title and says the readout.
        onNode(hasContentDescription("Monthly budget") and hasStateDescription("$500")).assertExists()
    }

    @Test
    fun form() = runComposeUiTest {
        setContent { M3ETheme(useDynamicColor = false) { FormSnippet() } }
        onNodeWithText("New expense").assertExists()
        onNodeWithContentDescription("Amount").performTextInput("12.50")
        onNodeWithContentDescription("Note").performTextInput("Coffee")
        onNodeWithText("12.50").assertExists()
        onNodeWithText("Coffee").assertExists()
    }

    @Test
    fun password() = runComposeUiTest {
        var signedIn: String? = null
        setContent { M3ETheme(useDynamicColor = false) { PasswordSnippet { signedIn = it } } }
        val field = onNodeWithContentDescription("Password")
        field.assert(SemanticsMatcher.keyIsDefined(SemanticsProperties.Password))
        field.assert(SemanticsMatcher.keyIsDefined(SemanticsProperties.ContentType))
        field.performTextInput("secret")
        field.assert(SemanticsMatcher.expectValue(SemanticsProperties.EditableText, AnnotatedString("••••••")))
        onNodeWithContentDescription("Show password").performClick()
        field.assert(SemanticsMatcher.expectValue(SemanticsProperties.EditableText, AnnotatedString("secret")))
        field.performImeAction()
        assertEquals("secret", signedIn)
    }

    @Test
    fun searchBar() = runComposeUiTest {
        setContent { M3ETheme(useDynamicColor = false) { SearchBarSnippet() } }
        onNodeWithContentDescription("Search entries").performTextInput("bus")
        onNodeWithText("bus").assertExists()
        onNodeWithContentDescription("Clear").performClick()
        onNodeWithText("bus").assertDoesNotExist()
    }

    @Test
    fun searchView() = runComposeUiTest {
        setContent { M3ETheme(useDynamicColor = false) { SearchViewSnippet() } }
        onNodeWithText("Vienna").assertDoesNotExist()
        onNodeWithContentDescription("Search").performClick()
        waitForIdle()
        onNodeWithText("Vienna").performClick()
        waitForIdle()
        onNodeWithText("Berlin").assertDoesNotExist()
        onNodeWithText("Vienna").assertExists()
    }

    @Test
    fun carousel() = runComposeUiTest {
        setContent { M3ETheme(useDynamicColor = false) { CarouselSnippet() } }
        onNodeWithText("Coast").assertExists()
    }

    // ---------------------------------------------------------- navigation

    @Test
    fun navBar() = runComposeUiTest {
        setContent { M3ETheme(useDynamicColor = false) { NavBarSnippet() } }
        onNodeWithContentDescription("Home").assertIsSelected()
        onNodeWithContentDescription("Settings").performClick()
        waitForIdle()
        onNodeWithContentDescription("Settings").assertIsSelected()
    }

    @Test
    fun standardNavBar() = runComposeUiTest {
        val destinations = listOf(
            M3ENavDestination("Home", Icons.Outlined.Home),
            M3ENavDestination("Stats", Icons.Outlined.BarChart),
        )
        setContent { M3ETheme(useDynamicColor = false) { StandardNavBarSnippet(destinations) } }
        onNode(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Tab).and(hasText("Stats")))
            .performClick()
        waitForIdle()
        onNode(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Tab).and(hasText("Stats")))
            .assertIsSelected()
    }

    @Test
    fun navBarStyle() = runComposeUiTest {
        val destinations = listOf(
            M3ENavDestination("Home", Icons.Outlined.Home),
            M3ENavDestination("Stats", Icons.Outlined.BarChart),
        )
        setContent { M3ETheme(useDynamicColor = false) { NavBarStyleSnippet(destinations) } }
        // Icons only: the current destination shows no label, but keeps its name.
        onNodeWithText("Home").assertDoesNotExist()
        onNodeWithContentDescription("Home").assertIsSelected()
        onNodeWithContentDescription("Stats").performClick()
        waitForIdle()
        onNodeWithContentDescription("Stats").assertIsSelected()
    }

    @Test
    fun tabActive() = runComposeUiTest {
        var ticks = 0
        setContent { M3ETheme(useDynamicColor = false) { TabActiveSnippet(refreshClock = { ticks++ }) } }
        waitForIdle()
        assertTrue(ticks >= 1, "ticks while active: $ticks")
    }

    @Test
    fun expandableFab() = runComposeUiTest {
        var expenses = 0
        setContent {
            M3ETheme(useDynamicColor = false) { ExpandableFabSnippet(addExpense = { expenses++ }, addIncome = {}) }
        }
        onNodeWithContentDescription("Quick actions").performClick()
        waitForIdle()
        onNodeWithText("Expense").performClick()
        assertEquals(1, expenses)
    }

    @Test
    fun addFab() = runComposeUiTest {
        var added = 0
        setContent { M3ETheme(useDynamicColor = false) { AddFabSnippet(addEntry = { added++ }) } }
        onNodeWithContentDescription("Add entry").performClick()
        assertEquals(1, added)
    }

    @Test
    fun appBars() = runComposeUiTest {
        var back = 0
        var edit = 0
        setContent { M3ETheme(useDynamicColor = false) { AppBarsSnippet(onBack = { back++ }, onEdit = { edit++ }) } }
        onNodeWithText("Groceries").assertExists()
        onNodeWithContentDescription("Back").performClick()
        onNodeWithContentDescription("Edit").performClick()
        assertEquals(1, back)
        assertEquals(1, edit)
    }

    // --------------------------------------------------- dialogs and states

    @Test
    fun confirmDialog() = runComposeUiTest {
        var deleted = 0
        setContent { M3ETheme(useDynamicColor = false) { ConfirmDialogSnippet(delete = { deleted++ }) } }
        onNodeWithText("Delete entry").performClick()
        onNodeWithText("Delete this entry?").assertExists()
        onNodeWithText("Delete").performClick()
        waitForIdle()
        assertEquals(1, deleted)
        onNodeWithText("Delete this entry?").assertDoesNotExist()
    }

    @Test
    fun bottomSheet() = runComposeUiTest {
        setContent { M3ETheme(useDynamicColor = false) { BottomSheetSnippet() } }
        onNodeWithText("Sort").performClick()
        waitForIdle()
        onNodeWithText("Sort by").assertExists()
        onNodeWithText("Amount").performClick()
        waitForIdle()
        onNodeWithText("Sort by").assertDoesNotExist()
    }

    @Test
    fun optionSheet() = runComposeUiTest {
        setContent { M3ETheme(useDynamicColor = false) { OptionSheetSnippet() } }
        onNodeWithText("Sort by Date").performClick()
        waitForIdle()
        onNodeWithText("Category").performClick()
        waitForIdle()
        onNodeWithText("Sort by Category").assertExists()
        onNodeWithText("Amount").assertDoesNotExist()
    }

    @Test
    fun listItem() = runComposeUiTest {
        setContent { M3ETheme(useDynamicColor = false) { ListItemSnippet() } }
        onNodeWithText("Savings").assertIsNotSelected().performClick()
        onNodeWithText("Savings").assertIsSelected()
        onNodeWithText("Checking").assertIsNotSelected()
    }

    @Test
    fun snackBarHost() = runComposeUiTest {
        var restored = 0
        setContent { M3ETheme(useDynamicColor = false) { SnackBarHostSnippet(restore = { restored++ }) } }
        onNodeWithText("Delete").performClick()
        onNodeWithText("Entry deleted").assertExists()
        onNodeWithText("Undo").performClick()
        waitForIdle()
        assertEquals(1, restored)
        onNodeWithText("Entry deleted").assertDoesNotExist()
    }

    @Test
    fun floatingSnackBar() = runComposeUiTest {
        var undone = 0
        setContent { M3ETheme(useDynamicColor = false) { FloatingSnackBarSnippet(undo = { undone++ }) } }
        onNodeWithText("Entry saved").assertExists()
        onNodeWithText("Undo").performClick()
        waitForIdle()
        assertEquals(1, undone)
        onNodeWithText("Entry saved").assertDoesNotExist()
    }

    @Test
    fun emptyAndErrorStates() = runComposeUiTest {
        var added = 0
        var reloaded = 0
        setContent {
            M3ETheme(useDynamicColor = false) {
                Column {
                    EmptyStateSnippet(addEntry = { added++ })
                    ErrorStateSnippet(reload = { reloaded++ })
                }
            }
        }
        onNodeWithText("Add expense").performClick()
        onNodeWithText("Retry").performClick()
        assertEquals(1, added)
        assertEquals(1, reloaded)
    }

    @Test
    fun inlineError() = runComposeUiTest {
        var reloaded = 0
        setContent { M3ETheme(useDynamicColor = false) { InlineErrorSnippet(reload = { reloaded++ }) } }
        onNodeWithText("Couldn't load this week's chart.").assertExists()
        onNodeWithText("Try again").performClick()
        assertEquals(1, reloaded)
    }

    // -------------------------------------------------------- data display

    @Test
    fun currencyTextAndProgress() = runComposeUiTest {
        setContent {
            M3ETheme(useDynamicColor = false) {
                Column {
                    CurrencyTextSnippet()
                    ProgressSnippet()
                }
            }
        }
        onNodeWithText("$1,234.56").assertExists()
        onNodeWithText("62%").assertExists()
    }

    @Test
    fun statBento() = runComposeUiTest {
        var opened = 0
        setContent { M3ETheme(useDynamicColor = false) { StatBentoSnippet(openSpending = { opened++ }) } }
        onNodeWithText("Spent").performClick()
        assertEquals(1, opened)
        onNodeWithText("Saved").assertExists()
    }

    @Test
    fun capsuleBarChart() = runComposeUiTest {
        setContent { M3ETheme(useDynamicColor = false) { CapsuleBarChartSnippet() } }
        onNodeWithText("Wed").assertIsSelected()
        onNodeWithText("Tue").performClick()
        onNodeWithText("Tue").assertIsSelected()
    }

    @Test
    fun pressableCard() = runComposeUiTest {
        var opened = 0
        setContent { M3ETheme(useDynamicColor = false) { PressableCardSnippet(openBudget = { opened++ }) } }
        onNodeWithText("Budget").performClick()
        assertEquals(1, opened)
    }

    @Test
    fun badgesAndLoading() = runComposeUiTest {
        setContent {
            M3ETheme(useDynamicColor = false) {
                Column {
                    CategoryBadges()
                    LoadingSnippet(loading = false)
                    LoadingSnippet(loading = true)
                }
            }
        }
        onNodeWithText("Loaded").assertExists()
    }

    @Test
    fun expressiveShapes() = runComposeUiTest {
        setContent { M3ETheme(useDynamicColor = false) { ExpressiveShapesSnippet() } }
        onNodeWithText("Ticket").assertExists()
    }

    @Test
    fun appLoading() = show { AppLoadingSnippet() }

    @Test
    fun staggeredEntrance() = runComposeUiTest {
        setContent { M3ETheme(useDynamicColor = false) { StaggeredEntranceSnippet() } }
        waitForIdle()
        onNodeWithText("Lunch").assertExists()
    }
}
