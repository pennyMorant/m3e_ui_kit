/*
 * Copyright 2025 Google LLC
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
 * Modified for m3e_ui_kit: translated to Dart from the kit's vendored Kotlin
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/hct/Cam16.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

// ignore_for_file: constant_identifier_names

import 'dart:math' as math;

import '../utils/color_utils.dart';
import '../utils/kmp_compat.dart';
import '../utils/kotlin_math.dart';
import '../utils/math_utils.dart';
import 'viewing_conditions.dart';

/// CAM16, a color appearance model. Colors are not just defined by their hex code, but rather, a hex
/// code and viewing conditions.
///
/// CAM16 instances also have coordinates in the CAM16-UCS space, called J*, a*, b*, or jstar, astar,
/// bstar in code. CAM16-UCS is included in the CAM16 specification, and should be used when
/// measuring distances between colors.
///
/// In traditional color spaces, a color can be identified solely by the observer's measurement of
/// the color. Color appearance models such as CAM16 also use information about the environment where
/// the color was observed, known as the viewing conditions.
///
/// For example, white under the traditional assumption of a midday sun white point is accurately
/// measured as a slightly chromatic blue by CAM16. (roughly, hue 203, chroma 3, lightness 100)
class Cam16 {
  const Cam16._(
    this.hue,
    this.chroma,
    this.j,
    this.q,
    this.m,
    this.s,
    this.jstar,
    this.astar,
    this.bstar,
  );

  /// Hue in CAM16
  final double hue;

  /// Chroma in CAM16
  final double chroma;

  /// Lightness in CAM16
  final double j;

  /// Brightness in CAM16.
  ///
  /// Prefer lightness, brightness is an absolute quantity. For example, a sheet of white paper is
  /// much brighter viewed in sunlight than in indoor light, but it is the lightest object under any
  /// lighting.
  final double q;

  /// Colorfulness in CAM16.
  ///
  /// Prefer chroma, colorfulness is an absolute quantity. For example, a yellow toy car is much more
  /// colorful outside than inside, but it has the same chroma in both environments.
  final double m;

  /// Saturation in CAM16.
  ///
  /// Colorfulness in proportion to brightness. Prefer chroma, saturation measures colorfulness
  /// relative to the color's own brightness, where chroma is colorfulness relative to white.
  final double s;

  /// Lightness coordinate in CAM16-UCS
  final double jstar;

  /// a* coordinate in CAM16-UCS
  final double astar;

  /// b* coordinate in CAM16-UCS
  final double bstar;

  // Data-class equality, as Kotlin generates it: doubles compare as
  // `Double.compare` does (NaN equals NaN, -0.0 differs from 0.0).
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is Cam16 &&
        hue.compareTo(other.hue) == 0 &&
        chroma.compareTo(other.chroma) == 0 &&
        j.compareTo(other.j) == 0 &&
        q.compareTo(other.q) == 0 &&
        m.compareTo(other.m) == 0 &&
        s.compareTo(other.s) == 0 &&
        jstar.compareTo(other.jstar) == 0 &&
        astar.compareTo(other.astar) == 0 &&
        bstar.compareTo(other.bstar) == 0;
  }

  @override
  int get hashCode => Object.hash(hue, chroma, j, q, m, s, jstar, astar, bstar);

  @override
  String toString() {
    return 'Cam16(hue=$hue, chroma=$chroma, j=$j, q=$q, m=$m, s=$s, '
        'jstar=$jstar, astar=$astar, bstar=$bstar)';
  }

  /// CAM16 instances also have coordinates in the CAM16-UCS space, called J*, a*, b*, or jstar,
  /// astar, bstar in code. CAM16-UCS is included in the CAM16 specification, and is used to measure
  /// distances between colors.
  double distance(Cam16 other) {
    final dJ = jstar - other.jstar;
    final dA = astar - other.astar;
    final dB = bstar - other.bstar;
    final dEPrime = math.sqrt(dJ * dJ + dA * dA + dB * dB);
    final dE = 1.41 * math.pow(dEPrime, 0.63);
    return dE;
  }

  /// ARGB representation of the color. Assumes the color was viewed in default viewing conditions,
  /// which are near-identical to the default viewing conditions for sRGB.
  int toInt() {
    return viewed(ViewingConditions.DEFAULT);
  }

  /// ARGB representation of the color, in defined viewing conditions.
  ///
  /// @param viewingConditions Information about the environment where the color will be viewed.
  /// @return ARGB representation of color
  int viewed(ViewingConditions viewingConditions) {
    final xyz = xyzInViewingConditions(viewingConditions);
    return ColorUtils.argbFromXyz(xyz[0], xyz[1], xyz[2]);
  }

  List<double> xyzInViewingConditions(
    ViewingConditions viewingConditions, {
    List<double>? returnArray,
  }) {
    final alpha = (chroma == 0.0 || j == 0.0)
        ? 0.0
        : chroma / math.sqrt(j / 100.0);
    final t = math
        .pow(
          alpha / math.pow(1.64 - math.pow(0.29, viewingConditions.n), 0.73),
          1.0 / 0.9,
        )
        .toDouble();
    final hRad = toRadians(hue);
    final eHue = 0.25 * (math.cos(hRad + 2.0) + 3.8);
    final ac =
        viewingConditions.aw *
        math
            .pow(j / 100.0, 1.0 / viewingConditions.c / viewingConditions.z)
            .toDouble();
    final p1 =
        eHue * (50000.0 / 13.0) * viewingConditions.nc * viewingConditions.ncb;
    final p2 = ac / viewingConditions.nbb;
    final hSin = math.sin(hRad);
    final hCos = math.cos(hRad);
    final gamma =
        23.0 *
        (p2 + 0.305) *
        t /
        (23.0 * p1 + 11.0 * t * hCos + 108.0 * t * hSin);
    final a = gamma * hCos;
    final b = gamma * hSin;
    final rA = (460.0 * p2 + 451.0 * a + 288.0 * b) / 1403.0;
    final gA = (460.0 * p2 - 891.0 * a - 261.0 * b) / 1403.0;
    final bA = (460.0 * p2 - 220.0 * a - 6300.0 * b) / 1403.0;
    final rCBase = math.max(0.0, 27.13 * rA.abs() / (400.0 - rA.abs()));
    final rC =
        rA.sign *
        (100.0 / viewingConditions.fl) *
        math.pow(rCBase, 1.0 / 0.42).toDouble();
    final gCBase = math.max(0.0, 27.13 * gA.abs() / (400.0 - gA.abs()));
    final gC =
        gA.sign *
        (100.0 / viewingConditions.fl) *
        math.pow(gCBase, 1.0 / 0.42).toDouble();
    final bCBase = math.max(0.0, 27.13 * bA.abs() / (400.0 - bA.abs()));
    final bC =
        bA.sign *
        (100.0 / viewingConditions.fl) *
        math.pow(bCBase, 1.0 / 0.42).toDouble();
    final rF = rC / viewingConditions.rgbD[0];
    final gF = gC / viewingConditions.rgbD[1];
    final bF = bC / viewingConditions.rgbD[2];
    final matrix = CAM16RGB_TO_XYZ;
    final x = rF * matrix[0][0] + gF * matrix[0][1] + bF * matrix[0][2];
    final y = rF * matrix[1][0] + gF * matrix[1][1] + bF * matrix[1][2];
    final z = rF * matrix[2][0] + gF * matrix[2][1] + bF * matrix[2][2];
    if (returnArray != null) {
      returnArray[0] = x;
      returnArray[1] = y;
      returnArray[2] = z;
      return returnArray;
    } else {
      return <double>[x, y, z];
    }
  }

  // Transforms XYZ color space coordinates to 'cone'/'RGB' responses in CAM16.
  static const List<List<double>> XYZ_TO_CAM16RGB = <List<double>>[
    <double>[0.401288, 0.650173, -0.051461],
    <double>[-0.250268, 1.204414, 0.045854],
    <double>[-0.002079, 0.048952, 0.953127],
  ];

  // Transforms 'cone'/'RGB' responses in CAM16 to XYZ color space coordinates.
  static const List<List<double>> CAM16RGB_TO_XYZ = <List<double>>[
    <double>[1.8620678, -1.0112547, 0.14918678],
    <double>[0.38752654, 0.62144744, -0.00897398],
    <double>[-0.0158415, -0.03412294, 1.0499644],
  ];

  /// Create a CAM16 color from a color, assuming the color was viewed in default viewing
  /// conditions.
  ///
  /// @param argb ARGB representation of a color.
  static Cam16 fromInt(int argb) {
    return fromIntInViewingConditions(argb, ViewingConditions.DEFAULT);
  }

  /// Create a CAM16 color from a color in defined viewing conditions.
  ///
  /// @param argb ARGB representation of a color.
  /// @param viewingConditions Information about the environment where the color was observed.
  // The RGB => XYZ conversion matrix elements are derived scientific constants. While the values
  // may differ at runtime due to floating point imprecision, keeping the values the same, and
  // accurate, across implementations takes precedence.
  static Cam16 fromIntInViewingConditions(
    int argb,
    ViewingConditions viewingConditions,
  ) {
    // Transform ARGB int to XYZ
    final red = (argb & 0x00ff0000) >> 16;
    final green = (argb & 0x0000ff00) >> 8;
    final blue = argb & 0x000000ff;
    final redL = ColorUtils.linearized(red);
    final greenL = ColorUtils.linearized(green);
    final blueL = ColorUtils.linearized(blue);
    final x = 0.41233895 * redL + 0.35762064 * greenL + 0.18051042 * blueL;
    final y = 0.2126 * redL + 0.7152 * greenL + 0.0722 * blueL;
    final z = 0.01932141 * redL + 0.11916382 * greenL + 0.95034478 * blueL;
    return fromXyzInViewingConditions(x, y, z, viewingConditions);
  }

  static Cam16 fromXyzInViewingConditions(
    double x,
    double y,
    double z,
    ViewingConditions viewingConditions,
  ) {
    // Transform XYZ to 'cone'/'rgb' responses
    final matrix = XYZ_TO_CAM16RGB;
    final rT = x * matrix[0][0] + y * matrix[0][1] + z * matrix[0][2];
    final gT = x * matrix[1][0] + y * matrix[1][1] + z * matrix[1][2];
    final bT = x * matrix[2][0] + y * matrix[2][1] + z * matrix[2][2];

    // Discount illuminant
    final rD = viewingConditions.rgbD[0] * rT;
    final gD = viewingConditions.rgbD[1] * gT;
    final bD = viewingConditions.rgbD[2] * bT;

    // Chromatic adaptation
    final rAF = math
        .pow(viewingConditions.fl * rD.abs() / 100.0, 0.42)
        .toDouble();
    final gAF = math
        .pow(viewingConditions.fl * gD.abs() / 100.0, 0.42)
        .toDouble();
    final bAF = math
        .pow(viewingConditions.fl * bD.abs() / 100.0, 0.42)
        .toDouble();
    final rA = rD.sign * 400.0 * rAF / (rAF + 27.13);
    final gA = gD.sign * 400.0 * gAF / (gAF + 27.13);
    final bA = bD.sign * 400.0 * bAF / (bAF + 27.13);

    // redness-greenness
    final a = (11.0 * rA + -12.0 * gA + bA) / 11.0;
    // yellowness-blueness
    final b = (rA + gA - 2.0 * bA) / 9.0;

    // auxiliary components
    final u = (20.0 * rA + 20.0 * gA + 21.0 * bA) / 20.0;
    final p2 = (40.0 * rA + 20.0 * gA + bA) / 20.0;

    // hue
    final atan2 = math.atan2(b, a);
    final atanDegrees = toDegrees(atan2);
    final hue = MathUtils.sanitizeDegreesDouble(atanDegrees);
    final hueRadians = toRadians(hue);

    // achromatic response to color
    final ac = p2 * viewingConditions.nbb;

    // CAM16 lightness and brightness
    final j =
        100.0 *
        math
            .pow(
              ac / viewingConditions.aw,
              viewingConditions.c * viewingConditions.z,
            )
            .toDouble();
    final q =
        4.0 /
        viewingConditions.c *
        math.sqrt(j / 100.0) *
        (viewingConditions.aw + 4.0) *
        viewingConditions.flRoot;

    // CAM16 chroma, colorfulness, and saturation.
    final huePrime = hue < 20.14 ? hue + 360 : hue;
    final eHue = 0.25 * (math.cos(toRadians(huePrime) + 2.0) + 3.8);
    final p1 =
        50000.0 / 13.0 * eHue * viewingConditions.nc * viewingConditions.ncb;
    final t = p1 * kotlinHypot(a, b) / (u + 0.305);
    final alpha =
        math.pow(1.64 - math.pow(0.29, viewingConditions.n), 0.73).toDouble() *
        math.pow(t, 0.9).toDouble();
    // CAM16 chroma, colorfulness, saturation
    final c = alpha * math.sqrt(j / 100.0);
    final m = c * viewingConditions.flRoot;
    final s =
        50.0 *
        math.sqrt(alpha * viewingConditions.c / (viewingConditions.aw + 4.0));

    // CAM16-UCS components
    final jstar = (1.0 + 100.0 * 0.007) * j / (1.0 + 0.007 * j);
    final mstar = 1.0 / 0.0228 * kotlinLn1p(0.0228 * m);
    final astar = mstar * math.cos(hueRadians);
    final bstar = mstar * math.sin(hueRadians);
    return Cam16._(hue, c, j, q, m, s, jstar, astar, bstar);
  }

  /// @param j CAM16 lightness
  /// @param c CAM16 chroma
  /// @param h CAM16 hue
  static Cam16 fromJch(double j, double c, double h) {
    return _fromJchInViewingConditions(j, c, h, ViewingConditions.DEFAULT);
  }

  /// @param j CAM16 lightness
  /// @param c CAM16 chroma
  /// @param h CAM16 hue
  /// @param viewingConditions Information about the environment where the color was observed.
  static Cam16 _fromJchInViewingConditions(
    double j,
    double c,
    double h,
    ViewingConditions viewingConditions,
  ) {
    final q =
        4.0 /
        viewingConditions.c *
        math.sqrt(j / 100.0) *
        (viewingConditions.aw + 4.0) *
        viewingConditions.flRoot;
    final m = c * viewingConditions.flRoot;
    final alpha = c / math.sqrt(j / 100.0);
    final s =
        50.0 *
        math.sqrt(alpha * viewingConditions.c / (viewingConditions.aw + 4.0));
    final hueRadians = toRadians(h);
    final jstar = (1.0 + 100.0 * 0.007) * j / (1.0 + 0.007 * j);
    final mstar = 1.0 / 0.0228 * kotlinLn1p(0.0228 * m);
    final astar = mstar * math.cos(hueRadians);
    final bstar = mstar * math.sin(hueRadians);
    return Cam16._(h, c, j, q, m, s, jstar, astar, bstar);
  }

  /// Create a CAM16 color from CAM16-UCS coordinates.
  ///
  /// @param jstar CAM16-UCS lightness.
  /// @param astar CAM16-UCS a dimension. Like a* in L*a*b*, it is a Cartesian coordinate on the Y
  ///   axis.
  /// @param bstar CAM16-UCS b dimension. Like a* in L*a*b*, it is a Cartesian coordinate on the X
  ///   axis.
  static Cam16 fromUcs(double jstar, double astar, double bstar) {
    return fromUcsInViewingConditions(
      jstar,
      astar,
      bstar,
      ViewingConditions.DEFAULT,
    );
  }

  /// Create a CAM16 color from CAM16-UCS coordinates in defined viewing conditions.
  ///
  /// @param jstar CAM16-UCS lightness.
  /// @param astar CAM16-UCS a dimension. Like a* in L*a*b*, it is a Cartesian coordinate on the Y
  ///   axis.
  /// @param bstar CAM16-UCS b dimension. Like a* in L*a*b*, it is a Cartesian coordinate on the X
  ///   axis.
  /// @param viewingConditions Information about the environment where the color was observed.
  static Cam16 fromUcsInViewingConditions(
    double jstar,
    double astar,
    double bstar,
    ViewingConditions viewingConditions,
  ) {
    final m = kotlinHypot(astar, bstar);
    final m2 = kotlinExpm1(m * 0.0228) / 0.0228;
    final c = m2 / viewingConditions.flRoot;
    var h = math.atan2(bstar, astar) * (180.0 / math.pi);
    if (h < 0.0) {
      h += 360.0;
    }
    final j = jstar / (1.0 - (jstar - 100.0) * 0.007);
    return _fromJchInViewingConditions(j, c, h, viewingConditions);
  }
}
