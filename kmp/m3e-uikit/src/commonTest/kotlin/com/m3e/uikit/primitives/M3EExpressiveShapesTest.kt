package com.m3e.uikit.primitives

import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Canvas
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.Paint
import androidx.compose.ui.graphics.PixelMap
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.graphics.drawOutline
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.m3e.uikit.ui.UiTest
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.floor
import kotlin.math.pow
import kotlin.math.sign
import kotlin.math.sin
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotEquals
import kotlin.test.assertTrue

/**
 * The outlines of the expressive shapes, as the Flutter kit draws them
 * (m3e_expressive_shapes.dart): each is drawn into a bitmap, and pixels well
 * inside and well outside its edge are checked. A [UiTest], because on the
 * Android host a Compose `Path` needs Robolectric's native graphics.
 */
class M3EExpressiveShapesTest : UiTest() {

    /** [shape]'s outline, [width] by [height] pixels at [density], drawn opaque. */
    private fun draw(
        shape: Shape,
        width: Int,
        height: Int,
        density: Float = 1f,
        direction: LayoutDirection = LayoutDirection.Ltr,
    ): PixelMap {
        val bitmap = ImageBitmap(width, height)
        val outline = shape.createOutline(Size(width.toFloat(), height.toFloat()), direction, Density(density))
        Canvas(bitmap).drawOutline(outline, Paint().apply { color = Color.Black })
        return bitmap.toPixelMap()
    }

    private fun PixelMap.filled(x: Int, y: Int): Boolean = this[x, y].alpha > 0.5f

    private fun PixelMap.filledCount(): Int {
        var n = 0
        for (y in 0 until height) for (x in 0 until width) if (filled(x, y)) n++
        return n
    }

    /** Each of [inside] filled, each of [outside] not. */
    private fun PixelMap.assertShape(
        what: String,
        inside: List<Pair<Int, Int>> = emptyList(),
        outside: List<Pair<Int, Int>> = emptyList(),
    ) {
        for ((x, y) in inside) assertTrue(filled(x, y), "$what: ($x, $y) should be inside")
        for ((x, y) in outside) assertTrue(!filled(x, y), "$what: ($x, $y) should be outside")
    }

    // ------------------------------------------------------------ wave fill

    @Test
    fun theWaveFillGrowsFromTheLeft() {
        draw(M3EWaveFillClipper(progress = 0.3f), 200, 40)
            .assertShape("left to right", inside = listOf(10 to 20), outside = listOf(190 to 20))
    }

    @Test
    fun theWaveFillGrowsFromTheRightInRightToLeftLayouts() {
        draw(M3EWaveFillClipper(progress = 0.3f), 200, 40, direction = LayoutDirection.Rtl)
            .assertShape("right to left", inside = listOf(190 to 20), outside = listOf(10 to 20))
    }

    @Test
    fun theWaveFillsEdgeSwingsTwiceDownItsHeight() {
        // 200 x 80 at 0.3: the edge at x = 60, 6 either side. A whole wave
        // every 40: furthest out (66) at y = 10, furthest in (54) at y = 30.
        val inside = listOf(63 to 10, 51 to 30)
        val outside = listOf(68 to 10, 56 to 30)
        draw(M3EWaveFillClipper(progress = 0.3f), 200, 80).assertShape("ltr", inside, outside)
        // Mirrored, wave and all.
        val mirror = { p: Pair<Int, Int> -> (199 - p.first) to p.second }
        draw(M3EWaveFillClipper(progress = 0.3f), 200, 80, direction = LayoutDirection.Rtl)
            .assertShape("rtl", inside.map(mirror), outside.map(mirror))
    }

    @Test
    fun theWaveFillsAmplitudeIsInDp() {
        // At density 2: the edge at x = 120, swinging 12 pixels out at y = 20.
        draw(M3EWaveFillClipper(progress = 0.3f), 400, 160, density = 2f)
            .assertShape("6dp at 2x", inside = listOf(128 to 20), outside = listOf(135 to 20))
    }

    @Test
    fun theWaveFillsProgressIsClamped() {
        val all = 50 * 20
        for ((progress, filled) in listOf(
            0f to 0, 0.001f to 0, -1f to 0, Float.NaN to 0, Float.POSITIVE_INFINITY to 0,
            0.999f to all, 1f to all, 2f to all,
        )) {
            assertEquals(filled, draw(M3EWaveFillClipper(progress), 50, 20).filledCount(), "progress $progress")
            assertEquals(filled, draw(M3EBottomWaveFillClipper(progress), 50, 20).filledCount(), "bottom, progress $progress")
        }
    }

    @Test
    fun theBottomWaveFillRisesWithAWaveAndAHalfAcrossItsTop() {
        // 200 x 100 at 0.3: the level at y = 70, 5 either side; lowest (75)
        // a sixth of the way across, highest (65) halfway.
        val inside = listOf(100 to 67, 33 to 77, 100 to 95)
        val outside = listOf(100 to 62, 33 to 72, 100 to 10)
        draw(M3EBottomWaveFillClipper(progress = 0.3f), 200, 100).assertShape("ltr", inside, outside)
        // Left to right in either direction, as in the Flutter kit.
        draw(M3EBottomWaveFillClipper(progress = 0.3f), 200, 100, direction = LayoutDirection.Rtl)
            .assertShape("rtl", inside, outside)
    }

    @Test
    fun theWaveFillsCompareByValue() {
        assertEquals(M3EWaveFillClipper(0.3f), M3EWaveFillClipper(0.3f))
        assertEquals(M3EWaveFillClipper(0.3f).hashCode(), M3EWaveFillClipper(0.3f).hashCode())
        assertNotEquals(M3EWaveFillClipper(0.3f), M3EWaveFillClipper(0.4f))
        assertNotEquals(M3EWaveFillClipper(0.3f), M3EWaveFillClipper(0.3f, waveAmplitude = 4.dp))
        assertEquals(M3EBottomWaveFillClipper(0.3f), M3EBottomWaveFillClipper(0.3f))
        assertNotEquals(M3EBottomWaveFillClipper(0.3f), M3EBottomWaveFillClipper(0.3f, waveCount = 2f))
    }

    // --------------------------------------------------------- soft polygon

    @Test
    fun theSoftHexagonHasAVertexAtTheTopRoundedOff() {
        // In a circle 96 across: the top vertex at y = 2, rounded down to
        // about 4.9; the sides upright at x = 8.4 and 91.6. A hexagon with a
        // flat top would leave (50, 7) out.
        draw(M3ESoftPolygonBorder(), 100, 100).assertShape(
            "hexagon",
            inside = listOf(50 to 7, 12 to 50, 50 to 50),
            outside = listOf(50 to 2, 5 to 50, 12 to 12),
        )
    }

    @Test
    fun theSoftPolygonFitsTheShorterSideCentred() {
        draw(M3ESoftPolygonBorder(), 200, 100).assertShape(
            "200 x 100",
            inside = listOf(100 to 7, 62 to 50),
            outside = listOf(55 to 50, 20 to 50),
        )
    }

    @Test
    fun theSoftPolygonTakesItsNumberOfSides() {
        // A diamond: a vertex at the top.
        draw(M3ESoftPolygonBorder(sides = 4), 100, 100).assertShape(
            "4 sides",
            inside = listOf(50 to 50, 50 to 10),
            outside = listOf(15 to 15, 85 to 85),
        )
        assertEquals(0, draw(M3ESoftPolygonBorder(sides = 0), 20, 20).filledCount())
    }

    // ------------------------------------------------------ scalloped stamp

    /**
     * Where a scallop of a stamp [width] by [height] pixels bulges out (at
     * [scallops] evenly spaced angles from 0) and where it dips in (halfway
     * between): the points of the unscalloped squircle there, which a bulge
     * covers by 4dp and a dip leaves 4dp out.
     */
    private fun scallopProbes(width: Int, height: Int, scallops: Int): Pair<List<Pair<Int, Int>>, List<Pair<Int, Int>>> {
        fun base(theta: Double): Pair<Int, Int> {
            val c = cos(theta)
            val s = sin(theta)
            val x = width / 2.0 + width * 0.468 * sign(c) * abs(c).pow(0.65)
            val y = height / 2.0 + height * 0.42 * sign(s) * abs(s).pow(0.65)
            return floor(x).toInt() to floor(y).toInt()
        }
        val bulges = List(scallops) { k -> base(2 * PI * k / scallops) }
        val dips = List(scallops) { k -> base((2 * k + 1) * PI / scallops) }
        return bulges to dips
    }

    @Test
    fun theStampHasAScallopForAbout9dpOfWidth() {
        // 200dp wide: 200 / 18 rounds to 11, so 22 scallops.
        val (bulges, dips) = scallopProbes(200, 100, scallops = 22)
        draw(M3EScallopedStampPillBorder(), 200, 100).assertShape("200dp", bulges, dips)
    }

    @Test
    fun theStampHasAtLeast10Scallops() {
        // 60dp wide: 60 / 18 rounds to 3, so 6, but at least 10.
        val (bulges, dips) = scallopProbes(60, 60, scallops = 10)
        draw(M3EScallopedStampPillBorder(), 60, 60).assertShape("60dp", bulges, dips)
    }

    @Test
    fun theStampCountsItsScallopsAndTheirDepthInDp() {
        // 240 pixels at density 2 are 120dp: 14 scallops (not the 26 of
        // 240dp), 8 pixels in and out.
        val (bulges, dips) = scallopProbes(240, 120, scallops = 14)
        draw(M3EScallopedStampPillBorder(), 240, 120, density = 2f).assertShape("120dp at 2x", bulges, dips)
    }

    // --------------------------------------------------------- ticket notch

    @Test
    fun theTicketHasANotchInEachSide() {
        // 200 x 60: notches 8.4 round, corners 18.
        draw(M3ETicketNotchBorder(), 200, 60).assertShape(
            "200 x 60",
            inside = listOf(100 to 30, 12 to 30, 187 to 30, 100 to 2),
            outside = listOf(3 to 30, 196 to 30, 1 to 1, 198 to 58),
        )
    }

    @Test
    fun theTicketsNotchesAreAtLeast6dp() {
        // 30dp high at density 3: 0.14 of the height is 4.2dp, so 6dp (18
        // pixels), not 12.6 pixels.
        draw(M3ETicketNotchBorder(), 600, 90, density = 3f)
            .assertShape("30dp high", inside = listOf(30 to 45), outside = listOf(15 to 45))
    }

    @Test
    fun theTicketsNotchesAreAtMost10dp() {
        // 100dp high at density 2: 0.14 of the height is 14dp, so 10dp (20
        // pixels), not 28.
        draw(M3ETicketNotchBorder(), 400, 200, density = 2f)
            .assertShape("100dp high", inside = listOf(24 to 100))
    }

    @Test
    fun theTicketsNotchesAreMeasuredInDp() {
        // 60dp high at density 2: 8.4dp, 16.8 pixels (not 10 pixels).
        draw(M3ETicketNotchBorder(), 400, 120, density = 2f)
            .assertShape("60dp high", inside = listOf(20 to 60), outside = listOf(13 to 60))
    }

    @Test
    fun theTicketTakesItsCornerRadius() {
        draw(M3ETicketNotchBorder(cornerRadius = 0.dp), 200, 60).assertShape("square", inside = listOf(1 to 1))
        // At most 0.35 of the shorter side: 21 of 60. Round 40, (8, 8)
        // would be out.
        draw(M3ETicketNotchBorder(cornerRadius = 40.dp), 200, 60)
            .assertShape("40dp", inside = listOf(100 to 2, 8 to 8), outside = listOf(2 to 2))
    }

    // ----------------------------------------------------------- equality

    @Test
    fun theKitsShapesCompareByValue() {
        // So that a badge does not pop again for a new but equal shape.
        assertEquals(M3ESoftPolygonBorder(6), M3ESoftPolygonBorder(6))
        assertEquals(M3ESoftPolygonBorder(6).hashCode(), M3ESoftPolygonBorder(6).hashCode())
        assertNotEquals(M3ESoftPolygonBorder(6), M3ESoftPolygonBorder(7))
        assertEquals(M3ETicketNotchBorder(18.dp), M3ETicketNotchBorder(18.dp))
        assertEquals(M3ETicketNotchBorder(18.dp).hashCode(), M3ETicketNotchBorder(18.dp).hashCode())
        assertNotEquals(M3ETicketNotchBorder(18.dp), M3ETicketNotchBorder(19.dp))
        val stamp = M3EScallopedStampPillBorder()
        val otherStamp = M3EScallopedStampPillBorder()
        assertTrue(stamp !== otherStamp)
        assertEquals(stamp, otherStamp)
        assertEquals(stamp.hashCode(), otherStamp.hashCode())
        assertNotEquals<Any>(stamp, M3ESoftPolygonBorder())
    }

    // ------------------------------------------------------------ the set

    @Test
    fun theSetsCornersAreTheFlutterKits() {
        val leaf = listOf(94 to 5, 5 to 94)
        val leafCut = listOf(5 to 5, 94 to 94)
        draw(M3EExpressiveShapes.diagonalLeaf, 100, 100).assertShape("leaf", leaf, leafCut)
        // The physical corners, in either direction.
        draw(M3EExpressiveShapes.diagonalLeaf, 100, 100, direction = LayoutDirection.Rtl)
            .assertShape("leaf, rtl", leaf, leafCut)
        draw(M3EExpressiveShapes.flatBaseArch, 100, 100)
            .assertShape("arch", inside = listOf(5 to 94, 94 to 94), outside = listOf(5 to 5, 94 to 5))
        draw(M3EExpressiveShapes.beveledOctagon, 100, 100)
            .assertShape("octagon: 18 cut", inside = listOf(12 to 12), outside = listOf(5 to 5))
        draw(M3EExpressiveShapes.beveledTag, 100, 100)
            .assertShape("tag: 14 cut", inside = listOf(9 to 9), outside = listOf(3 to 3))
        draw(M3EExpressiveShapes.stadium, 200, 100)
            .assertShape("stadium", inside = listOf(2 to 50, 100 to 2), outside = listOf(5 to 5, 194 to 94))
        assertEquals(RoundedCornerShape(percent = 50), M3EExpressiveShapes.stadium)
        assertEquals(M3ESoftPolygonBorder(6), M3EExpressiveShapes.softHexagon)
        assertEquals(M3EScallopedStampPillBorder(), M3EExpressiveShapes.scallopedStamp)
        assertEquals(M3ETicketNotchBorder(), M3EExpressiveShapes.ticketNotch)
    }

    @Test
    fun theMaterialShapesFillTheirSize() {
        for ((name, shape) in listOf(
            "cookie" to M3EExpressiveShapes.scallopedCookie,
            "clover" to M3EExpressiveShapes.clover,
        )) {
            // Stretched to 200 x 100. (M3EExpressiveShapesUiTest checks them
            // against material3's own toShape(), pixel for pixel.)
            draw(shape, 200, 100).assertShape(
                name,
                inside = listOf(100 to 50, 70 to 50, 130 to 50),
                outside = listOf(2 to 2, 197 to 97),
            )
        }
        assertEquals(M3EExpressiveShapes.clover, M3EExpressiveShapes.clover)
        assertNotEquals(M3EExpressiveShapes.clover, M3EExpressiveShapes.scallopedCookie)
    }
}
