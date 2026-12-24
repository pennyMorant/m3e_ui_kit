package com.m3e.uikit.flutter

import android.os.VibrationEffect.Composition
import android.view.HapticFeedbackConstants
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

/**
 * The styles must play as the KMP kit plays them on Android
 * (kmp/m3e-uikit/src/androidMain/.../M3EPlatform.android.kt).
 */
class HapticSpecTest {
    @Test
    fun matchesTheKmpKit() {
        assertEquals(
            HapticSpec(Composition.PRIMITIVE_LOW_TICK, 0.45f, HapticFeedbackConstants.CLOCK_TICK),
            HapticSpec.of("selection"),
        )
        assertEquals(
            HapticSpec(Composition.PRIMITIVE_TICK, 0.55f, HapticFeedbackConstants.TEXT_HANDLE_MOVE),
            HapticSpec.of("light"),
        )
        assertEquals(
            HapticSpec(Composition.PRIMITIVE_CLICK, 0.72f, HapticFeedbackConstants.CONTEXT_CLICK),
            HapticSpec.of("medium"),
        )
        assertEquals(
            HapticSpec(Composition.PRIMITIVE_THUD, 0.85f, HapticFeedbackConstants.LONG_PRESS),
            HapticSpec.of("heavy"),
        )
    }

    @Test
    fun rejectsUnknownStyles() {
        assertNull(HapticSpec.of("rumble"))
    }
}
