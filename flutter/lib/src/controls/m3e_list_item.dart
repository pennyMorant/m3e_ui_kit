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
 * Modified for m3e_ui_kit: a Dart port of the Expressive ListItem and
 * SegmentedListItem of androidx.compose.material3 1.5.0 (ListItem.kt's
 * InteractiveListItem and its decorators, and ListItemDefaults.kt; the
 * layout is in m3e_list_item_layout.dart). The token values are inlined,
 * the springs are the theme's (M3EMotionScheme), dragging is a parameter as
 * Flutter has no interaction source, and the item changes at once when the
 * platform asks for reduced motion.
 */

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/m3e_motion.dart';
import '../theme/m3e_springs.dart';
import 'm3e_corner_shape.dart';
import 'm3e_list_item_layout.dart';

/// The shapes an [M3EListItem] morphs between: Compose's `ListItemShapes`.
///
/// When several states hold, the first of pressed, dragged, selected,
/// focused and hovered picks the shape.
@immutable
class M3EListItemShapes {
  /// Creates a set of shapes; each is Compose's default unless given.
  const M3EListItemShapes({
    this.shape = m3eListItemShape,
    this.selectedShape = m3eListItemActiveShape,
    this.pressedShape = m3eListItemActiveShape,
    this.focusedShape = m3eListItemActiveShape,
    this.hoveredShape = m3eListItemHoveredShape,
    this.draggedShape = m3eListItemActiveShape,
  });

  /// The shape at rest: 4dp corners.
  final M3ERoundedCornerShape shape;

  /// The shape while selected or checked: 16dp corners.
  final M3ERoundedCornerShape selectedShape;

  /// The shape while pressed: 16dp corners.
  final M3ERoundedCornerShape pressedShape;

  /// The shape while focused: 16dp corners.
  final M3ERoundedCornerShape focusedShape;

  /// The shape under a mouse: 12dp corners.
  final M3ERoundedCornerShape hoveredShape;

  /// The shape while dragged: 16dp corners.
  final M3ERoundedCornerShape draggedShape;

  /// These shapes with the given ones in place of their own.
  M3EListItemShapes copyWith({
    M3ERoundedCornerShape? shape,
    M3ERoundedCornerShape? selectedShape,
    M3ERoundedCornerShape? pressedShape,
    M3ERoundedCornerShape? focusedShape,
    M3ERoundedCornerShape? hoveredShape,
    M3ERoundedCornerShape? draggedShape,
  }) => M3EListItemShapes(
    shape: shape ?? this.shape,
    selectedShape: selectedShape ?? this.selectedShape,
    pressedShape: pressedShape ?? this.pressedShape,
    focusedShape: focusedShape ?? this.focusedShape,
    hoveredShape: hoveredShape ?? this.hoveredShape,
    draggedShape: draggedShape ?? this.draggedShape,
  );

  // ListItemShapes.shapeForInteraction.
  M3ERoundedCornerShape _resolve(
    Set<WidgetState> states, {
    required bool selected,
    required bool dragged,
  }) => states.contains(WidgetState.pressed)
      ? pressedShape
      : dragged
      ? draggedShape
      : selected
      ? selectedShape
      : states.contains(WidgetState.focused)
      ? focusedShape
      : states.contains(WidgetState.hovered)
      ? hoveredShape
      : shape;

  @override
  bool operator ==(Object other) =>
      other is M3EListItemShapes &&
      other.shape == shape &&
      other.selectedShape == selectedShape &&
      other.pressedShape == pressedShape &&
      other.focusedShape == focusedShape &&
      other.hoveredShape == hoveredShape &&
      other.draggedShape == draggedShape;

  @override
  int get hashCode => Object.hash(
    shape,
    selectedShape,
    pressedShape,
    focusedShape,
    hoveredShape,
    draggedShape,
  );
}

/// The colours of an [M3EListItem]'s parts in one state.
@immutable
class M3EListItemColorSet {
  /// Creates a set with a colour for each part.
  const M3EListItemColorSet({
    required this.container,
    required this.content,
    required this.leading,
    required this.trailing,
    required this.overline,
    required this.supporting,
  });

  const M3EListItemColorSet._on(this.container, Color on)
    : content = on,
      leading = on,
      trailing = on,
      overline = on,
      supporting = on;

  /// The item's fill.
  final Color container;

  /// The headline, and the ripple.
  final Color content;

  /// The leading content.
  final Color leading;

  /// The trailing content.
  final Color trailing;

  /// The overline text.
  final Color overline;

  /// The supporting text.
  final Color supporting;

  /// This set with the given colours in place of its own.
  M3EListItemColorSet copyWith({
    Color? container,
    Color? content,
    Color? leading,
    Color? trailing,
    Color? overline,
    Color? supporting,
  }) => M3EListItemColorSet(
    container: container ?? this.container,
    content: content ?? this.content,
    leading: leading ?? this.leading,
    trailing: trailing ?? this.trailing,
    overline: overline ?? this.overline,
    supporting: supporting ?? this.supporting,
  );

  @override
  bool operator ==(Object other) =>
      other is M3EListItemColorSet &&
      other.container == container &&
      other.content == content &&
      other.leading == leading &&
      other.trailing == trailing &&
      other.overline == overline &&
      other.supporting == supporting;

  @override
  int get hashCode =>
      Object.hash(container, content, leading, trailing, overline, supporting);
}

/// The colours of an [M3EListItem] in each state: Compose's
/// `ListItemColors`, its 24 colours as four sets.
@immutable
class M3EListItemColors {
  /// Creates the colours from a set for each state.
  const M3EListItemColors({
    required this.enabled,
    required this.disabled,
    required this.selected,
    required this.dragged,
  });

  /// At rest.
  final M3EListItemColorSet enabled;

  /// While the item is disabled, selected or not.
  final M3EListItemColorSet disabled;

  /// While selected or checked.
  final M3EListItemColorSet selected;

  /// While dragged.
  final M3EListItemColorSet dragged;

  /// These colours with the given sets in place of their own.
  M3EListItemColors copyWith({
    M3EListItemColorSet? enabled,
    M3EListItemColorSet? disabled,
    M3EListItemColorSet? selected,
    M3EListItemColorSet? dragged,
  }) => M3EListItemColors(
    enabled: enabled ?? this.enabled,
    disabled: disabled ?? this.disabled,
    selected: selected ?? this.selected,
    dragged: dragged ?? this.dragged,
  );

  @override
  bool operator ==(Object other) =>
      other is M3EListItemColors &&
      other.enabled == enabled &&
      other.disabled == disabled &&
      other.selected == selected &&
      other.dragged == dragged;

  @override
  int get hashCode => Object.hash(enabled, disabled, selected, dragged);
}

/// The defaults of [M3EListItem] and [M3ESegmentedListItem]: Compose's
/// `ListItemDefaults`.
abstract final class M3EListItemDefaults {
  /// 16dp at the sides, 10dp above and below.
  static const EdgeInsetsGeometry contentPadding =
      EdgeInsetsDirectional.fromSTEB(
        m3eListItemStartPadding,
        m3eListItemTopPadding,
        m3eListItemEndPadding,
        m3eListItemBottomPadding,
      );

  /// The space between two items of a segmented list: 2dp.
  static const double segmentedGap = 2;

  /// How high a dragged item is raised: Material's level 4, 8dp.
  static const double draggedElevation = 8;

  /// The shapes of item [index] of the [count] in a segmented list: the
  /// list's outer corners are 16dp, and the corners between items those of
  /// [defaultShapes].
  static M3EListItemShapes segmentedShapes(
    int index,
    int count, {
    M3EListItemShapes defaultShapes = const M3EListItemShapes(),
  }) {
    const outer = m3eListItemActiveShape;
    final base = defaultShapes.shape;
    final first = index == 0 || count == 1;
    final last = index == count - 1 || count == 1;
    if (!first && !last) return defaultShapes;
    return defaultShapes.copyWith(
      shape: M3ERoundedCornerShape(
        topStart: first ? outer.topStart : base.topStart,
        topEnd: first ? outer.topEnd : base.topEnd,
        bottomStart: last ? outer.bottomStart : base.bottomStart,
        bottomEnd: last ? outer.bottomEnd : base.bottomEnd,
        side: base.side,
      ),
    );
  }

  /// The colours in [scheme]: `onSurface` and `onSurfaceVariant` on
  /// `surface`, `onSecondaryContainer` on `secondaryContainer` while
  /// selected, `onTertiaryContainer` on `tertiaryContainer` while dragged,
  /// and `onSurface` at 38% while disabled.
  ///
  /// Compose gives a [M3ESegmentedListItem] the same colours, so its list
  /// stands out on a page or a sheet in `surfaceContainer`.
  static M3EListItemColors colors(ColorScheme scheme) => M3EListItemColors(
    enabled: M3EListItemColorSet(
      container: scheme.surface,
      content: scheme.onSurface,
      leading: scheme.onSurfaceVariant,
      trailing: scheme.onSurfaceVariant,
      overline: scheme.onSurfaceVariant,
      supporting: scheme.onSurfaceVariant,
    ),
    disabled: M3EListItemColorSet._on(
      scheme.surface,
      scheme.onSurface.withValues(alpha: 0.38),
    ),
    selected: M3EListItemColorSet._on(
      scheme.secondaryContainer,
      scheme.onSecondaryContainer,
    ),
    dragged: M3EListItemColorSet._on(
      scheme.tertiaryContainer,
      scheme.onTertiaryContainer,
    ),
  );
}

enum _ListItemRole { none, button, radio, checkbox }

/// Material 3 Expressive's list item: a port of Compose's `ListItem`.
///
/// A headline ([content]) with an optional [overline] above it, [supporting]
/// text under it, and [leading] and [trailing] content at the sides. It is
/// at least 56dp tall, 72 with one more line and 88 with two; in a taller
/// one the parts sit at the top instead of the middle.
///
/// There is a constructor for each of Compose's kinds. This one is a plain
/// row, or a button when [onPressed] is given; [M3EListItem.selectable] is
/// one choice of several, and [M3EListItem.checkable] turns on and off.
///
/// The item's corners round from 4dp to 12 under a mouse and to 16 while
/// selected, focused, pressed or dragged, on the theme's fast spatial
/// spring, and its colours change on the default effects spring; under
/// reduced motion both change at once.
///
/// Text and icons in the parts take the part's colour and text style:
/// `bodyLarge` for the headline, `bodyMedium` for the supporting text,
/// `labelSmall` for the overline and the trailing content, `titleMedium` for
/// the leading content. A checkbox, radio button, switch or icon button in
/// [leading] or [trailing] takes no more room than it is drawn in, as the
/// item's own padding makes up its touch target.
/// Flutter's [Switch] is still 40dp tall, which makes a one-line item 60;
/// in a [SizedBox] 32dp high, as it is drawn, the item keeps its 56.
///
/// For a list of connected items, see [M3ESegmentedListItem]. The kit's own
/// grouped rows are `M3ESegmentedCardList`'s.
class M3EListItem extends StatefulWidget {
  /// Creates a plain item, or a clickable one when [onPressed] is given.
  const M3EListItem({
    super.key,
    this.onPressed,
    this.onLongPress,
    this.enabled = true,
    this.dragged = false,
    this.leading,
    this.trailing,
    this.overline,
    this.supporting,
    this.shapes = const M3EListItemShapes(),
    this.colors,
    this.elevation = 0,
    this.draggedElevation = M3EListItemDefaults.draggedElevation,
    this.contentPadding = M3EListItemDefaults.contentPadding,
    this.focusNode,
    this.autofocus = false,
    required this.content,
  }) : selected = false,
       _role = onPressed == null ? _ListItemRole.none : _ListItemRole.button;

  /// Creates an item that is one choice of several, a radio button to
  /// assistive tech. [onPressed] is called also when it is already
  /// [selected].
  const M3EListItem.selectable({
    super.key,
    required this.selected,
    required VoidCallback this.onPressed,
    this.onLongPress,
    this.enabled = true,
    this.dragged = false,
    this.leading,
    this.trailing,
    this.overline,
    this.supporting,
    this.shapes = const M3EListItemShapes(),
    this.colors,
    this.elevation = 0,
    this.draggedElevation = M3EListItemDefaults.draggedElevation,
    this.contentPadding = M3EListItemDefaults.contentPadding,
    this.focusNode,
    this.autofocus = false,
    required this.content,
  }) : _role = _ListItemRole.radio;

  /// Creates an item that turns on and off, a checkbox to assistive tech.
  /// [onCheckedChange] is called with the new value.
  M3EListItem.checkable({
    super.key,
    required bool checked,
    required ValueChanged<bool> onCheckedChange,
    this.onLongPress,
    this.enabled = true,
    this.dragged = false,
    this.leading,
    this.trailing,
    this.overline,
    this.supporting,
    this.shapes = const M3EListItemShapes(),
    this.colors,
    this.elevation = 0,
    this.draggedElevation = M3EListItemDefaults.draggedElevation,
    this.contentPadding = M3EListItemDefaults.contentPadding,
    this.focusNode,
    this.autofocus = false,
    required this.content,
  }) : selected = checked,
       onPressed = (() => onCheckedChange(!checked)),
       _role = _ListItemRole.checkbox;

  /// Whether the item is selected, or checked.
  final bool selected;

  /// Called when the item is tapped; it takes no taps when null. It plays no
  /// haptic, as Compose's.
  final VoidCallback? onPressed;

  /// Called on a long press; needs [onPressed], as in Compose.
  final VoidCallback? onLongPress;

  /// Whether the item takes taps. When false it is drawn disabled, and
  /// assistive tech hears that it is.
  final bool enabled;

  /// Whether the item is being dragged, in a list the user can reorder:
  /// raised by [draggedElevation], in the dragged colours and shape.
  final bool dragged;

  /// Before the text, 12dp from it: an icon, an avatar or a control.
  final Widget? leading;

  /// After the text, 12dp from it: an icon, a short text or a control.
  final Widget? trailing;

  /// A small line above [content].
  final Widget? overline;

  /// Text under [content].
  final Widget? supporting;

  /// The shapes the item morphs between.
  final M3EListItemShapes shapes;

  /// The item's colours; [M3EListItemDefaults.colors] when null.
  final M3EListItemColors? colors;

  /// The item's shadow elevation at rest.
  final double elevation;

  /// The item's shadow elevation while [dragged].
  final double draggedElevation;

  /// The space around the item's content, which is part of its minimum
  /// height.
  final EdgeInsetsGeometry contentPadding;

  /// The item's focus node, when it takes taps.
  final FocusNode? focusNode;

  /// Whether the item takes the focus when it first shows.
  final bool autofocus;

  /// The headline.
  final Widget content;

  final _ListItemRole _role;

  @override
  State<M3EListItem> createState() => _M3EListItemState();
}

/// An item of a segmented list, whose items are connected cards with a small
/// gap between them: a port of Compose's `SegmentedListItem`.
///
/// An [M3EListItem] whose [shapes] are given, usually
/// [M3EListItemDefaults.segmentedShapes] for its place in the list; put
/// [M3EListItemDefaults.segmentedGap] between the items:
///
/// ```dart
/// Column(
///   spacing: M3EListItemDefaults.segmentedGap,
///   children: [
///     for (final (index, name) in names.indexed)
///       M3ESegmentedListItem(
///         shapes: M3EListItemDefaults.segmentedShapes(index, names.length),
///         onPressed: () => open(name),
///         content: Text(name),
///       ),
///   ],
/// )
/// ```
class M3ESegmentedListItem extends M3EListItem {
  /// Creates a plain item, or a clickable one when [onPressed] is given.
  const M3ESegmentedListItem({
    super.key,
    required super.shapes,
    super.onPressed,
    super.onLongPress,
    super.enabled,
    super.dragged,
    super.leading,
    super.trailing,
    super.overline,
    super.supporting,
    super.colors,
    super.elevation,
    super.draggedElevation,
    super.contentPadding,
    super.focusNode,
    super.autofocus,
    required super.content,
  });

  /// Creates an item that is one choice of several, as
  /// [M3EListItem.selectable].
  const M3ESegmentedListItem.selectable({
    super.key,
    required super.shapes,
    required super.selected,
    required super.onPressed,
    super.onLongPress,
    super.enabled,
    super.dragged,
    super.leading,
    super.trailing,
    super.overline,
    super.supporting,
    super.colors,
    super.elevation,
    super.draggedElevation,
    super.contentPadding,
    super.focusNode,
    super.autofocus,
    required super.content,
  }) : super.selectable();

  /// Creates an item that turns on and off, as [M3EListItem.checkable].
  M3ESegmentedListItem.checkable({
    super.key,
    required super.shapes,
    required super.checked,
    required super.onCheckedChange,
    super.onLongPress,
    super.enabled,
    super.dragged,
    super.leading,
    super.trailing,
    super.overline,
    super.supporting,
    super.colors,
    super.elevation,
    super.draggedElevation,
    super.contentPadding,
    super.focusNode,
    super.autofocus,
    required super.content,
  }) : super.checkable();
}

/// Six colours at once, each through Oklab as Compose's animateColor.
class _ColorSetTween extends Tween<M3EListItemColorSet> {
  _ColorSetTween({super.end});

  @override
  M3EListItemColorSet lerp(double t) {
    final a = begin!;
    final b = end!;
    if (a == b) return b;
    Color mix(Color from, Color to) => M3EColorTween.lerpOklab(from, to, t);
    return M3EListItemColorSet(
      container: mix(a.container, b.container),
      content: mix(a.content, b.content),
      leading: mix(a.leading, b.leading),
      trailing: mix(a.trailing, b.trailing),
      overline: mix(a.overline, b.overline),
      supporting: mix(a.supporting, b.supporting),
    );
  }
}

class _M3EListItemState extends State<M3EListItem>
    with SingleTickerProviderStateMixin {
  final WidgetStatesController _states = WidgetStatesController();
  late final M3EListItemShapeMorph _morph = M3EListItemShapeMorph(
    this,
    _targetShape,
  );

  M3ERoundedCornerShape get _targetShape => widget.shapes._resolve(
    widget.onPressed == null ? const {} : _states.value,
    selected: widget.selected,
    dragged: widget.dragged,
  );

  @override
  void initState() {
    super.initState();
    _states.addListener(_statesChanged);
  }

  @override
  void didUpdateWidget(M3EListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    // `key(this)` in shapeForInteraction: new shapes start over, unanimated.
    if (widget.shapes != oldWidget.shapes) {
      _morph.snapTo(_targetShape);
    } else {
      _syncShape();
    }
  }

  void _statesChanged() {
    // The ink well can update its states while it is built; morphing then
    // would rebuild an ancestor of it during the build.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncShape();
      });
      return;
    }
    _syncShape();
  }

  void _syncShape() {
    if (m3eReducedMotionOf(context)) {
      _morph.snapTo(_targetShape);
    } else {
      _morph.animateTo(_targetShape, M3EMotionScheme.of(context).fastSpatial);
    }
  }

  @override
  void dispose() {
    _states.dispose();
    _morph.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final motion = m3eReducedMotionOf(context)
        ? null
        : M3EMotionScheme.of(context);
    final colors =
        widget.colors ?? M3EListItemDefaults.colors(theme.colorScheme);
    final colorSet = !widget.enabled
        ? colors.disabled
        : widget.dragged
        ? colors.dragged
        : widget.selected
        ? colors.selected
        : colors.enabled;

    final item = M3ESpringTweenBuilder<M3EListItemColorSet>(
      tween: _ColorSetTween(end: colorSet),
      spring: motion?.defaultEffects,
      builder: (context, colors, _) => M3ESpringTweenBuilder<double>(
        tween: Tween<double>(
          end: widget.dragged ? widget.draggedElevation : widget.elevation,
        ),
        spring: motion?.fastSpatial,
        builder: (context, elevation, _) => AnimatedBuilder(
          animation: _morph.progress,
          builder: (context, content) => Material(
            color: colors.container,
            elevation: elevation < 0 ? 0 : elevation,
            shape: _morph.value,
            clipBehavior: Clip.antiAlias,
            // The springs are the animation: Material adds none of its own.
            animationDuration: Duration.zero,
            child: content,
          ),
          child: _clickable(colors, _layout(context, theme, colors)),
        ),
      ),
    );

    final interactive = widget.onPressed != null;
    final selectable = widget._role == _ListItemRole.radio;
    return Semantics(
      container: true,
      enabled: interactive || !widget.enabled ? widget.enabled : null,
      button: widget._role == _ListItemRole.button ? true : null,
      selected: selectable ? widget.selected : null,
      checked: widget._role == _ListItemRole.checkbox || selectable
          ? widget.selected
          : null,
      inMutuallyExclusiveGroup: selectable ? true : null,
      child: item,
    );
  }

  Widget _clickable(M3EListItemColorSet colors, Widget content) {
    if (widget.onPressed == null) return content;
    final ripple = colors.content.withValues(alpha: 1);
    return InkWell(
      onTap: widget.enabled ? widget.onPressed : null,
      onLongPress: widget.enabled ? widget.onLongPress : null,
      canRequestFocus: widget.enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      statesController: _states,
      splashFactory: InkRipple.splashFactory,
      splashColor: ripple.withValues(alpha: m3eListItemPressedOpacity),
      highlightColor: Colors.transparent,
      focusColor: ripple.withValues(alpha: m3eListItemFocusOpacity),
      hoverColor: ripple.withValues(alpha: m3eListItemHoverOpacity),
      child: content,
    );
  }

  Widget _layout(
    BuildContext context,
    ThemeData theme,
    M3EListItemColorSet colors,
  ) {
    final text = theme.textTheme;
    // ProvideContentColorTextStyle.
    Widget part(Widget child, Color color, TextStyle? style) => IconTheme.merge(
      data: IconThemeData(color: color),
      child: DefaultTextStyle.merge(
        style: (style ?? const TextStyle()).copyWith(color: color),
        child: child,
      ),
    );
    // LeadingDecorator and TrailingDecorator: the item's padding is part of
    // a control's touch target, so the control takes no more than its size.
    // (Outside `part`: a Theme brings an icon theme of its own.)
    Widget side(Widget child) => Theme(
      data: theme.copyWith(
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        checkboxTheme: theme.checkboxTheme.copyWith(
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: _controlDensity,
        ),
        switchTheme: theme.switchTheme.copyWith(
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: EdgeInsets.zero,
        ),
        radioTheme: theme.radioTheme.copyWith(
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: _controlDensity,
        ),
      ),
      child: child,
    );

    final leading = widget.leading;
    final trailing = widget.trailing;
    final overline = widget.overline;
    final supporting = widget.supporting;
    return Padding(
      padding: widget.contentPadding,
      child: M3EListItemLayout(
        verticalPadding: widget.contentPadding.vertical,
        leading: leading == null
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: m3eListItemInternalSpacing,
                ),
                child: side(part(leading, colors.leading, text.titleMedium)),
              ),
        trailing: trailing == null
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: m3eListItemInternalSpacing,
                ),
                child: side(part(trailing, colors.trailing, text.labelSmall)),
              ),
        overline: overline == null
            ? null
            : part(overline, colors.overline, text.labelSmall),
        supporting: supporting == null
            ? null
            : part(supporting, colors.supporting, text.bodyMedium),
        content: part(widget.content, colors.content, text.bodyLarge),
      ),
    );
  }
}

/// Makes Flutter's 40dp checkbox and radio button 24dp, which is what
/// Compose's are without a minimum touch target: 20dp and 2dp around it.
const VisualDensity _controlDensity = VisualDensity(
  horizontal: VisualDensity.minimumDensity,
  vertical: VisualDensity.minimumDensity,
);
