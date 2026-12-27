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
// Tooltip.kt and RichTooltipTokens.kt.

import 'dart:math' as math;
import 'dart:ui' show clampDouble;

import 'package:material_ui/material_ui.dart';

import '../theme/m3e_motion.dart';
import '../theme/m3e_springs.dart';

/// `SpacingBetweenTooltipAndAnchor`.
const double _spacing = 4;

/// Long enough to count as staying.
const Duration _stays = Duration(days: 1);

/// The side of its child an [M3ERichTooltip] shows on when there is room:
/// Compose's `TooltipAnchorPosition`. Otherwise it is on the other side.
enum M3ETooltipPosition {
  /// Over the child.
  above,

  /// Under the child.
  below,

  /// To the left of the child.
  left,

  /// To the right of the child.
  right,

  /// Before the child, in reading order.
  start,

  /// After the child, in reading order.
  end,
}

/// Material's rich tooltip, Compose's `TooltipBox` with a `RichTooltip`: a
/// small card by [child] with a [title], a [text] and an [action], to
/// explain what the child does. For a name alone, use a [Tooltip].
///
/// It shows when [child] is held, or a mouse is over it, and goes after a
/// moment. A [persistent] one stays until a tap elsewhere or the escape key;
/// one with an [action] should be. To show it from the app, with a button
/// say, call [M3ERichTooltipState.show] through a [GlobalKey].
class M3ERichTooltip extends StatefulWidget {
  /// Creates a rich tooltip for [child].
  const M3ERichTooltip({
    super.key,
    this.title,
    required this.text,
    this.action,
    this.persistent = false,
    this.caret = false,
    this.position = M3ETooltipPosition.above,
    this.triggerMode = TooltipTriggerMode.longPress,
    this.maxWidth = 320,
    this.containerColor,
    this.semanticsLabel,
    required this.child,
  });

  /// The heading, usually a [Text]. In `titleSmall`.
  final Widget? title;

  /// The explanation, usually a [Text]. In `bodyMedium`.
  final Widget text;

  /// A [TextButton], say, to learn more. It doesn't close the tooltip: call
  /// [M3ERichTooltipState.hide].
  final Widget? action;

  /// Whether it stays until it is dismissed.
  final bool persistent;

  /// Whether a small triangle points at the child.
  final bool caret;

  /// The side it shows on.
  final M3ETooltipPosition position;

  /// How a touch shows it. [TooltipTriggerMode.manual] leaves it to
  /// [M3ERichTooltipState.show], and to a mouse.
  final TooltipTriggerMode triggerMode;

  /// How wide it can be.
  final double maxWidth;

  /// The card. By default [ColorScheme.surfaceContainer].
  final Color? containerColor;

  /// What a screen reader says for the tooltip on the child, before it is
  /// shown.
  final String? semanticsLabel;

  /// What it explains.
  final Widget child;

  @override
  State<M3ERichTooltip> createState() => M3ERichTooltipState();
}

/// The state of an [M3ERichTooltip], to [show] and [hide] it.
class M3ERichTooltipState extends State<M3ERichTooltip> {
  final GlobalKey<RawTooltipState> _tooltip = GlobalKey<RawTooltipState>();

  /// Where the caret points from, in the card.
  final ValueNotifier<_Caret?> _caret = ValueNotifier(null);

  @override
  void dispose() {
    _caret.dispose();
    super.dispose();
  }

  /// Shows the tooltip until it is dismissed.
  void show() => _tooltip.currentState?.ensureTooltipVisible();

  /// Hides the tooltip, and any other that is open.
  void hide() => RawTooltip.dismissAllToolTips();

  Offset _place(TooltipPositionContext at) {
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final side = switch (widget.position) {
      M3ETooltipPosition.start =>
        ltr ? M3ETooltipPosition.left : M3ETooltipPosition.right,
      M3ETooltipPosition.end =>
        ltr ? M3ETooltipPosition.right : M3ETooltipPosition.left,
      final position => position,
    };
    final anchor = Rect.fromCenter(
      center: at.target,
      width: at.targetSize.width,
      height: at.targetSize.height,
    );
    final size = at.tooltipSize;
    final overlay = at.overlaySize;
    var x = at.target.dx - size.width / 2;
    var y = at.target.dy - size.height / 2;
    switch (side) {
      case M3ETooltipPosition.above:
        y = anchor.top - size.height - _spacing;
        if (y < 0) y = anchor.bottom + _spacing;
      case M3ETooltipPosition.below:
        y = anchor.bottom + _spacing;
        if (y + size.height > overlay.height) {
          y = anchor.top - size.height - _spacing;
        }
      case M3ETooltipPosition.left:
        x = anchor.left - size.width - _spacing;
        if (x < 0) x = anchor.right + _spacing;
      default:
        x = anchor.right + _spacing;
        if (x + size.width > overlay.width) {
          x = anchor.left - size.width - _spacing;
        }
    }
    x = clampDouble(x, 0, math.max(0, overlay.width - size.width));
    y = clampDouble(y, 0, math.max(0, overlay.height - size.height));
    if (widget.caret) {
      final beside =
          side == M3ETooltipPosition.left || side == M3ETooltipPosition.right;
      final caret = beside
          ? _Caret(
              x > anchor.left ? AxisDirection.left : AxisDirection.right,
              at.target.dy - y,
            )
          : _Caret(
              y > anchor.top ? AxisDirection.up : AxisDirection.down,
              at.target.dx - x,
            );
      if (caret != _caret.value) {
        // This is during layout.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _caret.value = caret;
        });
      }
    }
    return Offset(x, y);
  }

  @override
  Widget build(BuildContext context) {
    final motion = M3EMotionScheme.of(context);
    final scale = M3ESpringCurve(motion.fastSpatial);
    final fade = M3ESpringCurve(motion.fastEffects);
    final duration = m3eReducedMotionOf(context)
        ? Duration.zero
        : scale.duration > fade.duration
        ? scale.duration
        : fade.duration;
    return RawTooltip(
      key: _tooltip,
      semanticsTooltip: widget.semanticsLabel,
      triggerMode: widget.triggerMode,
      // BasicTooltipDefaults.TooltipDuration.
      touchDelay: widget.persistent
          ? _stays
          : const Duration(milliseconds: 1500),
      dismissDelay: widget.persistent
          ? _stays
          : const Duration(milliseconds: 100),
      // A tap on the card, on its action, doesn't dismiss it: _card's
      // TapRegion tells the taps apart.
      enableTapToDismiss: false,
      animationStyle: AnimationStyle(
        curve: Curves.linear,
        duration: duration,
        reverseDuration: duration,
      ),
      positionDelegate: _place,
      tooltipBuilder: (context, animation) => TapRegion(
        onTapOutside: (_) => hide(),
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final t = animation.value;
            final leaving = animation.status == AnimationStatus.reverse;
            double at(M3ESpringCurve spring) {
              final curve = spring.within(duration);
              return leaving ? 1 - curve.transform(1 - t) : curve.transform(t);
            }

            return Opacity(
              opacity: clampDouble(
                duration == Duration.zero ? t : at(fade),
                0,
                1,
              ),
              child: Transform.scale(
                scale: 0.8 + 0.2 * (duration == Duration.zero ? t : at(scale)),
                child: child,
              ),
            );
          },
          child: _card(context),
        ),
      ),
      child: widget.child,
    );
  }

  Widget _card(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final texts = theme.textTheme;
    final title = widget.title;
    final action = widget.action;
    final scaler = MediaQuery.textScalerOf(context);
    // paddingFromBaseline: so far from the top to the first baseline, and
    // more when the text's own ascent is taller.
    Widget fromBaseline(double distance, Widget child) => Baseline(
      baseline: math.max(distance, scaler.scale(16)),
      baselineType: TextBaseline.alphabetic,
      child: child,
    );
    final text = DefaultTextStyle(
      style: texts.bodyMedium!.copyWith(color: scheme.onSurfaceVariant),
      child: widget.text,
    );
    return Semantics(
      container: true,
      liveRegion: true,
      child: ValueListenableBuilder<_Caret?>(
        valueListenable: _caret,
        builder: (context, caret, child) => Material(
          color: widget.containerColor ?? scheme.surfaceContainer,
          elevation: 3,
          shape: _TooltipShape(widget.caret ? caret : null),
          child: child,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 40,
            maxWidth: widget.maxWidth,
            minHeight: 24,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  fromBaseline(
                    28,
                    DefaultTextStyle(
                      style: texts.titleSmall!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      child: title,
                    ),
                  ),
                if (title == null && action == null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: text,
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: fromBaseline(24, text),
                  ),
                if (action != null)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 36),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: DefaultTextStyle(
                        style: texts.labelLarge!.copyWith(
                          color: scheme.primary,
                        ),
                        child: action,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A caret on the edge towards [direction], [at] so far along it.
@immutable
class _Caret {
  const _Caret(this.direction, this.at);

  final AxisDirection direction;
  final double at;

  @override
  bool operator ==(Object other) =>
      other is _Caret && other.direction == direction && other.at == at;

  @override
  int get hashCode => Object.hash(direction, at);
}

/// `TooltipCaretShape`: 12dp corners (`CornerMedium`) and a caret of
/// `TooltipDefaults.caretSize`, 16 by 8.
///
/// Compose's caret misses a child near the edge of the window, which the
/// card can't be centred on. This one points at the child.
class _TooltipShape extends OutlinedBorder {
  const _TooltipShape(this.caret);

  final _Caret? caret;

  static const double _corner = 12;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final card = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(_corner)));
    final caret = this.caret;
    if (caret == null) return card;
    // On the straight part of the edge.
    double along(double length) => clampDouble(
      caret.at,
      math.min(_corner + 8, length / 2),
      math.max(length - _corner - 8, length / 2),
    );
    final (base, out) = switch (caret.direction) {
      AxisDirection.up => (
        rect.topLeft + Offset(along(rect.width), 0),
        const Offset(0, -8),
      ),
      AxisDirection.down => (
        rect.bottomLeft + Offset(along(rect.width), 0),
        const Offset(0, 8),
      ),
      AxisDirection.left => (
        rect.topLeft + Offset(0, along(rect.height)),
        const Offset(-8, 0),
      ),
      AxisDirection.right => (
        rect.topRight + Offset(0, along(rect.height)),
        const Offset(8, 0),
      ),
    };
    final half = Offset(out.dy.abs(), out.dx.abs());
    final tip = base + out;
    final triangle = Path()
      ..moveTo(base.dx - half.dx, base.dy - half.dy)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(base.dx + half.dx, base.dy + half.dy)
      ..close();
    return Path.combine(PathOperation.union, card, triangle);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  _TooltipShape copyWith({BorderSide? side}) => this;

  @override
  ShapeBorder scale(double t) => this;

  @override
  bool operator ==(Object other) =>
      other is _TooltipShape && other.caret == caret;

  @override
  int get hashCode => caret.hashCode;
}
