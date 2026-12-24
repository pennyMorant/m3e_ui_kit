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
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/hct/ViewingConditions.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

// ignore_for_file: non_constant_identifier_names

import 'dart:math' as math;

import '../utils/color_utils.dart';
import '../utils/kotlin_math.dart';
import '../utils/math_utils.dart';
import 'cam16.dart';

/// In traditional color spaces, a color can be identified solely by the observer's measurement of
/// the color. Color appearance models such as CAM16 also use information about the environment where
/// the color was observed, known as the viewing conditions.
///
/// For example, white under the traditional assumption of a midday sun white point is accurately
/// measured as a slightly chromatic blue by CAM16. (roughly, hue 203, chroma 3, lightness 100)
///
/// This class caches intermediate values of the CAM16 conversion process that depend only on viewing
/// conditions, enabling speed ups.
class ViewingConditions {
  /// Parameters are intermediate values of the CAM16 conversion process. Their names are shorthand for
  /// technical color science terminology, this class would not benefit from documenting them
  /// individually. A brief overview is available in the CAM16 specification, and a complete overview
  /// requires a color science textbook, such as Fairchild's Color Appearance Models.
  ViewingConditions._(
    this.n,
    this.aw,
    this.nbb,
    this.ncb,
    this.c,
    this.nc,
    this.rgbD,
    this.fl,
    this.flRoot,
    this.z,
  );

  final double n;
  final double aw;
  final double nbb;
  final double ncb;
  final double c;
  final double nc;
  final List<double> rgbD;
  final double fl;
  final double flRoot;
  final double z;

  // Data-class equality, as Kotlin generates it: doubles compare as
  // `Double.compare` does (NaN equals NaN, -0.0 differs from 0.0), and the
  // `DoubleArray` compares by identity.
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is ViewingConditions &&
        n.compareTo(other.n) == 0 &&
        aw.compareTo(other.aw) == 0 &&
        nbb.compareTo(other.nbb) == 0 &&
        ncb.compareTo(other.ncb) == 0 &&
        c.compareTo(other.c) == 0 &&
        nc.compareTo(other.nc) == 0 &&
        identical(rgbD, other.rgbD) &&
        fl.compareTo(other.fl) == 0 &&
        flRoot.compareTo(other.flRoot) == 0 &&
        z.compareTo(other.z) == 0;
  }

  @override
  int get hashCode => Object.hash(
    n,
    aw,
    nbb,
    ncb,
    c,
    nc,
    identityHashCode(rgbD),
    fl,
    flRoot,
    z,
  );

  @override
  String toString() {
    return 'ViewingConditions(n=$n, aw=$aw, nbb=$nbb, ncb=$ncb, c=$c, nc=$nc, '
        'rgbD=$rgbD, fl=$fl, flRoot=$flRoot, z=$z)';
  }

  /// sRGB-like viewing conditions.
  static final ViewingConditions DEFAULT = defaultWithBackgroundLstar(50.0);

  /// Create ViewingConditions from a simple, physically relevant, set of parameters.
  ///
  /// @param whitePoint White point, measured in the XYZ color space. default = D65, or sunny day
  ///   afternoon
  /// @param adaptingLuminance The luminance of the adapting field. Informally, how bright it is in
  ///   the room where the color is viewed. Can be calculated from lux by multiplying lux by
  ///   0.0586. default = 11.72, or 200 lux.
  /// @param backgroundLstar The lightness of the area surrounding the color. measured by L* in
  ///   L*a*b*. default = 50.0
  /// @param surround A general description of the lighting surrounding the color. 0 is pitch dark,
  ///   like watching a movie in a theater. 1.0 is a dimly light room, like watching TV at home at
  ///   night. 2.0 means there is no difference between the lighting on the color and around it.
  ///   default = 2.0
  /// @param discountingIlluminant Whether the eye accounts for the tint of the ambient lighting,
  ///   such as knowing an apple is still red in green light. default = false, the eye does not
  ///   perform this process on self-luminous objects like displays.
  static ViewingConditions make(
    List<double> whitePoint,
    double adaptingLuminance,
    double backgroundLstar,
    double surround,
    bool discountingIlluminant,
  ) {
    // A background of pure black is non-physical and leads to infinities that represent the idea
    // that any color viewed in pure black can't be seen.
    backgroundLstar = math.max(0.1, backgroundLstar);
    // Transform white point XYZ to 'cone'/'rgb' responses
    final matrix = Cam16.XYZ_TO_CAM16RGB;
    final xyz = whitePoint;
    final rW =
        xyz[0] * matrix[0][0] + xyz[1] * matrix[0][1] + xyz[2] * matrix[0][2];
    final gW =
        xyz[0] * matrix[1][0] + xyz[1] * matrix[1][1] + xyz[2] * matrix[1][2];
    final bW =
        xyz[0] * matrix[2][0] + xyz[1] * matrix[2][1] + xyz[2] * matrix[2][2];
    final f = 0.8 + surround / 10.0;
    final double c;
    if (f >= 0.9) {
      c = MathUtils.lerp(0.59, 0.69, (f - 0.9) * 10.0);
    } else {
      c = MathUtils.lerp(0.525, 0.59, (f - 0.8) * 10.0);
    }
    double d;
    if (discountingIlluminant) {
      d = 1.0;
    } else {
      d = f * (1.0 - 1.0 / 3.6 * math.exp((-adaptingLuminance - 42.0) / 92.0));
    }
    d = d.clamp(0.0, 1.0);
    final nc = f;
    final rgbD = <double>[
      d * (100.0 / rW) + 1.0 - d,
      d * (100.0 / gW) + 1.0 - d,
      d * (100.0 / bW) + 1.0 - d,
    ];
    final k = 1.0 / (5.0 * adaptingLuminance + 1.0);
    final k4 = k * k * k * k;
    final k4F = 1.0 - k4;
    final fl =
        k4 * adaptingLuminance +
        0.1 * k4F * k4F * kotlinCbrt(5.0 * adaptingLuminance);
    final n = ColorUtils.yFromLstar(backgroundLstar) / whitePoint[1];
    final z = 1.48 + math.sqrt(n);
    final nbb = 0.725 / math.pow(n, 0.2);
    final ncb = nbb;
    final rgbAFactors = <double>[
      math.pow(fl * rgbD[0] * rW / 100.0, 0.42).toDouble(),
      math.pow(fl * rgbD[1] * gW / 100.0, 0.42).toDouble(),
      math.pow(fl * rgbD[2] * bW / 100.0, 0.42).toDouble(),
    ];
    final rgbA = <double>[
      400.0 * rgbAFactors[0] / (rgbAFactors[0] + 27.13),
      400.0 * rgbAFactors[1] / (rgbAFactors[1] + 27.13),
      400.0 * rgbAFactors[2] / (rgbAFactors[2] + 27.13),
    ];
    final aw = (2.0 * rgbA[0] + rgbA[1] + 0.05 * rgbA[2]) * nbb;
    return ViewingConditions._(
      n,
      aw,
      nbb,
      ncb,
      c,
      nc,
      rgbD,
      fl,
      math.pow(fl, 0.25).toDouble(),
      z,
    );
  }

  /// Create sRGB-like viewing conditions with a custom background lstar.
  ///
  /// Default viewing conditions have a lstar of 50, midgray.
  static ViewingConditions defaultWithBackgroundLstar(double lstar) {
    return make(
      ColorUtils.whitePointD65(),
      200.0 / math.pi * ColorUtils.yFromLstar(50.0) / 100.0,
      lstar,
      2.0,
      false,
    );
  }
}
