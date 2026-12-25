import 'package:flutter/foundation.dart' show clampDouble;
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../theme/m3e_colors.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_radius.dart';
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
/// shows [value]; on a stepped slider, at the stop nearest it, as Compose's
/// slider does, and the readout shows that stop too.
///
/// As the user moves a stepped slider, a selection haptic plays each time
/// the value reaches another stop; a continuous one plays none, as
/// Material's slider plays none. The readout counts to a new value over
/// 160ms (through the stops between, on a stepped slider), or jumps there
/// under reduced motion.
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

  /// The slider's value. The slider always shows this one, at the nearest
  /// stop on a stepped slider.
  final double value;

  /// Called with the new value while the user drags or taps the slider: the
  /// KMP card's `onValueChange`.
  ///
  /// On a stepped slider it gets only stops, and only a stop other than the
  /// one the slider shows. The card does not move itself: rebuild it with
  /// the new [value].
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

  /// The readout's text for a value.
  ///
  /// It only gets values the slider can take: while the readout counts to a
  /// new value, the stops between (on a continuous slider, any value
  /// between).
  final String Function(double value) valueFormatter;

  /// A line under [title]; none when null or blank.
  final String? subtitle;

  @override
  State<M3EStepSliderCard> createState() => _M3EStepSliderCardState();
}

class _M3EStepSliderCardState extends State<M3EStepSliderCard> {
  /// The KMP card's `tween(160)`, whose easing is Compose's default
  /// `FastOutSlowInEasing` (Flutter's [Curves.fastOutSlowIn] has the same
  /// control points).
  static const Duration _readoutDuration = Duration(milliseconds: 160);

  /// The value the last haptic was for: the caller's, until the user moves
  /// the slider to another stop. Not state: nothing reads it to draw.
  late double _ticker = widget.value;

  @override
  void didUpdateWidget(covariant M3EStepSliderCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // As the KMP card's SideEffect: each new value from the caller.
    _ticker = widget.value;
  }

  /// [value] moved to the nearest of the slider's stops: [M3EStepSliderCard.min],
  /// [M3EStepSliderCard.max] and the stops between. On a continuous slider,
  /// [value] as it is. The KMP kit's `StepSliderMath.snap`.
  double _snap(double value) {
    final divisions = widget.divisions;
    final span = widget.max - widget.min;
    if (divisions == null || span <= 0) return value;
    final fraction = clampDouble((value - widget.min) / span, 0, 1);
    final stop = (fraction * divisions).round();
    return widget.min + span * stop / divisions;
  }

  void _handleChanged(double next) {
    // A stepped Slider only reports values on its stops.
    if (widget.divisions != null && next != _ticker) {
      _ticker = next;
      M3EHaptics.selectionClick();
    }
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    final subtitle = widget.subtitle;
    // As Compose's SliderState: the value in range, at the nearest stop.
    final shown = _snap(clampDouble(widget.value, widget.min, widget.max));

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
                        Text(
                          widget.title,
                          style: typography.cardTitle.copyWith(
                            color: cs.onSurface,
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
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: widget.value),
                    duration: m3eReducedMotionOf(context)
                        ? Duration.zero
                        : _readoutDuration,
                    curve: Curves.fastOutSlowIn,
                    builder: (context, readout, _) => Text(
                      widget.valueFormatter(_snap(readout)),
                      style: typography.compactMetric.copyWith(
                        color: cs.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Slider(
                value: shown,
                min: widget.min,
                max: widget.max,
                divisions: widget.divisions,
                onChanged: _handleChanged,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
