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
