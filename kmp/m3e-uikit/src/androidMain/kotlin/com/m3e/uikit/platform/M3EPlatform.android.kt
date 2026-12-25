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
import android.view.View
import android.view.Window
import androidx.compose.material3.ColorScheme
import androidx.compose.material3.dynamicDarkColorScheme
import androidx.compose.material3.dynamicLightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalView
import androidx.core.view.WindowCompat
import java.util.WeakHashMap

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

/**
 * The system bars' appearance each [M3ESystemBarsAppearance] in a window asks
 * for, oldest first, and what the bars had before the first. The newest
 * wins. When one leaves, the newest left takes over; when the last leaves,
 * the bars get back what they had. Themes need not leave in the order they
 * came: in a crossfade or a navigation transition the incoming screen's
 * theme arrives before the outgoing one leaves. Touched on the main thread
 * only.
 */
private class BarsRequests(
    val lightStatusBars: Boolean,
    val lightNavigationBars: Boolean,
) {
    val requests = mutableListOf<BarsRequest>()
}

private class BarsRequest(var isDark: Boolean)

private val barsRequests = WeakHashMap<Window, BarsRequests>()

private fun Window.applyBars(view: View, lightStatus: Boolean, lightNavigation: Boolean) {
    val controller = WindowCompat.getInsetsController(this, view)
    controller.isAppearanceLightStatusBars = lightStatus
    controller.isAppearanceLightNavigationBars = lightNavigation
}

@Composable
internal actual fun M3ESystemBarsAppearance(isDark: Boolean) {
    val view = LocalView.current
    if (view.isInEditMode) return
    val window = remember(view) { view.context.findActivity()?.window } ?: return
    val request = remember(window) { BarsRequest(isDark) }
    DisposableEffect(window, request) {
        val controller = WindowCompat.getInsetsController(window, view)
        val requests = barsRequests.getOrPut(window) {
            BarsRequests(controller.isAppearanceLightStatusBars, controller.isAppearanceLightNavigationBars)
        }
        requests.requests += request
        onDispose {
            requests.requests -= request
            val newest = requests.requests.lastOrNull()
            if (newest != null) {
                window.applyBars(view, !newest.isDark, !newest.isDark)
            } else {
                window.applyBars(view, requests.lightStatusBars, requests.lightNavigationBars)
                barsRequests.remove(window)
            }
        }
    }
    // Runs after the effect above has added the request, and again when the
    // mode changes; only the newest request sets the bars.
    SideEffect {
        request.isDark = isDark
        if (barsRequests[window]?.requests?.lastOrNull() === request) {
            window.applyBars(view, !isDark, !isDark)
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
    return LocalM3EReducedMotionOverride.current ?: AnimatorScale.removed.value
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
internal actual fun rememberPlatformM3EHaptics(): M3EHapticFeedback {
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
