package com.m3e.uikit.ui

import androidx.compose.foundation.IndicationNodeFactory
import androidx.compose.foundation.LocalIndication
import androidx.compose.foundation.interaction.InteractionSource
import androidx.compose.material3.ColorScheme
import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.node.CompositionLocalConsumerModifierNode
import androidx.compose.ui.node.DelegatableNode
import androidx.compose.ui.node.currentValueOf
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.v2.runComposeUiTest
import com.m3e.uikit.components.M3EPillSegmentItem
import com.m3e.uikit.components.M3EPillSegmentedControl
import com.m3e.uikit.components.M3ESelectablePillGroup
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals

/**
 * The colour a ripple takes is the content colour where it sits
 * (Ripple.kt:769-781). This indication records that colour as it is made,
 * on the first press, in place of the ripple.
 */
private class ContentColorProbe(private val seen: MutableList<Color>) : IndicationNodeFactory {
    override fun create(interactionSource: InteractionSource): DelegatableNode = Node(seen)

    private class Node(val seen: MutableList<Color>) :
        Modifier.Node(),
        CompositionLocalConsumerModifierNode {
        override fun onAttach() {
            seen += currentValueOf(LocalContentColor)
        }
    }

    override fun equals(other: Any?): Boolean = other === this

    override fun hashCode(): Int = 0
}

/** Pills and segments ripple in their label's colour, as SegmentedButton does. */
@OptIn(ExperimentalTestApi::class)
class M3ERippleColorUiTest : UiTest() {

    @Test
    fun pillsRippleInTheirLabelColour() = runComposeUiTest {
        val seen = mutableListOf<Color>()
        lateinit var cs: ColorScheme
        setContent {
            M3ETheme(useDynamicColor = false) {
                cs = MaterialTheme.colorScheme
                // Whatever surrounds the group must not decide it.
                CompositionLocalProvider(
                    LocalIndication provides ContentColorProbe(seen),
                    LocalContentColor provides Color.Magenta,
                ) {
                    M3ESelectablePillGroup(
                        items = listOf("Q1", "Q2"),
                        selected = "Q1",
                        labelOf = { it },
                        onSelect = {},
                    )
                }
            }
        }
        for (label in listOf("Q1", "Q2")) {
            onNodeWithText(label).performTouchInput {
                down(center)
                advanceEventTime(200)
                up()
            }
        }
        waitForIdle()
        assertEquals(listOf(cs.onSecondaryContainer, cs.onSurfaceVariant), seen)
    }

    @Test
    fun segmentsRippleInTheirLabelColour() = runComposeUiTest {
        val seen = mutableListOf<Color>()
        lateinit var cs: ColorScheme
        setContent {
            M3ETheme(useDynamicColor = false) {
                cs = MaterialTheme.colorScheme
                CompositionLocalProvider(
                    LocalIndication provides ContentColorProbe(seen),
                    LocalContentColor provides Color.Magenta,
                ) {
                    M3EPillSegmentedControl(
                        value = "week",
                        items = listOf(M3EPillSegmentItem("week", "Week"), M3EPillSegmentItem("month", "Month")),
                        onValueChange = {},
                    )
                }
            }
        }
        for (label in listOf("Week", "Month")) {
            onNodeWithText(label).performTouchInput {
                down(center)
                advanceEventTime(200)
                up()
            }
        }
        waitForIdle()
        assertEquals(listOf(cs.onPrimary, cs.onSurfaceVariant), seen)
    }
}
