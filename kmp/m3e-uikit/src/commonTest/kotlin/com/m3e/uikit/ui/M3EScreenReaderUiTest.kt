package com.m3e.uikit.ui

import androidx.compose.material3.Text
import androidx.compose.ui.semantics.ProgressBarRangeInfo
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.semantics.getOrNull
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.hasContentDescription
import androidx.compose.ui.test.hasSetTextAction
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.isHeading
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performImeAction
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.text.input.ImeAction
import com.m3e.uikit.components.M3EConfirmButton
import com.m3e.uikit.components.M3EFloatingSnackBar
import com.m3e.uikit.components.M3EFormCard
import com.m3e.uikit.components.M3ESearchBar
import com.m3e.uikit.components.M3EStepSliderCard
import com.m3e.uikit.primitives.M3EBarDatum
import com.m3e.uikit.primitives.M3ECapsuleBarChart
import com.m3e.uikit.primitives.M3EPageSkeleton
import com.m3e.uikit.shell.M3ESecondaryAppBar
import com.m3e.uikit.shell.M3EShellAppBar
import kotlin.test.Test
import kotlin.test.assertEquals

/**
 * What TalkBack is told of the kit's components, as the Flutter kit's
 * (m3e_screen_reader_test.dart): titles that are headings, a value with
 * each bar and slider, and a word for each wait.
 */
@OptIn(ExperimentalTestApi::class)
class M3EScreenReaderUiTest : UiTest() {

    @Test
    fun appBarAndFormCardTitlesAreHeadings() = runComposeUiTest {
        showKit {
            androidx.compose.foundation.layout.Column {
                M3EShellAppBar(title = "Ledger")
                M3ESecondaryAppBar(title = "Details", onBackClick = {})
                M3EFormCard(title = "Account") { Text("Body") }
            }
        }
        for (title in listOf("Ledger", "Details", "Account")) {
            onNodeWithText(title).assert(isHeading())
        }
        onNodeWithText("Body").assert(SemanticsMatcher.keyNotDefined(SemanticsProperties.Heading))
    }

    @Test
    fun eachBarSaysItsLabelAndAmount() = runComposeUiTest {
        showKit {
            M3ECapsuleBarChart(
                data = listOf(M3EBarDatum("Mon", 1f, "$12"), M3EBarDatum("Tue", 2f, "$30")),
                selectedIndex = 0,
                onSelectIndex = {},
            )
        }
        // The bar, not the readout: the readout says the selected one.
        onNode(hasContentDescription("Tue, $30") and hasText("Tue")).assertExists()
        onNode(hasContentDescription("Mon, $12") and hasText("Mon")).assertExists()
    }

    @Test
    fun theSliderIsNamedByTheTitleAndSaysTheReadout() = runComposeUiTest {
        showKit {
            M3EStepSliderCard(
                title = "Budget",
                subtitle = "Each month",
                value = 2f,
                onValueChange = {},
                valueRange = 0f..4f,
                steps = 3,
                valueFormatter = { "$${(it * 100).toInt()}" },
            )
        }
        val slider = onNode(SemanticsMatcher.keyIsDefined(SemanticsProperties.ProgressBarRangeInfo))
        val config = slider.fetchSemanticsNode().config
        assertEquals(listOf("Budget"), config.getOrNull(SemanticsProperties.ContentDescription))
        assertEquals("$200", config.getOrNull(SemanticsProperties.StateDescription))
        // The title and the readout are said once, by the slider; the
        // subtitle as it is.
        val hidden = SemanticsMatcher.keyIsDefined(SemanticsProperties.HideFromAccessibility)
        onNode(hasText("Budget") and hidden).assertExists()
        onNode(hasText("$200") and hidden).assertExists()
        onNode(hasText("Each month") and !hidden).assertExists()
    }

    @Test
    fun thePageSkeletonIsOneIndeterminateProgressIndicator() = runComposeUiTest {
        showKit { M3EPageSkeleton() }
        val nodes = onAllNodes(SemanticsMatcher.keyIsDefined(SemanticsProperties.ProgressBarRangeInfo))
            .fetchSemanticsNodes()
        assertEquals(1, nodes.size)
        assertEquals(ProgressBarRangeInfo.Indeterminate, nodes.single().config[SemanticsProperties.ProgressBarRangeInfo])
    }

    @Test
    fun aLoadingConfirmButtonKeepsItsNameAndSaysItIsInProgress() = runComposeUiTest {
        showKit { M3EConfirmButton(label = "Save", onClick = {}, loading = true) }
        val button = onNodeWithContentDescription("Save")
        assertEquals("In progress", button.fetchSemanticsNode().config.getOrNull(SemanticsProperties.StateDescription))
        // The spinner is no node of its own.
        assertEquals(
            0,
            onAllNodes(SemanticsMatcher.keyIsDefined(SemanticsProperties.ProgressBarRangeInfo))
                .fetchSemanticsNodes().size,
        )
    }

    @Test
    fun theSnackBarIsAPaneAsMaterialsSnackbarHostMakesIt() = runComposeUiTest {
        showKit { M3EFloatingSnackBar(message = "Saved") }
        val pane = onNode(SemanticsMatcher.keyIsDefined(SemanticsProperties.PaneTitle))
        assertEquals("Alert", pane.fetchSemanticsNode().config[SemanticsProperties.PaneTitle])
        pane.assert(SemanticsMatcher.keyIsDefined(SemanticsProperties.LiveRegion))
    }

    @Test
    fun theSearchFieldHasASearchKeyThatCallsOnSearch() = runComposeUiTest {
        val searched = mutableListOf<String>()
        showKit { M3ESearchBar(query = "rent", onQueryChange = {}, onSearch = { searched += it }) }
        val field = onNode(hasSetTextAction())
        assertEquals(ImeAction.Search, field.fetchSemanticsNode().config[SemanticsProperties.ImeAction])
        field.performImeAction()
        assertEquals(listOf("rent"), searched)
    }
}
