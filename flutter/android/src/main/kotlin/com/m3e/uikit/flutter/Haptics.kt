package com.m3e.uikit.flutter

import android.content.Context
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.view.HapticFeedbackConstants
import android.view.View

/**
 * How the kit plays one haptic style on Android, the same as the KMP kit's
 * `AndroidM3EHapticFeedback`: a [VibrationEffect.Composition] primitive at a
 * scale where the vibrator supports it, otherwise [fallbackConstant] through
 * [View.performHapticFeedback].
 */
internal data class HapticSpec(
    val primitive: Int,
    val scale: Float,
    val fallbackConstant: Int,
) {
    companion object {
        /** The spec for a Dart `M3EHapticStyle` name, or null for an unknown one. */
        fun of(style: String): HapticSpec? = when (style) {
            "selection" -> HapticSpec(
                VibrationEffect.Composition.PRIMITIVE_LOW_TICK,
                0.45f,
                HapticFeedbackConstants.CLOCK_TICK,
            )
            "light" -> HapticSpec(
                VibrationEffect.Composition.PRIMITIVE_TICK,
                0.55f,
                HapticFeedbackConstants.TEXT_HANDLE_MOVE,
            )
            "medium" -> HapticSpec(
                VibrationEffect.Composition.PRIMITIVE_CLICK,
                0.72f,
                HapticFeedbackConstants.CONTEXT_CLICK,
            )
            "heavy" -> HapticSpec(
                VibrationEffect.Composition.PRIMITIVE_THUD,
                0.85f,
                HapticFeedbackConstants.LONG_PRESS,
            )
            else -> null
        }
    }
}

/**
 * Plays kit haptics. The throttle and the on/off switch live in Dart
 * (`M3EHaptics`), so every call that reaches here is played.
 */
internal class Haptics(context: Context) {
    /** The current activity's window, for the [View] fallback; null between activities. */
    var view: View? = null

    private val vibrator: Vibrator? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getSystemService(VibratorManager::class.java)?.defaultVibrator
        } else {
            null
        }

    /** Plays [spec]; false when there is neither a vibrator primitive nor a view to play it on. */
    fun perform(spec: HapticSpec): Boolean {
        val vib = vibrator
        if (
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
            vib != null &&
            vib.hasVibrator() &&
            vib.areAllPrimitivesSupported(spec.primitive)
        ) {
            vib.vibrate(
                VibrationEffect.startComposition()
                    .addPrimitive(spec.primitive, spec.scale)
                    .compose(),
            )
            return true
        }
        return view?.performHapticFeedback(spec.fallbackConstant) ?: false
    }
}
