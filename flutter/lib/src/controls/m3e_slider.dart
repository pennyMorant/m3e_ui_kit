// Copyright 2020 The Android Open Source Project
// Copyright 2026 pennyMorant
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//
// Ported to Dart, and modified, from androidx material3 1.5.0:
// Slider.kt and SliderTokens.kt.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Material's slider in the forms Flutter's [Slider] doesn't have: vertical,
/// Compose's `VerticalSlider`, and centred, with Compose's
/// `SliderDefaults.CenteredTrack`, whose bar grows from the middle to either
/// side, for a value that goes both ways from a neutral one. Its track can
/// also be any of Material's sizes.
///
/// For a plain horizontal slider, [Slider] in the kit's theme is already
/// Compose's.
class M3ESlider extends StatefulWidget {
  /// Creates a horizontal slider, as wide as its parent.
  const M3ESlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.centered = false,
    this.trackSize = 16,
    this.trackCornerSize,
    this.activeColor,
    this.inactiveColor,
    this.thumbColor,
    this.semanticFormatter,
    this.focusNode,
    this.autofocus = false,
  }) : axis = Axis.horizontal,
       topToBottom = true,
       assert(min <= max),
       assert(divisions == null || divisions > 0);

  /// Creates a vertical slider, as high as its parent. Its [min] is at the
  /// top, or with [topToBottom] false at the bottom, as a volume's is.
  const M3ESlider.vertical({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.topToBottom = true,
    this.centered = false,
    this.trackSize = 16,
    this.trackCornerSize,
    this.activeColor,
    this.inactiveColor,
    this.thumbColor,
    this.semanticFormatter,
    this.focusNode,
    this.autofocus = false,
  }) : axis = Axis.vertical,
       assert(min <= max),
       assert(divisions == null || divisions > 0);

  /// The value, shown between [min] and [max].
  final double value;

  /// Called with the new value as the slider is moved. Null disables it.
  final ValueChanged<double>? onChanged;

  /// Called with the value when a move ends.
  final ValueChanged<double>? onChangeEnd;

  /// The value at the start.
  final double min;

  /// The value at the end.
  final double max;

  /// The number of equal steps between [min] and [max], one more than
  /// Compose's `steps`, or null for any value.
  final int? divisions;

  /// Which way the slider runs.
  final Axis axis;

  /// Whether a vertical slider's [min] is at the top.
  final bool topToBottom;

  /// Whether the bar grows from the middle rather than from the start.
  final bool centered;

  /// How thick the track is. Material's sizes are 16, 24, 40, 56 and 96;
  /// the handle is longer by 12, and 44 at least.
  final double trackSize;

  /// The radius of the track's outer corners. By default half [trackSize].
  final double? trackCornerSize;

  /// The bar. By default [ColorScheme.primary].
  final Color? activeColor;

  /// The rest of the track. By default [ColorScheme.secondaryContainer].
  final Color? inactiveColor;

  /// The handle. By default [ColorScheme.primary].
  final Color? thumbColor;

  /// What a screen reader says for a value. By default how far along it is,
  /// in percent.
  final String Function(double value)? semanticFormatter;

  /// The slider's focus node.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  @override
  State<M3ESlider> createState() => _M3ESliderState();
}

class _M3ESliderState extends State<M3ESlider> {
  bool _focused = false;
  bool _pressed = false;
  bool _dragging = false;

  /// Where the finger went down, and how far along it is, from the start.
  double _down = 0;
  double _along = 0;

  /// The value last reported in this move; the parent may not have rebuilt.
  double? _last;

  @override
  void didUpdateWidget(M3ESlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Its recognizers go, and with them the end of the press or the drag.
    if (!_enabled) _pressed = _dragging = false;
  }

  bool get _enabled => widget.onChanged != null;
  bool get _vertical => widget.axis == Axis.vertical;

  /// Whether the start is at the right or the bottom.
  bool get _reversed => _vertical
      ? !widget.topToBottom
      : Directionality.of(context) == TextDirection.rtl;

  double get _range => widget.max - widget.min;

  double _fractionOf(double value) => _range == 0 || value.isNaN
      ? 0
      : clampDouble((value - widget.min) / _range, 0, 1);

  /// `calculateSnappedValue`.
  double _valueAt(double fraction) {
    var at = clampDouble(fraction, 0, 1);
    final divisions = widget.divisions;
    if (divisions != null) at = (at * divisions).round() / divisions;
    return widget.min + _range * at;
  }

  double _position(Offset local) {
    final size = context.size!;
    final at = _vertical ? local.dy : local.dx;
    return _reversed ? (_vertical ? size.height : size.width) - at : at;
  }

  void _changeTo(double value) {
    if (value == (_last ?? widget.value)) return;
    _last = value;
    widget.onChanged?.call(value);
  }

  void _moveTo(double position) {
    final size = context.size!;
    final length = _vertical ? size.height : size.width;
    final track = length - _SliderPainter.thumbWidth;
    if (track <= 0) return;
    _changeTo(_valueAt((position - _SliderPainter.thumbWidth / 2) / track));
  }

  void _end() {
    widget.onChangeEnd?.call(_last ?? widget.value);
    _last = null;
  }

  void _onDragStart(DragStartDetails details) {
    setState(() => _dragging = true);
    // From where the finger went down, as Compose: the slop is not made up.
    _along = _down;
    _last = null;
    _moveTo(_along);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _along += _reversed ? -details.primaryDelta! : details.primaryDelta!;
    _moveTo(_along);
  }

  void _onDragEnd(DragEndDetails? details) {
    if (!_dragging) return;
    setState(() => _dragging = false);
    _end();
  }

  void _step(double steps) {
    final value = _valueAt(
      _fractionOf(widget.value) + steps / (widget.divisions ?? 100),
    );
    _last = null;
    _changeTo(value);
    _end();
  }

  /// `slideOnKeyEvents`.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!_enabled || event is KeyUpEvent) return KeyEventResult.ignored;
    final count = widget.divisions ?? 100;
    final page = (count ~/ 10).clamp(1, 10).toDouble();
    final forward = _reversed ? -1.0 : 1.0;
    final double steps;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.home:
        steps = -count.toDouble();
      case LogicalKeyboardKey.end:
        steps = count.toDouble();
      case LogicalKeyboardKey.arrowRight when !_vertical:
      case LogicalKeyboardKey.arrowDown when _vertical:
        steps = forward;
      case LogicalKeyboardKey.arrowLeft when !_vertical:
      case LogicalKeyboardKey.arrowUp when _vertical:
        steps = -forward;
      case LogicalKeyboardKey.pageUp:
        steps = _vertical ? -page * forward : page;
      case LogicalKeyboardKey.pageDown:
        steps = _vertical ? page * forward : -page;
      default:
        return KeyEventResult.ignored;
    }
    _step(steps);
    return KeyEventResult.handled;
  }

  String _format(double value) =>
      widget.semanticFormatter?.call(value) ??
      '${(_fractionOf(value) * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final handle = math.max(44.0, widget.trackSize + 12);
    final across = math.max(48.0, handle);
    // SliderDefaults.colors().
    final active = _enabled
        ? widget.activeColor ?? scheme.primary
        : scheme.onSurface.withValues(alpha: 0.38);
    final inactive = _enabled
        ? widget.inactiveColor ?? scheme.secondaryContainer
        : scheme.onSurface.withValues(alpha: 0.12);
    final thumb = _enabled
        ? widget.thumbColor ?? scheme.primary
        : Color.alphaBlend(
            scheme.onSurface.withValues(alpha: 0.38),
            scheme.surface,
          );
    final value = _valueAt(_fractionOf(widget.value));
    // A tenth, or a step, for a screen reader.
    final step = 1 / math.min(widget.divisions ?? 10, 10);
    final more = _valueAt(_fractionOf(value) + step);
    final less = _valueAt(_fractionOf(value) - step);
    final start = _enabled ? _onDragStart : null;
    final update = _enabled ? _onDragUpdate : null;
    final end = _enabled ? _onDragEnd : null;
    void down(DragDownDetails details) =>
        _down = _position(details.localPosition);

    return Semantics(
      container: true,
      slider: true,
      enabled: _enabled,
      focused: _focused,
      value: _format(value),
      increasedValue: _format(more),
      decreasedValue: _format(less),
      onIncrease: _enabled ? () => _report(more) : null,
      onDecrease: _enabled ? () => _report(less) : null,
      child: Focus(
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        canRequestFocus: _enabled,
        onFocusChange: (focused) => setState(() => _focused = focused),
        onKeyEvent: _onKey,
        child: MouseRegion(
          cursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
            onTapCancel: _enabled
                ? () => setState(() => _pressed = false)
                : null,
            onTapUp: _enabled
                ? (details) {
                    setState(() => _pressed = false);
                    _last = null;
                    _moveTo(_position(details.localPosition));
                    _end();
                  }
                : null,
            onHorizontalDragDown: _enabled && !_vertical ? down : null,
            onHorizontalDragStart: _vertical ? null : start,
            onHorizontalDragUpdate: _vertical ? null : update,
            onHorizontalDragEnd: _vertical ? null : end,
            onHorizontalDragCancel: _enabled && !_vertical
                ? () => _onDragEnd(null)
                : null,
            onVerticalDragDown: _enabled && _vertical ? down : null,
            onVerticalDragStart: _vertical ? start : null,
            onVerticalDragUpdate: _vertical ? update : null,
            onVerticalDragEnd: _vertical ? end : null,
            onVerticalDragCancel: _enabled && _vertical
                ? () => _onDragEnd(null)
                : null,
            child: SizedBox(
              width: _vertical ? across : double.infinity,
              height: _vertical ? double.infinity : across,
              child: CustomPaint(
                painter: _SliderPainter(
                  fraction: _fractionOf(value),
                  divisions: widget.divisions,
                  axis: widget.axis,
                  reversed: _reversed,
                  centered: widget.centered,
                  trackSize: widget.trackSize,
                  cornerSize: widget.trackCornerSize ?? widget.trackSize / 2,
                  // The plain horizontal Track keeps its corners whole.
                  shrinkCorners:
                      widget.centered ||
                      _vertical ||
                      widget.trackCornerSize != null,
                  handle: handle,
                  narrow: _enabled && (_focused || _pressed || _dragging),
                  active: active,
                  inactive: inactive,
                  thumb: thumb,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _report(double value) {
    _last = null;
    _changeTo(value);
    _end();
  }
}

/// `SliderDefaults.drawTrack` and the thumb, drawn from left to right and
/// turned to the slider's axis and direction.
class _SliderPainter extends CustomPainter {
  const _SliderPainter({
    required this.fraction,
    required this.divisions,
    required this.axis,
    required this.reversed,
    required this.centered,
    required this.trackSize,
    required this.cornerSize,
    required this.shrinkCorners,
    required this.handle,
    required this.narrow,
    required this.active,
    required this.inactive,
    required this.thumb,
  });

  final double fraction;
  final int? divisions;
  final Axis axis;
  final bool reversed;
  final bool centered;
  final double trackSize;
  final double cornerSize;
  final bool shrinkCorners;
  final double handle;
  final bool narrow;
  final Color active;
  final Color inactive;
  final Color thumb;

  /// `SliderTokens.HandleWidth`.
  static const double thumbWidth = 4;

  /// `SliderTokens.ActiveHandleLeadingSpace`, from the thumb to the track.
  static const double _gap = 6;

  /// `TrackInsideCornerSize`.
  static const double _inside = 2;

  /// The radius of `TickSize` and `TrackStopIndicatorSize`.
  static const double _dot = 2;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (axis == Axis.vertical) {
      // Along the canvas's x is down the slider.
      canvas.transform(
        (Matrix4.zero()
              ..setEntry(0, 1, 1)
              ..setEntry(1, 0, 1)
              ..setEntry(2, 2, 1)
              ..setEntry(3, 3, 1))
            .storage,
      );
    }
    final length = axis == Axis.vertical ? size.height : size.width;
    final across = axis == Axis.vertical ? size.width : size.height;
    if (reversed) {
      canvas
        ..translate(length, 0)
        ..scale(-1, 1);
    }
    // The track runs from half a thumb in, at either end.
    canvas.translate(thumbWidth / 2, across / 2);
    _paint(canvas, length - thumbWidth);
    canvas.restore();
  }

  void _paint(Canvas canvas, double track) {
    if (track <= 0) return;
    final divisions = this.divisions;
    final ticks = divisions != null && divisions > 1;
    final value = ticks && fraction != 0 && fraction != 1
        ? (track - cornerSize * 2) * fraction + cornerSize
        : track * fraction;
    final middle = track / 2;

    // A centred track leaves room for the thumb on the thumb's side alone.
    final startGap = centered
        ? (fraction <= 0.5 ? thumbWidth / 2 : 0) + _gap
        : 0.0;
    final endGap = (!centered || fraction >= 0.5 ? thumbWidth / 2 : 0) + _gap;
    final wholeCorners = !shrinkCorners || ticks;
    final paint = Paint();
    void bar(double from, double to, double first, double last, Color color) {
      canvas.drawRRect(
        RRect.fromLTRBAndCorners(
          from,
          -trackSize / 2,
          to,
          trackSize / 2,
          topLeft: Radius.circular(first),
          bottomLeft: Radius.circular(first),
          topRight: Radius.circular(last),
          bottomRight: Radius.circular(last),
        ),
        paint..color = color,
      );
    }

    void dot(double at, Color color) =>
        canvas.drawCircle(Offset(at, 0), _dot, paint..color = color);

    final low = centered ? math.min(value, middle) : 0.0;
    final high = centered ? math.max(value, middle) : value;
    if (centered && low > startGap + (wholeCorners ? cornerSize : 0)) {
      bar(0, low - startGap, cornerSize, _inside, inactive);
      dot(cornerSize, active);
    }
    if (high < track - endGap - (wholeCorners ? cornerSize : 0)) {
      bar(high + endGap, track, _inside, cornerSize, inactive);
      dot(track - cornerSize, active);
    }
    final activeStart = centered && low < middle ? low + startGap : low;
    final activeEnd = !centered || high > middle ? high - endGap : high;
    final firstCorner = centered ? _inside : cornerSize;
    if (activeEnd - activeStart > (wholeCorners ? firstCorner : 0)) {
      bar(activeStart, activeEnd, firstCorner, _inside, active);
    }

    if (ticks) {
      final afterMiddle = value > middle;
      for (var i = centered ? 1 : 0; i < divisions; i++) {
        final at = cornerSize + (track - cornerSize * 2) * i / divisions;
        if (centered &&
            (at - middle).abs() <= (afterMiddle ? startGap : endGap)) {
          continue;
        }
        final gap = centered && !afterMiddle ? startGap : endGap;
        if ((at - value).abs() <= gap) continue;
        // A tick has the other part of the track's colour.
        dot(at, at >= activeStart && at <= activeEnd ? inactive : active);
      }
    }

    final width = narrow ? thumbWidth / 2 : thumbWidth;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(value, 0), width: width, height: handle),
        Radius.circular(width / 2),
      ),
      paint..color = thumb,
    );
  }

  @override
  bool shouldRepaint(_SliderPainter old) =>
      old.fraction != fraction ||
      old.divisions != divisions ||
      old.axis != axis ||
      old.reversed != reversed ||
      old.centered != centered ||
      old.trackSize != trackSize ||
      old.cornerSize != cornerSize ||
      old.shrinkCorners != shrinkCorners ||
      old.handle != handle ||
      old.narrow != narrow ||
      old.active != active ||
      old.inactive != inactive ||
      old.thumb != thumb;
}
