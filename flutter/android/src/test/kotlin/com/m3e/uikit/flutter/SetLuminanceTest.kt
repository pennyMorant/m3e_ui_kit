package com.m3e.uikit.flutter

import java.util.zip.CRC32
import kotlin.test.Test
import kotlin.test.assertEquals

/**
 * The plugin's setLuminance against Compose material3 1.5.0's own, run on an
 * Android device (API 35 emulator): the same 24,096 colours (20,000 from a
 * fixed generator, plus an RGB grid in steps of 17) at the 11 tones the
 * dynamic schemes use and 5 edge values. The device run checked every result
 * in-process and recorded a CRC32 of the results per tone, and every result
 * for the first 100 colours (src/test/resources).
 */
class SetLuminanceTest {
    private val tones = floatArrayOf(
        98f, 96f, 94f, 92f, 87f, 24f, 22f, 17f, 12f, 6f, 4f, 0f, 0.00005f, 50f, 99.99995f, 100f,
    )

    private val material3Crcs = listOf(
        0xa345b277, 0x36faf217, 0x6686aa1d, 0x7aac7e02, 0x939bda46, 0x3b4cbd6f, 0x5565a6f5, 0x345cf527,
        0x1d40c0e3, 0x9be0f738, 0x11683cbf, 0x2a43bbf7, 0x2a43bbf7, 0x1a314a76, 0x20f6ec93, 0x20f6ec93,
    )

    private fun colors(): IntArray {
        val out = ArrayList<Int>()
        var s = 0x2545F491L
        repeat(20000) {
            s = s * 6364136223846793005L + 1442695040888963407L
            out += (s ushr 33).toInt() or (0xFF shl 24)
        }
        for (r in 0..255 step 17) for (g in 0..255 step 17) for (b in 0..255 step 17) {
            out += (0xFF shl 24) or (r shl 16) or (g shl 8) or b
        }
        return out.toIntArray()
    }

    @Test
    fun matchesMaterial3OnTheSampledColours() {
        val lines = javaClass.classLoader!!.getResource("material3_set_luminance_samples.txt")!!
            .readText().trim().lines()
        assertEquals(100, lines.size)
        for (line in lines) {
            val (color, results) = line.split(':')
            val expected = results.split(',')
            assertEquals(tones.size, expected.size)
            for ((i, tone) in tones.withIndex()) {
                val actual = Integer.toHexString(setLuminance(color.toLong(16).toInt(), tone))
                assertEquals(expected[i], actual, "colour $color tone $tone")
            }
        }
    }

    @Test
    fun matchesMaterial3OnAllColours() {
        val colors = colors()
        assertEquals(24096, colors.size)
        for ((i, tone) in tones.withIndex()) {
            val crc = CRC32()
            for (c in colors) {
                val argb = setLuminance(c, tone)
                crc.update(byteArrayOf((argb ushr 24).toByte(), (argb ushr 16).toByte(), (argb ushr 8).toByte(), argb.toByte()))
            }
            assertEquals(material3Crcs[i], crc.value, "tone $tone")
        }
    }
}
