package com.m3e.uikit.ui

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.size
import androidx.compose.material3.Surface
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.semantics.SemanticsNode
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.semantics.getOrNull
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.hasClickAction
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.dp
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertTrue

/**
 * Every component, for what TalkBack and VoiceOver users depend on, read
 * from the semantics tree both screen readers are built from: each element
 * that can be clicked says what it is, and has a touch area of at least
 * 48dp square (Material's minimum; iOS asks for 44pt) that is its own.
 * Compose stretches a smaller target's touch area to 48dp, as Material's
 * own 40dp buttons and 32dp chips rely on, but only where no other target
 * is closer: two such areas overlapping, with unused space between the
 * targets themselves, is room a target could have had. Targets that meet
 * edge to edge (the bars of a dense chart) leave none. [M3EAccessibilityUiTest] checks each component's roles and
 * names; the Flutter kit's `m3e_a11y_guidelines_test.dart` checks labels,
 * tap target size and text contrast.
 */
@OptIn(ExperimentalTestApi::class)
class M3EAccessibilitySweepUiTest : UiTest() {

    /** What a screen reader says for [node], or `null` for nothing. */
    private fun spokenLabel(node: SemanticsNode): String? {
        val config = node.config
        return listOfNotNull(
            config.getOrNull(SemanticsProperties.ContentDescription)?.joinToString(" "),
            config.getOrNull(SemanticsProperties.Text)?.joinToString(" ") { it.text },
            config.getOrNull(SemanticsProperties.EditableText)?.text,
        ).joinToString(" ").ifBlank { null }
    }

    private fun SemanticsNode.isAncestorOf(other: SemanticsNode): Boolean {
        var parent = other.parent
        while (parent != null) {
            if (parent.id == id) return true
            parent = parent.parent
        }
        return false
    }

    /** Whether [a] and [b] share an edge, or overlap: no space between them. */
    private fun meetEdgeToEdge(a: Rect, b: Rect): Boolean {
        val gapX = maxOf(b.left - a.right, a.left - b.right)
        val gapY = maxOf(b.top - a.bottom, a.top - b.bottom)
        return gapX <= 0.5f && gapY <= 0.5f
    }

    /** The problems of the clickable elements in [content]. */
    private fun problems(name: String, content: @Composable () -> Unit): List<String> {
        val found = mutableListOf<String>()
        runComposeUiTest {
            setContent {
                M3ETheme(useDynamicColor = false) {
                    Surface(Modifier.fillMaxSize()) { Column { content() } }
                }
            }
            waitForIdle()
            val minimum = with(density) { 48.dp.toPx() } - 0.5f
            val targets = onAllNodes(hasClickAction()).fetchSemanticsNodes()
            for (node in targets) {
                val label = spokenLabel(node)
                val touch = node.touchBoundsInRoot
                if (label == null) {
                    found += "$name: a clickable element at ${node.boundsInRoot} says nothing"
                }
                if (touch.width < minimum || touch.height < minimum) {
                    found += "$name: \"$label\" is ${touch.width} x ${touch.height}px to touch, " +
                        "under 48dp ($minimum px)"
                }
            }
            for ((i, a) in targets.withIndex()) {
                for (b in targets.drop(i + 1)) {
                    if (a.isAncestorOf(b) || b.isAncestorOf(a)) continue
                    if (meetEdgeToEdge(a.boundsInRoot, b.boundsInRoot)) continue
                    val overlap = a.touchBoundsInRoot.intersect(b.touchBoundsInRoot)
                    if (overlap.width > 0.5f && overlap.height > 0.5f) {
                        found += "$name: the touch areas of \"${spokenLabel(a)}\" and " +
                            "\"${spokenLabel(b)}\" overlap by ${overlap.width} x ${overlap.height}px"
                    }
                }
            }
        }
        return found
    }

    @Test
    fun everyComponentIsLabelledAndLargeEnoughToTouch() {
        val found = ComponentGallery.cases(ComponentGallery.english)
            .flatMap { (name, content) -> problems(name, content) }
        assertTrue(found.isEmpty(), found.joinToString("\n"))
    }

    @Test
    fun theCheckFindsUnlabelledTargetsTooCloseTogether() {
        val found = problems("canary") {
            Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                Box(Modifier.size(20.dp).clickable {})
                Box(Modifier.size(20.dp).clickable {})
            }
        }
        assertTrue(found.any { "says nothing" in it }, found.toString())
        assertTrue(found.any { "overlap" in it }, found.toString())
    }
}
