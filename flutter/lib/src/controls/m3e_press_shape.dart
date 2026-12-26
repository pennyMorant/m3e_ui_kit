// The press morph of Compose's Expressive buttons, `Button(shapes = …)` and
// `IconButton(shapes = …)`, for the kit's own uses of Flutter's buttons:
// Button.kt's shapeByInteraction and IconButton.kt's shapeForInteraction,
// with internal/AnimatedShape.kt's morph as M3EToggleButton ports it.

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/m3e_motion.dart';
import '../theme/m3e_springs.dart';
import 'm3e_corner_shape.dart';

/// `ButtonDefaults.pressedShape` and `IconButtonDefaults.smallPressedShape`
/// (`ShapeKeyTokens.CornerSmall`): a 40dp button's corners while pressed.
const M3ERoundedCornerShape m3eSmallPressedShape = M3ERoundedCornerShape.all(
  M3ECornerSize.dp(8),
);

/// `ButtonDefaults.mediumPressedShape` (`ShapeKeyTokens.CornerMedium`): the
/// pressed corners `ButtonDefaults.shapesFor` gives a button 49 to 76dp
/// high.
const M3ERoundedCornerShape m3eMediumPressedShape = M3ERoundedCornerShape.all(
  M3ECornerSize.dp(12),
);

/// Builds a button with [statesController] for it to report its states to,
/// and the [shape] to draw it in at the moment.
typedef M3EPressShapeBuilder = Widget Function(
  BuildContext context,
  WidgetStatesController statesController,
  OutlinedBorder shape,
);

/// A button that is [shape] at rest and morphs to [pressedShape] while it
/// is pressed, and back on release, on the theme's default effects spring
/// (which Compose picks so that the button does not bounce). Under reduced
/// motion it switches at once.
///
/// [builder] builds the button: it passes the states controller to it, so
/// this knows when it is pressed, and draws it in the shape it is given,
/// with `animationDuration: Duration.zero` so that Material does not ease
/// each frame's shape again.
class M3EPressShape extends StatefulWidget {
  /// Creates a press morph from [shape] to [pressedShape].
  const M3EPressShape({
    super.key,
    this.shape = M3ERoundedCornerShape.full,
    required this.pressedShape,
    required this.builder,
  });

  /// The shape at rest: fully round by default, as Compose's buttons are.
  final M3ERoundedCornerShape shape;

  /// The shape while pressed.
  final M3ERoundedCornerShape pressedShape;

  /// Builds the button.
  final M3EPressShapeBuilder builder;

  @override
  State<M3EPressShape> createState() => _M3EPressShapeState();
}

class _M3EPressShapeState extends State<M3EPressShape>
    with SingleTickerProviderStateMixin {
  final WidgetStatesController _states = WidgetStatesController();
  late final AnimationController _progress = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  late M3ERoundedCornerShape _start = widget.shape;
  late M3ERoundedCornerShape _target = widget.shape;
  bool _pressed = false;

  M3ERoundedCornerShape get _restingShape =>
      _pressed ? widget.pressedShape : widget.shape;

  @override
  void initState() {
    super.initState();
    _states.addListener(_statesChanged);
  }

  @override
  void didUpdateWidget(M3EPressShape oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shape != oldWidget.shape ||
        widget.pressedShape != oldWidget.pressedShape) {
      _snapTo(_restingShape);
    }
  }

  void _statesChanged() {
    // The ink well updates the states while it is built (when the button is
    // disabled mid-press, say); morphing then would rebuild an ancestor of
    // the ink well during the build, so that waits for the frame's end.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _applyStates();
      });
      return;
    }
    _applyStates();
  }

  void _applyStates() {
    final pressed = _states.value.contains(WidgetState.pressed);
    if (pressed == _pressed) return;
    _pressed = pressed;
    if (m3eReducedMotionOf(context)) {
      setState(() => _snapTo(_restingShape));
    } else {
      _morphTo(_restingShape, M3EMotionScheme.of(context).defaultEffects);
    }
  }

  void _snapTo(M3ERoundedCornerShape shape) {
    _progress.stop();
    _start = shape;
    _target = shape;
    _progress.value = 1;
  }

  // AnimatedShape.kt, as M3EToggleButton's morph runs it.
  void _morphTo(M3ERoundedCornerShape newTarget, SpringDescription spring) {
    if (newTarget == _target) return;
    final p = _progress.value;
    final v = _progress.velocity;
    if (newTarget == _start) {
      // Released before the squeeze finished: run back from where it is,
      // its velocity reversed.
      _start = _target;
      _target = newTarget;
      m3eAnimateSpring(_progress, 1, spring, from: 1 - p, velocity: -v);
    } else {
      // A new target: hold the shape on screen and morph from it.
      if (p == 1) {
        _start = _target;
      } else if (p != 0) {
        _start = M3ERoundedCornerShape.lerpShapes(_start, _target, p);
      }
      _target = newTarget;
      m3eAnimateSpring(_progress, 1, spring, from: 0, velocity: 0);
    }
  }

  @override
  void dispose() {
    _states
      ..removeListener(_statesChanged)
      ..dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _progress,
    builder: (context, _) => widget.builder(
      context,
      _states,
      M3ERoundedCornerShape.lerpShapes(_start, _target, _progress.value),
    ),
  );
}
