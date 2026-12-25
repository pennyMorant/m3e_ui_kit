package com.m3e.uikit.platform

import androidx.compose.material3.ColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.staticCompositionLocalOf
import com.m3e.uikit.theme.M3ETokens

/**
 * Returns native OS dynamic [ColorScheme] when supported (Android 13+),
 * or `null` to fall back to the cross-platform Expressive seed scheme.
 *
 * On Android (the kit's minSdk is 33) it is always Compose's
 * `dynamicLightColorScheme` or `dynamicDarkColorScheme`; on iOS it is always
 * `null`.
 *
 * @param isDark whether to return the dark scheme instead of the light one.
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
 *
 * On Android it is true when the animator duration scale is 0 ("Remove
 * animations" in the accessibility settings, or the developer option); on
 * iOS when Reduce Motion is on. The value is kept current: a change of the
 * setting while the app runs recomposes the callers.
 */
@Composable
expect fun rememberReducedMotionEnabled(): Boolean

/**
 * Stands in for the platform's setting in [rememberReducedMotionEnabled], so
 * the kit's tests can run its components with reduced motion on or off. Not
 * public: the user turns animations off in the system's settings.
 */
internal val LocalM3EReducedMotionOverride = staticCompositionLocalOf<Boolean?> { null }

/**
 * The strength of a haptic played by [M3EHapticFeedback.perform], lightest
 * first. Each maps to a platform effect: on Android a vibration primitive
 * when the vibrator supports it, otherwise a `HapticFeedbackConstants`
 * value; on iOS a UIKit feedback generator.
 */
enum class M3EHapticStyle {
    /**
     * A light tick for a change of selection. Android: `PRIMITIVE_LOW_TICK`
     * at 0.45 scale, or `CLOCK_TICK`; iOS: `UISelectionFeedbackGenerator`.
     */
    Selection,

    /**
     * A light impact. Android: `PRIMITIVE_TICK` at 0.55 scale, or
     * `TEXT_HANDLE_MOVE`; iOS: a light `UIImpactFeedbackGenerator`.
     */
    Light,

    /**
     * A medium impact. Android: `PRIMITIVE_CLICK` at 0.72 scale, or
     * `CONTEXT_CLICK`; iOS: a medium `UIImpactFeedbackGenerator`.
     */
    Medium,

    /**
     * A heavy impact. Android: `PRIMITIVE_THUD` at 0.85 scale, or
     * `LONG_PRESS`; iOS: a heavy `UIImpactFeedbackGenerator`.
     */
    Heavy,
}

/**
 * Plays the kit's haptics. Get the platform's with [rememberM3EHaptics].
 *
 * The kit's implementations play nothing while [M3EHapticsConfig.enabled] is
 * false, and drop a haptic that comes less than
 * [M3EHapticsConfig.MIN_INTERVAL_MS] after the last one the same instance
 * played.
 */
interface M3EHapticFeedback {
    /**
     * Plays a haptic of [style].
     *
     * @param style how strong the haptic is.
     */
    fun perform(style: M3EHapticStyle)

    /** Plays [M3EHapticStyle.Selection]: a change of selection, a tap on a row or chip. */
    fun selectionClick() = perform(M3EHapticStyle.Selection)

    /** Plays [M3EHapticStyle.Light]: a confirming tap. */
    fun lightImpact() = perform(M3EHapticStyle.Light)

    /** Plays [M3EHapticStyle.Medium]: a weightier action, such as a destructive confirm. */
    fun mediumImpact() = perform(M3EHapticStyle.Medium)

    /** Plays [M3EHapticStyle.Heavy]. */
    fun heavyImpact() = perform(M3EHapticStyle.Heavy)
}

/**
 * Global toggle for M3E haptics (mirrors the Flutter kit's
 * `M3EHaptics.enabled`). Each [rememberM3EHaptics] instance drops haptics
 * closer together than [MIN_INTERVAL_MS] to its last one; the Flutter kit's
 * throttle is app-wide.
 */
object M3EHapticsConfig {
    /**
     * Whether the kit plays haptics; true by default. Read each time a haptic
     * would play, so a change takes effect at once. It also turns off the
     * long-press haptic of [com.m3e.uikit.shell.M3EShellNavBar]'s tooltips.
     */
    var enabled: Boolean = true

    /**
     * The shortest time between two haptics of one [M3EHapticFeedback], in
     * milliseconds: 55. A haptic sooner than that after the last is dropped.
     */
    const val MIN_INTERVAL_MS: Long = M3ETokens.HAPTICS_MIN_INTERVAL_MS.toLong()
}

/**
 * Returns the platform's [M3EHapticFeedback], remembered across
 * recompositions; the kit's components play their haptics through it.
 *
 * On Android it vibrates with a `VibrationEffect` composition primitive when
 * the device's vibrator supports it, and otherwise through the current
 * `View`'s `performHapticFeedback`. On iOS it uses UIKit's feedback
 * generators. See [M3EHapticStyle] for each style's effect.
 */
@Composable
fun rememberM3EHaptics(): M3EHapticFeedback =
    LocalM3EHapticsOverride.current ?: rememberPlatformM3EHaptics()

/** The platform's haptics, which [rememberM3EHaptics] returns. */
@Composable
internal expect fun rememberPlatformM3EHaptics(): M3EHapticFeedback

/**
 * Stands in for the platform's haptics in [rememberM3EHaptics], so the kit's
 * tests can record what its components play. Not public: an app turns the
 * kit's haptics off with [M3EHapticsConfig.enabled].
 */
internal val LocalM3EHapticsOverride = staticCompositionLocalOf<M3EHapticFeedback?> { null }
