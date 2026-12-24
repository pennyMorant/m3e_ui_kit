/*
 * Kotlin/JVM arithmetic semantics for the Dart translation of the vendored
 * Material Color Utilities. Dart's own operators and dart:math differ from
 * Kotlin on the JVM in rounding, remainders, float precision, sorting
 * stability and in the absence of cbrt/hypot; these helpers reproduce the
 * JVM's results so that the Dart port computes the same colours as the
 * Kotlin code it was translated from
 * (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/).
 *
 * kotlinCbrt and kotlinHypot are ports of fdlibm's s_cbrt.c and e_hypot.c,
 * the algorithms java.lang.StrictMath (and so kotlin.math on the JVM) uses:
 *
 * ====================================================
 * Copyright (C) 1993 by Sun Microsystems, Inc. All rights reserved.
 *
 * Developed at SunSoft, a Sun Microsystems, Inc. business.
 * Permission to use, copy, modify, and distribute this
 * software is freely granted, provided that this notice
 * is preserved.
 * ====================================================
 */

import 'dart:math' as math;
import 'dart:typed_data';

/// Kotlin `Double.roundToInt()` (Java `Math.round`): rounds to the nearest
/// integer, ties toward positive infinity (-2.5 → -2, 0.49999999999999994 →
/// 0). Values beyond the 32-bit `Int` range are clamped to it, as Kotlin does;
/// NaN throws, as Kotlin does.
///
/// `x - x.floorToDouble()` is the exact fractional part of `x`, so the tie
/// test is exact.
int kotlinRoundToInt(double x) {
  if (x.isNaN) {
    throw ArgumentError('Cannot round NaN value.');
  }
  if (x > 2147483647.0) {
    return 2147483647;
  }
  if (x < -2147483648.0) {
    return -2147483648;
  }
  final f = x.floorToDouble();
  return (x - f >= 0.5 ? f + 1 : f).toInt();
}

/// Kotlin `kotlin.math.round(x)` (Java `Math.rint`): rounds to the nearest
/// integer, ties to the even integer, keeping the sign of zero (-0.4 → -0.0).
/// Exact for every double.
double kotlinRound(double x) {
  if (x.isNaN || x.isInfinite) {
    return x;
  }
  final f = x.floorToDouble();
  // Exact: the fractional part of a double is representable.
  final diff = x - f;
  double r;
  if (diff < 0.5) {
    r = f;
  } else if (diff > 0.5) {
    r = f + 1.0;
  } else {
    r = f.remainder(2.0) == 0.0 ? f : f + 1.0;
  }
  return (r == 0.0 && x.isNegative) ? -0.0 : r;
}

final Float32List _float32 = Float32List(1);

/// Kotlin `Double.toFloat()`: rounds to the nearest 32-bit float (ties to
/// even) and returns it as a double.
///
/// Kotlin `Float` arithmetic is emulated by rounding each operand and each
/// result with this function: for +, -, *, / and sqrt, computing in double
/// and rounding once to float gives the correctly rounded float result,
/// because a double has more than 2 * 24 + 2 significand bits.
double kotlinToFloat(double x) {
  _float32[0] = x;
  return _float32[0];
}

/// A stable sort, as Kotlin's `sort`, `sortWith`, `sortedWith` and `sortedBy`
/// are (Dart's `List.sort` is not). Sorts [list] in place; elements that
/// [compare] finds equal keep their relative order.
void stableSort<T>(List<T> list, int Function(T, T) compare) {
  if (list.length < 2) {
    return;
  }
  final List<T> buffer = List<T>.of(list);
  _mergeSort<T>(buffer, list, 0, list.length, compare);
}

/// Sorts `src[lo, hi)` into `dst[lo, hi)`. On entry both lists hold the same
/// elements in that range.
void _mergeSort<T>(
  List<T> src,
  List<T> dst,
  int lo,
  int hi,
  int Function(T, T) compare,
) {
  if (hi - lo < 2) {
    return;
  }
  final mid = lo + ((hi - lo) >> 1);
  _mergeSort<T>(dst, src, lo, mid, compare);
  _mergeSort<T>(dst, src, mid, hi, compare);
  var i = lo;
  var j = mid;
  var k = lo;
  while (i < mid && j < hi) {
    // Take from the right run only when strictly smaller: keeps stability.
    if (compare(src[j], src[i]) < 0) {
      dst[k++] = src[j++];
    } else {
      dst[k++] = src[i++];
    }
  }
  while (i < mid) {
    dst[k++] = src[i++];
  }
  while (j < hi) {
    dst[k++] = src[j++];
  }
}

// IEEE 754 word access, as fdlibm's __HI/__LO.

final ByteData _words = ByteData(8);

/// The high 32 bits of [x], as a signed int (fdlibm `__HI(x)`).
int _hi(double x) {
  _words.setFloat64(0, x);
  return _words.getInt32(0);
}

/// The low 32 bits of [x], as an unsigned int (fdlibm `__LO(x)`).
int _lo(double x) {
  _words.setFloat64(0, x);
  return _words.getUint32(4);
}

/// [x] with its high 32 bits replaced by [hi] (fdlibm `__HI(x) = hi`).
double _withHi(double x, int hi) {
  _words.setFloat64(0, x);
  _words.setInt32(0, hi);
  return _words.getFloat64(0);
}

/// [x] with its low 32 bits replaced by [lo] (fdlibm `__LO(x) = lo`).
double _withLo(double x, int lo) {
  _words.setFloat64(0, x);
  _words.setUint32(4, lo);
  return _words.getFloat64(0);
}

/// A double from its high and low 32-bit words.
double _fromWords(int hi, int lo) {
  _words.setUint32(0, hi);
  _words.setUint32(4, lo);
  return _words.getFloat64(0);
}

// s_cbrt.c constants.
const int _cbrtB1 = 715094163; // B1 = (682-0.03306235651)*2**20
const int _cbrtB2 = 696219795; // B2 = (664-0.03306235651)*2**20
final double _cbrtC = _fromWords(0x3FE15F15, 0xF15F15F1); // 19/35
final double _cbrtD = _fromWords(0xBFE691DE, 0x2532C834); // -864/1225
final double _cbrtE = _fromWords(0x3FF6A0EA, 0x0EA0EA0F); // 99/70
final double _cbrtF = _fromWords(0x3FF9B6DB, 0x6DB6DB6E); // 45/28
final double _cbrtG = _fromWords(0x3FD6DB6D, 0xB6DB6DB7); // 5/14

/// Kotlin `kotlin.math.cbrt` on the JVM (`StrictMath.cbrt`), bit for bit:
/// a port of fdlibm's s_cbrt.c. Error less than 0.667 ulps.
double kotlinCbrt(double x) {
  // cbrt(NaN), cbrt(+-INF) and cbrt(+-0) are x itself.
  if (x == 0.0 || !x.isFinite) {
    return x;
  }
  final sign = x < 0.0 ? -1.0 : 1.0;
  x = x.abs(); // x <- |x|

  // Rough cbrt to 5 bits.
  var t = 0.0;
  if (x < 2.2250738585072014e-308) {
    // Subnormal number.
    t = _fromWords(0x43500000, 0); // t = 2**54
    t *= x;
    t = _withHi(t, _hi(t) ~/ 3 + _cbrtB2);
  } else {
    final hx = _hi(x);
    t = _withHi(t, hx ~/ 3 + _cbrtB1);
  }

  // New cbrt to 23 bits, may be implemented in single precision.
  var r = t * t / x;
  var s = _cbrtC + r * t;
  t *= _cbrtG + _cbrtF / (s + _cbrtE + _cbrtD / s);

  // Chopped to 20 bits and make it larger than cbrt(x).
  t = _withLo(t, 0);
  t = _withHi(t, _hi(t) + 0x00000001);

  // One step newton iteration to 53 bits with error less than 0.667 ulps.
  s = t * t; // t*t is exact
  r = x / s;
  final w = t + t;
  r = (r - t) / (w + r); // r-s is exact
  t = t + t * r;

  // Restore the sign.
  return sign * t;
}

/// Kotlin `kotlin.math.hypot` on the JVM (`Math.hypot`, which is
/// `StrictMath.hypot`), bit for bit: a port of fdlibm's e_hypot.c. Error less
/// than 1 ulp.
///
/// The operands are ordered by value, as the JVM's version of the algorithm
/// does (fdlibm compares only their high words; the two differ only when the
/// high words are equal).
double kotlinHypot(double x, double y) {
  var a = x.abs();
  var b = y.abs();

  if (!a.isFinite || !b.isFinite) {
    if (a == double.infinity || b == double.infinity) {
      return double.infinity;
    }
    return a + b; // NaN
  }

  if (b > a) {
    final tmp = a;
    a = b;
    b = tmp;
  }

  var ha = _hi(a); // high word of a
  var hb = _hi(b); // high word of b
  if ((ha - hb) > 0x3c00000) {
    return a + b; // a/b > 2**60
  }
  var k = 0;
  if (ha > 0x5f300000) {
    // a > 2**500: scale a and b by 2**-600.
    ha -= 0x25800000;
    hb -= 0x25800000;
    k += 600;
    a = _withHi(a, ha);
    b = _withHi(b, hb);
  }
  double t1;
  double t2;
  if (hb < 0x20b00000) {
    // b < 2**-500
    if (hb <= 0x000fffff) {
      // Subnormal b or 0.
      if ((hb | _lo(b)) == 0) {
        return a;
      }
      t1 = _fromWords(0x7fd00000, 0); // t1 = 2^1022
      b *= t1;
      a *= t1;
      k -= 1022;
    } else {
      // Scale a and b by 2^600.
      ha += 0x25800000; // a *= 2^600
      hb += 0x25800000; // b *= 2^600
      k -= 600;
      a = _withHi(a, ha);
      b = _withHi(b, hb);
    }
  }
  // Medium size a and b.
  var w = a - b;
  if (w > b) {
    t1 = _fromWords(ha, 0);
    t2 = a - t1;
    w = math.sqrt(t1 * t1 - (b * (-b) - t2 * (a + t1)));
  } else {
    a = a + a;
    final y1 = _fromWords(hb, 0);
    final y2 = b - y1;
    t1 = _fromWords(ha + 0x00100000, 0);
    t2 = a - t1;
    w = math.sqrt(t1 * y1 - (w * (-w) - (t1 * y2 + t2 * b)));
  }
  if (k != 0) {
    t1 = _withHi(1.0, _hi(1.0) + (k << 20)); // t1 = 2^k
    return t1 * w;
  }
  return w;
}

/// Kotlin `kotlin.math.expm1`: e^x - 1, accurate for x near zero.
///
/// Not bit-exact with the JVM (which uses fdlibm's s_expm1.c); it uses Kahan's
/// formulation on top of `math.exp` and `math.log`, accurate to a few ulps.
/// That is fine here: in the color utilities it only feeds the CAM16-UCS
/// conversions (`Cam16.fromUcs*`), which no generated color depends on.
double kotlinExpm1(double x) {
  final u = math.exp(x);
  if (u == 1.0) {
    return x;
  }
  if (u.isInfinite) {
    return u;
  }
  final um1 = u - 1.0;
  if (um1 == -1.0) {
    return -1.0;
  }
  return um1 * x / math.log(u);
}

/// Kotlin `kotlin.math.ln1p`: ln(1 + x), accurate for x near zero.
///
/// Not bit-exact with the JVM (which uses fdlibm's s_log1p.c); it uses Kahan's
/// formulation on top of `math.log`, accurate to a few ulps. That is fine
/// here: in the color utilities it only feeds the CAM16-UCS coordinates
/// `Cam16.astar` and `Cam16.bstar` (used by `Cam16.distance`), which no
/// generated color depends on.
double kotlinLn1p(double x) {
  final u = 1.0 + x;
  if (u == 1.0) {
    return x;
  }
  if (u.isInfinite) {
    return u;
  }
  return math.log(u) * x / (u - 1.0);
}
