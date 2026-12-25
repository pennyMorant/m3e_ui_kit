package com.m3e.uikit.platform

import androidx.compose.material3.ColorScheme
import androidx.compose.runtime.Composable
import com.m3e.uikit.theme.M3ETokens

/**
 * Returns native OS dynamic [ColorScheme] when supported (Android 13+),
 * or `null` to fall back to the cross-platform Expressive seed scheme.
 */
@Composable
expect fun rememberNativeDynamicColorScheme(isDark: Boolean): ColorScheme?

/**
 * Makes the system bars' icons readable on the theme: dark icons over a
 * light theme, light ones over a dark theme, also when the theme's mode is
 * not the system's. The bars themselves stay as the app's
 * `enableEdgeToEdge()` left them (the Flutter kit's theme sets the same
 * icons, over transparent bars, in its app bars' SystemUiOverlayStyle).
 * Android only: on iOS the status bar keeps the system's appearance.
 */
@Composable
internal expect fun M3ESystemBarsAppearance(isDark: Boolean)

/**
 * Returns true when the user has enabled Reduced Motion / disabled animations
 * at the OS accessibility level.
 */
@Composable
expect fun rememberReducedMotionEnabled(): Boolean

enum class M3EHapticStyle {
    Selection,
    Light,
    Medium,
    Heavy,
}

interface M3EHapticFeedback {
    fun perform(style: M3EHapticStyle)
    fun selectionClick() = perform(M3EHapticStyle.Selection)
    fun lightImpact() = perform(M3EHapticStyle.Light)
    fun mediumImpact() = perform(M3EHapticStyle.Medium)
    fun heavyImpact() = perform(M3EHapticStyle.Heavy)
}

/**
 * Global toggle for M3E haptics (mirrors the Flutter kit's
 * `M3EHaptics.enabled`). Each [rememberM3EHaptics] instance drops haptics
 * closer together than [MIN_INTERVAL_MS] to its last one; the Flutter kit's
 * throttle is app-wide.
 */
object M3EHapticsConfig {
    var enabled: Boolean = true
    const val MIN_INTERVAL_MS: Long = M3ETokens.HAPTICS_MIN_INTERVAL_MS.toLong()
}

@Composable
expect fun rememberM3EHaptics(): M3EHapticFeedback
