/*
 * The JVM-only calls the vendored Material Color Utilities makes, for Kotlin
 * Multiplatform common code. Results match the JVM's (and Android's), so
 * every target computes the same colours.
 *
 * Translated to Dart from the kit's Kotlin
 * (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/utils/KmpCompat.kt).
 */

import 'kotlin_math.dart';

/// `java.lang.Math.toRadians`: the same constant and operation as OpenJDK.
double toRadians(double angdeg) => angdeg * 0.017453292519943295;

/// `java.lang.Math.toDegrees`: the same constant and operation as OpenJDK.
double toDegrees(double angrad) => angrad * 57.29577951308232;

/// `DecimalFormat("0.0").format(value)` (half-even), for `toString`s only.
String formatOneDecimal(double value) {
  final tenths = kotlinRound(value.abs() * 10.0).toInt();
  final sign = (value < 0.0 && tenths != 0) ? '-' : '';
  return '$sign${tenths ~/ 10}.${tenths.remainder(10)}';
}
