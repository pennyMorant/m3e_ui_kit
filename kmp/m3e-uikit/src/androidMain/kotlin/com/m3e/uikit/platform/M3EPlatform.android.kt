package com.m3e.uikit.platform

import android.app.Activity
import android.content.ContentResolver
import android.content.Context
import android.content.ContextWrapper
import android.database.ContentObserver
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.os.VibrationEffect
import android.os.VibratorManager
import android.provider.Settings
import android.view.HapticFeedbackConstants
import androidx.compose.material3.ColorScheme
import androidx.compose.material3.dynamicDarkColorScheme
import androidx.compose.material3.dynamicLightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalView
import androidx.core.view.WindowCompat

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
internal actual fun M3ESystemBarsAppearance(isDark: Boolean) {
    val view = LocalView.current
    if (view.isInEditMode) return
    // It puts back what it found when it leaves, so a screen under a nested
    // M3ETheme of another mode hands the bars back to the theme around it.
    DisposableEffect(view, isDark) {
        val window = view.context.findActivity()?.window ?: return@DisposableEffect onDispose {}
        val controller = WindowCompat.getInsetsController(window, view)
        val lightStatusBars = controller.isAppearanceLightStatusBars
        val lightNavigationBars = controller.isAppearanceLightNavigationBars
        controller.isAppearanceLightStatusBars = !isDark
        controller.isAppearanceLightNavigationBars = !isDark
        onDispose {
            controller.isAppearanceLightStatusBars = lightStatusBars
            controller.isAppearanceLightNavigationBars = lightNavigationBars
        }
    }
}

private tailrec fun Context.findActivity(): Activity? = when (this) {
    is Activity -> this
    is ContextWrapper -> baseContext.findActivity()
    else -> null
}

@Composable
actual fun rememberReducedMotionEnabled(): Boolean {
    val context = LocalContext.current
    remember(context) { AnimatorScale.observe(context) }
    return AnimatorScale.removed.value
}

/**
 * Whether the animator duration scale is 0 ("Remove animations", or the
 * developer option), kept current: one observer for the process, so a
 * change while the app runs reaches every composable that asked, as
 * Flutter's MediaQuery does.
 */
private object AnimatorScale {
    val removed = mutableStateOf(false)
    private var observing = false

    fun observe(context: Context) {
        if (observing) return
        observing = true
        val resolver = context.applicationContext.contentResolver
        removed.value = read(resolver)
        resolver.registerContentObserver(
            Settings.Global.getUriFor(Settings.Global.ANIMATOR_DURATION_SCALE),
            false,
            object : ContentObserver(Handler(Looper.getMainLooper())) {
                override fun onChange(selfChange: Boolean) {
                    removed.value = read(resolver)
                }
            },
        )
    }

    private fun read(resolver: ContentResolver): Boolean = runCatching {
        Settings.Global.getFloat(resolver, Settings.Global.ANIMATOR_DURATION_SCALE, 1f) == 0f
    }.getOrDefault(false)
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
