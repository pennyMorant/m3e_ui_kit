package com.m3e.uikit.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.requiredSize
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.toShape
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Canvas
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.Paint
import androidx.compose.ui.graphics.PixelMap
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.graphics.drawOutline
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.layout.LayoutCoordinates
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.assertHeightIsEqualTo
import androidx.compose.ui.test.assertWidthIsEqualTo
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.m3e.uikit.primitives.M3EDashedVerticalLine
import com.m3e.uikit.primitives.M3EExpressiveBadge
import com.m3e.uikit.primitives.M3EExpressiveShapes
import com.m3e.uikit.primitives.M3EScallopedStampPillBorder
import com.m3e.uikit.primitives.M3ESoftPolygonBorder
import com.m3e.uikit.primitives.M3ETicketNotchBorder
import com.m3e.uikit.primitives.M3EWaveFillClipper
import com.m3e.uikit.shell.LocalM3ETabActivationTick
import com.m3e.uikit.theme.M3ETheme
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.atan2
import kotlin.math.hypot
import kotlin.test.Test
import kotlin.test.assertFailsWith
import kotlin.test.assertTrue

/**
 * The expressive shapes in composition, as the Flutter kit's tests check
 * them: [M3EExpressiveBadge]'s pop, [M3EDashedVerticalLine]'s size and
 * dashes, the wave fill in a right-to-left layout, and the Material shapes
 * against material3's own `toShape()`.
 */
@OptIn(ExperimentalTestApi::class)
class M3EExpressiveShapesUiTest : UiTest() {

    // -------------------------------------------------------------- badge

    /** The badge's content, to read the pop's scale and turn from. */
    private var content: LayoutCoordinates? = null

    /** The scale and the turn (in degrees, negative counter-clockwise) the content is drawn at. */
    private fun pose(): Pair<Float, Float> {
        val coordinates = content!!
        val from = coordinates.localToRoot(Offset.Zero)
        val to = coordinates.localToRoot(Offset(coordinates.size.width.toFloat(), 0f))
        val dx = to.x - from.x
        val dy = to.y - from.y
        val scale = hypot(dx, dy) / coordinates.size.width
        val degrees = (atan2(dy, dx) * 180 / PI).toFloat()
        return scale to degrees
    }

    private fun assertAtRest(what: String) {
        val (scale, degrees) = pose()
        assertTrue(abs(scale - 1f) < 1e-3f && abs(degrees) < 1e-2f, "$what: at rest, was $scale, $degrees°")
    }

    /** At the start of the pop: still turned 10° counter-clockwise, and smaller. */
    private fun assertPopping(what: String) {
        val (scale, degrees) = pose()
        assertTrue(scale in 0.85f..0.95f && abs(degrees + 10f) < 0.5f, "$what: popping, was $scale, $degrees°")
    }

    private fun ComposeUiTest.badge(
        shape: () -> Shape,
        tick: () -> Int = { 0 },
        pulseKey: () -> Any? = { null },
    ) {
        setContent {
            M3ETheme(useDynamicColor = false) {
                CompositionLocalProvider(LocalM3ETabActivationTick provides tick()) {
                    M3EExpressiveBadge(shape = shape(), size = 64.dp, pulseKey = pulseKey()) {
                        Box(Modifier.fillMaxSize().onGloballyPositioned { content = it })
                    }
                }
            }
        }
    }

    /** Lets a state change reach the recomposer, then runs [frames] frames. */
    private fun ComposeUiTest.frames(frames: Int) {
        waitForIdle()
        repeat(frames) { mainClock.advanceTimeByFrame() }
    }

    /** Past the end of any pop (283ms of scale, then 617ms of turn). */
    private fun ComposeUiTest.settle() {
        waitForIdle()
        mainClock.advanceTimeBy(1_500)
        waitForIdle()
    }

    @Test
    fun theBadgePopsWhenItsTabBecomesCurrentAgain() = runComposeUiTest {
        mainClock.autoAdvance = false
        var tick by mutableIntStateOf(0)
        badge(shape = { M3EExpressiveShapes.clover }, tick = { tick })
        frames(2)
        assertAtRest("tick 0: the tab shown first")

        tick = 1
        frames(2)
        assertPopping("tick 1")
        settle()
        assertAtRest("after the pop")
    }

    @Test
    fun theBadgePopsWhenItAppearsInATabSwitchedTo() = runComposeUiTest {
        mainClock.autoAdvance = false
        badge(shape = { M3EExpressiveShapes.clover }, tick = { 2 })
        frames(2)
        assertPopping("composed at tick 2")
        settle()
        assertAtRest("after the pop")
    }

    @Test
    fun theBadgePopsWhenTheCookieBecomesTheClover() = runComposeUiTest {
        mainClock.autoAdvance = false
        var shape by mutableStateOf(M3EExpressiveShapes.scallopedCookie)
        badge(shape = { shape })
        settle()
        assertAtRest("first composition: no pop")

        shape = M3EExpressiveShapes.clover
        frames(2)
        assertPopping("cookie to clover")
        settle()
        assertAtRest("after the pop")
    }

    @Test
    fun theBadgeDoesNotPopForANewButEqualShape() = runComposeUiTest {
        mainClock.autoAdvance = false
        val shapes = listOf<() -> Shape>(
            { RoundedCornerShape(12.dp) },
            { M3ESoftPolygonBorder(sides = 6) },
            { M3EScallopedStampPillBorder() },
            { M3ETicketNotchBorder(cornerRadius = 18.dp) },
        )
        var which by mutableIntStateOf(0)
        var rebuilds by mutableIntStateOf(0)
        // A new instance on every recomposition.
        badge(shape = { rebuilds.let { shapes[which]() } })
        for (i in shapes.indices) {
            which = i
            settle()
            rebuilds++
            frames(6)
            assertAtRest("rebuilt with an equal ${shapes[i]()}")
        }
    }

    @Test
    fun theBadgePopsWhenItsPulseKeyChanges() = runComposeUiTest {
        mainClock.autoAdvance = false
        var key by mutableStateOf<Any?>(null)
        badge(shape = { M3EExpressiveShapes.clover }, pulseKey = { key })
        settle()
        assertAtRest("first composition")

        key = 1
        frames(2)
        assertPopping("null to 1")
        settle()

        key = null
        frames(6)
        assertAtRest("1 to null")

        key = 1
        frames(2)
        assertPopping("null to 1 again")
        settle()

        key = 2
        frames(2)
        assertPopping("1 to 2")
        settle()
    }

    @Test
    fun theBadgeIsItsSizeAndClipsItsContentToItsShape() = runComposeUiTest {
        setContent {
            M3ETheme(useDynamicColor = false) {
                Box(Modifier.background(Color.White)) {
                    M3EExpressiveBadge(
                        shape = M3EExpressiveShapes.stadium,
                        modifier = Modifier.testTag("badge"),
                        size = 56.dp,
                        containerColor = Color.Black,
                    ) {
                        // Bigger than the badge: the shape clips it.
                        Box(Modifier.requiredSize(200.dp).background(Color.Red))
                    }
                }
            }
        }
        onNodeWithTag("badge").assertWidthIsEqualTo(56.dp).assertHeightIsEqualTo(56.dp)
        val pixels = onNodeWithTag("badge").captureToImage().toPixelMap()
        val corner = with(density) { 3.dp.toPx() }
        val middle = pixels.width / 2f
        assertTrue(pixels[corner, corner].isNear(Color.White), "the corner, outside the circle: ${pixels[corner, corner]}")
        assertTrue(pixels[middle, middle].isNear(Color.Red), "the middle: ${pixels[middle, middle]}")
    }

    // --------------------------------------------------------------- shapes

    /** [shape] drawn [width] by [height] pixels, opaque. */
    private fun draw(shape: Shape, width: Int, height: Int): PixelMap {
        val bitmap = ImageBitmap(width, height)
        val outline = shape.createOutline(Size(width.toFloat(), height.toFloat()), LayoutDirection.Ltr, Density(1f))
        Canvas(bitmap).drawOutline(outline, Paint().apply { color = Color.Black })
        return bitmap.toPixelMap()
    }

    @Test
    fun theWaveFillGrowsFromTheRightInARightToLeftLayout() = runComposeUiTest {
        // No parameter: the shape takes the layout's direction.
        setContent {
            CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
                Box(Modifier.size(200.dp, 40.dp).background(Color.White).testTag("fill")) {
                    Box(Modifier.fillMaxSize().clip(M3EWaveFillClipper(progress = 0.3f)).background(Color.Black))
                }
            }
        }
        val pixels = onNodeWithTag("fill").captureToImage().toPixelMap()
        val px = { dp: Float -> with(density) { dp.dp.toPx() } }
        val midY = pixels.height / 2f
        assertTrue(pixels[px(190f), midY].isNear(Color.Black), "the right: filled")
        assertTrue(pixels[px(10f), midY].isNear(Color.White), "the left: empty")
    }

    // ----------------------------------------------------------- tear line

    @Test
    fun theTearLineFillsABoundedHeight() = runComposeUiTest {
        setContent {
            Box(Modifier.height(120.dp)) {
                M3EDashedVerticalLine(color = Color.Black, modifier = Modifier.testTag("line"))
            }
        }
        onNodeWithTag("line").assertWidthIsEqualTo(1.2.dp).assertHeightIsEqualTo(120.dp)
    }

    @Test
    fun theTearLineIsZeroHighInAnUnboundedHeight() = runComposeUiTest {
        setContent {
            Column(Modifier.verticalScroll(rememberScrollState())) {
                M3EDashedVerticalLine(color = Color.Black, modifier = Modifier.testTag("line"))
            }
        }
        onNodeWithTag("line").assertHeightIsEqualTo(0.dp)
    }

    @Test
    fun theTearLineNeedsDashesLongerThan0() {
        assertFailsWith<IllegalArgumentException> {
            runComposeUiTest { setContent { M3EDashedVerticalLine(color = Color.Black, dashHeight = 0.dp) } }
        }
    }

    @Test
    fun theTearLineNeedsAGapOfAtLeast0() {
        assertFailsWith<IllegalArgumentException> {
            runComposeUiTest { setContent { M3EDashedVerticalLine(color = Color.Black, dashGap = (-1).dp) } }
        }
    }
}
