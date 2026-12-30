package com.m3e.uikit.primitives

import androidx.compose.ui.unit.dp
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/**
 * [M3ECapsuleBarChart]'s rules, as numbers: the value its bars' heights
 * are relative to, and which of its labels are drawn. The Flutter kit's
 * m3e_capsule_bar_chart_test.dart tests its port of them with the same
 * cases.
 */
class M3ECapsuleBarChartTest {

    private fun bars(vararg values: Float) = values.map { M3EBarDatum(label = "", value = it, formattedValue = "") }

    @Test
    fun theLargestValueIsTheTopHoweverSmall() {
        assertEquals(0.005f, capsuleMaxValue(bars(0.002f, 0.005f)))
        assertEquals(1e-6f, capsuleMaxValue(bars(1e-6f)))
        assertEquals(120f, capsuleMaxValue(bars(42f, 120f, 3f)))
    }

    @Test
    fun aBarIsNeitherTooThinNorTooWide() {
        assertEquals(10.dp, capsuleBarWidth(8.dp))
        assertEquals(24.8.dp, capsuleBarWidth(40.dp))
        assertEquals(32.dp, capsuleBarWidth(160.dp))
    }

    @Test
    fun aNanValueIsLeftOut() {
        assertEquals(20f, capsuleMaxValue(bars(10f, Float.NaN, 20f)))
        assertEquals(20f, capsuleMaxValue(bars(Float.NaN, 20f)))
    }

    @Test
    fun anInfiniteValueIsLeftOut() {
        assertEquals(20f, capsuleMaxValue(bars(10f, Float.POSITIVE_INFINITY, 20f)))
        assertEquals(20f, capsuleMaxValue(bars(Float.NEGATIVE_INFINITY, 20f)))
    }

    @Test
    fun negativeValuesBesidePositiveOnesAreLeftOut() {
        assertEquals(5f, capsuleMaxValue(bars(-50f, 5f)))
    }

    @Test
    fun withNoValueAboveZeroTheTopIsOne() {
        assertEquals(1f, capsuleMaxValue(bars(0f, 0f)))
        assertEquals(1f, capsuleMaxValue(bars(-3f, -1f)))
        assertEquals(1f, capsuleMaxValue(bars(Float.NaN, Float.POSITIVE_INFINITY)))
        assertEquals(1f, capsuleMaxValue(emptyList()))
    }

    @Test
    fun everyLabelIsDrawnWhenTheWidestFitsInASlot() {
        assertEquals(1, capsuleLabelStep(slot = 30f, widest = 26f, spacing = 4f, count = 12))
        assertEquals(1, capsuleLabelStep(slot = 30f, widest = 10f, spacing = 4f, count = 12))
    }

    @Test
    fun otherwiseEveryNthIsTheFewestSlotsTheWidestFitsAcross() {
        // 31 days on a 360dp phone: 10.7dp slots, "31" 12dp wide.
        assertEquals(2, capsuleLabelStep(slot = 10.7f, widest = 12f, spacing = 4f, count = 31))
        assertEquals(2, capsuleLabelStep(slot = 15f, widest = 26f, spacing = 4f, count = 12))
        assertEquals(3, capsuleLabelStep(slot = 10f, widest = 26f, spacing = 4f, count = 12))
    }

    @Test
    fun atMostEveryBarWhichLeavesTheSelectedLabelAlone() {
        assertEquals(12, capsuleLabelStep(slot = 1f, widest = 26f, spacing = 4f, count = 12))
        assertEquals(12, capsuleLabelStep(slot = 0f, widest = 12f, spacing = 4f, count = 12))
        assertEquals(1, capsuleLabelStep(slot = 1f, widest = 26f, spacing = 4f, count = 1))
    }

    @Test
    fun theSelectedLabelIsDrawnInPlaceOfTheOnesItWouldTouch() {
        fun shown(count: Int, selected: Int, step: Int) = (0 until count).filter { capsuleLabelShown(it, selected, step) }
        assertEquals((0 until 12).toList(), shown(12, selected = 5, step = 1))
        assertEquals(listOf(0, 3, 7), shown(12, selected = 7, step = 3))
        assertEquals(listOf(0, 3, 6, 9), shown(12, selected = 6, step = 3))
        assertEquals(listOf(0, 2, 4, 6, 8, 11), shown(12, selected = 11, step = 2))
        assertEquals(listOf(5), shown(12, selected = 5, step = 12))
    }

    @Test
    fun drawnLabelsAreAlwaysAtLeastAStepApart() {
        for (count in 1..40) for (step in 1..count) for (selected in 0 until count) {
            val shown = (0 until count).filter { capsuleLabelShown(it, selected, step) }
            assertTrue(selected in shown)
            assertTrue(
                shown.zipWithNext().all { (a, b) -> b - a >= step },
                "$count bars, every $step, selected $selected: $shown",
            )
        }
    }
}
