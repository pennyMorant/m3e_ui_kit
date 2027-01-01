import 'package:flutter/foundation.dart' show clampDouble;
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_figures.dart';
import '../platform/m3e_haptics.dart';
import '../theme/m3e_colors.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_radius.dart';
import '../theme/m3e_springs.dart';
import '../theme/m3e_typography.dart';

/// A card with a title, Material's [Slider] and its value, which counts to a
/// new value and ticks a haptic at each stop: the KMP kit's
/// `M3EStepSliderCard`.
///
/// A full-width `tintedCardColor` card with the kit's card radius, padded
/// 18dp at the sides and 16dp above and below: [title] (`cardTitle`) and
/// [subtitle] (`supporting`) at the start, the readout ([valueFormatter]'s
/// text, `compactMetric` in `primary`) at the end, and 8dp below them the
/// slider.
///
/// The parameters are [Slider]'s: [divisions] is the number of intervals
/// between [min] and [max], one more than the KMP card's `steps` (the stops
/// between the two ends), or null for a continuous slider. The slider always
/// shows [value]: between [min] and [max], and on a stepped slider at the
/// stop nearest it (the lower, halfway between two), as Compose's slider
/// does; the readout shows the same.
///
/// To assistive tech the slider is named by [title], and says the readout's
/// text as its value, as the KMP card's slider; the title and the readout
/// are not said again.
///
/// As the user moves a stepped slider, a selection haptic plays each time
/// the value reaches another stop; a continuous one plays none, as
/// Material's slider plays none. Stops are told apart by their numbers, not
/// their values, so a value a rounding away from the stop the thumb is at
/// is that stop. The readout counts to a new value with the theme's default
/// effects spring ([M3EMotionScheme]), which never overshoots, through the
/// stops between on a stepped slider; it jumps there under reduced motion.
///
/// The slider's track spans the card's content width and the slider is 48dp
/// high, as Compose's: Flutter's would leave 20dp at each end for a press
/// halo the kit's theme does not draw.
class M3EStepSliderCard extends StatefulWidget {
  /// Creates a step slider card titled [title].
  const M3EStepSliderCard({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    required this.valueFormatter,
    this.subtitle,
  }) : assert(min <= max),
       assert(divisions == null || divisions > 0);

  /// The card's title.
  final String title;

  /// The slider's value. The slider always shows it: between [min] and
  /// [max], at the nearest stop on a stepped slider; a value that is not a
  /// number, at [min].
  final double value;

  /// Called with the new value while the user drags or taps the slider: the
  /// KMP card's `onValueChange`.
  ///
  /// On a stepped slider it gets only stops, each the value the card shows
  /// for it ([max] for the last, though Flutter's slider may round it past
  /// [max]), and only a stop other than the one the slider shows. The card
  /// does not move itself: rebuild it with the new [value].
  final ValueChanged<double> onChanged;

  /// The value at the slider's start. Defaults to 0.
  final double min;

  /// The value at the slider's end. Defaults to 1.
  final double max;

  /// The number of intervals between [min] and [max], as [Slider]'s, or null
  /// (the default) for a continuous slider.
  ///
  /// The KMP card's `steps` is one less: 9 `steps` are 10 [divisions].
  final int? divisions;

  /// The readout's text for a value, which is also the slider's value for
  /// assistive tech, as in the KMP card.
  ///
  /// It only gets values the slider can take, between [min] and [max]: while
  /// the readout counts to a new value, the stops between (on a continuous
  /// slider, any value between), and for assistive tech the slider's value
  /// and the values a step either side.
  final String Function(double value) valueFormatter;

  /// A line under [title]; none when null or blank.
  final String? subtitle;

  @override
  State<M3EStepSliderCard> createState() => _M3EStepSliderCardState();
}

class _M3EStepSliderCardState extends State<M3EStepSliderCard> {
  /// The value the last haptic was for: the caller's, until the user moves
  /// the slider to another stop. Not state: nothing reads it to draw.
  late double _ticker = widget.value;

  @override
  void didUpdateWidget(covariant M3EStepSliderCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // As the KMP card's SideEffect: each new value from the caller.
    _ticker = widget.value;
  }

  /// [value] where the slider shows it: [M3EStepSliderMath.snap] on this
  /// card's range and divisions.
  double _snap(double value) =>
      M3EStepSliderMath.snap(value, widget.min, widget.max, widget.divisions);

  /// The number of the stop nearest [value], or null on a continuous slider:
  /// [M3EStepSliderMath.stopIndex] on this card's range and divisions.
  int? _stopIndex(double value) => M3EStepSliderMath.stopIndex(
    value,
    widget.min,
    widget.max,
    widget.divisions,
  );

  void _handleChanged(double next) {
    final stop = _stopIndex(next);
    // Continuous: the value as it is, and no haptic.
    if (stop == null) {
      widget.onChanged(next);
      return;
    }
    // The stop the thumb is at, a rounding away (Flutter's slider names the
    // last stop min + divisions × (max − min) / divisions): nothing has
    // moved.
    if (stop == _stopIndex(widget.value)) return;
    if (M3EStepSliderMath.reachesAnotherStop(
      _ticker,
      next,
      widget.min,
      widget.max,
      widget.divisions,
    )) {
      _ticker = next;
      M3EHaptics.selectionClick();
    }
    widget.onChanged(
      M3EStepSliderMath.stopValue(
        stop,
        widget.min,
        widget.max,
        widget.divisions!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    final subtitle = widget.subtitle;
    // As Compose's SliderState: the value in range, at the nearest stop.
    final shown = _snap(widget.value);

    return SizedBox(
      width: double.infinity,
      child: Material(
        color: cs.tintedCardColor,
        shape: RoundedRectangleBorder(borderRadius: M3ERadius.cardBorder),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // The slider says the title and the value: they are
                        // not said again here, as in the KMP card.
                        ExcludeSemantics(
                          child: Text(
                            widget.title,
                            style: typography.cardTitle.copyWith(
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                        if (subtitle != null && subtitle.trim().isNotEmpty)
                          Text(
                            subtitle,
                            style: typography.supporting.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  // Counts between the values the thumb shows, with an
                  // effects spring: it never overshoots, so the readout
                  // never passes the value it counts to.
                  M3ESpringTweenBuilder<double>(
                    tween: Tween<double>(end: shown),
                    spring: m3eReducedMotionOf(context)
                        ? null
                        : M3EMotionScheme.of(context).defaultEffects,
                    builder: (context, readout, _) => ExcludeSemantics(
                      child: Text(
                        m3eIsolatedFigure(
                          context,
                          widget.valueFormatter(_snap(readout)),
                        ),
                        style: typography.compactMetric.copyWith(
                          color: cs.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Named by the title, and its value the readout's text, not a
              // percentage of the range, as the KMP card's slider.
              MergeSemantics(
                child: Semantics(
                  label: widget.title,
                  child: Slider(
                    value: shown,
                    min: widget.min,
                    max: widget.max,
                    divisions: widget.divisions,
                    onChanged: _handleChanged,
                    semanticFormatterCallback: (value) =>
                        widget.valueFormatter(_snap(value)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The stops of [M3EStepSliderCard]'s slider, as the KMP kit's
/// `StepSliderMath` numbers them: [M3EStepSliderCard.min], the
/// `divisions - 1` stops between and [M3EStepSliderCard.max], from 0 at the
/// start to `divisions` at the end.
///
/// Stops are told apart by their numbers, not their values: one stop can
/// have two. Flutter's slider names the last of 0 to 0.1 in 3 divisions
/// 0.10000000000000002 (0 + 3 × 0.1 / 3), past the end, where the card
/// shows 0.1; both are stop 3. A stop's value is worked out from its number,
/// so a value on a stop stays there.
abstract final class M3EStepSliderMath {
  /// The number of the stop nearest [value]; halfway between two, the lower,
  /// as Compose's `SliderState` places its thumb. A value outside [min] to
  /// [max] is at the nearer end, one that is not a number at [min].
  ///
  /// Null on a continuous slider ([divisions] null or not positive), or a
  /// range with no stops to number: empty, or one whose span is infinite or
  /// not a number.
  static int? stopIndex(double value, double min, double max, int? divisions) {
    if (divisions == null || divisions <= 0) return null;
    final span = max - min;
    if (!(span > 0) || !span.isFinite) return null;
    final clamped = _clamp(value, min, max);
    // The stop at or below it, and the next; the nearer of the two, as
    // measured between their values.
    final below = ((clamped - min) / span * divisions).floor().clamp(
      0,
      divisions - 1,
    );
    final low = stopValue(below, min, max, divisions);
    final high = stopValue(below + 1, min, max, divisions);
    return (high - clamped).abs() < (clamped - low).abs() ? below + 1 : below;
  }

  /// The value of the stop numbered [index] (see [stopIndex]): [min] for the
  /// first, [max] for the last, and between them the one Flutter's slider
  /// reports for it, `min + index × (max − min) / divisions`.
  static double stopValue(int index, double min, double max, int divisions) {
    if (index <= 0) return min;
    if (index >= divisions) return max;
    return min + index * (max - min) / divisions;
  }

  /// [value] where the slider shows it: on a stepped slider the value of the
  /// nearest stop (see [stopIndex]); on a continuous one, or a range with no
  /// stops, [value] between [min] and [max], or [min] if it is not a number.
  /// The KMP kit's `StepSliderMath.snap`.
  static double snap(double value, double min, double max, int? divisions) {
    final index = stopIndex(value, min, max, divisions);
    if (index == null) return _clamp(value, min, max);
    return stopValue(index, min, max, divisions!);
  }

  /// Whether moving from [from] to [to] lands on another stop: on a stepped
  /// slider, whether the two are nearest different stops; on a continuous
  /// one, never, as Material's slider plays no haptic.
  static bool reachesAnotherStop(
    double from,
    double to,
    double min,
    double max,
    int? divisions,
  ) {
    final stop = stopIndex(from, min, max, divisions);
    return stop != null && stop != stopIndex(to, min, max, divisions);
  }

  /// [value] between [min] and [max]; a value that is not a number, [min].
  static double _clamp(double value, double min, double max) =>
      value.isNaN || !(max >= min) ? min : clampDouble(value, min, max);
}
