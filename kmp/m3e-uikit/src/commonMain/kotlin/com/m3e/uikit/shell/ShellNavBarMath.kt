package com.m3e.uikit.shell

import kotlin.math.abs
import kotlin.math.max

/** A destination's horizontal bounds inside the nav bar's track, in pixels. */
internal data class NavSlot(val left: Float, val width: Float) {
    val center: Float get() = left + width / 2f

    fun closeTo(other: NavSlot): Boolean =
        abs(left - other.left) < 0.5f && abs(width - other.width) < 0.5f
}

/**
 * The geometry of [M3EShellNavBar], kept free of Compose so it can be unit
 * tested. Every formula mirrors the Flutter kit's `M3EShellNavBar`,
 * which is the reference for this component. All lengths are in pixels.
 */
internal object ShellNavBarMath {
    /** Fraction of the overshoot the pill follows past either end of the track. */
    private const val RUBBER_BAND = 0.15f

    /**
     * Pill width while dragging: interpolated between the widths of the two
     * destinations whose centers surround the finger. [slots] may run right to
     * left (an RTL layout).
     */
    fun interpolatedWidth(slots: List<NavSlot>, fingerX: Float, fallback: Float): Float {
        if (slots.isEmpty()) return fallback
        if (slots.size == 1) return slots.first().width
        if (slots.first().center > slots.last().center) {
            return interpolatedWidth(slots.asReversed(), fingerX, fallback)
        }
        if (fingerX <= slots.first().center) return slots.first().width
        if (fingerX >= slots.last().center) return slots.last().width
        for (i in 0 until slots.lastIndex) {
            val a = slots[i]
            val b = slots[i + 1]
            if (fingerX >= a.center && fingerX <= b.center) {
                val span = abs(b.center - a.center)
                if (span < 0.01f) return a.width
                val t = ((fingerX - a.center) / span).coerceIn(0f, 1f)
                return lerp(a.width, b.width, t)
            }
        }
        return slots.last().width
    }

    /** Index of the destination whose center is closest to [centerX]. */
    fun nearestSlot(slots: List<NavSlot>, centerX: Float): Int {
        var bestIndex = 0
        var bestDistance = Float.POSITIVE_INFINITY
        slots.forEachIndexed { i, slot ->
            val distance = abs(centerX - slot.center)
            if (distance < bestDistance) {
                bestDistance = distance
                bestIndex = i
            }
        }
        return bestIndex
    }

    /**
     * Where along the pill the finger holds it, as a fraction of its width:
     * the touch-down point when it landed on the pill (kept away from the very
     * ends), otherwise the middle.
     */
    fun grabAnchor(startX: Float, pillLeft: Float, pillWidth: Float): Float {
        val inside = pillWidth > 0f && startX >= pillLeft && startX <= pillLeft + pillWidth
        return if (inside) ((startX - pillLeft) / pillWidth).coerceIn(0.15f, 0.85f) else 0.5f
    }

    /**
     * Pill left edge for a finger-driven [rawLeft]: free inside the track, and
     * past either end it follows 15% of the overshoot, at most [maxOvershoot].
     */
    fun rubberBandLeft(rawLeft: Float, maxLeft: Float, maxOvershoot: Float): Float = when {
        rawLeft < 0f -> (rawLeft * RUBBER_BAND).coerceIn(-maxOvershoot, 0f)
        rawLeft > maxLeft -> maxLeft + ((rawLeft - maxLeft) * RUBBER_BAND).coerceIn(0f, maxOvershoot)
        else -> rawLeft
    }

    /** How much a drag step stretches the pill, from 0 (still) to 1. */
    fun dragStretch(deltaX: Float, fullStretchDelta: Float): Float =
        (abs(deltaX) / fullStretchDelta).coerceIn(0f, 1f)

    /**
     * Pill (scaleX, scaleY) while dragging: [base] held still, wider and
     * flatter the faster it moves.
     */
    fun dragScale(stretch: Float, base: Float = 1.02f): Pair<Float, Float> =
        (base + stretch * 0.05f) to (base - stretch * 0.06f)

    /**
     * Destination to commit when the drag ends. A fast flick that has moved the
     * pill at least [minTravel] off the current destination advances one step
     * in the flick direction, even before the pill crosses the midpoint.
     * [velocity] and [pillCenterOffset] are positive to the right; with [rtl]
     * the destinations run right to left, so rightward is the previous one.
     */
    fun releaseTarget(
        previewIndex: Int,
        currentIndex: Int,
        count: Int,
        velocity: Float,
        pillCenterOffset: Float,
        flingVelocity: Float,
        minTravel: Float,
        rtl: Boolean = false,
    ): Int {
        if (abs(velocity) <= flingVelocity || previewIndex != currentIndex) return previewIndex
        val rightward = if (rtl) -1 else 1
        val step = when {
            velocity > 0f && pillCenterOffset > minTravel -> rightward
            velocity < 0f && pillCenterOffset < -minTravel -> -rightward
            else -> 0
        }
        return (previewIndex + step).takeIf { it in 0 until count } ?: previewIndex
    }

    /**
     * Initial velocity for the snap spring, which runs from 0 to 1: the release
     * velocity divided by the distance left to travel, clamped to ±3.2. Zero
     * when the pill is within [minTravel] of its target.
     */
    fun snapVelocity(
        velocityPxPerSec: Float,
        fromLeft: Float?,
        targetLeft: Float?,
        minTravel: Float,
    ): Float {
        if (fromLeft == null || targetLeft == null) return 0f
        val delta = targetLeft - fromLeft
        if (abs(delta) <= minTravel) return 0f
        return (velocityPxPerSec / delta).coerceIn(-3.2f, 3.2f)
    }

    /**
     * Pill (left, width) at snap progress [t], moving from the origin toward
     * [target]. The width never drops below [minWidth]; the spring may
     * overshoot the ends of the track by at most [maxOvershoot].
     */
    fun snappedPill(
        fromLeft: Float,
        fromWidth: Float,
        target: NavSlot,
        t: Float,
        trackWidth: Float,
        minWidth: Float,
        maxOvershoot: Float,
    ): Pair<Float, Float> {
        val width = max(minWidth, lerp(fromWidth, target.width, t.coerceIn(0f, 1f)))
        val rawLeft = lerp(fromLeft, target.left, t)
        val maxLeft = (trackWidth - width).coerceAtLeast(0f)
        return rawLeft.coerceIn(-maxOvershoot, maxLeft + maxOvershoot) to width
    }

    /**
     * Icon scale during the highlight bounce at progress [t] (0 to 1): dips to
     * 0.92, springs to 1.08, settles at 1. [ease] shapes the last two phases.
     */
    fun iconBounceScale(t: Float, ease: (Float) -> Float): Float = when {
        t <= 0f || t >= 1f -> 1f
        t < 0.25f -> lerp(1f, 0.92f, t / 0.25f)
        t < 0.65f -> lerp(0.92f, 1.08f, ease((t - 0.25f) / 0.40f))
        else -> lerp(1.08f, 1f, ease((t - 0.65f) / 0.35f))
    }

    private fun lerp(a: Float, b: Float, t: Float): Float = a + (b - a) * t
}
