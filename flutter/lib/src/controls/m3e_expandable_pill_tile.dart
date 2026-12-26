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
 * Modified for m3e_ui_kit: the tile's header row is a Dart port of the
 * clickable ListItem of androidx.compose.material3 1.5.0 (ListItem.kt's
 * InteractiveListItem, its decorators and InteractiveListItemMeasurePolicy;
 * ListItemDefaults' ContentPadding, shapes() and verticalAlignment(); and
 * internal/AnimatedShape.kt's shape morph). The values of the ListTokens,
 * ShapeTokens and StateTokens it reads are inlined, its spring is the
 * theme's fast spatial one (M3EMotionScheme, for Compose's MotionScheme),
 * and the shape jumps to its end state when the platform asks for reduced
 * motion.
 */

import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../primitives/m3e_icon_badge.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_springs.dart';
import '../theme/m3e_typography.dart';
import 'm3e_corner_shape.dart';
import 'm3e_selectable_pill_group.dart';

// ListItemDefaults.ContentPadding: ListTokens.ItemLeadingSpace,
// ItemTrailingSpace, ItemTopSpace and ItemBottomSpace. (Under a precision
// pointer Compose pads 12 above and below; the kit sizes for touch.)
const double _startPadding = 16;
const double _endPadding = 16;
const double _topPadding = 10;
const double _bottomPadding = 10;

// InteractiveListInternalSpacing (ListTokens.ItemBetweenSpace): the leading
// content's end padding and the trailing content's start padding.
const double _internalSpacing = 12;

// ListTokens.ItemOneLineContainerHeight, ItemTwoLineContainerHeight and
// ItemThreeLineContainerHeight.
const double _oneLineHeight = 56;
const double _twoLineHeight = 72;
const double _threeLineHeight = 88;

/// InteractiveListVerticalAlignmentBreakpoint: how tall the item, less its
/// top and bottom padding, gets before its content is aligned to the top
/// instead of centred (ListItemDefaults.verticalAlignment()).
const double _verticalAlignmentBreakpoint =
    (_threeLineHeight + _twoLineHeight) / 2 - _topPadding - _bottomPadding;

// ShapeTokens, as MaterialTheme.shapes gives them by default (Shapes()).
const M3ECornerSize _cornerExtraSmall = M3ECornerSize.dp(4);
const M3ECornerSize _cornerMedium = M3ECornerSize.dp(12);
const M3ECornerSize _cornerLarge = M3ECornerSize.dp(16);

// ListItemDefaults.shapes(): ListTokens.ItemContainerExpressiveShape and the
// Item{Hovered,Focused,Pressed}ContainerExpressiveShape.
const M3ERoundedCornerShape _shape = M3ERoundedCornerShape.all(
  _cornerExtraSmall,
);
const M3ERoundedCornerShape _hoveredShape = M3ERoundedCornerShape.all(
  _cornerMedium,
);
const M3ERoundedCornerShape _focusedShape = M3ERoundedCornerShape.all(
  _cornerLarge,
);
const M3ERoundedCornerShape _pressedShape = M3ERoundedCornerShape.all(
  _cornerLarge,
);

// RippleDefaults.RippleAlpha (StateTokens).
const double _pressedStateLayerOpacity = 0.1;
const double _focusStateLayerOpacity = 0.1;
const double _hoverStateLayerOpacity = 0.08;

/// Compose's `Spring.DefaultDisplacementThreshold`, where Float springs end.
const double _defaultVisibilityThreshold = 0.01;

/// Springs [controller] to [target] from [from] (by default its value) with
/// [velocity] (by default its own), as a retargeted Compose `Animatable`
/// does, ending within [_defaultVisibilityThreshold] of the target.
void _animateSpring(
  AnimationController controller,
  double target,
  SpringDescription spring, {
  double? from,
  double? velocity,
}) {
  final omega = math.sqrt(spring.stiffness / spring.mass);
  controller.animateWith(
    SpringSimulation(
      spring,
      from ?? controller.value,
      target,
      velocity ?? controller.velocity,
      tolerance: Tolerance(
        distance: _defaultVisibilityThreshold,
        velocity: _defaultVisibilityThreshold * omega,
      ),
      snapToEnd: true,
    ),
  );
}

/// A settings list tile that displays the active selection as a pill badge on
/// the main bar and smoothly expands an inline [M3ESelectablePillGroup] below
/// the header instead of interrupting flow with a modal bottom sheet. The
/// options open and close, sliding and fading, and the chevron turns, with
/// the theme's default springs ([M3EMotionScheme]: spatial for the size and
/// the turn, effects for the fade), as the KMP tile's; under reduced motion
/// they appear and go at once.
///
/// The header is Compose's clickable `ListItem` on a transparent container,
/// as the KMP kit's: padded 16 at the sides and 10 above and below, 12
/// between the icon badge, the text and the selection badge, and at least 56
/// tall (72 with a [subtitle]). Its ripple is clipped to its shape, which
/// rounds from 4 to 12 under a mouse and to 16 while focused or pressed, on
/// the theme's fast spatial spring (at once under reduced motion).
///
/// Its header tells assistive tech whether the options are expanded or
/// collapsed, as [PopupMenuButton] and [SubmenuButton] mark theirs.
class M3EExpandablePillTile<T> extends StatefulWidget {
  /// Creates a collapsed tile with a pill for each of [items].
  const M3EExpandablePillTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.items,
    required this.selectedValue,
    required this.valueBuilder,
    required this.labelBuilder,
    required this.selectedBadgeLabel,
    required this.onChanged,
    this.enableHaptics = true,
  });

  /// The header's leading icon, drawn in an [M3EIconBadge].
  final IconData icon;

  /// The header's title.
  final String title;

  /// A line under [title], ending in an ellipsis when it does not fit; none
  /// when null or blank.
  final String? subtitle;

  /// The options, a pill each, as [M3ESelectablePillGroup.items].
  final List<T> items;

  /// The selected option's value, as [M3ESelectablePillGroup.selectedValue].
  final Object? selectedValue;

  /// The value an option stands for, compared with [selectedValue].
  final Object? Function(T item) valueBuilder;

  /// The text of an option's pill.
  final String Function(BuildContext context, T item) labelBuilder;

  /// The text of the badge at the end of the header, which shows the
  /// current selection.
  final String selectedBadgeLabel;

  /// Called with the option the user picks; the tile then collapses.
  ///
  /// Tapping the selected option only collapses the tile. The tile does not
  /// change its own selection: rebuild it with the new [selectedValue] and
  /// [selectedBadgeLabel].
  final ValueChanged<T> onChanged;

  /// Whether the tile plays its selection haptics, when the header is
  /// tapped and when an option is picked. Defaults to true.
  final bool enableHaptics;

  @override
  State<M3EExpandablePillTile<T>> createState() =>
      _M3EExpandablePillTileState<T>();
}

/// Compose's `AnimatedShapeState`: morphs from [start] to [target] as
/// [progress] goes from 0 to 1.
class _ShapeMorph {
  _ShapeMorph(TickerProvider vsync, M3ERoundedCornerShape initial)
    : start = initial,
      target = initial,
      progress = AnimationController.unbounded(vsync: vsync, value: 1);

  M3ERoundedCornerShape start;
  M3ERoundedCornerShape target;
  final AnimationController progress;

  M3ERoundedCornerShape get value =>
      M3ERoundedCornerShape.lerpShapes(start, target, progress.value);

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
      _animateSpring(progress, 1, spring, from: 1 - p, velocity: -v);
    } else {
      // A new target: freeze the shape on screen and morph from it.
      if (p == 1) {
        start = target;
      } else if (p != 0) {
        start = M3ERoundedCornerShape.lerpShapes(start, target, p);
      }
      target = newTarget;
      _animateSpring(progress, 1, spring, from: 0, velocity: 0);
    }
  }

  void dispose() => progress.dispose();
}

class _M3EExpandablePillTileState<T> extends State<M3EExpandablePillTile<T>>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;

  /// The header's hover, focus and press states, which pick its shape.
  final WidgetStatesController _states = WidgetStatesController();
  late final _ShapeMorph _morph;

  @override
  void initState() {
    super.initState();
    _morph = _ShapeMorph(this, _shape);
    _states.addListener(_handleStatesChanged);
  }

  @override
  void dispose() {
    _states.dispose();
    _morph.dispose();
    super.dispose();
  }

  void _handleStatesChanged() {
    // The ink well can update its states while it is built; morphing then
    // would rebuild an ancestor of it during the build, so that waits for
    // the frame's end.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncShape();
      });
      return;
    }
    _syncShape();
  }

  // ListItemShapes.shapeForInteraction: pressed, then focused, then hovered.
  void _syncShape() {
    final states = _states.value;
    final target = states.contains(WidgetState.pressed)
        ? _pressedShape
        : states.contains(WidgetState.focused)
        ? _focusedShape
        : states.contains(WidgetState.hovered)
        ? _hoveredShape
        : _shape;
    if (m3eReducedMotionOf(context)) {
      _morph.snapTo(target);
    } else {
      _morph.animateTo(target, M3EMotionScheme.of(context).fastSpatial);
    }
  }

  void _toggle() {
    if (widget.enableHaptics) {
      M3EHaptics.selectionClick();
    }
    setState(() => _expanded = !_expanded);
  }

  void _select(T item) {
    widget.onChanged(item);
    _collapse();
  }

  void _collapse() => setState(() => _expanded = false);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final disableAnimations = m3eReducedMotionOf(context);
    // The theme's springs, as the KMP tile's; none under reduced motion.
    final motion = disableAnimations ? null : M3EMotionScheme.of(context);

    // ListItemDefaults.colors(): the leading and trailing content in
    // ItemLeadingIconColor and ItemTrailingIconColor, the ripple in the
    // content color (ItemLabelTextColor).
    final sideIcons = IconThemeData(color: cs.onSurfaceVariant);
    final rippleColor = cs.onSurface;

    // The kit's row type, as the KMP kit's setting rows: a listTitle title
    // over a supporting subtitle.
    final row = _ListItemLayout(
      // LeadingDecorator.
      leading: Padding(
        padding: const EdgeInsetsDirectional.only(end: _internalSpacing),
        child: IconTheme.merge(
          data: sideIcons,
          child: M3EIconBadge(widget.icon),
        ),
      ),
      content: Text(
        widget.title,
        style: context.m3eTypography.listTitle.copyWith(color: cs.onSurface),
      ),
      supporting: (widget.subtitle?.trim().isEmpty ?? true)
          ? null
          : Text(
              widget.subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.m3eTypography.supporting.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
      // TrailingDecorator.
      trailing: Padding(
        padding: const EdgeInsetsDirectional.only(start: _internalSpacing),
        child: IconTheme.merge(
          data: sideIcons,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Squeezed (by 200% text on a phone, say), the badge wraps its
              // text rather than overflow, as Compose's Row lets it.
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    widget.selectedBadgeLabel,
                    style: context.m3eTypography.label.copyWith(
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              M3ESpringTweenBuilder<double>(
                tween: Tween<double>(end: _expanded ? math.pi : 0.0),
                spring: motion?.defaultSpatial,
                builder: (context, angle, chevron) =>
                    Transform.rotate(angle: angle, child: chevron),
                child: const Icon(Icons.expand_more_rounded),
              ),
            ],
          ),
        ),
      ),
    );

    final options = Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: M3ESelectablePillGroup<T>(
        items: widget.items,
        selectedValue: widget.selectedValue,
        valueBuilder: widget.valueBuilder,
        labelBuilder: widget.labelBuilder,
        onSelected: _select,
        // Tapping the current option closes the tile too.
        onReselected: (_) => _collapse(),
        enableHaptics: widget.enableHaptics,
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A node of its own, as the KMP tile's header: the options below are
        // beside it, not in it.
        Semantics(
          container: true,
          expanded: _expanded,
          // InteractiveListItem: a transparent container clipped to the
          // morphing shape, clickable with Compose's ripple.
          child: AnimatedBuilder(
            animation: _morph.progress,
            builder: (context, child) => InkWell(
              onTap: _toggle,
              statesController: _states,
              // The ink well clips its ripple and state layers to this, and
              // updates them as it changes.
              customBorder: _morph.value,
              splashFactory: InkRipple.splashFactory,
              splashColor: rippleColor.withValues(
                alpha: _pressedStateLayerOpacity,
              ),
              highlightColor: Colors.transparent,
              focusColor: rippleColor.withValues(
                alpha: _focusStateLayerOpacity,
              ),
              hoverColor: rippleColor.withValues(
                alpha: _hoverStateLayerOpacity,
              ),
              child: child,
            ),
            // Marked for assistive tech as ListTile marked the row: a
            // button, enabled and not selected.
            child: Semantics(
              button: true,
              selected: false,
              enabled: true,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  _startPadding,
                  _topPadding,
                  _endPadding,
                  _bottomPadding,
                ),
                child: row,
              ),
            ),
          ),
        ),
        _ExpandVertically(visible: _expanded, motion: motion, child: options),
      ],
    );
  }
}

/// KMP's `AnimatedVisibility(expandVertically(expandFrom = Alignment.Top) +
/// fadeIn, shrinkVertically(shrinkTowards = Alignment.Top) + fadeOut)`:
/// [child] is revealed from the top down as it fades in, and hidden from
/// the bottom up as it fades out, the size with [motion]'s default spatial
/// spring and the opacity with its default effects spring, each from where
/// it is. Once hidden, [child] is not built. With no [motion] (reduced
/// motion) it shows and goes at once.
class _ExpandVertically extends StatefulWidget {
  const _ExpandVertically({
    required this.visible,
    required this.motion,
    required this.child,
  });

  final bool visible;
  final M3EMotionScheme? motion;
  final Widget child;

  @override
  State<_ExpandVertically> createState() => _ExpandVerticallyState();
}

class _ExpandVerticallyState extends State<_ExpandVertically>
    with TickerProviderStateMixin {
  // The share of the child's height shown, which the spatial spring may
  // take past either end, and its opacity.
  late final AnimationController _size = AnimationController.unbounded(
    vsync: this,
    value: widget.visible ? 1 : 0,
  );
  // Compose's expandVertically springs the clip's height in pixels, to
  // within 0.01px. This springs a share of the height, so the spring's
  // usual 0.01 would end it up to 1% short, a jump that shows: it ends
  // within a hundredth of that instead.
  static const double _sizeThreshold = 1e-4;

  late final AnimationController _alpha = AnimationController(
    vsync: this,
    value: widget.visible ? 1 : 0,
  );

  @override
  void didUpdateWidget(covariant _ExpandVertically oldWidget) {
    super.didUpdateWidget(oldWidget);
    final motion = widget.motion;
    final target = widget.visible ? 1.0 : 0.0;
    if (motion == null) {
      _size.value = target;
      _alpha.value = target;
      return;
    }
    if (widget.visible == oldWidget.visible) return;
    m3eAnimateSpring(
      _size,
      target,
      motion.defaultSpatial,
      visibilityThreshold: _sizeThreshold,
    );
    m3eAnimateSpring(_alpha, target, motion.defaultEffects);
  }

  @override
  void dispose() {
    _size.dispose();
    _alpha.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_size, _alpha]),
      builder: (context, child) {
        final hidden =
            !widget.visible && !_size.isAnimating && !_alpha.isAnimating;
        if (hidden) return const SizedBox(width: double.infinity);
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: math.max(_size.value, 0),
            child: Opacity(opacity: _alpha.value, child: child),
          ),
        );
      },
      child: widget.child,
    );
  }
}

enum _ListItemSlot { leading, content, supporting, trailing }

/// InteractiveListItemLayout: [leading] at the start, [trailing] at the end,
/// and [content] over [supporting] between them, each aligned on its own by
/// ListItemDefaults.verticalAlignment().
class _ListItemLayout
    extends SlottedMultiChildRenderObjectWidget<_ListItemSlot, RenderBox> {
  const _ListItemLayout({
    required this.leading,
    required this.trailing,
    required this.content,
    required this.supporting,
  });

  final Widget leading;
  final Widget trailing;
  final Widget content;
  final Widget? supporting;

  @override
  Iterable<_ListItemSlot> get slots => _ListItemSlot.values;

  @override
  Widget? childForSlot(_ListItemSlot slot) => switch (slot) {
    _ListItemSlot.leading => leading,
    _ListItemSlot.content => content,
    _ListItemSlot.supporting => supporting,
    _ListItemSlot.trailing => trailing,
  };

  @override
  _RenderListItemLayout createRenderObject(BuildContext context) =>
      _RenderListItemLayout(textDirection: Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderListItemLayout renderObject,
  ) {
    renderObject.textDirection = Directionality.of(context);
  }
}

typedef _ItemLayout = ({
  Size size,
  BoxConstraints contentConstraints,
  Offset leading,
  Offset trailing,
  Offset content,
  Offset supporting,
});

/// InteractiveListItemMeasurePolicy, without the overline the tile does not
/// use.
class _RenderListItemLayout extends RenderBox
    with SlottedContainerRenderObjectMixin<_ListItemSlot, RenderBox> {
  _RenderListItemLayout({required this._textDirection});

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox? get _leading => childForSlot(_ListItemSlot.leading);
  RenderBox? get _trailing => childForSlot(_ListItemSlot.trailing);
  RenderBox? get _content => childForSlot(_ListItemSlot.content);
  RenderBox? get _supporting => childForSlot(_ListItemSlot.supporting);

  // In reading order, as ListTile's, for painting, hit testing and the
  // label assistive tech reads out (not in the order the slots were filled).
  @override
  Iterable<RenderBox> get children => <RenderBox>[
    ?_leading,
    ?_content,
    ?_supporting,
    ?_trailing,
  ];

  /// The item's default minimum height less its top and bottom padding: one
  /// line, or two with supporting text. (Compose makes an item with
  /// supporting text of more than one line three lines tall; the tile's
  /// subtitle is one line.)
  static double _minHeight({required bool hasSupporting}) =>
      (hasSupporting ? _twoLineHeight : _oneLineHeight) -
      _topPadding -
      _bottomPadding;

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
    final content = _content;
    final supporting = _supporting;

    final leadingSize = leading == null
        ? Size.zero
        : layoutChild(leading, loose);
    final trailingSize = trailing == null
        ? Size.zero
        : layoutChild(trailing, _offset(loose, horizontal: -leadingSize.width));
    final sidesWidth = leadingSize.width + trailingSize.width;
    final contentConstraints = _offset(loose, horizontal: -sidesWidth);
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
              vertical: -contentSize.height,
            ),
          );

    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : sidesWidth + math.max(contentSize.width, supportingSize.width);
    final mainHeight = contentSize.height + supportingSize.height;
    // As Modifier.defaultMinSize: only when the parent sets no minimum.
    final minHeight = constraints.minHeight == 0
        ? math.min(
            _minHeight(hasSupporting: supporting != null),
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
      content: Offset(x(leadingSize.width, contentSize.width), mainY),
      supporting: Offset(
        x(leadingSize.width, supportingSize.width),
        mainY + contentSize.height,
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
        math.max(of(_content), of(_supporting)) +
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
    final content = _content;
    final supporting = _supporting;
    final contentHeight = content == null ? 0.0 : measure(content, remaining);
    final supportingHeight = supporting == null
        ? 0.0
        : measure(supporting, remaining);
    return math.max(
      math.max(
        math.max(leadingHeight, contentHeight + supportingHeight),
        trailingHeight,
      ),
      _minHeight(hasSupporting: supportingHeight > 0),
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
