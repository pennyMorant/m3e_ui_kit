package com.m3e.uikit.flutter

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.colorspace.ColorSpaces
import androidx.compose.ui.graphics.toArgb
import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals

/** ComposeLuminance.kt must give what Compose itself gives, bit for bit. */
class ComposeLuminanceTest {
    /** material3 1.3.1's Color.setLuminance, in-range branch, on Compose's own classes. */
    private fun composeSetLuminance(argb: Int, newLuminance: Float): Int {
        val sLAB = Color(argb).convert(ColorSpaces.CieLab)
        return Color(newLuminance, sLAB.component2(), sLAB.component3(), colorSpace = ColorSpaces.CieLab)
            .convert(ColorSpaces.Srgb)
            .toArgb()
    }

    /** The tones Compose's dynamicTonalPalette sets with setLuminance. */
    private val paletteTones = floatArrayOf(98f, 96f, 94f, 92f, 87f, 24f, 22f, 17f, 12f, 6f, 4f)

    private fun hex(argb: Int) = "%08X".format(argb)

    private fun mismatches(colors: Sequence<Int>, tones: FloatArray): List<String> {
        val out = mutableListOf<String>()
        for (argb in colors) for (tone in tones) {
            val expected = composeSetLuminance(argb, tone)
            val actual = setLuminance(argb, tone)
            if (actual != expected && out.size < 20) out += "${hex(argb)} L=$tone: compose ${hex(expected)}, port ${hex(actual)}"
        }
        return out
    }

    @Test
    fun matchesComposeOnAnRgbGrid() {
        // Every 5th level per channel (52³ ≈ 140k colours), each at every palette tone.
        val levels = (0..255 step 5).toList()
        val grid = sequence { for (r in levels) for (g in levels) for (b in levels) yield((0xFF shl 24) or (r shl 16) or (g shl 8) or b) }
        assertEquals(emptyList(), mismatches(grid, paletteTones))
    }

    @Test
    fun matchesComposeOnRandomColoursAndTones() {
        val random = Random(20261224)
        val colors = generateSequence { (0xFF shl 24) or random.nextInt(0x1000000) }.take(50_000)
        // 0.5 to 98: the reference above is only the in-range branch, and as a
        // Float 0.0001f is already below the Double 0.0001 the branch tests.
        val tones = FloatArray(40) { 0.5f + it * 2.5f }
        assertEquals(emptyList(), mismatches(colors, tones))
    }

    @Test
    fun outOfRangeLuminanceGivesGrey() {
        // The branch Compose takes for L* ≈ 0 and ≈ 100: monet's aRGBFromLstar.
        assertEquals(0xFF000000.toInt(), setLuminance(0xFF336699.toInt(), 0f))
        assertEquals(0xFFFFFFFF.toInt(), setLuminance(0xFF336699.toInt(), 100f))
    }
}
