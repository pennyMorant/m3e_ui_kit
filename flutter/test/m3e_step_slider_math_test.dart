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

  test('halfway between two stops, snap goes to the lower', () {
    expect(snap(12.5, 0, 100, 4), 0);
    expect(snap(11.25, 10, 20, 4), 10);
    expect(snap(12.6, 0, 100, 4), 25);
  });

  test('the ends are the range\'s, whatever the step\'s rounding', () {
    for (final (min, max, divisions) in [
      (0.0, 0.1, 3),
      (0.0, 0.7, 3),
      (0.1, 0.7, 3),
      (0.1, 0.9, 7),
      (0.0, 0.1, 6),
    ]) {
      expect(snap(max, min, max, divisions), max, reason: '$min..$max');
      expect(snap(min, min, max, divisions), min, reason: '$min..$max');
    }
  });

  test('a stop\'s value is the one Flutter\'s slider reports for it', () {
    // Slider._lerp: min + i × (max − min) / divisions.
    for (final (min, max, divisions) in [
      (0.0, 100.0, 100),
      (0.1, 0.9, 8),
      (-1.0, 1.0, 6),
    ]) {
      for (var i = 1; i < divisions; i++) {
        final reported = min + i * (max - min) / divisions;
        expect(snap(reported, min, max, divisions), reported);
        expect(M3EStepSliderMath.stopIndex(reported, min, max, divisions), i);
      }
    }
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

  test('stops are told apart by their numbers', () {
    expect(M3EStepSliderMath.stopIndex(30, 0, 100, 10), 3);
    expect(M3EStepSliderMath.stopIndex(30.000000000000004, 0, 100, 10), 3);
    expect(M3EStepSliderMath.stopIndex(-5, 0, 100, 10), 0);
    expect(M3EStepSliderMath.stopIndex(500, 0, 100, 10), 10);
    expect(M3EStepSliderMath.stopIndex(double.nan, 0, 100, 10), 0);
    expect(M3EStepSliderMath.stopIndex(30, 0, 100, null), isNull);
    expect(M3EStepSliderMath.stopIndex(5, 5, 5, 4), isNull);
    expect(M3EStepSliderMath.stopIndex(5, 0, double.nan, 4), isNull);

    bool reaches(double from, double to, int? divisions) =>
        M3EStepSliderMath.reachesAnotherStop(from, to, 0, 100, divisions);
    expect(reaches(30, 30.000000000000004, 10), isFalse);
    expect(reaches(40, 50, 4), isFalse, reason: 'both nearest 50');
    expect(reaches(30, 40, 10), isTrue);
    expect(reaches(30, 40, null), isFalse, reason: 'continuous');
  });
}
