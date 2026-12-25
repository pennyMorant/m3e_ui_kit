package com.m3e.uikit.shell

import kotlin.test.Test
import kotlin.test.assertEquals

/**
 * Expected values are worked out by hand from the Flutter kit's
 * `M3EShellNavBar`, the reference for [M3EShellNavBar].
 */
class ShellNavBarMathTest {
    // Selected item with its label (100 wide), then two icon-only items.
    private val slots = listOf(NavSlot(0f, 100f), NavSlot(104f, 48f), NavSlot(156f, 48f))

    private fun assertPair(expected: Pair<Float, Float>, actual: Pair<Float, Float>) {
        assertEquals(expected.first, actual.first, 1e-4f)
        assertEquals(expected.second, actual.second, 1e-4f)
    }

    @Test
    fun dragWidthBlendsTheTwoDestinationsAroundTheFinger() {
        assertEquals(100f, ShellNavBarMath.interpolatedWidth(slots, 30f, fallback = 48f))
        assertEquals(48f, ShellNavBarMath.interpolatedWidth(slots, 200f, fallback = 48f))
        // Halfway between centers 50 and 128.
        assertEquals(74f, ShellNavBarMath.interpolatedWidth(slots, 89f, fallback = 48f), 1e-4f)
        assertEquals(48f, ShellNavBarMath.interpolatedWidth(emptyList(), 89f, fallback = 48f))
    }

    @Test
    fun dragWidthBlendsInRightToLeftLayouts() {
        // The same bar mirrored: index 0 (100 wide) is rightmost.
        val rtl = listOf(NavSlot(104f, 100f), NavSlot(52f, 48f), NavSlot(0f, 48f))
        assertEquals(100f, ShellNavBarMath.interpolatedWidth(rtl, 180f, fallback = 48f))
        assertEquals(48f, ShellNavBarMath.interpolatedWidth(rtl, 10f, fallback = 48f))
        // Halfway between centers 154 (index 0) and 76 (index 1).
        assertEquals(74f, ShellNavBarMath.interpolatedWidth(rtl, 115f, fallback = 48f), 1e-4f)
    }

    @Test
    fun nearestSlotUsesCenters() {
        assertEquals(1, ShellNavBarMath.nearestSlot(slots, 130f))
        assertEquals(2, ShellNavBarMath.nearestSlot(slots, 160f))
    }

    @Test
    fun grabAnchorKeepsTheTouchPointAwayFromThePillEnds() {
        assertEquals(0.15f, ShellNavBarMath.grabAnchor(10f, 0f, 100f))
        assertEquals(0.5f, ShellNavBarMath.grabAnchor(50f, 0f, 100f))
        assertEquals(0.85f, ShellNavBarMath.grabAnchor(95f, 0f, 100f))
        assertEquals(0.5f, ShellNavBarMath.grabAnchor(150f, 0f, 100f), "touch-down off the pill")
        assertEquals(0.5f, ShellNavBarMath.grabAnchor(0f, 0f, 0f), "pill not laid out")
    }

    @Test
    fun rubberBandFollowsFifteenPercentOfTheOvershootUpToTheLimit() {
        assertEquals(-3f, ShellNavBarMath.rubberBandLeft(-20f, maxLeft = 100f, maxOvershoot = 4f), 1e-4f)
        assertEquals(-4f, ShellNavBarMath.rubberBandLeft(-40f, maxLeft = 100f, maxOvershoot = 4f))
        assertEquals(101.5f, ShellNavBarMath.rubberBandLeft(110f, maxLeft = 100f, maxOvershoot = 4f), 1e-4f)
        assertEquals(104f, ShellNavBarMath.rubberBandLeft(200f, maxLeft = 100f, maxOvershoot = 4f))
        assertEquals(50f, ShellNavBarMath.rubberBandLeft(50f, maxLeft = 100f, maxOvershoot = 4f))
    }

    @Test
    fun pillStretchesWiderAndFlatterWithDragSpeed() {
        assertEquals(0.5f, ShellNavBarMath.dragStretch(11f, fullStretchDelta = 22f))
        assertEquals(1f, ShellNavBarMath.dragStretch(-44f, fullStretchDelta = 22f))
        assertPair(1.02f to 1.02f, ShellNavBarMath.dragScale(0f))
        assertPair(1.07f to 0.96f, ShellNavBarMath.dragScale(1f))
    }

    @Test
    fun theStylesDragScaleIsThePillsScaleHeldStill() {
        // M3EShellNavBarStyle.dragScale, 1.02 by default (the line above).
        assertEquals(1.02f, M3EShellNavBarStyle().dragScale)
        assertPair(1.2f to 1.2f, ShellNavBarMath.dragScale(0f, base = 1.2f))
        assertPair(1.25f to 1.14f, ShellNavBarMath.dragScale(1f, base = 1.2f))
    }

    @Test
    fun fastFlickAdvancesOneDestination() {
        fun target(preview: Int, current: Int, velocity: Float, offset: Float) =
            ShellNavBarMath.releaseTarget(preview, current, 3, velocity, offset, flingVelocity = 450f, minTravel = 8f)

        assertEquals(1, target(preview = 0, current = 0, velocity = 500f, offset = 10f))
        assertEquals(0, target(preview = 0, current = 0, velocity = 400f, offset = 10f), "too slow")
        assertEquals(0, target(preview = 0, current = 0, velocity = 500f, offset = 5f), "barely moved")
        assertEquals(0, target(preview = 0, current = 0, velocity = -500f, offset = -10f), "already first")
        assertEquals(2, target(preview = 2, current = 2, velocity = 500f, offset = 10f), "already last")
        assertEquals(1, target(preview = 1, current = 0, velocity = -900f, offset = 60f), "pill already moved")
    }

    @Test
    fun fastFlickFollowsTheFingerInRightToLeftLayouts() {
        fun target(preview: Int, current: Int, velocity: Float, offset: Float) =
            ShellNavBarMath.releaseTarget(
                preview, current, 3, velocity, offset, flingVelocity = 450f, minTravel = 8f, rtl = true,
            )

        // Index 0 is rightmost, so a flick to the right goes to the previous one.
        assertEquals(0, target(preview = 1, current = 1, velocity = 500f, offset = 10f))
        assertEquals(2, target(preview = 1, current = 1, velocity = -500f, offset = -10f))
        assertEquals(0, target(preview = 0, current = 0, velocity = 500f, offset = 10f), "already rightmost")
        assertEquals(2, target(preview = 2, current = 2, velocity = -500f, offset = -10f), "already leftmost")
    }

    @Test
    fun snapVelocityIsNormalisedByTheDistanceLeft() {
        assertEquals(1f, ShellNavBarMath.snapVelocity(100f, fromLeft = 0f, targetLeft = 100f, minTravel = 8f))
        assertEquals(3.2f, ShellNavBarMath.snapVelocity(1000f, fromLeft = 0f, targetLeft = 100f, minTravel = 8f))
        assertEquals(0f, ShellNavBarMath.snapVelocity(1000f, fromLeft = 0f, targetLeft = 5f, minTravel = 8f))
        assertEquals(0f, ShellNavBarMath.snapVelocity(1000f, fromLeft = null, targetLeft = 5f, minTravel = 8f))
    }

    @Test
    fun snapInterpolatesTowardTheTargetWithinTheTrack() {
        fun snap(fromWidth: Float, target: NavSlot, t: Float) = ShellNavBarMath.snappedPill(
            fromLeft = 0f, fromWidth = fromWidth, target = target, t = t,
            trackWidth = 204f, minWidth = 44f, maxOvershoot = 4f,
        )

        assertPair(52f to 74f, snap(100f, slots[1], 0.5f))
        // Spring overshoot: the width stops at the target, the position may pass it.
        assertPair(124.8f to 48f, snap(100f, slots[1], 1.2f))
        // ...but by at most 4 past the end of the track.
        assertPair(160f to 48f, snap(100f, slots[2], 1.3f))
        assertPair(0f to 44f, snap(30f, slots[1], 0f))
    }

    @Test
    fun iconBounceDipsOvershootsAndSettles() {
        val linear: (Float) -> Float = { it }
        assertEquals(1f, ShellNavBarMath.iconBounceScale(0f, linear))
        assertEquals(0.96f, ShellNavBarMath.iconBounceScale(0.125f, linear), 1e-4f)
        assertEquals(0.92f, ShellNavBarMath.iconBounceScale(0.25f, linear), 1e-4f)
        assertEquals(1f, ShellNavBarMath.iconBounceScale(0.45f, linear), 1e-4f)
        assertEquals(1.08f, ShellNavBarMath.iconBounceScale(0.65f, linear), 1e-4f)
        assertEquals(1f, ShellNavBarMath.iconBounceScale(1f, linear))
    }
}
