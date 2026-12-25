package com.m3e.uikit.primitives

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.AbsoluteRoundedCornerShape
import androidx.compose.foundation.shape.CutCornerShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.ExperimentalMaterial3ExpressiveApi
import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.MaterialShapes
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.contentColorFor
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.geometry.center
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Matrix
import androidx.compose.ui.graphics.Outline
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import androidx.graphics.shapes.RoundedPolygon
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.min
import kotlin.math.pow
import kotlin.math.roundToInt
import kotlin.math.sign
import kotlin.math.sin

/**
 * Sculptural Material 3 Expressive shapes, as the Flutter kit's
 * `M3EExpressiveShapes`.
 *
 * Each is a [Shape]: give it to [M3EExpressiveBadge], to a `Surface` or a
 * `Card`, or to `Modifier.clip` and `Modifier.background`.
 */
object M3EExpressiveShapes {
    /**
     * Material's 12-sided cookie ([MaterialShapes.Cookie12Sided]), as
     * `toShape()` draws it: stretched to fill the size it is given.
     */
    @OptIn(ExperimentalMaterial3ExpressiveApi::class)
    val scallopedCookie: Shape by lazy { MaterialPolygonShape(MaterialShapes.Cookie12Sided) }

    /**
     * Material's four-leaf clover ([MaterialShapes.Clover4Leaf]), as
     * `toShape()` draws it: stretched to fill the size it is given.
     */
    @OptIn(ExperimentalMaterial3ExpressiveApi::class)
    val clover: Shape by lazy { MaterialPolygonShape(MaterialShapes.Clover4Leaf) }

    /** A hexagon with soft corners ([M3ESoftPolygonBorder]). */
    val softHexagon: Shape = M3ESoftPolygonBorder(sides = 6)

    /** A rectangle with its corners cut 18dp in: an octagon. */
    val beveledOctagon: Shape = CutCornerShape(18.dp)

    /** A pill with a scalloped edge, as a stamp's ([M3EScallopedStampPillBorder]). */
    val scallopedStamp: Shape = M3EScallopedStampPillBorder()

    /** A ticket with a notch in each side ([M3ETicketNotchBorder]). */
    val ticketNotch: Shape = M3ETicketNotchBorder()

    /**
     * A leaf: 28dp round at the top-left and bottom-right corners, 4dp at the
     * other two. Those are the physical corners: they stay where they are in
     * right-to-left layouts, as in the Flutter kit.
     */
    val diagonalLeaf: Shape = AbsoluteRoundedCornerShape(
        topLeft = 28.dp,
        topRight = 4.dp,
        bottomRight = 28.dp,
        bottomLeft = 4.dp,
    )

    /** A rectangle with its corners cut 14dp in. */
    val beveledTag: Shape = CutCornerShape(14.dp)

    /** An arch: 28dp round on top, 6dp at the bottom. */
    val flatBaseArch: Shape = AbsoluteRoundedCornerShape(
        topLeft = 28.dp,
        topRight = 28.dp,
        bottomRight = 6.dp,
        bottomLeft = 6.dp,
    )

    /** A stadium: fully round ends, a semicircle on each of the shorter sides. */
    val stadium: Shape = RoundedCornerShape(percent = 50)
}

/**
 * A [RoundedPolygon] drawn as material3's `toShape()` draws it, outside
 * composition: its cubics as a path, scaled to the size and centred in it.
 * Equal polygons are equal shapes, so [M3EExpressiveBadge] does not pop again
 * for the same Material shape.
 */
private class MaterialPolygonShape(private val polygon: RoundedPolygon) : Shape {
    override fun createOutline(size: Size, layoutDirection: LayoutDirection, density: Density): Outline {
        val path = Path()
        polygon.cubics.forEachIndexed { i, cubic ->
            if (i == 0) path.moveTo(cubic.anchor0X, cubic.anchor0Y)
            path.cubicTo(
                cubic.control0X, cubic.control0Y,
                cubic.control1X, cubic.control1Y,
                cubic.anchor1X, cubic.anchor1Y,
            )
        }
        path.close()
        path.transform(Matrix().apply { scale(x = size.width, y = size.height) })
        path.translate(size.center - path.getBounds().center)
        return Outline.Generic(path)
    }

    override fun equals(other: Any?): Boolean =
        this === other || (other is MaterialPolygonShape && other.polygon == polygon)

    override fun hashCode(): Int = polygon.hashCode()
}

/**
 * Sculptural Material 3 Expressive badge in any [Shape], with the pop of
 * [M3EScallopedBadge]: from 86% scale and a 10° counter-clockwise tilt, it
 * springs back to full size, then turns upright.
 *
 * It pops when its tab of an `M3ESpringSlideTabStack` becomes the current one
 * again (and when it appears in a tab whose activation tick is above 0), as
 * [M3EScallopedBadge] does; when [pulseKey] changes to another non-null value;
 * and when [shape] becomes a shape not equal to the old one. Under reduced
 * motion it holds still.
 *
 * @param shape the badge's outline, such as one of [M3EExpressiveShapes];
 *   [content] is clipped to it.
 * @param modifier the [Modifier] for the badge.
 * @param size the badge's width and height. Defaults to 44dp, as
 *   [M3EScallopedBadge]'s.
 * @param containerColor the shape's fill.
 * @param contentColor the colour [content] takes by default, as
 *   [LocalContentColor].
 * @param pulseKey when this changes to another non-null value, the badge pops
 *   again. `null` by default.
 * @param content centred in the badge, inset by 0.16 of [size] on every side;
 *   usually an `Icon`.
 */
@Composable
fun M3EExpressiveBadge(
    shape: Shape,
    modifier: Modifier = Modifier,
    size: Dp = 44.dp,
    containerColor: Color = MaterialTheme.colorScheme.primaryContainer,
    contentColor: Color = contentColorFor(containerColor),
    pulseKey: Any? = null,
    content: @Composable BoxScope.() -> Unit,
) {
    Box(
        modifier = modifier
            .size(size)
            .then(rememberM3EBadgePop(pulseKey = pulseKey, shapeKey = shape))
            .clip(shape)
            .background(containerColor)
            .padding(size * 0.16f),
        contentAlignment = Alignment.Center,
    ) {
        CompositionLocalProvider(LocalContentColor provides contentColor) {
            content()
        }
    }
}

/**
 * Clips a fill that grows from the start edge across [progress] of the width,
 * with a gentle vertical sine wave along its leading edge. Use it with
 * `Modifier.clip` on the fill.
 *
 * The fill grows from the left, and from the right in right-to-left layouts:
 * the shape takes the layout direction from where it is drawn. (The Flutter
 * kit's clipper takes a `textDirection` for this.)
 *
 * Equal values are equal shapes.
 *
 * @property progress how much of the width is filled, from 0 to 1. A value
 *   outside that range is clamped to it, and one that is not finite counts as
 *   0. Nothing shows at 0.001 and below, and the whole area at 0.999 and above.
 * @property waveAmplitude how far the wave swings to each side of the fill's
 *   edge; less where the edge is closer than that to the side of the box.
 *   Defaults to 6dp.
 * @property waveCount how many whole waves run down the edge. Defaults to 2.
 */
class M3EWaveFillClipper(
    val progress: Float,
    val waveAmplitude: Dp = 6.dp,
    val waveCount: Float = 2f,
) : Shape {
    override fun createOutline(size: Size, layoutDirection: LayoutDirection, density: Density): Outline {
        val p = clampedProgress(progress)
        if (p <= 0.001f) return Outline.Generic(Path())
        if (p >= 0.999f) return Outline.Rectangle(Rect(Offset.Zero, size))

        // Built from the left, then mirrored for right-to-left.
        val rtl = layoutDirection == LayoutDirection.Rtl
        fun dx(x: Float) = if (rtl) size.width - x else x
        val baseX = size.width * p
        val amp = min(with(density) { waveAmplitude.toPx() }, min(baseX, size.width - baseX))
        val path = Path()
        path.moveTo(dx(0f), 0f)
        path.lineTo(dx(baseX), 0f)
        for (i in 0..WaveSteps) {
            val t = i.toDouble() / WaveSteps
            val y = (t * size.height).toFloat()
            val x = (baseX + amp * sin(t * PI * 2 * waveCount)).toFloat()
            path.lineTo(dx(x.coerceIn(0f, size.width)), y)
        }
        path.lineTo(dx(0f), size.height)
        path.close()
        return Outline.Generic(path)
    }

    override fun equals(other: Any?): Boolean =
        this === other || (
            other is M3EWaveFillClipper &&
                other.progress == progress &&
                other.waveAmplitude == waveAmplitude &&
                other.waveCount == waveCount
            )

    override fun hashCode(): Int {
        var result = progress.hashCode()
        result = 31 * result + waveAmplitude.hashCode()
        result = 31 * result + waveCount.hashCode()
        return result
    }

    override fun toString(): String =
        "M3EWaveFillClipper(progress=$progress, waveAmplitude=$waveAmplitude, waveCount=$waveCount)"
}

/**
 * Clips a fill that rises from the bottom across [progress] of the height,
 * with a gentle horizontal sine wave along its top surface, as in a savings
 * jar. Use it with `Modifier.clip` on the fill.
 *
 * The wave runs from left to right in right-to-left layouts too, as in the
 * Flutter kit. Equal values are equal shapes.
 *
 * @property progress how much of the height is filled, from 0 to 1. A value
 *   outside that range is clamped to it, and one that is not finite counts as
 *   0. Nothing shows at 0.001 and below, and the whole area at 0.999 and above.
 * @property waveAmplitude how far the wave swings above and below the fill's
 *   level; less where the level is closer than that to the top or bottom.
 *   Defaults to 5dp.
 * @property waveCount how many whole waves run across the top, left to right.
 *   Defaults to 1.5.
 */
class M3EBottomWaveFillClipper(
    val progress: Float,
    val waveAmplitude: Dp = 5.dp,
    val waveCount: Float = 1.5f,
) : Shape {
    override fun createOutline(size: Size, layoutDirection: LayoutDirection, density: Density): Outline {
        val p = clampedProgress(progress)
        if (p <= 0.001f) return Outline.Generic(Path())
        if (p >= 0.999f) return Outline.Rectangle(Rect(Offset.Zero, size))

        val baseY = size.height * (1f - p)
        val amp = min(with(density) { waveAmplitude.toPx() }, min(baseY, size.height - baseY))
        val path = Path()
        path.moveTo(0f, size.height)
        path.lineTo(0f, baseY)
        for (i in 0..WaveSteps) {
            val t = i.toDouble() / WaveSteps
            val x = (t * size.width).toFloat()
            val y = (baseY + amp * sin(t * PI * 2 * waveCount)).toFloat()
            path.lineTo(x, y.coerceIn(0f, size.height))
        }
        path.lineTo(size.width, size.height)
        path.close()
        return Outline.Generic(path)
    }

    override fun equals(other: Any?): Boolean =
        this === other || (
            other is M3EBottomWaveFillClipper &&
                other.progress == progress &&
                other.waveAmplitude == waveAmplitude &&
                other.waveCount == waveCount
            )

    override fun hashCode(): Int {
        var result = progress.hashCode()
        result = 31 * result + waveAmplitude.hashCode()
        result = 31 * result + waveCount.hashCode()
        return result
    }

    override fun toString(): String =
        "M3EBottomWaveFillClipper(progress=$progress, waveAmplitude=$waveAmplitude, waveCount=$waveCount)"
}

/** The points each wave clipper's wavy edge is drawn through, less one. */
private const val WaveSteps = 40

/** [progress] in 0..1; 0 when it is not finite. */
private fun clampedProgress(progress: Float): Float =
    if (progress.isFinite()) progress.coerceIn(0f, 1f) else 0f

/**
 * A vertical perforated tear line, for ticket-stub cards.
 *
 * It is [strokeWidth] wide and as tall as its parent lets it be, as a
 * `VerticalDivider` is. Where the parent leaves its height unbounded (in a
 * scrolling column, say) it is 0 high and draws nothing. The dashes have
 * round ends and stop 6dp short of the top and the bottom.
 *
 * @param color the dashes' colour.
 * @param modifier the [Modifier] for the line.
 * @param dashHeight the length of each dash, above 0. Defaults to 4dp.
 * @param dashGap the space from one dash to the next, 0 or more. Defaults to
 *   4dp.
 * @param strokeWidth the line's thickness. Defaults to 1.2dp.
 * @throws IllegalArgumentException if [dashHeight] is not above 0 or
 *   [dashGap] is below 0.
 */
@Composable
fun M3EDashedVerticalLine(
    color: Color,
    modifier: Modifier = Modifier,
    dashHeight: Dp = 4.dp,
    dashGap: Dp = 4.dp,
    strokeWidth: Dp = 1.2.dp,
) {
    require(dashHeight > 0.dp) { "dashHeight must be above 0, was $dashHeight" }
    require(dashGap >= 0.dp) { "dashGap must not be below 0, was $dashGap" }
    Canvas(modifier.fillMaxHeight().width(strokeWidth)) {
        val dash = dashHeight.toPx()
        val step = dash + dashGap.toPx()
        val maxY = size.height - DashInset.toPx()
        val x = size.width / 2
        var y = DashInset.toPx()
        while (y < maxY) {
            val endY = min(y + dash, maxY)
            drawLine(
                color = color,
                start = Offset(x, y),
                end = Offset(x, endY),
                strokeWidth = strokeWidth.toPx(),
                cap = StrokeCap.Round,
            )
            y += step
        }
    }
}

/** How far short of the top and the bottom [M3EDashedVerticalLine]'s dashes stop. */
private val DashInset = 6.dp

/**
 * A regular polygon with softly rounded corners and a vertex at the top,
 * drawn in a circle 0.96 of the shorter side across, centred in the size it
 * is given. As the Flutter kit's `M3ESoftPolygonBorder`.
 *
 * It is the same in right-to-left layouts. Equal values are equal shapes, so
 * [M3EExpressiveBadge] does not pop again when given a new but equal one.
 *
 * @property sides how many sides the polygon has. Defaults to 6. With none
 *   (0 or fewer) it draws nothing.
 */
class M3ESoftPolygonBorder(val sides: Int = 6) : Shape {
    override fun createOutline(size: Size, layoutDirection: LayoutDirection, density: Density): Outline {
        val n = max(sides, 0)
        val cx = size.width / 2.0
        val cy = size.height / 2.0
        val radius = min(size.width, size.height) * 0.48
        val xs = DoubleArray(n) { i -> cx + radius * cos(-PI / 2 + i * 2 * PI / n) }
        val ys = DoubleArray(n) { i -> cy + radius * sin(-PI / 2 + i * 2 * PI / n) }
        val path = Path()
        for (i in 0 until n) {
            val prev = (i - 1 + n) % n
            val next = (i + 1) % n
            // From CornerBlend of the way back to the previous vertex, round
            // this one, to CornerBlend of the way on to the next.
            val startX = (xs[i] + (xs[prev] - xs[i]) * CornerBlend).toFloat()
            val startY = (ys[i] + (ys[prev] - ys[i]) * CornerBlend).toFloat()
            val endX = (xs[i] + (xs[next] - xs[i]) * CornerBlend).toFloat()
            val endY = (ys[i] + (ys[next] - ys[i]) * CornerBlend).toFloat()
            if (i == 0) path.moveTo(startX, startY) else path.lineTo(startX, startY)
            path.quadraticTo(xs[i].toFloat(), ys[i].toFloat(), endX, endY)
        }
        path.close()
        return Outline.Generic(path)
    }

    override fun equals(other: Any?): Boolean =
        this === other || (other is M3ESoftPolygonBorder && other.sides == sides)

    override fun hashCode(): Int = sides

    override fun toString(): String = "M3ESoftPolygonBorder(sides=$sides)"

    private companion object {
        const val CornerBlend = 0.24
    }
}

/**
 * A rounded, squarish pill with a scalloped edge, as a postage stamp's. As
 * the Flutter kit's `M3EScallopedStampPillBorder`.
 *
 * The scallops swing 4dp in and out, and there are more of them the wider
 * the shape: one for about every 9dp of width, and at least 10. It is the
 * same in right-to-left layouts, and every instance is the same shape.
 */
class M3EScallopedStampPillBorder : Shape {
    override fun createOutline(size: Size, layoutDirection: LayoutDirection, density: Density): Outline {
        val cx = size.width / 2.0
        val cy = size.height / 2.0
        val rx = size.width * 0.468
        val ry = size.height * 0.42
        val amp = with(density) { ScallopDepth.toPx() }.toDouble()
        val waves = scallopCount(size.width / density.density)
        val path = Path()
        for (i in 0..ScallopSteps) {
            val theta = i.toDouble() / ScallopSteps * PI * 2
            val wave = cos(waves * theta)
            val cosT = cos(theta)
            val sinT = sin(theta)
            // A squircle: each coordinate's distance from the centre raised
            // to the power 0.65 squares the ellipse off.
            val sx = sign(cosT) * abs(cosT).pow(0.65)
            val sy = sign(sinT) * abs(sinT).pow(0.65)
            val x = (cx + rx * sx + amp * wave * cosT).toFloat()
            val y = (cy + ry * sy + amp * wave * sinT).toFloat()
            if (i == 0) path.moveTo(x, y) else path.lineTo(x, y)
        }
        path.close()
        return Outline.Generic(path)
    }

    override fun equals(other: Any?): Boolean = other is M3EScallopedStampPillBorder

    override fun hashCode(): Int = M3EScallopedStampPillBorder::class.hashCode()

    override fun toString(): String = "M3EScallopedStampPillBorder()"

    private companion object {
        /** The points the edge is drawn through, less one. */
        const val ScallopSteps = 180

        /** How far the scallops swing in and out. */
        val ScallopDepth = 4.dp

        /**
         * How many scallops a stamp [widthDp] wide has: one for about every
         * 9dp (an even number), and at least 10.
         */
        fun scallopCount(widthDp: Float): Int = max(10, (widthDp / 18f).roundToInt() * 2)
    }
}

/**
 * A rounded rectangle with a half-round notch in the middle of its left and
 * right sides, as a ticket's. As the Flutter kit's `M3ETicketNotchBorder`.
 *
 * A notch's radius is 0.14 of the height, from 6dp to 10dp. The corners are
 * quadratic curves, not quarter circles. It is the same in right-to-left
 * layouts. Equal values are equal shapes.
 *
 * @property cornerRadius the corners' radius, at most 0.35 of the shorter
 *   side. Defaults to 18dp.
 */
class M3ETicketNotchBorder(val cornerRadius: Dp = 18.dp) : Shape {
    override fun createOutline(size: Size, layoutDirection: LayoutDirection, density: Density): Outline {
        val w = size.width
        val h = size.height
        val cr = min(with(density) { cornerRadius.toPx() }, min(w, h) * 0.35f)
        val notch = with(density) { (h * 0.14f).coerceIn(NotchMin.toPx(), NotchMax.toPx()) }
        val midY = h / 2
        val path = Path()
        path.moveTo(cr, 0f)
        path.lineTo(w - cr, 0f)
        path.quadraticTo(w, 0f, w, cr)
        path.lineTo(w, midY - notch)
        // Counter-clockwise, into the ticket: through (w - notch, midY).
        path.arcTo(Rect(Offset(w, midY), notch), -90f, -180f, false)
        path.lineTo(w, h - cr)
        path.quadraticTo(w, h, w - cr, h)
        path.lineTo(cr, h)
        path.quadraticTo(0f, h, 0f, h - cr)
        path.lineTo(0f, midY + notch)
        // Counter-clockwise, into the ticket: through (notch, midY).
        path.arcTo(Rect(Offset(0f, midY), notch), 90f, -180f, false)
        path.lineTo(0f, cr)
        path.quadraticTo(0f, 0f, cr, 0f)
        path.close()
        return Outline.Generic(path)
    }

    override fun equals(other: Any?): Boolean =
        this === other || (other is M3ETicketNotchBorder && other.cornerRadius == cornerRadius)

    override fun hashCode(): Int = cornerRadius.hashCode()

    override fun toString(): String = "M3ETicketNotchBorder(cornerRadius=$cornerRadius)"

    private companion object {
        val NotchMin = 6.dp
        val NotchMax = 10.dp
    }
}
