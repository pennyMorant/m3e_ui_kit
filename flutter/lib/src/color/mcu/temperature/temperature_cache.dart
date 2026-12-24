/*
 * Copyright 2022 Google LLC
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
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/temperature/TemperatureCache.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

import 'dart:math' as math;

import '../hct/hct.dart';
import '../utils/color_utils.dart';
import '../utils/kmp_compat.dart';
import '../utils/kotlin_math.dart';
import '../utils/math_utils.dart';

/// Design utilities using color temperature theory.
///
/// Analogous colors, complementary color, and cache to efficiently, lazily, generate data for
/// calculations when needed.
class TemperatureCache {
  TemperatureCache(this.input);

  final Hct input;

  Hct? _precomputedComplement;
  List<Hct>? _precomputedHctsByTemp;
  List<Hct>? _precomputedHctsByHue;
  Map<Hct, double>? _precomputedTempsByHct;

  /// A color that complements the input color aesthetically.
  ///
  /// In art, this is usually described as being across the color wheel. History of this shows intent
  /// as a color that is just as cool-warm as the input color is warm-cool.
  Hct get complement {
    if (_precomputedComplement != null) {
      return _precomputedComplement!;
    }
    final coldestHue = _coldest.hue;
    final coldestTemp = _tempsByHct[_coldest]!;
    final warmestHue = _warmest.hue;
    final warmestTemp = _tempsByHct[_warmest]!;
    final range = warmestTemp - coldestTemp;
    final startHueIsColdestToWarmest = _isBetween(
      input.hue,
      coldestHue,
      warmestHue,
    );
    final startHue = startHueIsColdestToWarmest ? warmestHue : coldestHue;
    final endHue = startHueIsColdestToWarmest ? coldestHue : warmestHue;
    const directionOfRotation = 1.0;
    var smallestError = 1000.0;
    var answer = _hctsByHue[kotlinRoundToInt(input.hue)];
    final complementRelativeTemp = 1.0 - getRelativeTemperature(input);
    // Find the color in the other section, closest to the inverse percentile
    // of the input color. This is the complement.
    var hueAddend = 0.0;
    while (hueAddend <= 360.0) {
      final hue = MathUtils.sanitizeDegreesDouble(
        startHue + directionOfRotation * hueAddend,
      );
      if (!_isBetween(hue, startHue, endHue)) {
        hueAddend += 1.0;
        continue;
      }
      final possibleAnswer = _hctsByHue[kotlinRoundToInt(hue)];
      final relativeTemp = (_tempsByHct[possibleAnswer]! - coldestTemp) / range;
      final error = (complementRelativeTemp - relativeTemp).abs();
      if (error < smallestError) {
        smallestError = error;
        answer = possibleAnswer;
      }
      hueAddend += 1.0;
    }
    _precomputedComplement = answer;
    return _precomputedComplement!;
  }

  /// A set of colors with differing hues, equidistant in temperature.
  ///
  /// In art, this is usually described as a set of 5 colors on a color wheel divided into 12
  /// sections. This method allows provision of either of those values.
  ///
  /// Behavior is undefined when count or divisions is 0. When divisions < count, colors repeat.
  ///
  /// Kotlin overloads this as `getAnalogousColors()` (5 colors, 12 divisions) and
  /// `getAnalogousColors(count, divisions)`; Dart has no overloading, so both are this one method
  /// with optional positional parameters defaulting to the no-argument overload's values.
  ///
  /// @param count The number of colors to return, includes the input color.
  /// @param divisions The number of divisions on the color wheel.
  List<Hct> getAnalogousColors([int count = 5, int divisions = 12]) {
    // The starting hue is the hue of the input color.
    final startHue = kotlinRoundToInt(input.hue);
    final startHct = _hctsByHue[startHue];
    var lastTemp = getRelativeTemperature(startHct);
    final List<Hct> allColors = <Hct>[];
    allColors.add(startHct);
    // A Kotlin Float (`0f`): every addition is rounded to 32-bit float.
    var absoluteTotalTempDelta = 0.0;
    for (var i = 0; i <= 359; i++) {
      final hue = MathUtils.sanitizeDegreesInt(startHue + i);
      final hct = _hctsByHue[hue];
      final temp = getRelativeTemperature(hct);
      final tempDelta = (temp - lastTemp).abs();
      lastTemp = temp;
      absoluteTotalTempDelta = kotlinToFloat(
        absoluteTotalTempDelta + kotlinToFloat(tempDelta),
      );
    }
    var hueAddend = 1;
    final tempStep = absoluteTotalTempDelta / divisions.toDouble();
    var totalTempDelta = 0.0;
    lastTemp = getRelativeTemperature(startHct);
    while (allColors.length < divisions) {
      final hue = MathUtils.sanitizeDegreesInt(startHue + hueAddend);
      final hct = _hctsByHue[hue];
      final temp = getRelativeTemperature(hct);
      final tempDelta = (temp - lastTemp).abs();
      totalTempDelta += tempDelta;
      var desiredTotalTempDeltaForIndex = allColors.length * tempStep;
      var indexSatisfied = totalTempDelta >= desiredTotalTempDeltaForIndex;
      var indexAddend = 1;
      // Keep adding this hue to the answers until its temperature is
      // insufficient. This ensures consistent behavior when there aren't
      // `divisions` discrete steps between 0 and 360 in hue with `tempStep`
      // delta in temperature between them.
      //
      // For example, white and black have no analogues: there are no other
      // colors at T100/T0. Therefore, they should just be added to the array
      // as answers.
      while (indexSatisfied && allColors.length < divisions) {
        allColors.add(hct);
        desiredTotalTempDeltaForIndex =
            (allColors.length + indexAddend) * tempStep;
        indexSatisfied = totalTempDelta >= desiredTotalTempDeltaForIndex;
        indexAddend++;
      }
      lastTemp = temp;
      hueAddend++;
      if (hueAddend > 360) {
        while (allColors.length < divisions) {
          allColors.add(hct);
        }
        break;
      }
    }
    final List<Hct> answers = <Hct>[];
    answers.add(input);
    final ccwCount = ((count - 1.0) / 2.0).floorToDouble().toInt();
    for (var i = 1; i < ccwCount + 1; i++) {
      var index = 0 - i;
      while (index < 0) {
        index = allColors.length + index;
      }
      if (index >= allColors.length) {
        index = index.remainder(allColors.length);
      }
      answers.insert(0, allColors[index]);
    }
    final cwCount = count - ccwCount - 1;
    for (var i = 1; i < cwCount + 1; i++) {
      var index = i;
      while (index < 0) {
        index = allColors.length + index;
      }
      if (index >= allColors.length) {
        index = index.remainder(allColors.length);
      }
      answers.add(allColors[index]);
    }
    return answers;
  }

  /// Temperature relative to all colors with the same chroma and tone.
  ///
  /// @param hct HCT to find the relative temperature of.
  /// @return Value on a scale from 0 to 1.
  double getRelativeTemperature(Hct hct) {
    final range = _tempsByHct[_warmest]! - _tempsByHct[_coldest]!;
    final differenceFromColdest = _tempsByHct[hct]! - _tempsByHct[_coldest]!;
    // Handle when there's no difference in temperature between warmest and
    // coldest: for example, at T100, only one color is available, white.
    if (range == 0.0) {
      return 0.5;
    } else {
      return differenceFromColdest / range;
    }
  }

  /// Coldest color with same chroma and tone as input.
  Hct get _coldest => _hctsByTemp[0];

  /// HCTs for all colors with the same chroma/tone as the input.
  ///
  /// Sorted by hue, ex. index 0 is hue 0.
  List<Hct> get _hctsByHue {
    if (_precomputedHctsByHue != null) {
      return _precomputedHctsByHue!;
    }
    final List<Hct> hcts = <Hct>[];
    var hue = 0.0;
    while (hue <= 360.0) {
      final colorAtHue = Hct.from(hue, input.chroma, input.tone);
      hcts.add(colorAtHue);
      hue += 1.0;
    }
    final unmodifiableList = List<Hct>.unmodifiable(hcts);
    _precomputedHctsByHue = unmodifiableList;
    return unmodifiableList;
  }

  /// HCTs for all colors with the same chroma/tone as the input.
  ///
  /// Sorted from coldest first to warmest last.
  List<Hct> get _hctsByTemp {
    if (_precomputedHctsByTemp != null) {
      return _precomputedHctsByTemp!;
    }
    final List<Hct> hcts = List<Hct>.of(_hctsByHue);
    hcts.add(input);
    // Kotlin `sortWith(compareBy { tempsByHct[it]!! })`: a stable sort by
    // `Double.compareTo`, which Dart's `double.compareTo` matches.
    final tempsByHct = _tempsByHct;
    stableSort<Hct>(hcts, (a, b) => tempsByHct[a]!.compareTo(tempsByHct[b]!));
    _precomputedHctsByTemp = hcts;
    return hcts;
  }

  /// Keys of HCTs in getHctsByTemp, values of raw temperature.
  Map<Hct, double> get _tempsByHct {
    if (_precomputedTempsByHct != null) {
      return _precomputedTempsByHct!;
    }
    final List<Hct> allHcts = List<Hct>.of(_hctsByHue);
    allHcts.add(input);
    // Hct has identity equality, in Kotlin and here.
    final Map<Hct, double> temperaturesByHct = <Hct, double>{};
    for (final hct in allHcts) {
      temperaturesByHct[hct] = rawTemperature(hct);
    }
    _precomputedTempsByHct = temperaturesByHct;
    return temperaturesByHct;
  }

  /// Warmest color with same chroma and tone as input.
  Hct get _warmest => _hctsByTemp[_hctsByTemp.length - 1];

  /// Value representing cool-warm factor of a color. Values below 0 are considered cool, above,
  /// warm.
  ///
  /// Color science has researched emotion and harmony, which art uses to select colors. Warm-cool
  /// is the foundation of analogous and complementary colors. See:
  /// - Li-Chen Ou's Chapter 19 in Handbook of Color Psychology (2015).
  /// - Josef Albers' Interaction of Color chapters 19 and 21.
  ///
  /// Implementation of Ou, Woodcock and Wright's algorithm, which uses Lab/LCH color space. Return
  /// value has these properties:
  /// - Values below 0 are cool, above 0 are warm.
  /// - Lower bound: -9.66. Chroma is infinite. Assuming max of Lab chroma 130.
  /// - Upper bound: 8.61. Chroma is infinite. Assuming max of Lab chroma 130.
  static double rawTemperature(Hct color) {
    final lab = ColorUtils.labFromArgb(color.toInt());
    final hue = MathUtils.sanitizeDegreesDouble(
      toDegrees(math.atan2(lab[2], lab[1])),
    );
    final chroma = kotlinHypot(lab[1], lab[2]);
    return -0.5 +
        0.02 *
            math.pow(chroma, 1.07) *
            math.cos(toRadians(MathUtils.sanitizeDegreesDouble(hue - 50.0)));
  }

  /// Determines if an angle is between two other angles, rotating clockwise.
  static bool _isBetween(double angle, double a, double b) {
    if (a < b) {
      return a <= angle && angle <= b;
    } else {
      return a <= angle || angle <= b;
    }
  }
}
