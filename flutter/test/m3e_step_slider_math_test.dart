// The stops of M3EStepSliderCard's slider, as the KMP kit's StepSliderMath
// (M3EFormControls.kt) and its tests (M3EComponentsBehaviourUiTest.kt):
// numbered from 0 at the start, told apart by their numbers, halfway
// between two the lower, as Compose's SliderState places its thumb.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/src/controls/m3e_step_slider_card.dart';

void main() {
  double snap(double value, double min, double max, int? divisions) =>
      M3EStepSliderMath.snap(value, min, max, divisions);

  test('snap moves a value to the nearest stop', () {
    expect(snap(30, 0, 100, 4), 25);
    expect(snap(40, 0, 100, 4), 50);
    expect(snap(14, 10, 20, 2), 15);
    expect(snap(30, 0, 100, null), 30, reason: 'continuous');
    expect(snap(5, 5, 5, 4), 5, reason: 'an empty range');
  });

  test('snap keeps a value in range', () {
    expect(snap(150, 0, 100, null), 100, reason: 'continuous, above');
    expect(snap(-1, 0, 100, null), 0, reason: 'continuous, below');
    expect(snap(150, 0, 100, 4), 100, reason: 'stepped, above');
    expect(snap(7, 5, 5, 4), 5, reason: 'an empty range');
  });

  test('snap never traps', () {
    expect(snap(double.nan, 0, 100, 4), 0);
    expect(snap(double.nan, 0, 100, null), 0);
    // A span past the largest double has no stops to count, nor do
    // infinite ends: the value, in range.
    expect(snap(3, -double.maxFinite, double.maxFinite, 2), 3);
    expect(snap(3, double.negativeInfinity, double.infinity, 4), 3);
    expect(snap(double.infinity, 0, 100, 4), 100);
    // More stops than a slider can draw.
    expect(snap(50, 0, 100, 1 << 52), 50);
  });
}
