/*
 * Copyright 2023 Google LLC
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
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/dynamiccolor/ToneDeltaPair.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

// ignore_for_file: constant_identifier_names

import 'dynamic_color.dart';

/// Documents a constraint between two DynamicColors, in which their tones must have a certain
/// distance from each other.
///
/// The polarity is an adjective that describes "A", compared to "B". For instance, ToneDeltaPair(A,
/// B, 15, 'darker') states that A's tone should be at least 15 darker than B's.
///
/// Prefer a DynamicColor with a background, this is for special cases when designers want tonal
/// distance, literally contrast, between two colors that don't have a background / foreground
/// relationship or a contrast guarantee.
///
/// [roleA] The first role in a pair.
/// [roleB] The second role in a pair.
/// [delta] Required difference between tones. Absolute value, negative values have undefined
///   behavior.
/// [polarity] The relative relation between tones of roleA and roleB, as described above.
/// [stayTogether] Whether these two roles should stay on the same side of the "awkward zone"
///   (T50-59). This is necessary for certain cases where one role has two backgrounds.
/// [constraint] How to fulfill the tone delta pair constraint.
class ToneDeltaPair {
  ToneDeltaPair(
    this.roleA,
    this.roleB,
    this.delta,
    this.polarity, {
    this.stayTogether = true,
    this.constraint = DeltaConstraint.EXACT,
  });

  final DynamicColor roleA;
  final DynamicColor roleB;
  final double delta;
  final TonePolarity polarity;
  final bool stayTogether;
  final DeltaConstraint constraint;

  /// Kotlin data class `copy`.
  ToneDeltaPair copyWith({
    DynamicColor? roleA,
    DynamicColor? roleB,
    double? delta,
    TonePolarity? polarity,
    bool? stayTogether,
    DeltaConstraint? constraint,
  }) {
    return ToneDeltaPair(
      roleA ?? this.roleA,
      roleB ?? this.roleB,
      delta ?? this.delta,
      polarity ?? this.polarity,
      stayTogether: stayTogether ?? this.stayTogether,
      constraint: constraint ?? this.constraint,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ToneDeltaPair &&
        roleA == other.roleA &&
        roleB == other.roleB &&
        delta == other.delta &&
        polarity == other.polarity &&
        stayTogether == other.stayTogether &&
        constraint == other.constraint;
  }

  @override
  int get hashCode =>
      Object.hash(roleA, roleB, delta, polarity, stayTogether, constraint);

  @override
  String toString() =>
      'ToneDeltaPair(roleA=$roleA, roleB=$roleB, delta=$delta, '
      'polarity=${polarity.name}, stayTogether=$stayTogether, '
      'constraint=${constraint.name})';
}

/// Describes how to fulfill a tone delta pair constraint.
///
/// Determines if the delta is a minimum, maximum, or exact tonal distance that must be maintained.
enum DeltaConstraint {
  // The tone of roleA must be an exact delta away from the tone of roleB.
  EXACT,
  // The tonal distance of roleA and roleB must be at most delta.
  NEARER,
  // The tonal distance of roleA and roleB must be at least delta.
  FARTHER,
}

/// Describes the relationship in lightness between two colors.
///
/// 'relative_darker' and 'relative_lighter' describes the tone adjustment relative to the surface
/// color trend (white in light mode; black in dark mode). For instance, ToneDeltaPair(A, B, 10,
/// 'relative_lighter', 'farther') states that A should be at least 10 lighter than B in light
/// mode, and at least 10 darker than B in dark mode.
enum TonePolarity {
  // The tone of roleA is always darker than the tone of roleB.
  DARKER,
  // The tone of roleA is always lighter than the tone of roleB.
  LIGHTER,
  // The tone of roleA is darker than the tone of roleB in light mode, and lighter than the tone
  // ofroleB in dark mode.
  RELATIVE_DARKER,
  // The tone of roleA is lighter than the tone of roleB in light mode, and darker than the tone
  // ofroleB in dark mode.
  RELATIVE_LIGHTER,
}
