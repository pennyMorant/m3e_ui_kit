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
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/utils/MathUtils.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

/// Utility methods for mathematical operations.
abstract final class MathUtils {
  /// The linear interpolation function.
  ///
  /// @return start if amount = 0 and stop if amount = 1
  static double lerp(double start, double stop, double amount) {
    return (1.0 - amount) * start + amount * stop;
  }

  /// Sanitizes a degree measure as an integer.
  ///
  /// @return a degree measure between 0 (inclusive) and 360 (exclusive).
  static int sanitizeDegreesInt(int degrees) {
    degrees = degrees.remainder(360);
    if (degrees < 0) {
      degrees += 360;
    }
    return degrees;
  }

  /// Sanitizes a degree measure as a floating-point number.
  ///
  /// @return a degree measure between 0.0 (inclusive) and 360.0 (exclusive).
  static double sanitizeDegreesDouble(double degrees) {
    degrees = degrees.remainder(360.0);
    if (degrees < 0) {
      degrees += 360.0;
    }
    return degrees;
  }

  /// Clamps an integer between two floating-point numbers.
  ///
  /// @return input when min <= input <= max, and either min or max otherwise.
  static double clampDouble(double min, double max, double input) {
    if (input < min) {
      return min;
    } else if (input > max) {
      return max;
    }
    return input;
  }

  /// Sign of direction change needed to travel from one angle to another.
  ///
  /// For angles that are 180 degrees apart from each other, both directions have the same travel
  /// distance, so either direction is shortest. The value 1.0 is returned in this case.
  ///
  /// @param from The angle travel starts from, in degrees.
  /// @param to The angle travel ends at, in degrees.
  /// @return -1 if decreasing from leads to the shortest travel distance, 1 if increasing from leads
  ///   to the shortest travel distance.
  static double rotationDirection(double from, double to) {
    final increasingDifference = sanitizeDegreesDouble(to - from);
    return increasingDifference <= 180.0 ? 1.0 : -1.0;
  }

  /// Distance of two points on a circle, represented using degrees.
  static double differenceDegrees(double a, double b) {
    return 180.0 - ((a - b).abs() - 180.0).abs();
  }

  /// Multiplies a 1x3 row vector with a 3x3 matrix.
  static List<double> matrixMultiply(
    List<double> row,
    List<List<double>> matrix,
  ) {
    final a =
        row[0] * matrix[0][0] + row[1] * matrix[0][1] + row[2] * matrix[0][2];
    final b =
        row[0] * matrix[1][0] + row[1] * matrix[1][1] + row[2] * matrix[1][2];
    final c =
        row[0] * matrix[2][0] + row[1] * matrix[2][1] + row[2] * matrix[2][2];
    return <double>[a, b, c];
  }
}
