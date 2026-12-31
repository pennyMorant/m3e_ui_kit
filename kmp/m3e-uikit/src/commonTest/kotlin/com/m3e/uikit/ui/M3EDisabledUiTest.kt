package com.m3e.uikit.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.width
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Language
import androidx.compose.material3.ColorScheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.graphics.luminance
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.assertHasNoClickAction
import androidx.compose.ui.test.assertIsEnabled
import androidx.compose.ui.test.assertIsFocused
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.assertIsOn
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.dp
import com.m3e.uikit.components.M3EInputField
import com.m3e.uikit.components.M3ESearchBar
import com.m3e.uikit.components.M3ESettingRow
import com.m3e.uikit.components.M3EToggleRow
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/**
 * The form components disabled: they take no input and play no haptic,
 * assistive tech hears that they are disabled, and they are drawn in
 * Compose's disabled colour, `onSurface` at 38% (ListTokens.ItemDisabled*,
 * OutlinedTextFieldTokens.Disabled*). The Flutter kit's twin is
 * m3e_disabled_test.dart.
 */
@OptIn(ExperimentalTestApi::class)
class M3EDisabledUiTest : UiTest() {

    private fun disabled(cs: ColorScheme) = cs.onSurface.copy(alpha = 0.38f)

    // The fields' insetSurfaceColor is surfaceContainerHigh.

    /** Shows [content] on the scheme's surface, 360dp wide, tagged "content". */
    private fun ComposeUiTest.showOnSurface(
        haptics: RecordingM3EHaptics = RecordingM3EHaptics(),
        content: @Composable () -> Unit,
    ): Lazy<ColorScheme> = showKit(haptics) {
        Box(Modifier.background(MaterialTheme.colorScheme.surface).testTag("content").width(360.dp)) {
            content()
        }
    }

    private fun ComposeUiTest.textColor(text: String): Color =
        onNodeWithText(text, useUnmergedTree = true).textLayout().layoutInput.style.color

    private fun ComposeUiTest.px(dp: Int): Float = with(density) { dp.dp.toPx() }

    /**
     * The darkest pixel's luminance in [bounds]: nothing drawn there is
     * darker than its darkest colour.
     */
    private fun ComposeUiTest.darkest(bounds: Rect): Float {
        val pixels = onRoot().captureToImage().toPixelMap()
        var least = 1f
        for (y in bounds.top.toInt() until bounds.bottom.toInt().coerceAtMost(pixels.height)) {
            for (x in bounds.left.toInt() until bounds.right.toInt().coerceAtMost(pixels.width)) {
                least = minOf(least, pixels[x, y].luminance())
            }
        }
        return least
    }

    /**
     * Asserts that nothing in [bounds] is drawn darker than the disabled
     * colour on [backgrounds] (the darkest of them), but something is drawn.
     */
    private fun ComposeUiTest.assertAllDisabled(bounds: Rect, cs: ColorScheme, backgrounds: List<Color>) {
        val floor = backgrounds.minOf { disabled(cs).compositeOver(it).luminance() }
        val least = darkest(bounds)
        assertTrue(least >= floor - 0.02f, "a part is darker ($least) than the disabled colour ($floor)")
        assertTrue(least < backgrounds.minOf { it.luminance() } - 0.02f, "nothing is drawn: $least")
    }

    private fun ComposeUiTest.bounds(tag: String): Rect = onNodeWithTag(tag).fetchSemanticsNode().boundsInRoot

    /** A disabled badge's fill on the surface: the disabled colour at 9%. */
    private fun badgeFill(cs: ColorScheme) = disabled(cs).copy(alpha = 0.09f).compositeOver(cs.surface)

    @Test
    fun aDisabledSettingRowTakesNoClickAndPlaysNoHaptic() = runComposeUiTest {
        val haptics = RecordingM3EHaptics()
        var clicks = 0
        showOnSurface(haptics) {
            M3ESettingRow(title = "Currency", onClick = { clicks++ }, enabled = false, trailingText = "CNY")
        }
        onNodeWithText("Currency").assertIsNotEnabled().performClick()
        waitForIdle()
        assertEquals(0, clicks)
        assertTrue(haptics.played.isEmpty(), "played ${haptics.played}")
    }

    @Test
    fun aSettingRowWithoutAClickOnlyShowsSomething() = runComposeUiTest {
        showOnSurface { M3ESettingRow(title = "Version", onClick = null, trailingText = "1.0.0") }
        onNodeWithText("Version").assertIsEnabled().assertHasNoClickAction()
        // One thing to hear.
        onNodeWithText("1.0.0").assertHasNoClickAction()
        assertEquals(
            onNodeWithText("Version").fetchSemanticsNode().id,
            onNodeWithText("1.0.0").fetchSemanticsNode().id,
        )
    }

    @Test
    fun anInputFieldTakesTheFocusTheAppGivesIt() = runComposeUiTest {
        val focus = FocusRequester()
        showOnSurface { M3EInputField("", {}, Modifier.focusRequester(focus), label = "Note") }
        runOnIdle { focus.requestFocus() }
        onNodeWithContentDescription("Note").assertIsFocused()
    }

    @Test
    fun aDisabledToggleRowSaysItsStateTakesNoTapAndIsDrawnDisabled() = runComposeUiTest {
        val haptics = RecordingM3EHaptics()
        val changes = mutableListOf<Boolean>()
        val cs by showOnSurface(haptics) {
            M3EToggleRow(
                title = "Sync",
                checked = true,
                onCheckedChange = { changes += it },
                enabled = false,
                subtitle = "Keep records on every device",
                icon = Icons.Rounded.Language,
            )
        }
        onNodeWithText("Sync").assertIsNotEnabled().assertIsOn().performClick()
        waitForIdle()
        assertTrue(changes.isEmpty(), "changed to $changes")
        assertTrue(haptics.played.isEmpty(), "played ${haptics.played}")
        assertEquals(disabled(cs), textColor("Sync"))
        assertEquals(disabled(cs), textColor("Keep records on every device"))
        // The texts, the badge and the switch (Compose's disabled switch: its
        // track onSurface at 12%, its check onSurface at 38%).
        assertAllDisabled(bounds("content"), cs, listOf(cs.surface, badgeFill(cs)))
    }

    @Test
    fun aDisabledFieldIsNotEditableAndDrawnDisabledEvenInError() = runComposeUiTest {
        val cs by showOnSurface {
            Column {
                M3EInputField(
                    value = "Lunch",
                    onValueChange = {},
                    enabled = false,
                    label = "Note",
                    supportingText = "Too short",
                    isError = true,
                )
                M3EInputField(value = "", onValueChange = {}, enabled = false, placeholder = "What was it for?")
            }
        }
        val field = onNodeWithContentDescription("Note").assertIsNotEnabled()
        assertEquals(disabled(cs), field.textLayout().layoutInput.style.color)
        assertEquals(disabled(cs), textColor("Too short"))
        assertEquals(disabled(cs), textColor("What was it for?"))
        val inset = cs.surfaceContainerHigh
        // The label, the text and the supporting line, on the page or the
        // field: none darker, none in the error colour.
        assertAllDisabled(bounds("content"), cs, listOf(cs.surface, inset))
        // The field keeps its recessed container, with no border.
        val box = field.fetchSemanticsNode().boundsInRoot
        val pixels = onRoot().captureToImage().toPixelMap()
        val inside = pixels[box.left + px(6), box.center.y]
        assertTrue(inside.isNear(inset, 0.02f), "container $inside, expected $inset")
        // On the border's line, which disabled is not drawn.
        val edge = pixels[box.left + 0.5f, box.center.y]
        assertTrue(edge.isNear(inset, 0.02f), "edge $edge, expected $inset")
    }

    @Test
    fun aDisabledSearchBarTakesNoClearAndIsDrawnDisabled() = runComposeUiTest {
        val haptics = RecordingM3EHaptics()
        val asked = mutableListOf<String>()
        val cs by showOnSurface(haptics) {
            Column {
                M3ESearchBar(
                    query = "rent",
                    onQueryChange = { asked += it },
                    enabled = false,
                    placeholder = "Find",
                    clearContentDescription = "Clear",
                )
                M3ESearchBar(query = "", onQueryChange = {}, enabled = false, placeholder = "Search")
            }
        }
        // A disabled field cannot be set: it has no SetText action.
        val field = onNodeWithContentDescription("Find").assertIsNotEnabled()
        assertTrue(SemanticsActions.SetText !in field.fetchSemanticsNode().config)
        assertEquals(disabled(cs), field.textLayout().layoutInput.style.color)
        onNodeWithContentDescription("Clear").assertIsNotEnabled().performClick()
        waitForIdle()
        assertTrue(asked.isEmpty(), "asked $asked")
        assertTrue(haptics.played.isEmpty(), "played ${haptics.played}")
        val inset = cs.surfaceContainerHigh
        // The search icons, the query, the placeholder (not read: the field
        // says it as its name) and the clear icon.
        assertAllDisabled(bounds("content"), cs, listOf(cs.surface, inset, cs.surfaceContainerHighest))
    }
}
