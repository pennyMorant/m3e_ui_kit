/*
 * Copyright 2022 The Android Open Source Project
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
 * Modified for m3e_ui_kit: a Dart port of what the list items of
 * androidx.compose.material3 1.5.0 share (ListItem.kt's
 * InteractiveListItemMeasurePolicy; ListItemDefaults' ContentPadding,
 * shapes() and verticalAlignment(); and internal/AnimatedShape.kt's shape
 * morph), for M3EListItem and M3EExpandablePillTile. The values of the
 * ListTokens, ShapeTokens and StateTokens it reads are inlined.
 */

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/m3e_springs.dart';
import 'm3e_corner_shape.dart';

// ListItemDefaults.ContentPadding: ListTokens.ItemLeadingSpace,
// ItemTrailingSpace, ItemTopSpace and ItemBottomSpace. (Under a precision
// pointer Compose pads 12 above and below; the kit sizes for touch.)

/// An item's padding at its start.
const double m3eListItemStartPadding = 16;

/// An item's padding at its end.
const double m3eListItemEndPadding = 16;

/// An item's padding above its content.
const double m3eListItemTopPadding = 10;

/// An item's padding below its content.
const double m3eListItemBottomPadding = 10;

/// InteractiveListInternalSpacing (ListTokens.ItemBetweenSpace): the leading
/// content's end padding and the trailing content's start padding.
const double m3eListItemInternalSpacing = 12;

// ListTokens.ItemOneLineContainerHeight, ItemTwoLineContainerHeight and
// ItemThreeLineContainerHeight.
const double _oneLineHeight = 56;
const double _twoLineHeight = 72;
const double _threeLineHeight = 88;

/// InteractiveListVerticalAlignmentBreakpoint: how tall the item, less its
/// top and bottom padding, gets before its content is aligned to the top
/// instead of centred (ListItemDefaults.verticalAlignment()).
const double _verticalAlignmentBreakpoint =
    (_threeLineHeight + _twoLineHeight) / 2 -
    m3eListItemTopPadding -
    m3eListItemBottomPadding;

// ListItemDefaults.shapes(), with ShapeTokens as MaterialTheme.shapes gives
// them by default (Shapes()).

/// ListTokens.ItemContainerExpressiveShape: an item at rest.
const M3ERoundedCornerShape m3eListItemShape = M3ERoundedCornerShape.all(
  M3ECornerSize.dp(4),
);

/// ListTokens.ItemHoveredContainerExpressiveShape.
const M3ERoundedCornerShape m3eListItemHoveredShape = M3ERoundedCornerShape.all(
  M3ECornerSize.dp(12),
);

/// ListTokens' selected, pressed, focused and dragged expressive shapes, and
/// the outer corners of a segmented list (ListTokens.ContainerShape).
const M3ERoundedCornerShape m3eListItemActiveShape = M3ERoundedCornerShape.all(
  M3ECornerSize.dp(16),
);

// RippleDefaults.RippleAlpha (StateTokens).

/// The ripple's opacity.
const double m3eListItemPressedOpacity = 0.1;

/// The focus layer's opacity.
const double m3eListItemFocusOpacity = 0.1;

/// The hover layer's opacity.
const double m3eListItemHoverOpacity = 0.08;

/// Compose's `AnimatedShapeState`: morphs from [start] to [target] as
/// [progress] goes from 0 to 1.
class M3EListItemShapeMorph {
  /// Creates a morph at rest at [initial].
  M3EListItemShapeMorph(TickerProvider vsync, M3ERoundedCornerShape initial)
    : start = initial,
      target = initial,
      progress = AnimationController.unbounded(vsync: vsync, value: 1);

  /// The shape the morph runs from.
  M3ERoundedCornerShape start;

  /// The shape the morph runs to.
  M3ERoundedCornerShape target;

  /// How far it is, which the spring may take past either end.
  final AnimationController progress;

  /// The shape on screen.
  M3ERoundedCornerShape get value =>
      M3ERoundedCornerShape.lerpShapes(start, target, progress.value);

  /// Goes to [shape] at once.
  void snapTo(M3ERoundedCornerShape shape) {
    progress.stop();
    start = shape;
    target = shape;
    progress.value = 1;
  }

  /// Morphs to [newTarget] with [spring], the theme's fast spatial one.
  void animateTo(M3ERoundedCornerShape newTarget, SpringDescription spring) {
    if (newTarget == target) return;
    final p = progress.value;
    final v = progress.velocity;
    if (newTarget == start) {
      // The interaction reversed before the morph finished: run back from
      // where it is with the velocity reversed, as upstream does.
      start = target;
      target = newTarget;
      m3eAnimateSpring(progress, 1, spring, from: 1 - p, velocity: -v);
    } else {
      // A new target: freeze the shape on screen and morph from it.
      if (p == 1) {
        start = target;
      } else if (p != 0) {
        start = M3ERoundedCornerShape.lerpShapes(start, target, p);
      }
      target = newTarget;
      m3eAnimateSpring(progress, 1, spring, from: 0, velocity: 0);
    }
  }

  /// Frees the animation.
  void dispose() => progress.dispose();
}

/// The parts of an [M3EListItemLayout].
enum M3EListItemSlot {
  /// At the start.
  leading,

  /// Over the headline.
  overline,

  /// The headline.
  content,

  /// Under the headline.
  supporting,

  /// At the end.
  trailing,
}

/// InteractiveListItemLayout: [leading] at the start, [trailing] at the end,
/// and [overline], [content] and [supporting] stacked between them, each
/// aligned on its own by ListItemDefaults.verticalAlignment().
class M3EListItemLayout
    extends SlottedMultiChildRenderObjectWidget<M3EListItemSlot, RenderBox> {
  /// Lays out an item's parts.
  const M3EListItemLayout({
    super.key,
    this.leading,
    this.trailing,
    this.overline,
    required this.content,
    this.supporting,
    this.verticalPadding = m3eListItemTopPadding + m3eListItemBottomPadding,
  });

  /// The part at the start, with its space to the text.
  final Widget? leading;

  /// The part at the end, with its space to the text.
  final Widget? trailing;

  /// The line over [content].
  final Widget? overline;

  /// The headline.
  final Widget content;

  /// The text under [content].
  final Widget? supporting;

  /// The item's top and bottom padding together, which is part of its
  /// minimum height.
  final double verticalPadding;

  @override
  Iterable<M3EListItemSlot> get slots => M3EListItemSlot.values;

  @override
  Widget? childForSlot(M3EListItemSlot slot) => switch (slot) {
    M3EListItemSlot.leading => leading,
    M3EListItemSlot.overline => overline,
    M3EListItemSlot.content => content,
    M3EListItemSlot.supporting => supporting,
    M3EListItemSlot.trailing => trailing,
  };

  @override
  M3ERenderListItem createRenderObject(BuildContext context) =>
      M3ERenderListItem(
        textDirection: Directionality.of(context),
        verticalPadding: verticalPadding,
        multilineHeight: MediaQuery.textScalerOf(context).scale(30),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    M3ERenderListItem renderObject,
  ) {
    renderObject
      ..textDirection = Directionality.of(context)
      ..verticalPadding = verticalPadding
      ..multilineHeight = MediaQuery.textScalerOf(context).scale(30);
  }
}

typedef _ItemLayout = ({
  Size size,
  BoxConstraints contentConstraints,
  Offset leading,
  Offset trailing,
  Offset overline,
  Offset content,
  Offset supporting,
});

/// InteractiveListItemMeasurePolicy.
class M3ERenderListItem extends RenderBox
    with SlottedContainerRenderObjectMixin<M3EListItemSlot, RenderBox> {
  /// Creates the render object.
  M3ERenderListItem({
    required this._textDirection,
    required this._verticalPadding,
    required this._multilineHeight,
  });

  /// The item's top and bottom padding together.
  double get verticalPadding => _verticalPadding;
  double _verticalPadding;
  set verticalPadding(double value) {
    if (_verticalPadding == value) return;
    _verticalPadding = value;
    markNeedsLayout();
  }

  /// How tall supporting content is taken to be of more than one line:
  /// isSupportingMultilineHeuristic's 30sp. Compose uses it for intrinsic
  /// sizes alone, and compares baselines when it lays out; a Flutter child
  /// does not report its last baseline.
  double get multilineHeight => _multilineHeight;
  double _multilineHeight;
  set multilineHeight(double value) {
    if (_multilineHeight == value) return;
    _multilineHeight = value;
    markNeedsLayout();
  }

  /// Which side is the start.
  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox? get _leading => childForSlot(M3EListItemSlot.leading);
  RenderBox? get _trailing => childForSlot(M3EListItemSlot.trailing);
  RenderBox? get _overline => childForSlot(M3EListItemSlot.overline);
  RenderBox? get _content => childForSlot(M3EListItemSlot.content);
  RenderBox? get _supporting => childForSlot(M3EListItemSlot.supporting);

  // In reading order, as ListTile's, for painting, hit testing and the
  // label assistive tech reads out (not in the order the slots were filled).
  @override
  Iterable<RenderBox> get children => <RenderBox>[
    ?_leading,
    ?_overline,
    ?_content,
    ?_supporting,
    ?_trailing,
  ];

  /// The item's default minimum height less its padding, by its ListItemType:
  /// three lines with an overline and supporting text, or with supporting
  /// text of more than one line; two with either; else one.
  double _minHeight({required bool hasOverline, required double? supporting}) {
    final hasSupporting = supporting != null;
    final height =
        (hasOverline && hasSupporting) ||
            (hasSupporting && supporting > multilineHeight)
        ? _threeLineHeight
        : hasOverline || hasSupporting
        ? _twoLineHeight
        : _oneLineHeight;
    return math.max(0, height - verticalPadding);
  }

  /// [constraints] (loose) less [horizontal] and [vertical]: Compose's
  /// `Constraints.offset`, never below zero.
  static BoxConstraints _offset(
    BoxConstraints constraints, {
    double horizontal = 0,
    double vertical = 0,
  }) => BoxConstraints(
    maxWidth: math.max(0, constraints.maxWidth + horizontal),
    maxHeight: math.max(0, constraints.maxHeight + vertical),
  );

  _ItemLayout _computeLayout(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final loose = constraints.loosen();
    final leading = _leading;
    final trailing = _trailing;
    final overline = _overline;
    final content = _content;
    final supporting = _supporting;

    final leadingSize = leading == null
        ? Size.zero
        : layoutChild(leading, loose);
    final trailingSize = trailing == null
        ? Size.zero
        : layoutChild(trailing, _offset(loose, horizontal: -leadingSize.width));
    final sidesWidth = leadingSize.width + trailingSize.width;
    final overlineSize = overline == null
        ? Size.zero
        : layoutChild(overline, _offset(loose, horizontal: -sidesWidth));
    final contentConstraints = _offset(
      loose,
      horizontal: -sidesWidth,
      vertical: -overlineSize.height,
    );
    final contentSize = content == null
        ? Size.zero
        : layoutChild(content, contentConstraints);
    final supportingSize = supporting == null
        ? Size.zero
        : layoutChild(
            supporting,
            _offset(
              loose,
              horizontal: -sidesWidth,
              vertical: -overlineSize.height - contentSize.height,
            ),
          );

    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : sidesWidth +
              math.max(
                overlineSize.width,
                math.max(contentSize.width, supportingSize.width),
              );
    final mainHeight =
        overlineSize.height + contentSize.height + supportingSize.height;
    // As Modifier.defaultMinSize: only when the parent sets no minimum.
    final minHeight = constraints.minHeight == 0
        ? math.min(
            _minHeight(
              hasOverline: overline != null,
              supporting: supporting == null ? null : supportingSize.height,
            ),
            constraints.maxHeight,
          )
        : constraints.minHeight;
    final height = math.min(
      math.max(
        math.max(math.max(leadingSize.height, mainHeight), trailingSize.height),
        minHeight,
      ),
      constraints.maxHeight,
    );

    // ListItemDefaults.verticalAlignment(): centred in a short item, at the
    // top of a tall one.
    double y(double childHeight) =>
        height < _verticalAlignmentBreakpoint ? (height - childHeight) / 2 : 0;
    // placeRelative: from the start edge, mirrored right to left.
    double x(double start, double childWidth) =>
        textDirection == TextDirection.rtl ? width - start - childWidth : start;

    final mainY = y(mainHeight);
    return (
      size: Size(width, height),
      contentConstraints: contentConstraints,
      leading: Offset(x(0, leadingSize.width), y(leadingSize.height)),
      trailing: Offset(
        x(width - trailingSize.width, trailingSize.width),
        y(trailingSize.height),
      ),
      overline: Offset(x(leadingSize.width, overlineSize.width), mainY),
      content: Offset(
        x(leadingSize.width, contentSize.width),
        mainY + overlineSize.height,
      ),
      supporting: Offset(
        x(leadingSize.width, supportingSize.width),
        mainY + overlineSize.height + contentSize.height,
      ),
    );
  }

  @override
  void performLayout() {
    final layout = _computeLayout(constraints, ChildLayoutHelper.layoutChild);
    size = constraints.constrain(layout.size);
    void place(RenderBox? child, Offset offset) {
      if (child != null) (child.parentData! as BoxParentData).offset = offset;
    }

    place(_leading, layout.leading);
    place(_trailing, layout.trailing);
    place(_overline, layout.overline);
    place(_content, layout.content);
    place(_supporting, layout.supporting);
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.constrain(
        _computeLayout(constraints, ChildLayoutHelper.dryLayoutChild).size,
      );

  // The item's baseline is its headline's, as ListTile's is its title's.
  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final content = _content;
    if (content == null) return null;
    final distance = content.getDistanceToActualBaseline(baseline);
    if (distance == null) return null;
    return distance + (content.parentData! as BoxParentData).offset.dy;
  }

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final content = _content;
    if (content == null) return null;
    final layout = _computeLayout(
      constraints,
      ChildLayoutHelper.dryLayoutChild,
    );
    final distance = content.getDryBaseline(
      layout.contentConstraints,
      baseline,
    );
    return distance == null ? null : distance + layout.content.dy;
  }

  // calculateIntrinsicWidth: the sides and the wider of the headline and
  // the supporting text.
  double _intrinsicWidth(double Function(RenderBox child) measure) {
    double of(RenderBox? child) => child == null ? 0 : measure(child);
    return of(_leading) +
        math.max(of(_overline), math.max(of(_content), of(_supporting))) +
        of(_trailing);
  }

  // calculateIntrinsicHeight: the sides take their widest from the width
  // before the headline and the supporting text are measured.
  double _intrinsicHeight(
    double width,
    double Function(RenderBox child, double width) measure,
  ) {
    var remaining = width;
    double side(RenderBox? child) {
      if (child == null) return 0;
      final height = measure(child, remaining);
      remaining = math.max(
        0,
        remaining - child.getMaxIntrinsicWidth(double.infinity),
      );
      return height;
    }

    final leadingHeight = side(_leading);
    final trailingHeight = side(_trailing);
    final overline = _overline;
    final content = _content;
    final supporting = _supporting;
    final overlineHeight = overline == null
        ? 0.0
        : measure(overline, remaining);
    final contentHeight = content == null ? 0.0 : measure(content, remaining);
    final supportingHeight = supporting == null
        ? 0.0
        : measure(supporting, remaining);
    return math.max(
      math.max(
        math.max(
          leadingHeight,
          overlineHeight + contentHeight + supportingHeight,
        ),
        trailingHeight,
      ),
      _minHeight(
        hasOverline: overlineHeight > 0,
        supporting: supportingHeight > 0 ? supportingHeight : null,
      ),
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _intrinsicWidth((child) => child.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _intrinsicWidth((child) => child.getMaxIntrinsicWidth(height));

  @override
  double computeMinIntrinsicHeight(double width) => _intrinsicHeight(
    width,
    (child, width) => child.getMinIntrinsicHeight(width),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => _intrinsicHeight(
    width,
    (child, width) => child.getMaxIntrinsicHeight(width),
  );

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        (child.parentData! as BoxParentData).offset + offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}
