package com.m3e.uikit.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Language
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.input.InputMode
import androidx.compose.ui.input.InputModeManager
import androidx.compose.ui.input.key.Key
import androidx.compose.ui.platform.LocalInputModeManager
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.semantics.getOrNull
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsNodeInteraction
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.isFocused
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performKeyInput
import androidx.compose.ui.test.performMouseInput
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.pressKey
import androidx.compose.ui.test.requestFocus
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.dp
import com.m3e.uikit.components.M3EAddFab
import com.m3e.uikit.components.M3EConfirmButton
import com.m3e.uikit.components.M3EExpandablePillTile
import com.m3e.uikit.components.M3EPillSegmentItem
import com.m3e.uikit.components.M3EPillSegmentedControl
import com.m3e.uikit.components.M3ESelectablePillChip
import com.m3e.uikit.components.M3ESettingRow
import com.m3e.uikit.components.M3EToggleRow
import com.m3e.uikit.primitives.M3EBarDatum
import com.m3e.uikit.primitives.M3ECapsuleBarChart
import com.m3e.uikit.primitives.M3EPressableCard
import com.m3e.uikit.theme.M3EThemeTokens
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/**
 * The kit's tappable components with a keyboard and a mouse, as the
 * Flutter kit's (m3e_state_layer_test.dart).
 *
 * Their ripple is Compose's, which shows a state layer in the content colour
 * while hovered (8%) or focused (10%). The pressable card, which has no
 * press ripple, shows those layers all the same.
 */
@OptIn(ExperimentalTestApi::class)
class M3EStateLayerUiTest : UiTest() {

    private var modes: InputModeManager? = null

    /** The pressable card on a surface; its colours: (card, content). */
    private fun ComposeUiTest.showCard(): () -> Pair<Color, Color> {
        var colours: Pair<Color, Color>? = null
        showKit {
            modes = LocalInputModeManager.current
            Surface(color = MaterialTheme.colorScheme.surface) {
                colours = M3EThemeTokens.extendedColors.tintedCardColor to
                    MaterialTheme.colorScheme.onSurface
                Box(Modifier.size(240.dp, 160.dp), contentAlignment = Alignment.Center) {
                    M3EPressableCard(onClick = {}, modifier = Modifier.size(200.dp, 120.dp).testTag("card")) {
                        Text("Card")
                    }
                }
            }
        }
        return { colours!! }
    }

    /** The colour of the card where its content leaves it bare. */
    private fun SemanticsNodeInteraction.bareColour(): Color {
        val pixels = captureToImage().toPixelMap()
        return pixels[pixels.width / 2, pixels.height * 4 / 5]
    }

    private fun assertLayer(actual: Color, card: Color, content: Color, alpha: Float, what: String) {
        val expected = content.copy(alpha = alpha).compositeOver(card)
        assertTrue(actual.isNear(expected, tolerance = 0.008f), "$what: $actual, expected $expected")
    }

    @Test
    fun pressableCardShowsTheHoverLayer() = runComposeUiTest {
        val colours = showCard()
        val card = onNodeWithTag("card")
        val (container, content) = colours()
        assertLayer(card.bareColour(), container, content, 0f, "at rest")

        card.performMouseInput { enter(center) }
        waitForIdle()
        assertLayer(card.bareColour(), container, content, 0.08f, "hovered")

        card.performMouseInput { exit() }
        waitForIdle()
        assertLayer(card.bareColour(), container, content, 0f, "no longer hovered")
    }

    @Test
    fun pressableCardShowsTheFocusLayer() = runComposeUiTest {
        val colours = showCard()
        val card = onNodeWithTag("card")
        val (container, content) = colours()
        runOnIdle { modes!!.requestInputMode(InputMode.Keyboard) }
        card.requestFocus()
        waitForIdle()
        assertLayer(card.bareColour(), container, content, 0.1f, "focused")
    }

    @Test
    fun pressableCardHasNoPressRipple() = runComposeUiTest {
        val colours = showCard()
        val card = onNodeWithTag("card")
        val (container, content) = colours()
        mainClock.autoAdvance = false
        card.performTouchInput { down(center) }
        mainClock.advanceTimeBy(400)
        // Scaled about its centre, the card still covers the point read.
        assertLayer(card.bareColour(), container, content, 0f, "pressed")
        card.performTouchInput { up() }
        mainClock.autoAdvance = true
    }

    @Test
    fun tabReachesEachComponentAndEnterActivatesIt() = runComposeUiTest {
        val log = mutableListOf<String>()
        var segment by mutableStateOf(0)
        var chip by mutableStateOf(false)
        var toggle by mutableStateOf(false)
        var bar by mutableStateOf(0)
        showKit {
            modes = LocalInputModeManager.current
            Column {
                M3EConfirmButton(label = "Confirm", onClick = { log += "confirm" })
                M3EPillSegmentedControl(
                    value = segment,
                    items = listOf(M3EPillSegmentItem(0, "Day"), M3EPillSegmentItem(1, "Week")),
                    onValueChange = { segment = it; log += "segment $it" },
                )
                M3ESelectablePillChip(selected = chip, onSelect = { chip = true; log += "chip" }, label = "Chip")
                M3EExpandablePillTile(
                    icon = Icons.Rounded.Language, title = "Tile", items = listOf("en", "fr"),
                    selected = "en", labelOf = { it }, selectedBadgeLabel = "EN", onSelect = {},
                )
                M3EAddFab(onClick = { log += "fab" })
                M3EPressableCard(onClick = { log += "card" }) { Text("Card") }
                M3ECapsuleBarChart(
                    data = listOf(M3EBarDatum("Mon", 1f, "1"), M3EBarDatum("Tue", 2f, "2")),
                    selectedIndex = bar,
                    onSelectIndex = { bar = it; log += "bar $it" },
                )
                M3ESettingRow(title = "Setting", onClick = { log += "setting" })
                M3EToggleRow(title = "Toggle", checked = toggle, onCheckedChange = { toggle = it; log += "toggle $it" })
            }
        }
        runOnIdle { modes!!.requestInputMode(InputMode.Keyboard) }
        onNodeWithText("Confirm").requestFocus()
        waitForIdle()

        fun focusedText(): String {
            val config = onNode(isFocused()).fetchSemanticsNode().config
            return config.getOrNull(SemanticsProperties.Text)?.joinToString() ?: ""
        }

        // Enter on each stop but the tile, which would open its choices to
        // the next Tab: a selected segment or bar stays as it is.
        val reached = mutableListOf<String>()
        repeat(11) { stop ->
            if (stop > 0) {
                onNode(isFocused()).performKeyInput { pressKey(Key.Tab) }
                waitForIdle()
            }
            val text = focusedText()
            reached += text
            if (text != "Tile, EN") {
                onNode(isFocused()).performKeyInput { pressKey(Key.Enter) }
                waitForIdle()
            }
        }

        assertEquals(
            // The FAB is named by its tooltip, none here.
            listOf("Confirm", "Day", "Week", "Chip", "Tile, EN", "", "Card", "Mon", "Tue", "Setting", "Toggle"),
            reached,
            "the Tab order",
        )
        assertEquals(
            listOf("confirm", "segment 1", "chip", "fab", "card", "bar 1", "setting", "toggle true"),
            log,
            "what Enter activated",
        )
    }
}
