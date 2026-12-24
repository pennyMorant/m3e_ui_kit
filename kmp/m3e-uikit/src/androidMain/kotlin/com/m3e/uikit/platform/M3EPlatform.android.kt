package com.m3e.uikit.platform

import android.content.Context
import android.os.SystemClock
import android.os.VibrationEffect
import android.os.VibratorManager
import android.provider.Settings
import android.view.HapticFeedbackConstants
import androidx.compose.material3.ColorScheme
import androidx.compose.material3.dynamicDarkColorScheme
import androidx.compose.material3.dynamicLightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalView

/**
 * Android minSdk = 33 (Android 13): native Material You dynamic color is
 * unconditionally supported without legacy API < 31 branches.
 */
@Composable
actual fun rememberNativeDynamicColorScheme(isDark: Boolean): ColorScheme? {
    val context = LocalContext.current
    return remember(context, isDark) {
        if (isDark) dynamicDarkColorScheme(context) else dynamicLightColorScheme(context)
    }
}

@Composable
actual fun rememberReducedMotionEnabled(): Boolean {
    val context = LocalContext.current
    return remember(context) {
        runCatching {
            Settings.Global.getFloat(
                context.contentResolver,
                Settings.Global.ANIMATOR_DURATION_SCALE,
                1f,
            ) == 0f
        }.getOrDefault(false)
    }
}

@Composable
actual fun rememberM3EHaptics(): M3EHapticFeedback {
    val context = LocalContext.current
    val view = LocalView.current
    return remember(context, view) {
        AndroidM3EHapticFeedback(context = context, fallbackView = view)
    }
}

private class AndroidM3EHapticFeedback(
    context: Context,
    private val fallbackView: android.view.View,
) : M3EHapticFeedback {
    private val vibrator = (context.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager)
        ?.defaultVibrator
    private var lastTriggerMs: Long = 0L

    override fun perform(style: M3EHapticStyle) {
        if (!M3EHapticsConfig.enabled) return
        val now = SystemClock.elapsedRealtime()
        if (now - lastTriggerMs < M3EHapticsConfig.MIN_INTERVAL_MS) return
        lastTriggerMs = now

        val vib = vibrator
        if (vib != null && vib.hasVibrator()) {
            val (primitive, scale) = when (style) {
                M3EHapticStyle.Selection -> VibrationEffect.Composition.PRIMITIVE_LOW_TICK to 0.45f
                M3EHapticStyle.Light -> VibrationEffect.Composition.PRIMITIVE_TICK to 0.55f
                M3EHapticStyle.Medium -> VibrationEffect.Composition.PRIMITIVE_CLICK to 0.72f
                M3EHapticStyle.Heavy -> VibrationEffect.Composition.PRIMITIVE_THUD to 0.85f
            }
            if (vib.areAllPrimitivesSupported(primitive)) {
                val effect = VibrationEffect.startComposition()
                    .addPrimitive(primitive, scale)
                    .compose()
                vib.vibrate(effect)
                return
            }
        }

        val constant = when (style) {
            M3EHapticStyle.Selection -> HapticFeedbackConstants.CLOCK_TICK
            M3EHapticStyle.Light -> HapticFeedbackConstants.TEXT_HANDLE_MOVE
            M3EHapticStyle.Medium -> HapticFeedbackConstants.CONTEXT_CLICK
            M3EHapticStyle.Heavy -> HapticFeedbackConstants.LONG_PRESS
        }
        fallbackView.performHapticFeedback(constant)
    }
}
