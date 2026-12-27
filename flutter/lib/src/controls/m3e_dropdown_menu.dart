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
 * Modified for m3e_ui_kit: a Dart port of the Expressive menus of
 * androidx.compose.material3 1.5.0 (Menu.kt's DropdownMenuPopup,
 * DropdownMenuGroup, DropdownMenuItem, SelectableDropdownMenuItem and
 * CheckableDropdownMenuItem, MenuDefaults, and internal/MenuPosition.kt).
 * The popup is Flutter's RawMenuAnchor. The token values are inlined, the
 * springs are the theme's (M3EMotionScheme), the groups and items work out
 * their shapes from their place, a menu taller than the screen scrolls, and
 * everything changes at once when the platform asks for reduced motion.
 */

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../primitives/m3e_touch_target.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_springs.dart';
import 'm3e_corner_shape.dart';
import 'm3e_list_item_layout.dart';

// DropdownMenuItemDefaultMinWidth and DropdownMenuItemDefaultMaxWidth.
const double _itemMinWidth = 112;
const double _itemMaxWidth = 280;
// SegmentedMenuTokens.Item: an item's minimum height as drawn.
const double _itemMinHeight = 44;
// DropdownMenuSelectableItemPadding, and its vertical padding with
// supporting text.
const double _itemOuterPadding = 4;
const double _supportingOuterPadding = 2;
// DropdownMenuItemHorizontalPadding and SelectableItemVerticalPadding.
const double _itemPadding = 12;
// MenuDefaults.itemHorizontalArrangement's spacing.
const double _itemSpacing = 8;
// SegmentedMenuTokens.ItemLeadingIconSize and ItemTrailingIconSize.
const double _iconSize = 20;
// DropdownMenuGroupVerticalPadding and DropdownMenuGroupDefaultMinHeight.
const double _groupVerticalPadding = 2;
const double _labelMinHeight = 32;
// MenuVerticalMargin and MenuHorizontalMargin.
const double _verticalMargin = 48;
const double _horizontalMargin = 8;
// ClosedScaleTarget.
const double _closedScale = 0.8;

const M3ECornerSize _extraSmall = M3ECornerSize.dp(4);
const M3ECornerSize _small = M3ECornerSize.dp(8);
const M3ECornerSize _medium = M3ECornerSize.dp(12);
const M3ECornerSize _large = M3ECornerSize.dp(16);

/// Where a menu opens beside its anchor: Compose's `MenuAnchorPosition`.
/// When there is no room there, it opens on the other side.
enum M3EMenuAnchorPosition {
  /// Under the anchor, their start edges in line.
  below,

  /// Over the anchor, their start edges in line.
  above,

  /// Before the anchor in the reading direction, their tops in line.
  start,

  /// After the anchor in the reading direction, their tops in line, as a
  /// submenu.
  end,
}

/// The shapes a menu item morphs between: Compose's `MenuItemShapes`.
@immutable
class M3EMenuItemShapes {
  /// Creates a set of shapes; each is Compose's default unless given.
  const M3EMenuItemShapes({
    this.shape = const M3ERoundedCornerShape.all(_extraSmall),
    this.selectedShape = const M3ERoundedCornerShape.all(_medium),
  });

  /// The shape while not selected.
  final M3ERoundedCornerShape shape;

  /// The shape while selected or checked: 12dp corners.
  final M3ERoundedCornerShape selectedShape;

  @override
  bool operator ==(Object other) =>
      other is M3EMenuItemShapes &&
      other.shape == shape &&
      other.selectedShape == selectedShape;

  @override
  int get hashCode => Object.hash(shape, selectedShape);
}

/// The shapes a menu group morphs between: Compose's `MenuGroupShapes`.
@immutable
class M3EMenuGroupShapes {
  /// Creates a set of shapes; each is Compose's default unless given.
  const M3EMenuGroupShapes({
    this.shape = const M3ERoundedCornerShape.all(_large),
    this.inactiveShape = const M3ERoundedCornerShape.all(_small),
  });

  /// The group's shape.
  final M3ERoundedCornerShape shape;

  /// The shape once a mouse has left the group: 8dp corners.
  final M3ERoundedCornerShape inactiveShape;

  @override
  bool operator ==(Object other) =>
      other is M3EMenuGroupShapes &&
      other.shape == shape &&
      other.inactiveShape == inactiveShape;

  @override
  int get hashCode => Object.hash(shape, inactiveShape);
}

/// The colours of a menu item: Compose's `MenuItemColors` and
/// `SelectableMenuItemColors`.
@immutable
class M3EMenuItemColors {
  /// Creates the colours.
  const M3EMenuItemColors({
    required this.containerColor,
    required this.textColor,
    required this.iconColor,
    required this.disabledColor,
    required this.selectedContainerColor,
    required this.selectedColor,
  });

  /// The item's fill, also while disabled.
  final Color containerColor;

  /// The item's text.
  final Color textColor;

  /// The leading icon and the trailing content.
  final Color iconColor;

  /// The text, icon and trailing content while disabled.
  final Color disabledColor;

  /// The item's fill while selected or checked.
  final Color selectedContainerColor;

  /// The text, icon and trailing content while selected or checked.
  final Color selectedColor;

  /// These colours with the given ones in place of their own.
  M3EMenuItemColors copyWith({
    Color? containerColor,
    Color? textColor,
    Color? iconColor,
    Color? disabledColor,
    Color? selectedContainerColor,
    Color? selectedColor,
  }) => M3EMenuItemColors(
    containerColor: containerColor ?? this.containerColor,
    textColor: textColor ?? this.textColor,
    iconColor: iconColor ?? this.iconColor,
    disabledColor: disabledColor ?? this.disabledColor,
    selectedContainerColor:
        selectedContainerColor ?? this.selectedContainerColor,
    selectedColor: selectedColor ?? this.selectedColor,
  );

  @override
  bool operator ==(Object other) =>
      other is M3EMenuItemColors &&
      other.containerColor == containerColor &&
      other.textColor == textColor &&
      other.iconColor == iconColor &&
      other.disabledColor == disabledColor &&
      other.selectedContainerColor == selectedContainerColor &&
      other.selectedColor == selectedColor;

  @override
  int get hashCode => Object.hash(
    containerColor,
    textColor,
    iconColor,
    disabledColor,
    selectedContainerColor,
    selectedColor,
  );
}

/// The defaults of [M3EDropdownMenu] and its parts: Compose's
/// `MenuDefaults`.
abstract final class M3EDropdownMenuDefaults {
  /// The space between two groups: 2dp.
  static const double groupSpacing = 2;

  /// The space around a [Divider] between two items of a group.
  static const EdgeInsetsGeometry dividerPadding = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 2,
  );

  /// The shapes of item [index] of the [count] in a group: 12dp at the
  /// group's top and bottom, 4dp between items. A lone item's are all 4dp.
  static M3EMenuItemShapes itemShapes(int index, int count) =>
      M3EMenuItemShapes(
        shape: _connected(
          index,
          count,
          _medium,
          _extraSmall,
          lone: _extraSmall,
        ),
      );

  /// The shapes of group [index] of the [count] in a menu: 16dp at the
  /// menu's top and bottom, 8dp between groups.
  static M3EMenuGroupShapes groupShapes(int index, int count) =>
      M3EMenuGroupShapes(
        shape: _connected(index, count, _large, _small, lone: _large),
      );

  static M3ERoundedCornerShape _connected(
    int index,
    int count,
    M3ECornerSize outer,
    M3ECornerSize inner, {
    required M3ECornerSize lone,
  }) {
    if (count <= 1) return M3ERoundedCornerShape.all(lone);
    final top = index == 0 ? outer : inner;
    final bottom = index == count - 1 ? outer : inner;
    return M3ERoundedCornerShape(
      topStart: top,
      topEnd: top,
      bottomStart: bottom,
      bottomEnd: bottom,
    );
  }

  /// A group's fill in [scheme]: `surfaceContainerLow`, or
  /// `tertiaryContainer` in a [vibrant] menu.
  static Color groupContainerColor(
    ColorScheme scheme, {
    bool vibrant = false,
  }) => vibrant ? scheme.tertiaryContainer : scheme.surfaceContainerLow;

  /// An item's colours in [scheme]: a selected one is on
  /// `tertiaryContainer`, or on `tertiary` in a [vibrant] menu.
  static M3EMenuItemColors itemColors(
    ColorScheme scheme, {
    bool vibrant = false,
  }) => vibrant
      ? M3EMenuItemColors(
          containerColor: scheme.tertiaryContainer,
          textColor: scheme.onTertiaryContainer,
          iconColor: scheme.onTertiaryContainer,
          disabledColor: scheme.onTertiaryContainer.withValues(alpha: 0.38),
          selectedContainerColor: scheme.tertiary,
          selectedColor: scheme.onTertiary,
        )
      : M3EMenuItemColors(
          containerColor: scheme.surfaceContainerLow,
          textColor: scheme.onSurface,
          iconColor: scheme.onSurfaceVariant,
          disabledColor: scheme.onSurface.withValues(alpha: 0.38),
          selectedContainerColor: scheme.tertiaryContainer,
          selectedColor: scheme.onTertiaryContainer,
        );
}

/// Material 3 Expressive's menu: a port of Compose's `DropdownMenuPopup`.
///
/// It opens beside [child] when [controller] is told to, and holds one or
/// more [groups] ([M3EDropdownMenuGroup]), each a card of its own:
///
/// ```dart
/// final menu = MenuController();
///
/// M3EDropdownMenu(
///   controller: menu,
///   groups: [
///     M3EDropdownMenuGroup(
///       children: [
///         M3EDropdownMenuItem(
///           onPressed: edit,
///           leadingIcon: const Icon(Icons.edit),
///           child: const Text('Edit'),
///         ),
///       ],
///     ),
///   ],
///   child: IconButton(
///     onPressed: menu.open,
///     icon: const Icon(Icons.more_vert),
///   ),
/// )
/// ```
///
/// The menu grows from 80% out of the side by its anchor as it fades in,
/// and goes the same way, on the theme's fast springs; at once under reduced
/// motion. It keeps 8dp from the sides of the screen and 48dp from its top
/// and bottom, and scrolls when it is taller than that.
///
/// A tap outside, the back button and the escape key close it; so does an
/// item, unless it says otherwise. The arrow keys move through the items.
class M3EDropdownMenu extends StatefulWidget {
  /// Creates a menu anchored to [child].
  const M3EDropdownMenu({
    super.key,
    required this.controller,
    required this.groups,
    this.position = M3EMenuAnchorPosition.below,
    this.offset = Offset.zero,
    this.vibrant = false,
    this.useRootOverlay = false,
    this.onOpen,
    this.onClose,
    required this.child,
  });

  /// Opens and closes the menu.
  final MenuController controller;

  /// The menu's cards, top to bottom, usually [M3EDropdownMenuGroup]s.
  final List<Widget> groups;

  /// Which side of the anchor the menu opens on.
  final M3EMenuAnchorPosition position;

  /// Moves the menu from its [position]; the horizontal part is mirrored
  /// right to left.
  final Offset offset;

  /// Whether the menu is in the vibrant colours, on `tertiaryContainer`.
  final bool vibrant;

  /// Whether the menu shows in the root overlay, over a shell's navigation
  /// bar, say, rather than in the nearest one.
  final bool useRootOverlay;

  /// Called when the menu opens.
  final VoidCallback? onOpen;

  /// Called when the menu starts to close.
  final VoidCallback? onClose;

  /// What the menu opens beside, often the button that opens it.
  final Widget child;

  @override
  State<M3EDropdownMenu> createState() => _M3EDropdownMenuState();
}

class _M3EDropdownMenuState extends State<M3EDropdownMenu>
    with TickerProviderStateMixin {
  late final AnimationController _opacity = AnimationController(vsync: this);
  late final AnimationController _scale = AnimationController.unbounded(
    vsync: this,
    value: _closedScale,
  );
  final FocusScopeNode _focus = FocusScopeNode(debugLabel: 'M3EDropdownMenu');
  bool _open = false;

  void _openRequested(Offset? position, VoidCallback showOverlay) {
    // Asked for again while it closes: come back from where it is.
    if (!widget.controller.isOpen) showOverlay();
    if (_open) return;
    setState(() => _open = true);
    _animate(1, 1);
    widget.onOpen?.call();
    // The menu takes the focus, so the arrow and escape keys work in it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _open && _focus.context != null) _focus.requestFocus();
    });
  }

  void _closeRequested(VoidCallback hideOverlay) {
    if (!_open) return;
    setState(() => _open = false);
    widget.onClose?.call();
    _animate(0, _closedScale).whenComplete(() {
      if (mounted && !_open) hideOverlay();
    });
  }

  Future<void> _animate(double opacity, double scale) async {
    if (m3eReducedMotionOf(context)) {
      _opacity.value = opacity;
      _scale.value = scale;
      return;
    }
    final motion = M3EMotionScheme.of(context);
    // The popup goes once both have come to rest, as Compose's does.
    await Future.wait([
      m3eAnimateSpring(_opacity, opacity, motion.fastEffects),
      m3eAnimateSpring(_scale, scale, motion.fastSpatial),
    ]);
  }

  @override
  void dispose() {
    _opacity.dispose();
    _scale.dispose();
    _focus.dispose();
    super.dispose();
  }

  Widget _overlay(BuildContext context, RawMenuOverlayInfo info) {
    return _MenuPopupLayout(
      anchor: info.anchorRect,
      position: widget.position,
      offset: widget.offset,
      textDirection: Directionality.of(context),
      scale: _scale,
      child: FadeTransition(
        opacity: _opacity,
        child: IgnorePointer(
          ignoring: !_open,
          child: TapRegion(
            groupId: info.tapRegionGroupId,
            onTapOutside: (_) => widget.controller.close(),
            child: PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) widget.controller.close();
              },
              child: Actions(
                actions: {
                  DismissIntent: DismissMenuAction(
                    controller: widget.controller,
                  ),
                },
                child: Shortcuts(
                  shortcuts: const {
                    SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
                    SingleActivator(LogicalKeyboardKey.arrowDown):
                        DirectionalFocusIntent(TraversalDirection.down),
                    SingleActivator(LogicalKeyboardKey.arrowUp):
                        DirectionalFocusIntent(TraversalDirection.up),
                  },
                  child: FocusScope(
                    node: _focus,
                    child: _MenuScope(
                      vibrant: widget.vibrant,
                      close: widget.controller.close,
                      child: _MenuGroups(groups: widget.groups),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => RawMenuAnchor(
    controller: widget.controller,
    // As Compose's focusable popup: the tap that closes it does no more.
    consumeOutsideTaps: true,
    useRootOverlay: widget.useRootOverlay,
    onOpenRequested: _openRequested,
    onCloseRequested: _closeRequested,
    overlayBuilder: _overlay,
    child: widget.child,
  );
}

/// What a menu tells its groups and items.
class _MenuScope extends InheritedWidget {
  const _MenuScope({
    required this.vibrant,
    required this.close,
    required super.child,
  });

  final bool vibrant;
  final VoidCallback close;

  static _MenuScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_MenuScope>();

  @override
  bool updateShouldNotify(_MenuScope oldWidget) => vibrant != oldWidget.vibrant;
}

/// A group's place in its menu, or an item's in its group.
class _MenuPlace extends InheritedWidget {
  const _MenuPlace({
    required this.index,
    required this.count,
    required super.child,
  });

  final int index;
  final int count;

  @override
  bool updateShouldNotify(_MenuPlace oldWidget) =>
      index != oldWidget.index || count != oldWidget.count;
}

/// The groups in a column as wide as the widest, which scrolls when it is
/// taller than its room.
class _MenuGroups extends StatefulWidget {
  const _MenuGroups({required this.groups});

  final List<Widget> groups;

  @override
  State<_MenuGroups> createState() => _MenuGroupsState();
}

class _MenuGroupsState extends State<_MenuGroups> {
  bool _overflows = false;

  @override
  Widget build(BuildContext context) {
    final groups = widget.groups;
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) {
        final overflows = notification.metrics.maxScrollExtent > 0;
        if (overflows != _overflows) setState(() => _overflows = overflows);
        return false;
      },
      child: SingleChildScrollView(
        // Unclipped while it fits, for the cards' shadows.
        clipBehavior: _overflows ? Clip.hardEdge : Clip.none,
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: M3EDropdownMenuDefaults.groupSpacing,
            children: [
              for (final (index, group) in groups.indexed)
                _MenuPlace(index: index, count: groups.length, child: group),
            ],
          ),
        ),
      ),
    );
  }
}

/// A card of items in an [M3EDropdownMenu]: a port of Compose's
/// `DropdownMenuGroup`.
///
/// Its [children] are [M3EDropdownMenuItem]s, with an
/// [M3EDropdownMenuLabel] over them, or a [Divider] between, when wanted.
/// The group takes its corners from its place in the menu, and its items
/// theirs from their place among its items. Under a mouse, a group the
/// pointer has left draws its corners in to 8dp.
class M3EDropdownMenuGroup extends StatefulWidget {
  /// Creates a group of [children].
  const M3EDropdownMenuGroup({
    super.key,
    this.shapes,
    this.containerColor,
    this.elevation = 3,
    required this.children,
  });

  /// The group's shapes; [M3EDropdownMenuDefaults.groupShapes] for its place
  /// in the menu when null.
  final M3EMenuGroupShapes? shapes;

  /// The group's fill; [M3EDropdownMenuDefaults.groupContainerColor] when
  /// null.
  final Color? containerColor;

  /// The group's shadow elevation: 3dp by default.
  final double elevation;

  /// The items, top to bottom.
  final List<Widget> children;

  @override
  State<M3EDropdownMenuGroup> createState() => _M3EDropdownMenuGroupState();
}

class _M3EDropdownMenuGroupState extends State<M3EDropdownMenuGroup> {
  bool _left = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final place = context.dependOnInheritedWidgetOfExactType<_MenuPlace>();
    final shapes =
        widget.shapes ??
        M3EDropdownMenuDefaults.groupShapes(
          place?.index ?? 0,
          place?.count ?? 1,
        );
    final count = widget.children.whereType<M3EDropdownMenuItem>().length;
    var index = 0;
    return MouseRegion(
      opaque: false,
      onEnter: (_) => setState(() => _left = false),
      onExit: (_) => setState(() => _left = true),
      child: _ShapeMorph(
        shape: _left ? shapes.inactiveShape : shapes.shape,
        shapesKey: shapes,
        builder: (context, shape, child) => Material(
          color:
              widget.containerColor ??
              M3EDropdownMenuDefaults.groupContainerColor(
                cs,
                vibrant: _MenuScope.of(context)?.vibrant ?? false,
              ),
          elevation: widget.elevation,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          animationDuration: Duration.zero,
          child: child,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: _groupVerticalPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final child in widget.children)
                child is M3EDropdownMenuItem
                    ? _MenuPlace(index: index++, count: count, child: child)
                    : child,
            ],
          ),
        ),
      ),
    );
  }
}

/// A heading over the items of an [M3EDropdownMenuGroup]: Compose's
/// `MenuDefaults.DropdownMenuGroupLabel`, `labelLarge` text at least 32dp
/// high.
class M3EDropdownMenuLabel extends StatelessWidget {
  /// Creates a heading showing [child], usually a [Text].
  const M3EDropdownMenuLabel({super.key, required this.child});

  /// The heading.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vibrant = _MenuScope.of(context)?.vibrant ?? false;
    return Semantics(
      header: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: _itemMinWidth,
          maxWidth: _itemMaxWidth,
          minHeight: _labelMinHeight,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: DefaultTextStyle.merge(
              style: theme.textTheme.labelLarge?.copyWith(
                color: vibrant
                    ? theme.colorScheme.onTertiaryContainer
                    : theme.colorScheme.onSurface,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

enum _MenuItemRole { button, radio, checkbox }

/// An item of an [M3EDropdownMenuGroup]: a port of Compose's Expressive
/// `DropdownMenuItem`, and with [M3EDropdownMenuItem.selectable] and
/// [M3EDropdownMenuItem.checkable] its `SelectableDropdownMenuItem` and
/// `CheckableDropdownMenuItem`.
///
/// It is drawn 44dp high in a 48dp touch target, 112 to 280dp wide, with
/// `labelLarge` text. A selected item changes to 12dp corners and the
/// selected colours. It plays no haptic, as Compose's.
class M3EDropdownMenuItem extends StatefulWidget {
  /// Creates an item that does something.
  const M3EDropdownMenuItem({
    super.key,
    required this.onPressed,
    this.leadingIcon,
    this.trailing,
    this.supportingText,
    this.shapes,
    this.colors,
    this.closeOnActivate = true,
    required this.child,
  }) : selected = false,
       selectedLeadingIcon = null,
       _role = _MenuItemRole.button;

  /// Creates an item that is one choice of several, a radio button to
  /// assistive tech. It is disabled when [onPressed] is null.
  const M3EDropdownMenuItem.selectable({
    super.key,
    required this.selected,
    required this.onPressed,
    this.leadingIcon,
    this.selectedLeadingIcon,
    this.trailing,
    this.supportingText,
    this.shapes,
    this.colors,
    this.closeOnActivate = true,
    required this.child,
  }) : _role = _MenuItemRole.radio;

  /// Creates an item that turns on and off, a checkbox to assistive tech.
  /// [onCheckedChange] is called with the new value; the item is disabled
  /// when it is null. The menu stays open unless [closeOnActivate].
  M3EDropdownMenuItem.checkable({
    super.key,
    required bool checked,
    required ValueChanged<bool>? onCheckedChange,
    this.leadingIcon,
    Widget? checkedLeadingIcon,
    this.trailing,
    this.supportingText,
    this.shapes,
    this.colors,
    this.closeOnActivate = false,
    required this.child,
  }) : selected = checked,
       selectedLeadingIcon = checkedLeadingIcon,
       onPressed = onCheckedChange == null
           ? null
           : (() => onCheckedChange(!checked)),
       _role = _MenuItemRole.checkbox;

  /// Whether the item is selected, or checked.
  final bool selected;

  /// Called when the item is tapped; it is disabled when null.
  final VoidCallback? onPressed;

  /// The icon before the text, 20dp unless it sets its own size.
  final Widget? leadingIcon;

  /// The icon before the text while selected, in place of [leadingIcon]. With
  /// no [leadingIcon] it opens and fades in, usually a check mark.
  final Widget? selectedLeadingIcon;

  /// Content at the end: a 20dp icon, or a short text such as a shortcut.
  final Widget? trailing;

  /// A line under the text, in `bodyMedium`.
  final Widget? supportingText;

  /// The item's shapes; [M3EDropdownMenuDefaults.itemShapes] for its place in
  /// the group when null.
  final M3EMenuItemShapes? shapes;

  /// The item's colours; [M3EDropdownMenuDefaults.itemColors] when null.
  final M3EMenuItemColors? colors;

  /// Whether a tap closes the menu, before [onPressed] is called.
  final bool closeOnActivate;

  /// The item's text.
  final Widget child;

  final _MenuItemRole _role;

  @override
  State<M3EDropdownMenuItem> createState() => _M3EDropdownMenuItemState();
}

class _M3EDropdownMenuItemState extends State<M3EDropdownMenuItem> {
  void _activate() {
    if (widget.closeOnActivate) _MenuScope.of(context)?.close();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final motion = m3eReducedMotionOf(context)
        ? null
        : M3EMotionScheme.of(context);
    final place = context.dependOnInheritedWidgetOfExactType<_MenuPlace>();
    final shapes =
        widget.shapes ??
        M3EDropdownMenuDefaults.itemShapes(
          place?.index ?? 0,
          place?.count ?? 1,
        );
    final colors =
        widget.colors ??
        M3EDropdownMenuDefaults.itemColors(
          theme.colorScheme,
          vibrant: _MenuScope.of(context)?.vibrant ?? false,
        );
    final enabled = widget.onPressed != null;
    final selected = widget.selected;
    final textColor = !enabled
        ? colors.disabledColor
        : selected
        ? colors.selectedColor
        : colors.textColor;
    final iconColor = !enabled
        ? colors.disabledColor
        : selected
        ? colors.selectedColor
        : colors.iconColor;
    // The surface's content colour, which its ripple takes.
    final ripple = selected ? colors.selectedColor : colors.textColor;

    final surface = M3ESpringTweenBuilder<Color?>(
      tween: M3EColorTween(
        end: enabled && selected
            ? colors.selectedContainerColor
            : colors.containerColor,
      ),
      spring: motion?.fastEffects,
      builder: (context, container, content) => _ShapeMorph(
        shape: selected ? shapes.selectedShape : shapes.shape,
        shapesKey: shapes,
        builder: (context, shape, content) => Material(
          color: container,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          animationDuration: Duration.zero,
          child: content,
        ),
        child: content,
      ),
      child: InkWell(
        onTap: enabled ? _activate : null,
        canRequestFocus: enabled,
        splashFactory: InkRipple.splashFactory,
        splashColor: ripple.withValues(alpha: m3eListItemPressedOpacity),
        highlightColor: Colors.transparent,
        focusColor: ripple.withValues(alpha: m3eListItemFocusOpacity),
        hoverColor: ripple.withValues(alpha: m3eListItemHoverOpacity),
        child: _content(theme.textTheme, motion, textColor, iconColor),
      ),
    );

    final radio = widget._role == _MenuItemRole.radio;
    final checkbox = widget._role == _MenuItemRole.checkbox;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: _itemOuterPadding,
        vertical: widget.supportingText == null ? 0 : _supportingOuterPadding,
      ),
      child: Semantics(
        container: true,
        enabled: enabled,
        button: radio || checkbox ? null : true,
        selected: radio ? selected : null,
        checked: radio || checkbox ? selected : null,
        inMutuallyExclusiveGroup: radio ? true : null,
        child: M3ETouchTarget(
          minSize: M3ETouchTarget.minSizeOf(context),
          child: surface,
        ),
      ),
    );
  }

  Widget _content(
    TextTheme text,
    M3EMotionScheme? motion,
    Color textColor,
    Color iconColor,
  ) {
    Widget side(Widget child, {TextStyle? style}) => IconTheme.merge(
      data: IconThemeData(color: iconColor, size: _iconSize),
      child: DefaultTextStyle.merge(
        style: (style ?? const TextStyle()).copyWith(color: iconColor),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: _iconSize),
          child: Center(widthFactor: 1, heightFactor: 1, child: child),
        ),
      ),
    );

    final leadingIcon = widget.leadingIcon;
    final selectedIcon = widget.selectedLeadingIcon;
    Widget? leading;
    if (selectedIcon != null && leadingIcon == null) {
      leading = _ExpandHorizontally(
        visible: widget.selected,
        motion: motion,
        child: side(selectedIcon),
      );
    } else if (selectedIcon != null && widget.selected) {
      leading = side(selectedIcon);
    } else if (leadingIcon != null) {
      leading = side(leadingIcon);
    }

    final supporting = widget.supportingText;
    final trailing = widget.trailing;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: _itemMinWidth,
        maxWidth: _itemMaxWidth,
        minHeight: _itemMinHeight,
      ),
      child: Padding(
        padding: const EdgeInsets.all(_itemPadding),
        child: Row(
          children: [
            if (leading != null) ...[
              leading,
              const SizedBox(width: _itemSpacing),
            ],
            Expanded(
              child: DefaultTextStyle.merge(
                style: text.labelLarge?.copyWith(color: textColor),
                child: supporting == null
                    ? widget.child
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          widget.child,
                          DefaultTextStyle.merge(
                            style: text.bodyMedium?.copyWith(color: textColor),
                            child: supporting,
                          ),
                        ],
                      ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: _itemSpacing),
              side(trailing, style: text.labelLarge),
            ],
          ],
        ),
      ),
    );
  }
}

/// shapeByInteraction: morphs to each new [shape] on the theme's fast
/// spatial spring, and starts over when [shapesKey] changes.
class _ShapeMorph extends StatefulWidget {
  const _ShapeMorph({
    required this.shape,
    required this.shapesKey,
    required this.builder,
    required this.child,
  });

  final M3ERoundedCornerShape shape;
  final Object shapesKey;
  final ValueWidgetBuilder<M3ERoundedCornerShape> builder;
  final Widget? child;

  @override
  State<_ShapeMorph> createState() => _ShapeMorphState();
}

class _ShapeMorphState extends State<_ShapeMorph>
    with SingleTickerProviderStateMixin {
  late final M3EListItemShapeMorph _morph = M3EListItemShapeMorph(
    this,
    widget.shape,
  );

  @override
  void didUpdateWidget(_ShapeMorph oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shapesKey != oldWidget.shapesKey ||
        m3eReducedMotionOf(context)) {
      _morph.snapTo(widget.shape);
    } else {
      _morph.animateTo(widget.shape, M3EMotionScheme.of(context).fastSpatial);
    }
  }

  @override
  void dispose() {
    _morph.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _morph.progress,
    builder: (context, child) => widget.builder(context, _morph.value, child),
    child: widget.child,
  );
}

/// AnimatedVisibility with expandHorizontally and fadeIn, and back: the
/// width on the fast spatial spring, from the end edge, and the opacity on
/// the fast effects spring.
class _ExpandHorizontally extends StatelessWidget {
  const _ExpandHorizontally({
    required this.visible,
    required this.motion,
    required this.child,
  });

  final bool visible;
  final M3EMotionScheme? motion;
  final Widget child;

  @override
  Widget build(BuildContext context) => M3ESpringTweenBuilder<double>(
    tween: Tween<double>(end: visible ? 1 : 0),
    spring: motion?.fastSpatial,
    builder: (context, width, child) => ClipRect(
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        widthFactor: math.max(width, 0),
        child: child,
      ),
    ),
    child: M3ESpringTweenBuilder<double>(
      tween: Tween<double>(end: visible ? 1 : 0),
      spring: motion?.fastEffects,
      builder: (context, opacity, child) =>
          Opacity(opacity: opacity.clamp(0, 1), child: child),
      child: child,
    ),
  );
}

/// Places the menu in the overlay as Compose's DropdownMenuPositionProvider,
/// and scales it about the point nearest its anchor
/// (calculateTransformOrigin).
class _MenuPopupLayout extends SingleChildRenderObjectWidget {
  const _MenuPopupLayout({
    required this.anchor,
    required this.position,
    required this.offset,
    required this.textDirection,
    required this.scale,
    required super.child,
  });

  final Rect anchor;
  final M3EMenuAnchorPosition position;
  final Offset offset;
  final TextDirection textDirection;
  final Animation<double> scale;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMenuPopup(
    anchor: anchor,
    position: position,
    offset: offset,
    textDirection: textDirection,
    scale: scale,
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderMenuPopup).update(
      anchor: anchor,
      position: position,
      offset: offset,
      textDirection: textDirection,
    );
  }
}

class _RenderMenuPopup extends RenderShiftedBox {
  _RenderMenuPopup({
    required this._anchor,
    required this._position,
    required this._offset,
    required this._textDirection,
    required this._scale,
  }) : super(null);

  Rect _anchor;
  M3EMenuAnchorPosition _position;
  Offset _offset;
  TextDirection _textDirection;
  final Animation<double> _scale;

  /// The point the menu grows from, in this box.
  Offset _origin = Offset.zero;

  void update({
    required Rect anchor,
    required M3EMenuAnchorPosition position,
    required Offset offset,
    required TextDirection textDirection,
  }) {
    if (anchor == _anchor &&
        position == _position &&
        offset == _offset &&
        textDirection == _textDirection) {
      return;
    }
    _anchor = anchor;
    _position = position;
    _offset = offset;
    _textDirection = textDirection;
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _scale.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _scale.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) return;
    child.layout(
      BoxConstraints(
        maxWidth: math.max(0, size.width - 2 * _horizontalMargin),
        maxHeight: math.max(0, size.height - 2 * _verticalMargin),
      ),
      parentUsesSize: true,
    );
    final menu = child.size;
    final position = Offset(
      _fit(_xCandidates(menu.width), menu.width, size.width, _horizontalMargin),
      _fit(
        _yCandidates(menu.height),
        menu.height,
        size.height,
        _verticalMargin,
      ),
    );
    (child.parentData! as BoxParentData).offset = position;
    final bounds = position & menu;
    _origin = Offset(
      _pivot(bounds.left, bounds.right, _anchor.left, _anchor.right),
      _pivot(bounds.top, bounds.bottom, _anchor.top, _anchor.bottom),
    );
  }

  List<double> _xCandidates(double width) {
    final rtl = _textDirection == TextDirection.rtl;
    // A menu's start edge at a line, and its end edge.
    double startAt(double x) => rtl ? x - width : x;
    double endAt(double x) => rtl ? x : x - width;
    final start = rtl ? _anchor.right : _anchor.left;
    final end = rtl ? _anchor.left : _anchor.right;
    final dx = rtl ? -_offset.dx : _offset.dx;
    final window = _anchor.center.dx < size.width / 2
        ? 0.0
        : size.width - width;
    return [
      for (final x in switch (_position) {
        M3EMenuAnchorPosition.below ||
        M3EMenuAnchorPosition.above => [startAt(start), endAt(end), window],
        M3EMenuAnchorPosition.start => [endAt(start), startAt(end), window],
        M3EMenuAnchorPosition.end => [startAt(end), endAt(start), window],
      })
        x + dx,
    ];
  }

  List<double> _yCandidates(double height) {
    final below = _anchor.bottom;
    final above = _anchor.top - height;
    final centered = _anchor.top - height / 2;
    final window = _anchor.center.dy < size.height / 2
        ? 0.0
        : size.height - height;
    return [
      for (final y in switch (_position) {
        M3EMenuAnchorPosition.below => [below, above, centered, window],
        M3EMenuAnchorPosition.above => [above, below, centered, window],
        M3EMenuAnchorPosition.start || M3EMenuAnchorPosition.end => [
          _anchor.top,
          _anchor.bottom - height,
          window,
        ],
      })
        y + _offset.dy,
    ];
  }

  /// The first of [candidates] at which [extent] fits [space] with [margin]
  /// at both ends; else the last, moved to where it does, or centred when it
  /// fits nowhere.
  static double _fit(
    List<double> candidates,
    double extent,
    double space,
    double margin,
  ) {
    for (final candidate in candidates) {
      if (candidate >= margin && candidate + extent <= space - margin) {
        return candidate;
      }
    }
    if (extent >= space - 2 * margin) return (space - extent) / 2;
    return candidates.last.clamp(margin, space - margin - extent);
  }

  static double _pivot(
    double start,
    double end,
    double anchorStart,
    double anchorEnd,
  ) {
    if (start >= anchorEnd) return start;
    if (end <= anchorStart) return end;
    return (math.max(anchorStart, start) + math.min(anchorEnd, end)) / 2;
  }

  Matrix4 get _transform => Matrix4.translationValues(_origin.dx, _origin.dy, 0)
    ..scaleByDouble(_scale.value, _scale.value, 1, 1)
    ..translateByDouble(-_origin.dx, -_origin.dy, 0, 1);

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_transform);
    super.applyPaintTransform(child, transform);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) return;
    if (_scale.value == 1) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      super.paint,
      oldLayer: layer as TransformLayer?,
    );
  }

  // Not opaque itself: only the menu takes taps.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      hitTestChildren(result, position: position);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: _transform,
        position: position,
        hitTest: (result, position) =>
            super.hitTestChildren(result, position: position),
      );
}
