import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        OverflowBoxFit,
        RenderProxyBox,
        RenderStack,
        SemanticsRole,
        StackParentData;
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../theme/m3e_colors.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_radius.dart';
import '../theme/m3e_springs.dart';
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
  /// it also names the bar for assistive tech, with [formattedValue] as its
  /// value.
  final String label;

  /// The bar's height, relative to the chart's largest value: the bar of the
  /// largest finite value reaches the top, however small it is.
  ///
  /// A bar is never drawn lower than 8% of the chart's height, nor lower
  /// than it is wide; when no value is above 0, every bar is that low. A NaN
  /// value draws no bar, and leaves the others as they are.
  final double value;

  /// The value as shown in the readout while the bar is selected, and the
  /// bar's value for assistive tech.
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
/// column, 32dp at most, in a full-height track ([chartHeight] tall) of
/// surfaceContainerHighest at 55%, with its label (`chipLabel`) 6dp under
/// it. The selected bar and its label are primary; the others are primary
/// at 72% with an onSurfaceVariant label. A change of a bar's height
/// animates with the theme's default spatial spring ([M3EMotionScheme]),
/// or jumps under reduced motion; a bar never grows past its track, and a
/// bar shown for the first time does not grow in. Each bar's
/// animation repaints only that bar.
///
/// Each bar's tap area takes half the gap on each side, so a tap between
/// two bars picks the nearer one. Tapping a bar that is not selected plays a
/// selection haptic and calls [onSelected]; its press ripple, onSurface,
/// stays on the bar's column, in 12dp corners.
///
/// A label is drawn whole, on one line, centred on its bar, never wrapped or
/// cut. When the labels do not all fit side by side 4dp apart (the days of a
/// month, or twelve months on a phone), only every few is drawn: every n-th
/// from the first, n the fewest bars the widest label fits across, and
/// always the selected bar's, in place of those beside it that it would
/// touch. Every bar is still named by its label for assistive tech.
///
/// For assistive tech the bars are a single choice, as Compose's single-choice
/// segmented buttons, which the KMP chart follows: a radio group of bars that
/// each say whether they are the checked one, named by their labels, with
/// their formatted values as their values, so that each bar's amount is heard
/// without selecting it. The readout is a live region that says "label,
/// value", announced when the selection changes.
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
    final maxValue = capsuleMaxValue(data);
    final readout = data[safeSelected];
    final widestLabel = _widestLabel(context, typography.chipLabel);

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
                      // What the amount leaves, as the KMP readout's label,
                      // so that a long label wraps and the amount stays
                      // whole.
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(end: 12),
                          child: Text(
                            readout.label,
                            style: typography.supportingLabel.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      // 16sp primary on the card leaves no room for dimmed
                      // cents.
                      M3ECurrencyText(
                        formatted: readout.formattedValue,
                        style: typography.compactMetric,
                        color: cs.primary,
                        dimCents: false,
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
                            formattedValue: data[index].formattedValue,
                            ratio: _ratio(data[index].value, maxValue),
                            index: index,
                            selectedIndex: safeSelected,
                            count: data.length,
                            widestLabel: widestLabel,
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

  /// A bar's height as a share of the track: [value] over [maxValue], from
  /// 8% to all of it. NaN stays NaN, as in Kotlin's `coerceIn`, and draws no
  /// bar.
  static double _ratio(double value, double maxValue) {
    final ratio = value / maxValue;
    return ratio.isNaN ? double.nan : ratio.clamp(0.08, 1.0);
  }

  /// The selected bar still takes taps, and still ripples, but does nothing
  /// else.
  static void _ignoreTap() {}

  /// The widest of the bars' labels as their [Text]s lay them out, whole on
  /// one line, in [style]: KMP measures them with a `TextMeasurer`.
  double _widestLabel(BuildContext context, TextStyle style) {
    // What Text adds to the style it is given.
    var effective = DefaultTextStyle.of(context).style.merge(style);
    if (MediaQuery.boldTextOf(context)) {
      effective = effective.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
      locale: Localizations.maybeLocaleOf(context),
    );
    var widest = 0.0;
    for (final bar in data) {
      painter
        ..text = TextSpan(text: bar.label, style: effective)
        ..layout();
      widest = math.max(widest, painter.width);
    }
    painter.dispose();
    return widest;
  }
}

/// The value the bars are as high as a share of, KMP's `capsuleMaxValue`:
/// the largest finite value in [data] when it is above 0, so that its bar
/// reaches the top however small it is; otherwise 1, so that every bar has
/// its least height. A NaN or infinite value is left out, so that it does
/// not take the other bars with it.
@visibleForTesting
double capsuleMaxValue(List<M3EBarDatum> data) {
  var largest = 0.0;
  for (final bar in data) {
    if (bar.value.isFinite && bar.value > largest) largest = bar.value;
  }
  return largest > 0 ? largest : 1;
}

/// Every how many of its [count] bars the chart shows a label, KMP's
/// `capsuleLabelStep`: 1 when the [widest] label and [spacing] fit in a
/// bar's [slot] (its column and half the gap on each side), otherwise the
/// fewest slots they fit across, at most [count], when only the selected
/// bar's label shows, as it does when the slot has no width.
@visibleForTesting
int capsuleLabelStep(double slot, double widest, double spacing, int count) {
  final most = math.max(count, 1);
  if (slot <= 0) return most;
  return ((widest + spacing) / slot).ceil().clamp(1, most);
}

/// Whether the bar at [index] shows its label when the chart shows one
/// every [step] bars, KMP's `capsuleLabelShown`: the [selected] bar always
/// does; of the others, every [step]-th from the first does, unless it is
/// fewer than [step] bars from the selected one, whose label it would
/// touch.
@visibleForTesting
bool capsuleLabelShown(int index, int selected, int step) =>
    index == selected ||
    (index % step == 0 && (index - selected).abs() >= step);

/// The card's padding, in logical pixels.
const double _padding = 18;

/// KMP's `BarGap`: the space between two bars, in logical pixels.
const double _barGap = 8;

/// KMP's `BarLabelSpacing`: the least space between two labels, in logical
/// pixels; labels that would come nearer are not all painted.
const double _labelSpacing = 4;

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
    required this.formattedValue,
    required this.ratio,
    required this.index,
    required this.selectedIndex,
    required this.count,
    required this.widestLabel,
    required this.chartHeight,
    required this.onTap,
  });

  final String label;

  /// The bar's value for assistive tech, as the KMP bar says it after its
  /// label.
  final String formattedValue;
  final double ratio;

  /// The bar's index, of [count] bars.
  final int index;

  /// The index of the selected bar.
  final int selectedIndex;

  /// How many bars the chart has.
  final int count;

  /// The widest of the chart's labels, which says which labels show.
  final double widestLabel;

  final double chartHeight;
  final VoidCallback onTap;

  bool get selected => index == selectedIndex;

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
    // KMP's animateFloatAsState with the theme's default spatial spring,
    // from where the bar is, at its speed.
    m3eAnimateSpring(
      _ratio,
      target,
      M3EMotionScheme.of(context).defaultSpatial,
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
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          // The column's width, which says how wide the bar's slot is.
          SizedBox(
            width: double.infinity,
            child: _ShownLabel(
              index: widget.index,
              selectedIndex: widget.selectedIndex,
              count: widget.count,
              widestLabel: widget.widestLabel,
              // Whole, on one line, centred on the bar: it may reach past
              // the bar's column, never wraps, as KMP's
              // wrapContentWidth(unbounded = true).
              child: OverflowBox(
                minWidth: 0,
                maxWidth: double.infinity,
                fit: OverflowBoxFit.deferToChild,
                child: Text(
                  widget.label,
                  maxLines: 1,
                  softWrap: false,
                  style: context.m3eTypography.chipLabel.copyWith(
                    color: selected ? cs.primary : cs.onSurfaceVariant,
                  ),
                ),
              ),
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
      value: widget.formattedValue,
      checked: selected,
      selected: apple ? selected : null,
      hint: apple && !selected
          ? WidgetsLocalizations.of(context).radioButtonUnselectedLabel
          : null,
      child: _BarStack(
        // A label wider than the slot is not cut.
        clipBehavior: Clip.none,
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

/// A bar's column under its ink layer. The ink layer covers the slot and is
/// on top, so it takes the taps. The column under it is hit too, so that a
/// tap found by the label (as in tests: `tap(find.text(label))`) reaches the
/// bar without a warning.
class _BarStack extends Stack {
  const _BarStack({super.clipBehavior, super.children});

  @override
  RenderStack createRenderObject(BuildContext context) => _RenderBarStack(
    alignment: alignment,
    textDirection: textDirection ?? Directionality.maybeOf(context),
    fit: fit,
    clipBehavior: clipBehavior,
  );
}

class _RenderBarStack extends RenderStack {
  _RenderBarStack({
    super.alignment,
    super.textDirection,
    super.fit,
    super.clipBehavior,
  });

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    var isHit = false;
    for (var child = lastChild; child != null; child = childBefore(child)) {
      final box = child;
      isHit =
          result.addWithPaintOffset(
            offset: (box.parentData! as StackParentData).offset,
            position: position,
            hitTest: (result, transformed) =>
                box.hitTest(result, position: transformed),
          ) ||
          isHit;
    }
    return isHit;
  }
}

/// A bar's label, painted only where the chart shows it, as KMP's
/// `drawWithContent` on the label: where the labels do not all fit side by
/// side, only every few is painted, and the selected bar's. Its width is
/// the bar's column, from which it works out, as it paints, how wide the
/// bar's slot is. Its label still names its bar for assistive tech.
class _ShownLabel extends SingleChildRenderObjectWidget {
  const _ShownLabel({
    required this.index,
    required this.selectedIndex,
    required this.count,
    required this.widestLabel,
    super.child,
  });

  final int index;
  final int selectedIndex;
  final int count;
  final double widestLabel;

  @override
  _RenderShownLabel createRenderObject(BuildContext context) =>
      _RenderShownLabel(
        index: index,
        selectedIndex: selectedIndex,
        count: count,
        widestLabel: widestLabel,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderShownLabel renderObject,
  ) {
    renderObject
      ..index = index
      ..selectedIndex = selectedIndex
      ..count = count
      ..widestLabel = widestLabel;
  }
}

class _RenderShownLabel extends RenderProxyBox {
  _RenderShownLabel({
    required this._index,
    required this._selectedIndex,
    required this._count,
    required this._widestLabel,
  });

  int get index => _index;
  int _index;
  set index(int value) {
    if (value == _index) return;
    _index = value;
    markNeedsPaint();
  }

  int get selectedIndex => _selectedIndex;
  int _selectedIndex;
  set selectedIndex(int value) {
    if (value == _selectedIndex) return;
    _selectedIndex = value;
    markNeedsPaint();
  }

  int get count => _count;
  int _count;
  set count(int value) {
    if (value == _count) return;
    _count = value;
    markNeedsPaint();
  }

  double get widestLabel => _widestLabel;
  double _widestLabel;
  set widestLabel(double value) {
    if (value == _widestLabel) return;
    _widestLabel = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final step = capsuleLabelStep(
      size.width + _barGap,
      _widestLabel,
      _labelSpacing,
      _count,
    );
    if (capsuleLabelShown(_index, _selectedIndex, step)) {
      super.paint(context, offset);
    }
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

/// How wide a bar is in a [column]: 62% of it, 10 to 32. A bar is never
/// lower than it is wide, so wider ones, on a wide window or where there are
/// few, would all look as high as each other. KMP's `capsuleBarWidth`.
double capsuleBarWidth(double column) =>
    (column * 0.62).clamp(10.0, 32.0).toDouble();

/// KMP's bar drawing: a capsule track the canvas's height, and the bar at
/// the bottom of it, both [capsuleBarWidth] wide, centred.
class _CapsulePainter extends CustomPainter {
  _CapsulePainter({
    required this.ratio,
    required this.hasBar,
    required this.trackColor,
    required this.barColor,
  }) : super(repaint: ratio);

  final Animation<double> ratio;
  final bool hasBar;
  final Color trackColor;
  final Color barColor;

  @override
  void paint(Canvas canvas, Size size) {
    final barWidth = capsuleBarWidth(size.width);
    final left = (size.width - barWidth) / 2;
    final radius = Radius.circular(barWidth / 2);
    canvas.drawRRect(
      RRect.fromLTRBR(left, 0, left + barWidth, size.height, radius),
      Paint()..color = trackColor,
    );
    if (!hasBar) return;
    // The spring may overshoot; the bar stops at the top of its track.
    final barHeight = math.max(
      size.height * math.min(ratio.value, 1.0),
      barWidth,
    );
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
      barColor != oldDelegate.barColor;
}
