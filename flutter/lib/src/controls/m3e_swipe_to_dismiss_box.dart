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
// SwipeToDismissBox.kt, and the settling of foundation's
// AnchoredDraggable.kt.

import 'dart:async';
import 'dart:ui' show clampDouble;

import 'package:material_ui/material_ui.dart';

import '../theme/m3e_motion.dart';

/// Where an [M3ESwipeToDismissBox]'s content is, or is going: Compose's
/// `SwipeToDismissBoxValue`.
enum M3ESwipeToDismissValue {
  /// Swiped away towards the end edge: to the right, left to right.
  startToEnd,

  /// Swiped away towards the start edge.
  endToStart,

  /// In place.
  settled,
}

/// Builds what shows behind the content of an [M3ESwipeToDismissBox] as it
/// moves.
///
/// [direction] is the way it has been swiped. [target] is where it would
/// settle if let go slowly now: [M3ESwipeToDismissValue.settled] until it
/// has moved far enough, and then [direction]; an icon or colour can change
/// with it.
typedef M3ESwipeBackgroundBuilder = Widget Function(
  BuildContext context,
  M3ESwipeToDismissValue direction,
  M3ESwipeToDismissValue target,
);

/// Content that is swiped sideways to dismiss it or to act on it, Compose's
/// `SwipeToDismissBox`: a list item to delete or archive.
///
/// Let go past [threshold], or flung, it slides out and [onDismiss] is
/// called; otherwise it slides back. What happens next is the app's to say:
/// take the item out of the list, or bring it back with
/// [M3ESwipeToDismissBoxState.reset], through a [GlobalKey], when the swipe
/// only did something to it.
///
/// Give each box of a list a [key] of its item's own, so that the next item
/// doesn't take over a dismissed one's state.
///
/// A swipe is no use to someone on a screen reader or a keyboard: offer the
/// same action another way too, such as from a menu.
class M3ESwipeToDismissBox extends StatefulWidget {
  /// Creates a box around [child].
  const M3ESwipeToDismissBox({
    super.key,
    required this.onDismiss,
    required this.backgroundBuilder,
    this.enableStartToEnd = true,
    this.enableEndToStart = true,
    this.enabled = true,
    this.threshold = 56,
    this.collapse = false,
    required this.child,
  });

  /// Called once the content has slid out, with the way it went.
  final ValueChanged<M3ESwipeToDismissValue> onDismiss;

  /// Builds what is behind the content, at the content's size.
  final M3ESwipeBackgroundBuilder backgroundBuilder;

  /// Whether it can be swiped towards the end edge.
  final bool enableStartToEnd;

  /// Whether it can be swiped towards the start edge.
  final bool enableEndToStart;

  /// Whether it can be swiped at all.
  final bool enabled;

  /// How far it has to be swiped to go when let go slowly.
  final double threshold;

  /// Whether the box closes up, once the content has slid out, before
  /// [onDismiss] is called, so that the rest of the list doesn't jump.
  ///
  /// Compose leaves that to `LazyColumn`'s `animateItem`.
  final bool collapse;

  /// The content.
  final Widget child;

  @override
  State<M3ESwipeToDismissBox> createState() => M3ESwipeToDismissBoxState();
}

/// The state of an [M3ESwipeToDismissBox], to [reset] or [dismiss] it.
class M3ESwipeToDismissBoxState extends State<M3ESwipeToDismissBox>
    with TickerProviderStateMixin {
  /// `AnchoredDraggableDefaults.SnapAnimationSpec`, a default `tween()`.
  static const Duration _duration = Duration(milliseconds: 300);

  /// `DismissVelocityThreshold`, a second.
  static const double _flingVelocity = 125;

  /// The content's offset towards the end edge, in widths of the box.
  late final AnimationController _offset = AnimationController.unbounded(
    vsync: this,
  );

  /// The box's height, as a share of the content's.
  late final AnimationController _height = AnimationController(
    vsync: this,
    duration: _duration,
    value: 1,
  );

  M3ESwipeToDismissValue _value = M3ESwipeToDismissValue.settled;

  /// Where the content rests: it changes when a slide ends.
  M3ESwipeToDismissValue get value => _value;

  @override
  void dispose() {
    _offset.dispose();
    _height.dispose();
    super.dispose();
  }

  /// Brings the content back. It can be swiped again once it is.
  Future<void> reset() async {
    if (_reducedMotion) {
      _height.value = 1;
    } else if (_height.value < 1) {
      unawaited(_height.forward());
    }
    await _slideTo(M3ESwipeToDismissValue.settled);
  }

  /// Slides the content out towards [direction], as a swipe does, and calls
  /// [M3ESwipeToDismissBox.onDismiss].
  Future<void> dismiss(M3ESwipeToDismissValue direction) =>
      direction == M3ESwipeToDismissValue.settled
      ? reset()
      : _slideTo(direction);

  bool get _reducedMotion => m3eReducedMotionOf(context);

  static double _anchor(M3ESwipeToDismissValue value) => switch (value) {
    M3ESwipeToDismissValue.startToEnd => 1,
    M3ESwipeToDismissValue.endToStart => -1,
    M3ESwipeToDismissValue.settled => 0,
  };

  Future<void> _slideTo(M3ESwipeToDismissValue target) async {
    if (_reducedMotion) {
      _offset.value = _anchor(target);
    } else {
      try {
        await _offset
            .animateTo(
              _anchor(target),
              duration: _duration,
              curve: Curves.fastOutSlowIn,
            )
            .orCancel;
      } on TickerCanceled {
        // Caught again, or gone.
        return;
      }
    }
    if (!mounted || target == _value) return;
    setState(() => _value = target);
    if (target == M3ESwipeToDismissValue.settled) return;
    if (widget.collapse) {
      if (_reducedMotion) {
        _height.value = 0;
      } else {
        try {
          await _height.animateBack(0, curve: Curves.fastOutSlowIn).orCancel;
        } on TickerCanceled {
          return;
        }
      }
      if (!mounted || _value != target) return;
    }
    widget.onDismiss(target);
  }

  double get _boxWidth => context.size?.width ?? 0;

  /// 1 where the end edge is on the right, -1 where it is on the left.
  double get _sign => Directionality.of(context) == TextDirection.rtl ? -1 : 1;

  static M3ESwipeToDismissValue _directionOf(double offset) => offset == 0
      ? M3ESwipeToDismissValue.settled
      : offset > 0
      ? M3ESwipeToDismissValue.startToEnd
      : M3ESwipeToDismissValue.endToStart;

  /// `computeTarget`, for content that was in place.
  M3ESwipeToDismissValue _targetFor(double offset, double width) =>
      offset.abs() * width > widget.threshold
      ? _directionOf(offset)
      : M3ESwipeToDismissValue.settled;

  void _onDragUpdate(DragUpdateDetails details) {
    final width = _boxWidth;
    if (width == 0) return;
    _offset.value = clampDouble(
      _offset.value + details.primaryDelta! * _sign / width,
      widget.enableEndToStart ? -1 : 0,
      widget.enableStartToEnd ? 1 : 0,
    );
  }

  void _onDragEnd(double velocity) {
    final offset = _offset.value;
    final along = velocity * _sign;
    final M3ESwipeToDismissValue target;
    if (along.abs() >= _flingVelocity) {
      // A fling goes to the next stop its way: back into place, too.
      target = offset != 0 && (along > 0) == (offset > 0)
          ? _directionOf(offset)
          : M3ESwipeToDismissValue.settled;
    } else {
      target = _targetFor(offset, _boxWidth);
    }
    unawaited(_slideTo(target));
  }

  @override
  Widget build(BuildContext context) {
    final draggable =
        widget.enabled &&
        (widget.enableStartToEnd || widget.enableEndToStart) &&
        _value == M3ESwipeToDismissValue.settled;
    final box = GestureDetector(
      onHorizontalDragStart: draggable ? (_) => _offset.stop() : null,
      onHorizontalDragUpdate: draggable ? _onDragUpdate : null,
      onHorizontalDragEnd: draggable
          ? (details) => _onDragEnd(details.primaryVelocity ?? 0)
          : null,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _offset,
              builder: (context, _) {
                final offset = _offset.value;
                if (offset == 0) return const SizedBox.shrink();
                return LayoutBuilder(
                  builder: (context, constraints) => widget.backgroundBuilder(
                    context,
                    _directionOf(offset),
                    _targetFor(offset, constraints.maxWidth),
                  ),
                );
              },
            ),
          ),
          AnimatedBuilder(
            animation: _offset,
            builder: (context, child) => FractionalTranslation(
              translation: Offset(_offset.value * _sign, 0),
              child: child,
            ),
            child: widget.child,
          ),
        ],
      ),
    );
    // Content that has slid out draws beside the box, unless it is cut off
    // while the box closes up.
    return AnimatedBuilder(
      animation: _height,
      builder: (context, child) => ClipRect(
        clipBehavior: _height.value < 1 ? Clip.hardEdge : Clip.none,
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: _height.value,
          child: child,
        ),
      ),
      child: box,
    );
  }
}
