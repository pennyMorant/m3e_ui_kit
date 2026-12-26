package com.m3e.uikit.theme

import androidx.compose.animation.core.FiniteAnimationSpec
import androidx.compose.animation.core.snap
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.MotionScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.ReadOnlyComposable

/**
 * The springs of the theme's [MotionScheme] that the kit's own components
 * animate with, as Material's components do.
 *
 * Spatial springs move things, resize them, turn them and change their
 * corners, and may overshoot (the expressive scheme's do); effects springs
 * change colour, opacity and figures, and never overshoot. The fast ones
 * suit small parts and presses, the slow ones large surfaces.
 */
internal enum class M3EMotion {
    FastSpatial,
    DefaultSpatial,
    SlowSpatial,
    FastEffects,
    DefaultEffects,
    SlowEffects,
}

/**
 * [motion]'s spec from the theme's [MotionScheme] (`MaterialTheme
 * .motionScheme`, which [M3ETheme] sets), or a jump to the target when
 * [reducedMotion] is true.
 */
@Composable
@ReadOnlyComposable
internal fun <T> m3eMotionSpec(motion: M3EMotion, reducedMotion: Boolean): FiniteAnimationSpec<T> =
    if (reducedMotion) snap() else MaterialTheme.motionScheme.specFor(motion)

/** [motion]'s spec in this scheme. */
internal fun <T> MotionScheme.specFor(motion: M3EMotion): FiniteAnimationSpec<T> = when (motion) {
    M3EMotion.FastSpatial -> fastSpatialSpec()
    M3EMotion.DefaultSpatial -> defaultSpatialSpec()
    M3EMotion.SlowSpatial -> slowSpatialSpec()
    M3EMotion.FastEffects -> fastEffectsSpec()
    M3EMotion.DefaultEffects -> defaultEffectsSpec()
    M3EMotion.SlowEffects -> slowEffectsSpec()
}
