/*
 * Copyright 2024 The Android Open Source Project
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Modified for m3e_ui_kit: a Dart port of DragHandle.kt from
 * androidx.compose.material3 1.5.0 (VerticalDragHandle, DragHandleColors,
 * DragHandleShapes, DragHandleSizes and VerticalDragHandleDefaults), with
 * the values of DragHandleTokens.kt inlined. Compose leaves the dragging to
 * a draggable modifier that shares the handle's interaction source; the
 * port recognizes the drag itself and reports it through callbacks.
 */

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:material_ui/material_ui.dart';

import 'm3e_touch_target.dart';

// DragHandleTokens.
const Size _size = Size(4, 48); // Width, Height
const Size _pressedSize = Size(12, 52); // PressedWidth, PressedHeight
const Size _draggedSize = Size(12, 52); // DraggedWidth, DraggedHeight
// ShapeKeyTokens.CornerMedium: Material's default medium shape.
const double _pressedCornerRadius = 12;

// StateTokens: the ripple's hover and dragged state layers.
const double _hoverStateLayerOpacity = 0.08;
const double _draggedStateLayerOpacity = 0.16;

/// The colors of an [M3EVerticalDragHandle] in its states: Compose's
/// `DragHandleColors`.
@immutable
class M3EDragHandleColors {
  /// Creates a set of drag handle colors;
  /// [M3EVerticalDragHandleDefaults.colors] gives the defaults.
  const M3EDragHandleColors({
    required this.color,
    required this.pressedColor,
    required this.draggedColor,
  });

  /// The handle's color when it is not pressed.
  final Color color;

  /// The handle's color while it is pressed but not dragged.
  final Color pressedColor;

  /// The handle's color while it is dragged.
  final Color draggedColor;

  /// A copy of these colors with the given ones replaced.
  M3EDragHandleColors copyWith({
    Color? color,
    Color? pressedColor,
    Color? draggedColor,
  }) {
    return M3EDragHandleColors(
      color: color ?? this.color,
      pressedColor: pressedColor ?? this.pressedColor,
      draggedColor: draggedColor ?? this.draggedColor,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is M3EDragHandleColors &&
        other.color == color &&
        other.pressedColor == pressedColor &&
        other.draggedColor == draggedColor;
  }

  @override
  int get hashCode => Object.hash(color, pressedColor, draggedColor);
}

/// The shapes of an [M3EVerticalDragHandle] in its states: Compose's
/// `DragHandleShapes`.
@immutable
class M3EDragHandleShapes {
  /// Creates a set of drag handle shapes;
  /// [M3EVerticalDragHandleDefaults.shapes] gives the defaults.
  const M3EDragHandleShapes({
    required this.shape,
    required this.pressedShape,
    required this.draggedShape,
  });

  /// The handle's shape when it is not pressed.
  final ShapeBorder shape;

  /// The handle's shape while it is pressed but not dragged.
  final ShapeBorder pressedShape;

  /// The handle's shape while it is dragged.
  final ShapeBorder draggedShape;

  /// A copy of these shapes with the given ones replaced.
  M3EDragHandleShapes copyWith({
    ShapeBorder? shape,
    ShapeBorder? pressedShape,
    ShapeBorder? draggedShape,
  }) {
    return M3EDragHandleShapes(
      shape: shape ?? this.shape,
      pressedShape: pressedShape ?? this.pressedShape,
      draggedShape: draggedShape ?? this.draggedShape,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is M3EDragHandleShapes &&
        other.shape == shape &&
        other.pressedShape == pressedShape &&
        other.draggedShape == draggedShape;
  }

  @override
  int get hashCode => Object.hash(shape, pressedShape, draggedShape);
}

/// The sizes of an [M3EVerticalDragHandle] in its states: Compose's
/// `DragHandleSizes`.
@immutable
class M3EDragHandleSizes {
  /// Creates a set of drag handle sizes;
  /// [M3EVerticalDragHandleDefaults.sizes] gives the defaults.
  const M3EDragHandleSizes({
    required this.size,
    required this.pressedSize,
    required this.draggedSize,
  });

  /// The handle's size when it is not pressed.
  final Size size;

  /// The handle's size while it is pressed but not dragged.
  final Size pressedSize;

  /// The handle's size while it is dragged.
  final Size draggedSize;

  /// A copy of these sizes with the given ones replaced.
  M3EDragHandleSizes copyWith({
    Size? size,
    Size? pressedSize,
    Size? draggedSize,
  }) {
    return M3EDragHandleSizes(
      size: size ?? this.size,
      pressedSize: pressedSize ?? this.pressedSize,
      draggedSize: draggedSize ?? this.draggedSize,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is M3EDragHandleSizes &&
        other.size == size &&
        other.pressedSize == pressedSize &&
        other.draggedSize == draggedSize;
  }

  @override
  int get hashCode => Object.hash(size, pressedSize, draggedSize);
}

/// The default values of [M3EVerticalDragHandle]: Compose's
/// `VerticalDragHandleDefaults`.
abstract final class M3EVerticalDragHandleDefaults {
  /// The colors from `DragHandleTokens`: outline at rest, onSurface while
  /// pressed or dragged. Any color given replaces its default.
  static M3EDragHandleColors colors(
    ColorScheme scheme, {
    Color? color,
    Color? pressedColor,
    Color? draggedColor,
  }) {
    return M3EDragHandleColors(
      color: color ?? scheme.outline,
      pressedColor: pressedColor ?? scheme.onSurface,
      draggedColor: draggedColor ?? scheme.onSurface,
    );
  }

  /// The shapes from `DragHandleTokens`: fully rounded at rest, 12dp
  /// corners (the medium shape) while pressed or dragged. Any shape given
  /// replaces its default.
  static M3EDragHandleShapes shapes({
    ShapeBorder? shape,
    ShapeBorder? pressedShape,
    ShapeBorder? draggedShape,
  }) {
    const medium = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(_pressedCornerRadius)),
    );
    return M3EDragHandleShapes(
      shape: shape ?? const StadiumBorder(),
      pressedShape: pressedShape ?? medium,
      draggedShape: draggedShape ?? medium,
    );
  }

  /// The sizes from `DragHandleTokens`: 4 by 48 at rest, 12 by 52 while
  /// pressed or dragged. Any size given replaces its default.
  static M3EDragHandleSizes sizes({
    Size? size,
    Size? pressedSize,
    Size? draggedSize,
  }) {
    return M3EDragHandleSizes(
      size: size ?? _size,
      pressedSize: pressedSize ?? _pressedSize,
      draggedSize: draggedSize ?? _draggedSize,
    );
  }
}

/// Material 3 Expressive vertical drag handle: a capsule users drag
/// sideways to resize or move something, such as the split between two
/// panes. A port of Compose's `VerticalDragHandle`.
///
/// It is 4 by 48 in the outline color, fully rounded. While a pointer is
/// down on it, it widens at once to 12 by 52 with 12dp corners in onSurface,
/// and stays so while it is dragged. It keeps the 48dp touch target around
/// itself, and the whole target takes the touch.
///
/// The handle keeps its own size whatever room it is given, centred in it:
/// stretched between two panes, it takes their height and still draws 4 by
/// 48 in the middle, as upstream. In a slot narrower than the touch target,
/// it takes the slot, and only the slot takes the touch: Compose's touch
/// target reaches past the slot, but Flutter takes a touch only within a
/// widget's bounds.
///
/// Compose's handle draws only; its caller adds a draggable modifier that
/// shares its interaction source. This one recognizes the horizontal drag
/// itself and reports it through [onDragStart], [onDragUpdate] and
/// [onDragEnd]: move what it resizes by each update's
/// [DragUpdateDetails.delta]. A mouse over it draws the hover state layer;
/// a drag draws the dragged one, as Compose's ripple does.
///
/// Compose's handle has no semantics of its own. Give it a [semanticLabel]
/// to name it, and an [onPressed] for an action that screen reader users
/// can take instead of dragging (for example, moving the split to its next
/// position), as Compose's adaptive pane handles do.
class M3EVerticalDragHandle extends StatefulWidget {
  /// Creates a vertical drag handle.
  const M3EVerticalDragHandle({
    super.key,
    this.sizes,
    this.colors,
    this.shapes,
    this.onDragStart,
    this.onDragUpdate,
    this.onDragEnd,
    this.onPressed,
    this.semanticLabel,
  });

  /// The handle's sizes; defaults to [M3EVerticalDragHandleDefaults.sizes].
  final M3EDragHandleSizes? sizes;

  /// The handle's colors; defaults to
  /// [M3EVerticalDragHandleDefaults.colors] of the theme's color scheme.
  final M3EDragHandleColors? colors;

  /// The handle's shapes; defaults to
  /// [M3EVerticalDragHandleDefaults.shapes].
  final M3EDragHandleShapes? shapes;

  /// Called when a horizontal drag on the handle starts: once the pointer
  /// has moved past the touch slop, as Compose's `draggable` starts.
  final GestureDragStartCallback? onDragStart;

  /// Called as the drag moves.
  final GestureDragUpdateCallback? onDragUpdate;

  /// Called when the drag ends, with the velocity it ended with; also when
  /// the pointer is cancelled.
  final GestureDragEndCallback? onDragEnd;

  /// Called when the handle is tapped, or activated by a screen reader.
  final VoidCallback? onPressed;

  /// The handle's accessibility label.
  final String? semanticLabel;

  @override
  State<M3EVerticalDragHandle> createState() => _M3EVerticalDragHandleState();
}

class _M3EVerticalDragHandleState extends State<M3EVerticalDragHandle> {
  /// The pointers down on the handle: Compose's `isPressed`, from the
  /// first pointer down to the last up or cancel.
  final Set<int> _pointers = {};
  bool _dragged = false;
  bool _hovered = false;

  bool get _pressed => _pointers.isNotEmpty;

  void _onPointerDown(PointerDownEvent event) {
    setState(() => _pointers.add(event.pointer));
  }

  void _onPointerMove(PointerMoveEvent event) {
    // Upstream's waitForUpOrCancellation also ends the press when the
    // pointer leaves the touch target.
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !_pointers.contains(event.pointer)) return;
    if (!box.size.contains(event.localPosition)) _onPointerGone(event);
  }

  void _onPointerGone(PointerEvent event) {
    if (!_pointers.contains(event.pointer)) return;
    setState(() => _pointers.remove(event.pointer));
  }

  void _onDragStart(DragStartDetails details) {
    setState(() => _dragged = true);
    widget.onDragStart?.call(details);
  }

  void _onDragEnd(DragEndDetails details) {
    setState(() => _dragged = false);
    widget.onDragEnd?.call(details);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sizes = widget.sizes ?? M3EVerticalDragHandleDefaults.sizes();
    final colors =
        widget.colors ?? M3EVerticalDragHandleDefaults.colors(scheme);
    final shapes = widget.shapes ?? M3EVerticalDragHandleDefaults.shapes();

    final Size size;
    final Color color;
    final ShapeBorder shape;
    if (_dragged) {
      (size, color, shape) = (
        sizes.draggedSize,
        colors.draggedColor,
        shapes.draggedShape,
      );
    } else if (_pressed) {
      (size, color, shape) = (
        sizes.pressedSize,
        colors.pressedColor,
        shapes.pressedShape,
      );
    } else {
      (size, color, shape) = (sizes.size, colors.color, shapes.shape);
    }
    // Compose's ripple: a state layer of the content color for a drag or a
    // hover.
    final stateLayerColor = IconTheme.of(context).color ?? scheme.onSurface;
    final stateLayerOpacity = _dragged
        ? _draggedStateLayerOpacity
        : _hovered
        ? _hoverStateLayerOpacity
        : 0.0;

    // Upstream measures the handle at its own size (`Constraints.fixed`)
    // whatever the constraints, and its parent centres it in the space it
    // takes: a stretched or narrow slot never stretches or squeezes the
    // drawn handle.
    Widget handle = M3ETouchTarget(
      minSize: M3ETouchTarget.minSizeOf(context),
      child: OverflowBox(
        minWidth: size.width,
        maxWidth: size.width,
        minHeight: size.height,
        maxHeight: size.height,
        fit: OverflowBoxFit.deferToChild,
        child: SizedBox.fromSize(
          size: size,
          child: CustomPaint(
            painter: _DragHandlePainter(
              shape: shape,
              color: color,
              stateLayer: stateLayerColor.withValues(
                alpha: stateLayerColor.a * stateLayerOpacity,
              ),
              textDirection: Directionality.of(context),
            ),
          ),
        ),
      ),
    );
    // Upstream's `draggable` starts a drag (and the dragged look) only past
    // the touch slop, even with nothing else competing for the pointer.
    final onPressed = widget.onPressed;
    handle = RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      gestures: {
        HorizontalDragGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<
              HorizontalDragGestureRecognizer
            >(
              () => HorizontalDragGestureRecognizer(debugOwner: this),
              (recognizer) => recognizer
                ..onlyAcceptDragOnThreshold = true
                ..onStart = _onDragStart
                ..onUpdate = widget.onDragUpdate
                ..onEnd = _onDragEnd,
            ),
        if (onPressed != null)
          TapGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                () => TapGestureRecognizer(debugOwner: this),
                (recognizer) => recognizer.onTap = onPressed,
              ),
      },
      child: handle,
    );
    handle = Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _onPointerDown,
      onPointerMove: _onPointerMove,
      onPointerUp: _onPointerGone,
      onPointerCancel: _onPointerGone,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: handle,
      ),
    );
    if (widget.semanticLabel == null && widget.onPressed == null) {
      return handle;
    }
    return Semantics(
      container: true,
      button: widget.onPressed != null,
      label: widget.semanticLabel,
      onTap: widget.onPressed,
      child: handle,
    );
  }
}

class _DragHandlePainter extends CustomPainter {
  const _DragHandlePainter({
    required this.shape,
    required this.color,
    required this.stateLayer,
    required this.textDirection,
  });

  final ShapeBorder shape;
  final Color color;
  final Color stateLayer;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    // Upstream clips the handle to its shape and fills the clip.
    final path = shape.getOuterPath(
      Offset.zero & size,
      textDirection: textDirection,
    );
    canvas.drawPath(path, Paint()..color = color);
    if (stateLayer.a > 0) canvas.drawPath(path, Paint()..color = stateLayer);
  }

  @override
  bool shouldRepaint(_DragHandlePainter oldDelegate) =>
      shape != oldDelegate.shape ||
      color != oldDelegate.color ||
      stateLayer != oldDelegate.stateLayer ||
      textDirection != oldDelegate.textDirection;
}
