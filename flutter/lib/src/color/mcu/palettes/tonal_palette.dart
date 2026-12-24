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
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/palettes/TonalPalette.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

// ignore_for_file: constant_identifier_names

import '../hct/hct.dart';
import '../utils/kotlin_math.dart';

/// A convenience class for retrieving colors that are constant in hue and chroma, but vary in tone.
///
/// TonalPalette is intended for use in a single thread due to its stateful caching.
class TonalPalette {
  TonalPalette._(this.hue, this.chroma, this.keyColor);

  /// The hue of the Tonal Palette, in HCT. Ranges from 0 to 360.
  final double hue;

  /// The chroma of the Tonal Palette, in HCT. Ranges from 0 to ~130 (for sRGB gamut).
  final double chroma;

  /// The key color is the first tone, starting from T50, that matches the palette's chroma.
  final Hct keyColor;

  Map<int, int> cache = <int, int>{};

  /// Create an ARGB color with HCT hue and chroma of this Tones instance, and the provided HCT tone.
  ///
  /// @param tone HCT tone, measured from 0 to 100.
  /// @return ARGB representation of a color with that tone.
  int tone(int tone) {
    var color = cache[tone];
    if (color == null) {
      if (tone == 99 && Hct.isYellow(hue)) {
        color = _averageArgb(this.tone(98), this.tone(100));
      } else {
        color = Hct.from(hue, chroma, tone.toDouble()).toInt();
      }
      cache[tone] = color;
    }
    return color;
  }

  /// Given a tone, use hue and chroma of palette to create a color, and return it as HCT.
  Hct getHct(double tone) {
    if (tone == 99.0 && Hct.isYellow(hue)) {
      return Hct.fromInt(this.tone(99));
    }
    return Hct.from(hue, chroma, tone);
  }

  int _averageArgb(int argb1, int argb2) {
    final red1 = (argb1 >>> 16) & 0xff;
    final green1 = (argb1 >>> 8) & 0xff;
    final blue1 = argb1 & 0xff;
    final red2 = (argb2 >>> 16) & 0xff;
    final green2 = (argb2 >>> 8) & 0xff;
    final blue2 = argb2 & 0xff;
    // Kotlin divides by `2f` and rounds the Float; the sum of two channels and
    // its half are exact in both float and double, so the double result is
    // the same.
    final red = kotlinRoundToInt((red1 + red2) / 2.0);
    final green = kotlinRoundToInt((green1 + green2) / 2.0);
    final blue = kotlinRoundToInt((blue1 + blue2) / 2.0);
    return (255 << 24) |
        ((red & 255) << 16) |
        ((green & 255) << 8) |
        (blue & 255);
  }

  /// Create tones using the HCT hue and chroma from a color.
  ///
  /// @param argb ARGB representation of a color
  /// @return Tones matching that color's hue and chroma.
  static TonalPalette fromInt(int argb) {
    return fromHct(Hct.fromInt(argb));
  }

  /// Create tones using a HCT color.
  ///
  /// @param hct HCT representation of a color.
  /// @return Tones matching that color's hue and chroma.
  static TonalPalette fromHct(Hct hct) {
    return TonalPalette._(hct.hue, hct.chroma, hct);
  }

  /// Create tones from a defined HCT hue and chroma.
  ///
  /// @param hue HCT hue
  /// @param chroma HCT chroma
  /// @return Tones matching hue and chroma.
  static TonalPalette fromHueAndChroma(double hue, double chroma) {
    final keyColor = _KeyColor(hue, chroma).create();
    return TonalPalette._(hue, chroma, keyColor);
  }
}

/// Key color is a color that represents the hue and chroma of a tonal palette.
///
/// (A private nested class of TonalPalette in Kotlin.)
class _KeyColor {
  _KeyColor(this._hue, this._requestedChroma);

  final double _hue;
  final double _requestedChroma;

  // Cache that maps tone to max chroma to avoid duplicated HCT calculation.
  final Map<int, double> _chromaCache = <int, double>{};

  /// Creates a key color from a [hue] and a [chroma]. The key color is the first tone, starting
  /// from T50, matching the given hue and chroma.
  ///
  /// @return Key color [Hct]
  Hct create() {
    // Pivot around T50 because T50 has the most chroma available, on
    // average. Thus it is most likely to have a direct answer.
    const pivotTone = 50;
    const toneStepSize = 1;
    // Epsilon to accept values slightly higher than the requested chroma.
    const epsilon = 0.01;

    // Binary search to find the tone that can provide a chroma that is closest
    // to the requested chroma.
    var lowerTone = 0;
    var upperTone = 100;
    while (lowerTone < upperTone) {
      final midTone = (lowerTone + upperTone) ~/ 2;
      final isAscending =
          _maxChroma(midTone) < _maxChroma(midTone + toneStepSize);
      final sufficientChroma =
          _maxChroma(midTone) >= _requestedChroma - epsilon;
      if (sufficientChroma) {
        // Either range [lowerTone, midTone] or [midTone, upperTone] has
        // the answer, so search in the range that is closer the pivot tone.
        if ((lowerTone - pivotTone).toDouble().abs() <
            (upperTone - pivotTone).toDouble().abs()) {
          upperTone = midTone;
        } else {
          if (lowerTone == midTone) {
            return Hct.from(_hue, _requestedChroma, lowerTone.toDouble());
          }
          lowerTone = midTone;
        }
      } else {
        // As there is no sufficient chroma in the midTone, follow the direction to the chroma
        // peak.
        if (isAscending) {
          lowerTone = midTone + toneStepSize;
        } else {
          // Keep midTone for potential chroma peak.
          upperTone = midTone;
        }
      }
    }
    return Hct.from(_hue, _requestedChroma, lowerTone.toDouble());
  }

  // Find the maximum chroma for a given tone
  double _maxChroma(int tone) {
    return _chromaCache.putIfAbsent(
      tone,
      () => Hct.from(_hue, _MAX_CHROMA_VALUE, tone.toDouble()).chroma,
    );
  }

  static const double _MAX_CHROMA_VALUE = 200.0;
}
