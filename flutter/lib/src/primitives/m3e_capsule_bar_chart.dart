import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show SemanticsRole;
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../theme/m3e_colors.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_radius.dart';
import '../theme/m3e_typography.dart';
import 'm3e_primitives.dart';

/// A bar of an [M3ECapsuleBarChart], as the KMP kit's `M3EBarDatum`.
@immutable
class M3EBarDatum {
  /// Creates a bar named [label], [value] high, that reads [formattedValue].
  const M3EBarDatum({
    required this.label,
    required this.value,
    required this.formattedValue,
  });

  /// The text under the bar, and in the readout while the bar is selected;
  /// it also names the bar for assistive tech.
  final String label;

  /// The bar's height, relative to the chart's largest value.
  ///
  /// A bar is never drawn lower than 8% of the chart's height, nor lower
  /// than it is wide.
  final double value;

  /// The value as shown in the readout while the bar is selected.
  final String formattedValue;

  @override
  bool operator ==(Object other) =>
      other is M3EBarDatum &&
      other.label == label &&
      other.value == value &&
      other.formattedValue == formattedValue;

  @override
  int get hashCode => Object.hash(label, value, formattedValue);

  @override
  String toString() =>
      'M3EBarDatum(label: $label, value: $value, '
      'formattedValue: $formattedValue)';
}

/// Dependency-free capsule bar chart, as the KMP kit's `M3ECapsuleBarChart`:
/// a readout of the selected bar over a row of capsule bars that select on
/// tap.
///
/// A `tintedCardColor` card with the kit's card corners and 18dp of padding,
/// as wide as its parent. On top, the selected bar's label (`supportingLabel`,
/// onSurfaceVariant) and, at the other end, its formatted value
/// (`compactMetric`, primary, cents not dimmed). 14dp below, the bars, side
/// by side, equally wide and 8dp apart, each a capsule 62% as wide as its
/// column in a full-height track ([chartHeight] tall) of
/// surfaceContainerHighest at 55%, with its label (`chipLabel`) 6dp under
/// it. The selected bar and its label are primary; the others are primary
/// at 72% with an onSurfaceVariant label. A change of a bar's height
/// animates over 420ms on Compose's `EaseOutCubic`, or jumps under reduced
/// motion; a bar shown for the first time does not grow in. Each bar's
/// animation repaints only that bar.
///
/// Each bar's tap area takes half the gap on each side, so a tap between
/// two bars picks the nearer one. Tapping a bar that is not selected plays a
/// selection haptic and calls [onSelected]; its press ripple, onSurface,
/// stays on the bar's column, in 12dp corners.
///
/// For assistive tech the bars are a single choice, as Compose's single-choice
/// segmented buttons, which the KMP chart follows: a radio group of bars that
/// each say whether they are the checked one, named by their labels. The
/// readout is a live region that says "label, value", announced when the
/// selection changes.
class M3ECapsuleBarChart extends StatelessWidget {
  /// Creates a chart of [data] with the bar at [selectedIndex] selected.
  const M3ECapsuleBarChart({
    super.key,
    required this.data,
    required this.selectedIndex,
    required this.onSelected,
    this.chartHeight = 132,
  });

  /// The bars, from the start side to the end side. When empty, nothing is
  /// drawn.
  final List<M3EBarDatum> data;

  /// The index of the selected bar, clamped to [data]'s indices.
  final int selectedIndex;

  /// Called with a bar's index when it is tapped and not already selected,
  /// after a selection haptic; KMP's `onSelectIndex`.
  ///
  /// The chart does not change its own selection: rebuild it with the new
  /// [selectedIndex].
  final ValueChanged<int> onSelected;

  /// The height of the bars' tracks, in logical pixels; the card is taller,
  /// with the readout and labels. Defaults to 132.
  final double chartHeight;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();

    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    final safeSelected = selectedIndex.clamp(0, data.length - 1);
    final maxValue = math.max(
      data.map((bar) => bar.value).reduce(math.max),
      0.01,
    );
    final readout = data[safeSelected];

    return Semantics(
      // KMP's Surface: a traversal group whose parts stay nodes of their own.
      container: true,
      explicitChildNodes: true,
      child: Material(
        color: cs.tintedCardColor,
        shape: RoundedRectangleBorder(borderRadius: M3ERadius.cardBorder),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: _padding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _padding),
                // A polite live region, as Compose's DatePicker headline: it
                // says the current label and value, never the value fading
                // out with the old one.
                child: Semantics(
                  container: true,
                  liveRegion: true,
                  label: '${readout.label}, ${readout.formattedValue}',
                  excludeSemantics: true,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        readout.label,
                        style: typography.supportingLabel.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      // What the label leaves, as Compose's Row gives its
                      // second child, so a long value shrinks to fit.
                      Flexible(
                        // 16sp primary on the card leaves no room for dimmed
                        // cents.
                        child: M3ECurrencyText(
                          formatted: readout.formattedValue,
                          style: typography.compactMetric,
                          color: cs.primary,
                          dimCents: false,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // KMP lays the bars' row out one gap wider than the padding
              // leaves and moves it half a gap to the start, so each bar's
              // tap area takes half the gap on each side while the bars sit
              // where Arrangement.spacedBy(gap) would put them. Half a gap
              // less padding on each side does the same.
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: _padding - _barGap / 2,
                ),
                // Compose's selectableGroup(), as Flutter's RadioGroup marks
                // its radios.
                child: Semantics(
                  container: true,
                  role: SemanticsRole.radioGroup,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var index = 0; index < data.length; index++)
                        Expanded(
                          child: _CapsuleBar(
                            label: data[index].label,
                            ratio: _ratio(data[index].value, maxValue),
                            selected: index == safeSelected,
                            chartHeight: chartHeight,
                            onTap: index == safeSelected
                                ? _ignoreTap
                                : () {
                                    M3EHaptics.selectionClick();
                                    onSelected(index);
                                  },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A bar's height as a share of the track: [value] over [maxValue], at
  /// least 8%. NaN stays NaN, as in Kotlin's `coerceIn`, and draws no bar.
  static double _ratio(double value, double maxValue) {
    final ratio = value / maxValue;
    return ratio.isNaN ? double.nan : ratio.clamp(0.08, 1.0);
  }

  /// The selected bar still takes taps, and still ripples, but does nothing
  /// else.
  static void _ignoreTap() {}
}

/// The card's padding, in logical pixels.
const double _padding = 18;

/// KMP's `BarGap`: the space between two bars, in logical pixels.
const double _barGap = 8;

/// The duration of a change of a bar's height, KMP's `tween(420)`.
const Duration _growDuration = Duration(milliseconds: 420);

/// Compose's `StateTokens.PressedStateLayerOpacity`, and its
/// `FocusStateLayerOpacity`: the alpha of the theme ripple on press and of
/// its focus layer.
const double _pressedAlpha = 0.10;

/// Compose's `StateTokens.HoverStateLayerOpacity`.
const double _hoverAlpha = 0.08;

/// One bar's column: its tap area, track, bar and label.
class _CapsuleBar extends StatefulWidget {
  const _CapsuleBar({
    required this.label,
    required this.ratio,
    required this.selected,
    required this.chartHeight,
    required this.onTap,
  });

  final String label;
  final double ratio;
  final bool selected;
  final double chartHeight;
  final VoidCallback onTap;

  @override
  State<_CapsuleBar> createState() => _CapsuleBarState();
}

class _CapsuleBarState extends State<_CapsuleBar>
    with SingleTickerProviderStateMixin {
  // A bar starts at its height and animates only its changes, as KMP's
  // animateFloatAsState. NaN, which draws no bar, is kept out of it.
  late final AnimationController _ratio = AnimationController.unbounded(
    vsync: this,
    value: widget.ratio.isNaN ? 0 : widget.ratio,
  );

  @override
  void didUpdateWidget(covariant _CapsuleBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final target = widget.ratio;
    if (target.isNaN || target == oldWidget.ratio) return;
    if (oldWidget.ratio.isNaN || m3eReducedMotionOf(context)) {
      _ratio.value = target;
      return;
    }
    _ratio.animateTo(
      target,
      duration: _growDuration,
      curve: M3EEasing.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _ratio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selected = widget.selected;
    final apple = switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };
    // The ripple's color: Compose's theme ripple takes the content color,
    // which the card's Surface sets to onSurface.
    final ripple = cs.onSurface;

    final column = Padding(
      padding: const EdgeInsets.symmetric(horizontal: _barGap / 2, vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: widget.chartHeight,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _CapsulePainter(
                  ratio: _ratio,
                  hasBar: !widget.ratio.isNaN,
                  trackColor: cs.surfaceContainerHighest.withValues(
                    alpha: _trackAlpha,
                  ),
                  barColor: selected
                      ? cs.primary
                      : cs.primary.withValues(alpha: _unselectedBarAlpha),
                  minBarWidth: 10,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.label,
            style: context.m3eTypography.chipLabel.copyWith(
              color: selected ? cs.primary : cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );

    // A radio button, reported as Flutter's Radio reports one
    // (raw_radio.dart) and as the kit's selectable pills are: in a mutually
    // exclusive group, checked when selected, and on iOS and macOS also
    // selected, with a "not selected" hint when it is not.
    return Semantics(
      container: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      selected: apple ? selected : null,
      hint: apple && !selected
          ? WidgetsLocalizations.of(context).radioButtonUnselectedLabel
          : null,
      child: Stack(
        children: [
          column,
          // Over the bar and label, as Compose draws its ripple over the
          // content. It covers the whole slot, so a tap in the gap counts,
          // but draws its ink only on the bar's column.
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              child: _ColumnInkResponse(
                onTap: widget.onTap,
                // Compose's plain ripple(), not the theme's InkSparkle.
                splashFactory: InkRipple.splashFactory,
                borderRadius: M3ERadius.controlBorder,
                splashColor: ripple.withValues(alpha: _pressedAlpha),
                highlightColor: Colors.transparent,
                hoverColor: ripple.withValues(alpha: _hoverAlpha),
                focusColor: ripple.withValues(alpha: _pressedAlpha),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// An [InkResponse] that draws its ink only on the bar's column: its slot
/// less half the gap on each side.
class _ColumnInkResponse extends InkResponse {
  const _ColumnInkResponse({
    super.onTap,
    super.splashFactory,
    super.borderRadius,
    super.splashColor,
    super.highlightColor,
    super.hoverColor,
    super.focusColor,
    super.child,
  }) : super(containedInkWell: true, highlightShape: BoxShape.rectangle);

  @override
  RectCallback? getRectCallback(RenderBox referenceBox) {
    return () => Rect.fromLTRB(
      _barGap / 2,
      0,
      math.max(_barGap / 2, referenceBox.size.width - _barGap / 2),
      referenceBox.size.height,
    );
  }
}

/// KMP's `capsuleTrackColor`: surfaceContainerHighest at this alpha, over
/// the card.
const double _trackAlpha = 0.55;

/// KMP's `CapsuleUnselectedBarAlpha`: the alpha of an unselected bar's
/// primary, the lowest that keeps WCAG's 3:1 for graphics against the track
/// across the golden seeds, light and dark.
const double _unselectedBarAlpha = 0.72;

/// KMP's bar drawing: a capsule track the canvas's height, and the bar at
/// the bottom of it, both 62% of the canvas's width (at least
/// [minBarWidth]), centred.
class _CapsulePainter extends CustomPainter {
  _CapsulePainter({
    required this.ratio,
    required this.hasBar,
    required this.trackColor,
    required this.barColor,
    required this.minBarWidth,
  }) : super(repaint: ratio);

  final Animation<double> ratio;
  final bool hasBar;
  final Color trackColor;
  final Color barColor;
  final double minBarWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final barWidth = math.max(size.width * 0.62, minBarWidth);
    final left = (size.width - barWidth) / 2;
    final radius = Radius.circular(barWidth / 2);
    canvas.drawRRect(
      RRect.fromLTRBR(left, 0, left + barWidth, size.height, radius),
      Paint()..color = trackColor,
    );
    if (!hasBar) return;
    final barHeight = math.max(size.height * ratio.value, barWidth);
    canvas.drawRRect(
      RRect.fromLTRBR(
        left,
        size.height - barHeight,
        left + barWidth,
        size.height,
        radius,
      ),
      Paint()..color = barColor,
    );
  }

  @override
  bool shouldRepaint(_CapsulePainter oldDelegate) =>
      ratio != oldDelegate.ratio ||
      hasBar != oldDelegate.hasBar ||
      trackColor != oldDelegate.trackColor ||
      barColor != oldDelegate.barColor ||
      minBarWidth != oldDelegate.minBarWidth;
}
