package com.m3e.uikit.ui

import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Language
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.dp
import com.m3e.uikit.components.M3EConfirmDialog
import com.m3e.uikit.components.M3EExpandablePillTile
import com.m3e.uikit.components.M3EFormCard
import com.m3e.uikit.components.M3EInlineErrorCard
import com.m3e.uikit.components.M3ESelectablePillChip
import com.m3e.uikit.components.M3ESettingRow
import com.m3e.uikit.primitives.M3EBarDatum
import com.m3e.uikit.primitives.M3ECapsuleBarChart
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/**
 * Long texts, at 200% text on a 360dp phone, where the components' short
 * examples in [M3ELargeTextUiTest] fit: each component keeps every part it
 * shows readable, as the Flutter kit's (m3e_long_text_test.dart).
 */
@OptIn(ExperimentalTestApi::class)
class M3ELongTextUiTest : UiTest() {

    private fun ComposeUiTest.showLarge(content: @Composable () -> Unit) {
        showKit {
            val density = LocalDensity.current.density
            CompositionLocalProvider(LocalDensity provides Density(density, fontScale = 2f)) {
                Box(Modifier.width(360.dp)) { content() }
            }
        }
    }

    private fun ComposeUiTest.widthOf(text: String): Float =
        onNodeWithText(text, useUnmergedTree = true).fetchSemanticsNode().boundsInRoot.width

    private fun ComposeUiTest.linesOf(text: String): Int =
        onNodeWithText(text, useUnmergedTree = true).textLayout().lineCount

    @Test
    fun aChipInAScrollingRowShowsItsLabel() = runComposeUiTest {
        showKit {
            Row(Modifier.horizontalScroll(rememberScrollState())) {
                M3ESelectablePillChip(selected = false, onSelect = {}, label = "Groceries")
            }
        }
        assertTrue(widthOf("Groceries") > 0f, "the label has no width")
        assertEquals(1, linesOf("Groceries"))
    }

    @Test
    fun theReadoutKeepsTheAmountBesideALongLabel() = runComposeUiTest {
        val label = "Tuesday the fourteenth of September"
        showLarge {
            M3ECapsuleBarChart(
                data = listOf(M3EBarDatum(label, 1f, "$1,234")),
                selectedIndex = 0,
                onSelectIndex = {},
            )
        }
        val amount = onNodeWithText("$1,234", useUnmergedTree = true).fetchSemanticsNode().boundsInRoot
        val screen = with(density) { 360.dp.toPx() }
        assertTrue(amount.width > 0f && amount.right <= screen + 0.5f, "the amount: $amount")
        assertEquals(1, linesOf("$1,234"))
        // The readout's label, above the bar's.
        val readoutLabel = onAllNodesWithText(label, useUnmergedTree = true)[0]
        assertTrue(readoutLabel.textLayout().lineCount > 1, "the label wraps")
    }

    @Test
    fun whatSitsBesideATextGoesUnderIt() = runComposeUiTest {
        showLarge {
            Column {
                M3ESettingRow(title = "Language", onClick = {}, trailingText = "English (United Kingdom)")
                M3EFormCard(title = "Welcome back", trailing = { Text("Create") }) {}
                M3EInlineErrorCard(message = "No connection", onRetry = {}, retryLabel = "Retry")
            }
        }
        fun bounds(text: String) = onNodeWithText(text, useUnmergedTree = true).fetchSemanticsNode().boundsInRoot
        for ((text, under) in listOf(
            "Language" to "English (United Kingdom)",
            "Welcome back" to "Create",
            "No connection" to "Retry",
        )) {
            assertTrue(bounds(under).top >= bounds(text).bottom, "$under under $text")
        }
    }

    @Test
    fun aTilesBadgeGoesUnderItsSubtitle() = runComposeUiTest {
        showLarge {
            M3EExpandablePillTile(
                icon = Icons.Rounded.Language,
                title = "Theme",
                subtitle = "Colours and contrast",
                items = listOf("System"),
                selected = "System",
                labelOf = { it },
                selectedBadgeLabel = "System",
                onSelect = {},
            )
        }
        fun bounds(text: String) = onNodeWithText(text, useUnmergedTree = true).fetchSemanticsNode().boundsInRoot
        assertTrue(bounds("System").top >= bounds("Colours and contrast").bottom)
    }

    @Test
    fun aTilesLongBadgeKeepsTheChevron() = runComposeUiTest {
        showLarge {
            M3EExpandablePillTile(
                icon = Icons.Rounded.Language,
                title = "Language",
                items = listOf("en"),
                selected = "en",
                labelOf = { it },
                selectedBadgeLabel = "English (United States)",
                onSelect = {},
            )
        }
        assertEquals(1, linesOf("English (United States)"))
        val badge = onNodeWithText("English (United States)", useUnmergedTree = true)
            .fetchSemanticsNode().boundsInRoot
        val screen = with(density) { 360.dp.toPx() }
        // The 24dp chevron and its 6dp gap still fit after the badge.
        assertTrue(badge.right + with(density) { 30.dp.toPx() } <= screen, "the badge: $badge")
    }

    @Test
    fun aDialogsButtonsStackWhereALabelWouldWrap() = runComposeUiTest {
        var confirm by mutableStateOf("Yes")
        showLarge {
            M3EConfirmDialog(title = "Delete?", message = "Gone.", confirmLabel = confirm, onConfirm = {}, onDismiss = {}, cancelLabel = "No")
        }
        fun bounds(text: String) = onNodeWithText(text).fetchSemanticsNode().boundsInRoot
        assertEquals(bounds("No").top, bounds("Yes").top)
        confirm = "Delete permanently"
        waitForIdle()
        assertTrue(bounds(confirm).bottom <= bounds("No").top)
        assertEquals(bounds(confirm).width, bounds("No").width)
    }
}
