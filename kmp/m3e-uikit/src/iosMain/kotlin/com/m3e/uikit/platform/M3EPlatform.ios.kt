package com.m3e.uikit.platform

import androidx.compose.material3.ColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import platform.Foundation.NSDate
import platform.Foundation.timeIntervalSince1970
import platform.UIKit.UIAccessibilityIsReduceMotionEnabled
import platform.UIKit.UIImpactFeedbackGenerator
import platform.UIKit.UIImpactFeedbackStyle
import platform.UIKit.UISelectionFeedbackGenerator

@Composable
actual fun rememberNativeDynamicColorScheme(isDark: Boolean): ColorScheme? = null

@Composable
actual fun rememberReducedMotionEnabled(): Boolean {
    return remember { UIAccessibilityIsReduceMotionEnabled() }
}

@Composable
actual fun rememberM3EHaptics(): M3EHapticFeedback {
    return remember { IosM3EHapticFeedback() }
}

private class IosM3EHapticFeedback : M3EHapticFeedback {
    private val selectionGenerator = UISelectionFeedbackGenerator()
    private val lightGenerator = UIImpactFeedbackGenerator(UIImpactFeedbackStyle.UIImpactFeedbackStyleLight)
    private val mediumGenerator = UIImpactFeedbackGenerator(UIImpactFeedbackStyle.UIImpactFeedbackStyleMedium)
    private val heavyGenerator = UIImpactFeedbackGenerator(UIImpactFeedbackStyle.UIImpactFeedbackStyleHeavy)
    private var lastTriggerMs: Long = 0L

    override fun perform(style: M3EHapticStyle) {
        if (!M3EHapticsConfig.enabled) return
        val nowMs = (NSDate().timeIntervalSince1970 * 1000.0).toLong()
        if (nowMs - lastTriggerMs < M3EHapticsConfig.MIN_INTERVAL_MS) return
        lastTriggerMs = nowMs

        when (style) {
            M3EHapticStyle.Selection -> {
                selectionGenerator.prepare()
                selectionGenerator.selectionChanged()
            }
            M3EHapticStyle.Light -> {
                lightGenerator.prepare()
                lightGenerator.impactOccurred()
            }
            M3EHapticStyle.Medium -> {
                mediumGenerator.prepare()
                mediumGenerator.impactOccurred()
            }
            M3EHapticStyle.Heavy -> {
                heavyGenerator.prepare()
                heavyGenerator.impactOccurred()
            }
        }
    }
}
