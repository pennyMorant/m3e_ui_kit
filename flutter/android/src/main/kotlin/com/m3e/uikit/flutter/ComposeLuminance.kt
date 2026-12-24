/*
 * Copyright 2019 The Android Open Source Project
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Modified for m3e_ui_kit: the one colour conversion Compose material3
 * 1.3.1's Color.setLuminance (DynamicTonalPalette.android.kt) makes, from
 * Compose ui-graphics 1.7.6 (Color.kt, Float16.kt, colorspace/ColorSpace.kt,
 * ColorSpaces.kt, Connector.kt, Rgb.kt, Lab.kt, Illuminant.kt, WhitePoint.kt,
 * Adaptation.kt), reduced to plain Kotlin on ARGB ints so the plugin does
 * not depend on Compose. Arithmetic, its order and the half-float storage of
 * Lab colours are kept as they are, so results match Compose bit for bit.
 */
package com.m3e.uikit.flutter

import kotlin.math.cbrt
import kotlin.math.pow
import kotlin.math.roundToInt

/**
 * Compose material3 1.3.1's `Color.setLuminance`: the colour with its CIELAB
 * L* replaced by [newLuminance] (0–100). Chroma may decrease, because chroma
 * has a different maximum for any given hue and luminance.
 */
internal fun setLuminance(argb: Int, newLuminance: Float): Int {
    if ((newLuminance < 0.0001) or (newLuminance > 99.9999)) {
        // aRGBFromLstar() from monet ColorUtil.java
        val y = 100 * labInvf((newLuminance + 16) / 116)
        val component = delinearized(y)
        return (0xFF shl 24) or (component shl 16) or (component shl 8) or component
    }

    // this.convert(ColorSpaces.CieLab): sRGB → CIE L*a*b*, stored as half floats.
    val r = ((argb shr 16) and 0xff).toFloat() / 255.0f
    val g = ((argb shr 8) and 0xff).toFloat() / 255.0f
    val b = (argb and 0xff).toFloat() / 255.0f
    val sLab = SrgbD50.toXyz(r, g, b).let { Lab.fromXyz(it[0], it[1], it[2]) }

    // Color(newLuminance, sLAB.component2(), sLAB.component3(), CieLab)
    val l = halfStored(newLuminance.coerceIn(0.0f, 100.0f))
    val a = halfStored(sLab[1])
    val bb = halfStored(sLab[2])

    // .convert(ColorSpaces.Srgb)
    val xyz = Lab.toXyz(l, a, bb)
    return SrgbD50.fromXyzToArgb(xyz[0], xyz[1], xyz[2])
}

/** A component as Compose keeps it in a non-sRGB Color: rounded to a half float. */
private fun halfStored(value: Float): Float = halfToFloat(floatToHalf(value))

/** Helper method from monet ColorUtils.java */
private fun labInvf(ft: Float): Float {
    val e = 216f / 24389f
    val kappa = 24389f / 27f
    val ft3 = ft * ft * ft
    return if (ft3 > e) {
        ft3
    } else {
        (116 * ft - 16) / kappa
    }
}

/** Helper method from monet ColorUtils.java: delinearizes an RGB component (0–100) to 0–255. */
private fun delinearized(rgbComponent: Float): Int {
    val normalized = rgbComponent / 100
    val delinearized =
        if (normalized <= 0.0031308) {
            normalized * 12.92
        } else {
            1.055 * normalized.toDouble().pow(1.0 / 2.4) - 0.055
        }
    return (delinearized * 255.0).roundToInt().coerceIn(0, 255)
}

/**
 * ColorSpaces.Srgb adapted to the D50 white point with the Bradford
 * transform: the side of Compose's sRGB ↔ Lab connectors that faces sRGB.
 */
private object SrgbD50 {
    // ColorSpaces.SrgbPrimaries, Illuminant.D65, Illuminant.D50.
    private val primaries = floatArrayOf(0.640f, 0.330f, 0.300f, 0.600f, 0.150f, 0.060f)
    private const val D65_X = 0.31271f
    private const val D65_Y = 0.32902f
    private const val D50_X = 0.34567f
    private const val D50_Y = 0.35850f

    // ColorSpaces.SrgbTransferParameters
    private const val GAMMA = 2.4
    private const val A = 1 / 1.055
    private const val B = 0.055 / 1.055
    private const val C = 1 / 12.92
    private const val D = 0.04045

    // Adaptation.Bradford
    private val bradford = floatArrayOf(
        0.8951f, -0.7502f, 0.0389f,
        0.2664f, 1.7135f, -0.0685f,
        -0.1614f, 0.0367f, 1.0296f,
    )

    // ColorSpace.adapt(Illuminant.D50): mul3x3(chromaticAdaptation(...), transform)
    private val transform: FloatArray = mul3x3(
        chromaticAdaptation(bradford, whitePointToXyz(D65_X, D65_Y), whitePointToXyz(D50_X, D50_Y)),
        computeXYZMatrix(primaries, D65_X, D65_Y),
    )
    private val inverseTransform: FloatArray = inverse3x3(transform)

    // Rgb.eotfFunc: response(x.coerceIn(min, max), ...)
    private fun eotf(x: Double): Double {
        val v = x.coerceIn(0.0, 1.0)
        return if (v >= D) (A * v + B).pow(GAMMA) else C * v
    }

    // Rgb.oetfFunc: rcpResponse(x, ...).coerceIn(min, max)
    private fun oetf(x: Double): Double =
        (if (x >= D * C) (x.pow(1.0 / GAMMA) - B) / A else x / C).coerceIn(0.0, 1.0)

    // Rgb.toXy + Rgb.toZ
    fun toXyz(r: Float, g: Float, b: Float): FloatArray {
        val v0 = eotf(r.toDouble()).toFloat()
        val v1 = eotf(g.toDouble()).toFloat()
        val v2 = eotf(b.toDouble()).toFloat()
        return floatArrayOf(
            transform[0] * v0 + transform[3] * v1 + transform[6] * v2,
            transform[1] * v0 + transform[4] * v1 + transform[7] * v2,
            transform[2] * v0 + transform[5] * v1 + transform[8] * v2,
        )
    }

    // Rgb.xyzaToColor, then Color(r, g, b, alpha = 1, Srgb).toArgb()
    fun fromXyzToArgb(x: Float, y: Float, z: Float): Int {
        val m = inverseTransform
        val v0 = oetf((m[0] * x + m[3] * y + m[6] * z).toDouble()).toFloat()
        val v1 = oetf((m[1] * x + m[4] * y + m[7] * z).toDouble()).toFloat()
        val v2 = oetf((m[2] * x + m[5] * y + m[8] * z).toDouble()).toFloat()
        return ((1.0f * 255.0f + 0.5f).toInt() shl 24) or
            ((v0.coerceIn(0.0f, 1.0f) * 255.0f + 0.5f).toInt() shl 16) or
            ((v1.coerceIn(0.0f, 1.0f) * 255.0f + 0.5f).toInt() shl 8) or
            (v2.coerceIn(0.0f, 1.0f) * 255.0f + 0.5f).toInt()
    }

    // WhitePoint.toXyz
    private fun whitePointToXyz(x: Float, y: Float) = floatArrayOf(x / y, 1.0f, (1f - x - y) / y)

    // Rgb.computeXYZMatrix
    private fun computeXYZMatrix(primaries: FloatArray, wx: Float, wy: Float): FloatArray {
        val rx = primaries[0]
        val ry = primaries[1]
        val gx = primaries[2]
        val gy = primaries[3]
        val bx = primaries[4]
        val by = primaries[5]

        val oneRxRy = (1 - rx) / ry
        val oneGxGy = (1 - gx) / gy
        val oneBxBy = (1 - bx) / by
        val oneWxWy = (1 - wx) / wy

        val rxRy = rx / ry
        val gxGy = gx / gy
        val bxBy = bx / by
        val wxWy = wx / wy

        val byNumerator =
            (oneWxWy - oneRxRy) * (gxGy - rxRy) - (wxWy - rxRy) * (oneGxGy - oneRxRy)
        val byDenominator =
            (oneBxBy - oneRxRy) * (gxGy - rxRy) - (bxBy - rxRy) * (oneGxGy - oneRxRy)
        val bY = byNumerator / byDenominator
        val gY = (wxWy - rxRy - bY * (bxBy - rxRy)) / (gxGy - rxRy)
        val rY = 1f - gY - bY

        val rYRy = rY / ry
        val gYGy = gY / gy
        val bYBy = bY / by

        return floatArrayOf(
            rYRy * rx, rY, rYRy * (1f - rx - ry),
            gYGy * gx, gY, gYGy * (1f - gx - gy),
            bYBy * bx, bY, bYBy * (1f - bx - by),
        )
    }

    // ColorSpace.chromaticAdaptation
    private fun chromaticAdaptation(
        matrix: FloatArray,
        srcWhitePoint: FloatArray,
        dstWhitePoint: FloatArray,
    ): FloatArray {
        val srcLMS = mul3x3Float3(matrix, srcWhitePoint)
        val dstLMS = mul3x3Float3(matrix, dstWhitePoint)
        // LMS is a diagonal matrix stored as a float[3]
        val lms = floatArrayOf(dstLMS[0] / srcLMS[0], dstLMS[1] / srcLMS[1], dstLMS[2] / srcLMS[2])
        return mul3x3(inverse3x3(matrix), mul3x3Diag(lms, matrix))
    }

    private fun inverse3x3(m: FloatArray): FloatArray {
        val a = m[0]
        val b = m[3]
        val c = m[6]
        val d = m[1]
        val e = m[4]
        val f = m[7]
        val g = m[2]
        val h = m[5]
        val i = m[8]

        val xA = e * i - f * h
        val xB = f * g - d * i
        val xC = d * h - e * g

        val det = a * xA + b * xB + c * xC

        val inverted = FloatArray(m.size)
        inverted[0] = xA / det
        inverted[1] = xB / det
        inverted[2] = xC / det
        inverted[3] = (c * h - b * i) / det
        inverted[4] = (a * i - c * g) / det
        inverted[5] = (b * g - a * h) / det
        inverted[6] = (b * f - c * e) / det
        inverted[7] = (c * d - a * f) / det
        inverted[8] = (a * e - b * d) / det
        return inverted
    }

    private fun mul3x3(lhs: FloatArray, rhs: FloatArray): FloatArray {
        val r = FloatArray(9)
        r[0] = lhs[0] * rhs[0] + lhs[3] * rhs[1] + lhs[6] * rhs[2]
        r[1] = lhs[1] * rhs[0] + lhs[4] * rhs[1] + lhs[7] * rhs[2]
        r[2] = lhs[2] * rhs[0] + lhs[5] * rhs[1] + lhs[8] * rhs[2]
        r[3] = lhs[0] * rhs[3] + lhs[3] * rhs[4] + lhs[6] * rhs[5]
        r[4] = lhs[1] * rhs[3] + lhs[4] * rhs[4] + lhs[7] * rhs[5]
        r[5] = lhs[2] * rhs[3] + lhs[5] * rhs[4] + lhs[8] * rhs[5]
        r[6] = lhs[0] * rhs[6] + lhs[3] * rhs[7] + lhs[6] * rhs[8]
        r[7] = lhs[1] * rhs[6] + lhs[4] * rhs[7] + lhs[7] * rhs[8]
        r[8] = lhs[2] * rhs[6] + lhs[5] * rhs[7] + lhs[8] * rhs[8]
        return r
    }

    private fun mul3x3Float3(lhs: FloatArray, rhs: FloatArray): FloatArray {
        val r0 = rhs[0]
        val r1 = rhs[1]
        val r2 = rhs[2]
        rhs[0] = lhs[0] * r0 + lhs[3] * r1 + lhs[6] * r2
        rhs[1] = lhs[1] * r0 + lhs[4] * r1 + lhs[7] * r2
        rhs[2] = lhs[2] * r0 + lhs[5] * r1 + lhs[8] * r2
        return rhs
    }

    private fun mul3x3Diag(lhs: FloatArray, rhs: FloatArray): FloatArray = floatArrayOf(
        lhs[0] * rhs[0], lhs[1] * rhs[1], lhs[2] * rhs[2],
        lhs[0] * rhs[3], lhs[1] * rhs[4], lhs[2] * rhs[5],
        lhs[0] * rhs[6], lhs[1] * rhs[7], lhs[2] * rhs[8],
    )
}

/** ColorSpaces.CieLab (colorspace/Lab.kt), D50. */
private object Lab {
    private const val A = 216.0f / 24389.0f
    private const val B = 841.0f / 108.0f
    private const val C = 4.0f / 29.0f
    private const val D = 6.0f / 29.0f

    // Illuminant.D50Xyz
    private val d50Xyz = floatArrayOf(0.964212f, 1.0f, 0.825188f)

    // Lab.xyzaToColor: the L*, a*, b* that Color(..., CieLab) then stores.
    fun fromXyz(x: Float, y: Float, z: Float): FloatArray {
        val x1 = x / d50Xyz[0]
        val y1 = y / d50Xyz[1]
        val z1 = z / d50Xyz[2]

        val fx = if (x1 > A) cbrt(x1) else B * x1 + C
        val fy = if (y1 > A) cbrt(y1) else B * y1 + C
        val fz = if (z1 > A) cbrt(z1) else B * z1 + C

        val l = 116.0f * fy - 16.0f
        val a1 = 500.0f * (fx - fy)
        val b = 200.0f * (fy - fz)

        return floatArrayOf(
            l.coerceIn(0.0f, 100.0f),
            a1.coerceIn(-128.0f, 128.0f),
            b.coerceIn(-128.0f, 128.0f),
        )
    }

    // Lab.toXy + Lab.toZ
    fun toXyz(v0: Float, v1: Float, v2: Float): FloatArray {
        val v00 = v0.coerceIn(0.0f, 100.0f)
        val v10 = v1.coerceIn(-128.0f, 128.0f)
        val v20 = v2.coerceIn(-128.0f, 128.0f)

        val fy = (v00 + 16.0f) / 116.0f
        val fx = fy + (v10 * 0.002f)
        val fz = fy - (v20 * 0.005f)
        val x = if (fx > D) fx * fx * fx else (1.0f / B) * (fx - C)
        val y = if (fy > D) fy * fy * fy else (1.0f / B) * (fy - C)
        val z = if (fz > D) fz * fz * fz else (1.0f / B) * (fz - C)

        return floatArrayOf(x * d50Xyz[0], y * d50Xyz[1], z * d50Xyz[2])
    }
}

// Float16.kt
private const val Fp16SignShift = 15
private const val Fp16SignMask = 0x8000
private const val Fp16ExponentShift = 10
private const val Fp16ExponentMask = 0x1f
private const val Fp16SignificandMask = 0x3ff
private const val Fp16ExponentBias = 15
private const val Fp32SignShift = 31
private const val Fp32ExponentShift = 23
private const val Fp32ExponentMask = 0xff
private const val Fp32SignificandMask = 0x7fffff
private const val Fp32ExponentBias = 127
private const val Fp32QNaNMask = 0x400000
private const val Fp32DenormalMagic = 126 shl 23
private val Fp32DenormalFloat = Float.fromBits(Fp32DenormalMagic)

private fun floatToHalf(f: Float): Short {
    val bits = f.toRawBits()
    val s = bits ushr Fp32SignShift
    var e = bits ushr Fp32ExponentShift and Fp32ExponentMask
    var m = bits and Fp32SignificandMask

    var outE = 0
    var outM = 0

    if (e == 0xff) { // Infinite or NaN
        outE = 0x1f
        outM = if (m != 0) 0x200 else 0
    } else {
        e = e - Fp32ExponentBias + Fp16ExponentBias
        if (e >= 0x1f) { // Overflow
            outE = 0x31
        } else if (e <= 0) { // Underflow
            if (e < -10) {
                // The absolute fp32 value is less than MIN_VALUE, flush to +/-0
            } else {
                // The fp32 value is a normalized float less than MIN_NORMAL,
                // we convert to a denorm fp16
                m = m or 0x800000 shr 1 - e
                if (m and 0x1000 != 0) m += 0x2000
                outM = m shr 13
            }
        } else {
            outE = e
            outM = m shr 13
            if (m and 0x1000 != 0) {
                // Round to nearest "0.5" up
                var out = outE shl Fp16ExponentShift or outM
                out++
                return (out or (s shl Fp16SignShift)).toShort()
            }
        }
    }

    return (s shl Fp16SignShift or (outE shl Fp16ExponentShift) or outM).toShort()
}

private fun halfToFloat(h: Short): Float {
    val bits = h.toInt() and 0xffff
    val s = bits and Fp16SignMask
    val e = bits ushr Fp16ExponentShift and Fp16ExponentMask
    val m = bits and Fp16SignificandMask

    var outE = 0
    var outM = 0

    if (e == 0) { // Denormal or 0
        if (m != 0) {
            // Convert denorm fp16 into normalized fp32
            var o = Float.fromBits(Fp32DenormalMagic + m)
            o -= Fp32DenormalFloat
            return if (s == 0) o else -o
        }
    } else {
        outM = m shl 13
        if (e == 0x1f) { // Infinite or NaN
            outE = 0xff
            if (outM != 0) { // SNaNs are quieted
                outM = outM or Fp32QNaNMask
            }
        } else {
            outE = e - Fp16ExponentBias + Fp32ExponentBias
        }
    }

    val out = s shl 16 or (outE shl Fp32ExponentShift) or outM
    return Float.fromBits(out)
}
