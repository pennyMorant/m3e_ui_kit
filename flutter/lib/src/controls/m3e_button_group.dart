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
 * Modified for m3e_ui_kit: a Dart port of ButtonGroup.kt from
 * androidx.compose.material3 1.5.0 (ButtonGroup, ButtonGroupDefaults,
 * ButtonGroupMenuState, ButtonGroupScope's items and modifiers, and
 * ButtonGroupMeasurePolicy with its press animation, EnlargeOnPressNode).
 * The tokens it reads (ButtonGroupSmallTokens,
 * ConnectedButtonGroupSmallTokens, ShapeTokens) are inlined, its springs
 * are the theme's (M3EMotionScheme, for Compose's MotionScheme), the
 * scope's DSL becomes a list of
 * item objects, and the group jumps to its end state when the platform asks
 * for reduced motion.
 */

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_compose_strings.dart';
import '../platform/m3e_overflow_menu.dart';
import '../theme/m3e_motion.dart';
import 'm3e_content_row.dart';
import 'm3e_corner_shape.dart';
import 'm3e_toggle_button.dart';

// ButtonGroupSmallTokens.BetweenSpace and
// ConnectedButtonGroupSmallTokens.BetweenSpace.
const double _betweenSpace = 12;
const double _connectedBetweenSpace = 2;

// ConnectedButtonGroupSmallTokens.InnerCornerCornerSize
// (ShapeTokens.CornerValueSmall) and PressedInnerCornerCornerSize
// (ShapeTokens.CornerValueExtraSmall).
/// `ShapeDefaults.CornerFull`, the connected buttons' outer corners: 100% of
/// the shorter side, which the shape scales down to a round end, and which
/// the toggle's shape morph blends from its full size, as Compose's does.
const M3ECornerSize _outerCorner = M3ECornerSize.percent(100);
const M3ECornerSize _innerCorner = M3ECornerSize.dp(8);
const M3ECornerSize _pressedInnerCorner = M3ECornerSize.dp(4);

// ButtonDefaults.ContentPadding (BaselineButtonTokens.LeadingSpace and
// TrailingSpace, 8dp vertically) and ButtonWithIconContentPadding.
const EdgeInsetsDirectional _buttonContentPadding =
    EdgeInsetsDirectional.fromSTEB(24, 8, 24, 8);
const EdgeInsetsDirectional _buttonWithIconContentPadding =
    EdgeInsetsDirectional.fromSTEB(16, 8, 24, 8);

/// ButtonDefaults.ContentPadding's end padding: how far an item that grows
/// with the press animation may squeeze its neighbour by default.
const double _defaultCompressionLimit = 24;

// ButtonDefaults.IconSpacing, MinWidth and MinHeight.
const double _buttonIconSpacing = 8;
const Size _buttonMinimumSize = Size(58, 40);

/// The size of Compose's `Icon` when nothing sizes it.
const double _defaultIconSize = 24;

// FilledButtonTokens' disabled opacities.
const double _disabledContainerOpacity = 0.1;
const double _disabledLabelTextOpacity = 0.38;

/// Compose's `Spring.DefaultDisplacementThreshold`, where Float springs end.
const double _defaultVisibilityThreshold = 0.01;

/// A released item starts shrinking once its press animation has passed
/// this, or after [_maxReleaseWait] (EnlargeOnPressNode's `waitUntil`).
const double _releaseThreshold = 0.75;
const Duration _maxReleaseWait = Duration(milliseconds: 1000);

/// Floating point slack when deciding whether items fit.
const double _fitTolerance = 1e-6;

void _animateSpring(
  AnimationController controller,
  double target,
  SpringDescription spring,
) {
  final omega = math.sqrt(spring.stiffness / spring.mass);
  controller.animateWith(
    SpringSimulation(
      spring,
      controller.value,
      target,
      controller.velocity,
      tolerance: Tolerance(
        distance: _defaultVisibilityThreshold,
        velocity: _defaultVisibilityThreshold * omega,
      ),
      snapToEnd: true,
    ),
  );
}

/// The state of a button group's overflow menu: Compose's
/// `ButtonGroupMenuState`.
///
/// [M3EButtonGroup] creates one and hands it to its overflow indicator and
/// to its items' menu content, which open and close the menu with [show]
/// and [dismiss].
class M3EButtonGroupMenuState extends ChangeNotifier {
  /// Creates a menu state, showing the menu if [initialIsShowing].
  M3EButtonGroupMenuState({bool initialIsShowing = false})
    : _isShowing = initialIsShowing;

  bool _isShowing;

  /// Whether the overflow menu is showing.
  bool get isShowing => _isShowing;

  /// Closes the overflow menu.
  void dismiss() {
    if (!_isShowing) return;
    _isShowing = false;
    notifyListeners();
  }

  /// Shows the overflow menu.
  void show() {
    if (_isShowing) return;
    _isShowing = true;
    notifyListeners();
  }
}

/// An item of an [M3EButtonGroup]: what Compose's `ButtonGroupScope`
/// functions add (`clickableItem`, `toggleableItem` and `customItem`).
///
/// Each item is drawn in the group as a button and, when it does not fit,
/// in the group's overflow menu as a menu item.
@immutable
sealed class M3EButtonGroupItem {
  const M3EButtonGroupItem._({this.weight})
    : assert(weight == null || weight > 0, 'weight must be positive');

  /// A button that calls [onPressed]: Compose's `clickableItem`.
  ///
  /// In the group it is a [FilledButton] with [icon] (24dp unless sized)
  /// before [label]; in the overflow menu a menu item that calls
  /// [onPressed] and closes the menu. When [onPressed] is null both are
  /// disabled. A [weight] makes the item share the group's free width with
  /// the other weighted items in proportion to it.
  const factory M3EButtonGroupItem.clickable({
    required VoidCallback? onPressed,
    required String label,
    Widget? icon,
    double? weight,
  }) = _ClickableItem;

  /// A toggle button checked when [value]: Compose's `toggleableItem`.
  ///
  /// In the group it is an [M3EToggleButton] with [icon] (24dp unless
  /// sized) before [label]; in the overflow menu a menu item that calls
  /// [onChanged] with `!value` and closes the menu. When [onChanged] is null
  /// both are disabled. [weight] is as for [M3EButtonGroupItem.clickable].
  const factory M3EButtonGroupItem.toggleable({
    required bool value,
    required ValueChanged<bool>? onChanged,
    required String label,
    Widget? icon,
    double? weight,
  }) = _ToggleableItem;

  /// Any widget: Compose's `customItem`, with the modifiers its content
  /// would take from the scope.
  ///
  /// [buttonGroupContent] is shown in the group and [menuContent] builds
  /// what the overflow menu shows for it. To grow when pressed and squeeze
  /// its neighbours, as the other items do, the item gives the group the
  /// [WidgetStatesController] its button updates as [statesController]
  /// (Compose's `Modifier.animateWidth(interactionSource)`), and
  /// [compressionLimit], how far a pressed neighbour may squeeze it (24 by
  /// default). Without a controller its neighbours cannot squeeze it.
  /// [weight] is as for [M3EButtonGroupItem.clickable] (Compose's
  /// `Modifier.weight`), and [alignment] places it vertically in place of
  /// the group's `verticalAlignment` (Compose's `Modifier.align`).
  const factory M3EButtonGroupItem.custom({
    required Widget buttonGroupContent,
    required Widget Function(
      BuildContext context,
      M3EButtonGroupMenuState menuState,
    )
    menuContent,
    WidgetStatesController? statesController,
    double? compressionLimit,
    double? weight,
    CrossAxisAlignment? alignment,
  }) = _CustomItem;

  /// The item's share of the group's free width, or null to size it by its
  /// content.
  final double? weight;
}

final class _ClickableItem extends M3EButtonGroupItem {
  const _ClickableItem({
    required this.onPressed,
    required this.label,
    this.icon,
    super.weight,
  }) : super._();

  final VoidCallback? onPressed;
  final String label;
  final Widget? icon;
}

final class _ToggleableItem extends M3EButtonGroupItem {
  const _ToggleableItem({
    required this.value,
    required this.onChanged,
    required this.label,
    this.icon,
    super.weight,
  }) : super._();

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;
  final Widget? icon;
}

final class _CustomItem extends M3EButtonGroupItem {
  const _CustomItem({
    required this.buttonGroupContent,
    required this.menuContent,
    this.statesController,
    this.compressionLimit,
    super.weight,
    this.alignment,
  }) : super._();

  final Widget buttonGroupContent;
  final Widget Function(BuildContext context, M3EButtonGroupMenuState menuState)
  menuContent;
  final WidgetStatesController? statesController;
  final double? compressionLimit;
  final CrossAxisAlignment? alignment;
}

/// Default values of [M3EButtonGroup] and of the connected button group:
/// Compose's `ButtonGroupDefaults`.
///
/// A connected button group is a row of [M3EToggleButton]s
/// [connectedSpaceBetween] apart whose outer corners are round: the first
/// takes [connectedLeadingButtonShapes], the last
/// [connectedTrailingButtonShapes] and the others
/// [connectedMiddleButtonShapes]. A checked button turns fully round.
abstract final class M3EButtonGroupDefaults {
  /// How much a pressed item grows, as a fraction of its width, taken from
  /// its neighbours: 15%.
  static const double expandedRatio = 0.15;

  /// The space between the items of a standard button group: 12
  /// (`ButtonGroupSmallTokens.BetweenSpace`).
  static const double spacing = _betweenSpace;

  /// The space between the buttons of a connected button group: 2
  /// (`ConnectedButtonGroupSmallTokens.BetweenSpace`).
  static const double connectedSpaceBetween = _connectedBetweenSpace;

  /// The leading button's shape: round at the start, 8dp corners at the end.
  static const OutlinedBorder connectedLeadingButtonShape =
      M3ERoundedCornerShape(
        topStart: _outerCorner,
        bottomStart: _outerCorner,
        topEnd: _innerCorner,
        bottomEnd: _innerCorner,
      );

  /// The leading button's pressed shape: round at the start, 4dp corners at
  /// the end.
  static const OutlinedBorder connectedLeadingButtonPressShape =
      M3ERoundedCornerShape(
        topStart: _outerCorner,
        bottomStart: _outerCorner,
        topEnd: _pressedInnerCorner,
        bottomEnd: _pressedInnerCorner,
      );

  /// The trailing button's shape: 8dp corners at the start, round at the
  /// end.
  static const OutlinedBorder connectedTrailingButtonShape =
      M3ERoundedCornerShape(
        topStart: _innerCorner,
        bottomStart: _innerCorner,
        topEnd: _outerCorner,
        bottomEnd: _outerCorner,
      );

  /// The trailing button's pressed shape: 4dp corners at the start, round
  /// at the end.
  static const OutlinedBorder connectedTrailingButtonPressShape =
      M3ERoundedCornerShape(
        topStart: _pressedInnerCorner,
        bottomStart: _pressedInnerCorner,
        topEnd: _outerCorner,
        bottomEnd: _outerCorner,
      );

  /// The shape of a checked button in a connected button group: fully
  /// round (`ShapeTokens.CornerFull`).
  static const OutlinedBorder connectedButtonCheckedShape =
      M3ERoundedCornerShape.full;

  /// The pressed shape of a middle button: 4dp corners.
  static const OutlinedBorder connectedMiddleButtonPressShape =
      M3ERoundedCornerShape.all(_pressedInnerCorner);

  /// The shape of a middle button: 8dp corners (`ShapeDefaults.Small`).
  static const OutlinedBorder _connectedMiddleButtonShape =
      M3ERoundedCornerShape.all(_innerCorner);

  /// The shapes of the first button of a connected button group.
  static M3EToggleButtonShapes connectedLeadingButtonShapes({
    OutlinedBorder shape = connectedLeadingButtonShape,
    OutlinedBorder pressedShape = connectedLeadingButtonPressShape,
    OutlinedBorder checkedShape = connectedButtonCheckedShape,
  }) => M3EToggleButtonShapes(
    shape: shape,
    pressedShape: pressedShape,
    checkedShape: checkedShape,
  );

  /// The shapes of a button between the first and the last of a connected
  /// button group.
  static M3EToggleButtonShapes connectedMiddleButtonShapes({
    OutlinedBorder shape = _connectedMiddleButtonShape,
    OutlinedBorder pressedShape = connectedMiddleButtonPressShape,
    OutlinedBorder checkedShape = connectedButtonCheckedShape,
  }) => M3EToggleButtonShapes(
    shape: shape,
    pressedShape: pressedShape,
    checkedShape: checkedShape,
  );

  /// The shapes of the last button of a connected button group.
  static M3EToggleButtonShapes connectedTrailingButtonShapes({
    OutlinedBorder shape = connectedTrailingButtonShape,
    OutlinedBorder pressedShape = connectedTrailingButtonPressShape,
    OutlinedBorder checkedShape = connectedButtonCheckedShape,
  }) => M3EToggleButtonShapes(
    shape: shape,
    pressedShape: pressedShape,
    checkedShape: checkedShape,
  );

  /// The default overflow indicator: Compose's
  /// `ButtonGroupDefaults.OverflowIndicator`, a filled icon button
  /// ([IconButton.filled]) with a "more" icon that opens and closes the menu
  /// of [menuState].
  ///
  /// Its [tooltip], also its accessibility label, is "More options" in the
  /// app's language by default. [style] restyles the icon button (Compose's
  /// `shape` and `colors`); when not [enabled] it is disabled.
  static Widget overflowIndicator(
    BuildContext context,
    M3EButtonGroupMenuState menuState, {
    bool enabled = true,
    ButtonStyle? style,
    String? tooltip,
  }) {
    return IconButton.filled(
      onPressed: enabled
          ? () => menuState.isShowing ? menuState.dismiss() : menuState.show()
          : null,
      tooltip: tooltip ?? ComposeString.buttonGroupMoreOptions.of(context),
      style: style,
      icon: const Icon(Icons.more_vert),
    );
  }
}

/// Material 3 Expressive button group: a row of buttons in which the
/// pressed one grows and squeezes its neighbours. Port of Compose's
/// `ButtonGroup`.
///
/// The [items] are [M3EButtonGroupItem]s, Compose's scope functions as
/// objects: [M3EButtonGroupItem.clickable] for buttons,
/// [M3EButtonGroupItem.toggleable] for toggle buttons and
/// [M3EButtonGroupItem.custom] for anything else. Each is as wide as its
/// content, or shares the free width by its weight, and items are
/// [spacing] apart.
///
/// While an item is pressed it grows by [expandedRatio] of its width (at
/// most 24dp, half of that each side for a middle item) on the theme's
/// fast spatial spring, taking the width from its neighbours; on release it
/// shrinks back once its growth has passed three quarters.
///
/// Items that do not fit go into a menu that [overflowIndicator], shown
/// after the last item that fits, opens: by default
/// [M3EButtonGroupDefaults.overflowIndicator].
///
/// For a connected button group, a single- or multi-select row of toggle
/// buttons, see [M3EButtonGroupDefaults].
class M3EButtonGroup extends StatefulWidget {
  /// Creates a button group of [items].
  ///
  /// [verticalAlignment] must be [CrossAxisAlignment.start],
  /// [CrossAxisAlignment.center] or [CrossAxisAlignment.end].
  const M3EButtonGroup({
    super.key,
    required this.items,
    this.overflowIndicator = M3EButtonGroupDefaults.overflowIndicator,
    this.expandedRatio = M3EButtonGroupDefaults.expandedRatio,
    this.spacing = M3EButtonGroupDefaults.spacing,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.verticalAlignment = CrossAxisAlignment.start,
  }) : assert(expandedRatio >= 0, 'expandedRatio must not be negative'),
       assert(
         verticalAlignment == CrossAxisAlignment.start ||
             verticalAlignment == CrossAxisAlignment.center ||
             verticalAlignment == CrossAxisAlignment.end,
         'verticalAlignment must be start, center or end',
       );

  /// The group's items, in reading order.
  final List<M3EButtonGroupItem> items;

  /// Builds what is shown after the items that fit when some do not, given
  /// the state of the menu they go into.
  final Widget Function(BuildContext context, M3EButtonGroupMenuState menuState)
  overflowIndicator;

  /// How much a pressed item grows, as a fraction of its width: 0 for not
  /// at all, 1 to double. 15% by default.
  final double expandedRatio;

  /// The space between the items (Compose's `horizontalArrangement`
  /// spacing). 12 by default.
  final double spacing;

  /// Where the items sit when the group is wider than they are, as in a
  /// [Row] (Compose's `horizontalArrangement` alignment). When some items
  /// overflow, the shown ones sit at the start with the indicator after
  /// them.
  final MainAxisAlignment mainAxisAlignment;

  /// How items shorter than the group are placed vertically (Compose's
  /// `verticalAlignment`, top by default).
  final CrossAxisAlignment verticalAlignment;

  @override
  State<M3EButtonGroup> createState() => _M3EButtonGroupState();
}

/// One item's press animation: Compose's `EnlargeOnPressNode`.
class _ItemMotion {
  _ItemMotion(TickerProvider vsync, this._reducedMotion, this._spring)
    : progress = AnimationController.unbounded(vsync: vsync) {
    progress.addListener(_onTick);
  }

  final bool Function() _reducedMotion;

  /// The theme's fast spatial spring, as of the last build.
  final SpringDescription Function() _spring;

  /// 0 at rest, 1 fully grown (overshooting with the spring).
  final AnimationController progress;

  /// The controller of a clickable or toggleable item's button: Compose's
  /// per-item `MutableInteractionSource`. A new one for each kind of item,
  /// so a button that leaves and one that arrives never share it.
  WidgetStatesController? own;

  /// The kind of item [own] was made for.
  Type? ownKind;

  /// Gives up [own]: its button leaves the tree with this frame, and may
  /// write to it on the way out (cancelling a press), so it is disposed
  /// once the frame is over.
  void retireOwn() {
    final controller = own;
    own = null;
    ownKind = null;
    if (controller == null) return;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) => controller.dispose())
      ..ensureVisualUpdate();
  }

  WidgetStatesController? _source;
  bool _pressed = false;
  Duration? _releasedAt;

  /// Listens to [source] for the item's pressed state; null stops.
  set source(WidgetStatesController? source) {
    if (identical(source, _source)) return;
    _source?.removeListener(_onStates);
    _source = source;
    source?.addListener(_onStates);
    _onStates();
  }

  void _onStates() {
    final pressed = _source?.value.contains(WidgetState.pressed) ?? false;
    if (pressed == _pressed) return;
    _pressed = pressed;
    if (pressed) {
      _releasedAt = null;
      if (_reducedMotion()) {
        progress.value = 1;
      } else {
        _animateSpring(progress, 1, _spring());
      }
    } else if (_reducedMotion() ||
        progress.value > _releaseThreshold ||
        !progress.isAnimating) {
      _release();
    } else {
      // Upstream waits for the growth to pass three quarters (at most a
      // second) before shrinking back, so a tap shows.
      _releasedAt = progress.lastElapsedDuration ?? Duration.zero;
    }
  }

  void _onTick() {
    final releasedAt = _releasedAt;
    if (releasedAt == null) return;
    final waited = (progress.lastElapsedDuration ?? Duration.zero) - releasedAt;
    if (progress.value > _releaseThreshold || waited > _maxReleaseWait) {
      _release();
    }
  }

  void _release() {
    _releasedAt = null;
    if (_reducedMotion()) {
      progress.value = 0;
    } else {
      _animateSpring(progress, 0, _spring());
    }
  }

  void dispose() {
    _source?.removeListener(_onStates);
    _source = null;
    retireOwn();
    progress.dispose();
  }
}

class _M3EButtonGroupState extends State<M3EButtonGroup>
    with TickerProviderStateMixin {
  final M3EButtonGroupMenuState _menuState = M3EButtonGroupMenuState();
  final MenuController _menuController = MenuController();

  /// How many items the last layout showed: Compose's
  /// `ButtonGroupOverflowState.visibleItemCount`.
  final ValueNotifier<int> _visibleCount = ValueNotifier<int>(0);
  bool _rebuildScheduled = false;

  List<_ItemMotion> _motions = const [];
  Listenable _motionListenable = Listenable.merge(const []);

  @override
  void initState() {
    super.initState();
    _visibleCount.value = widget.items.length;
    _menuState.addListener(_syncMenu);
    _visibleCount.addListener(_scheduleRebuild);
    _syncMotions();
  }

  @override
  void didUpdateWidget(covariant M3EButtonGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncMotions();
  }

  @override
  void dispose() {
    _menuState.removeListener(_syncMenu);
    _menuState.dispose();
    _visibleCount.dispose();
    for (final motion in _motions) {
      motion.dispose();
    }
    super.dispose();
  }

  /// Whether the platform asks for reduced motion, as of the last build:
  /// the press animations read it outside builds.
  bool _reduceMotion = false;

  bool _reducedMotion() => _reduceMotion;

  /// The theme's springs, as of the last build, for the same reason.
  M3EMotionScheme _motion = M3EMotionScheme.expressive;

  SpringDescription _pressSpring() => _motion.fastSpatial;

  void _syncMotions() {
    final items = widget.items;
    if (_motions.length != items.length) {
      for (var i = items.length; i < _motions.length; i++) {
        _motions[i].dispose();
      }
      _motions = [
        for (var i = 0; i < items.length; i++)
          i < _motions.length
              ? _motions[i]
              : _ItemMotion(this, _reducedMotion, _pressSpring),
      ];
      _motionListenable = Listenable.merge([
        for (final motion in _motions) motion.progress,
      ]);
    }
    for (var i = 0; i < items.length; i++) {
      final motion = _motions[i];
      final item = items[i];
      if (item is _CustomItem) {
        motion.source = item.statesController;
        motion.retireOwn();
        continue;
      }
      if (motion.own == null || motion.ownKind != item.runtimeType) {
        motion.retireOwn();
        motion
          ..own = WidgetStatesController()
          ..ownKind = item.runtimeType;
      }
      motion.source = motion.own;
    }
  }

  void _syncMenu() {
    if (_menuState.isShowing && !_menuController.isOpen) {
      _menuController.open();
    } else if (!_menuState.isShowing && _menuController.isOpen) {
      _menuController.close();
    }
  }

  /// The layout reports how many items fit; the items that do not leave
  /// focus traversal and enter the menu with the next build.
  void _scheduleRebuild() {
    if (_rebuildScheduled) return;
    _rebuildScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _rebuildScheduled = false;
      if (mounted) setState(() {});
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  Widget _buttonLabel(String label, Widget? icon) {
    final text = Text(
      label,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.visible,
    );
    if (icon == null) return text;
    // Squeezed by a pressed neighbour, the content shrinks from its end and
    // is clipped, as Compose's Button's Row.
    return M3EContentRow(
      children: [
        IconTheme.merge(
          data: const IconThemeData(size: _defaultIconSize),
          child: icon,
        ),
        const SizedBox(width: _buttonIconSpacing),
        text,
      ],
    );
  }

  // ClickableButtonGroupItem.ButtonGroupContent: Compose's Button.
  Widget _clickable(BuildContext context, _ClickableItem item, int index) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final disabledContent = cs.onSurfaceVariant.withValues(
      alpha: _disabledLabelTextOpacity,
    );
    return FilledButton(
      onPressed: item.onPressed,
      statesController: _motions[index].own,
      style: FilledButton.styleFrom(
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        iconColor: cs.onPrimary,
        disabledBackgroundColor: cs.onSurface.withValues(
          alpha: _disabledContainerOpacity,
        ),
        disabledForegroundColor: disabledContent,
        disabledIconColor: disabledContent,
        textStyle: theme.textTheme.labelLarge,
        padding: item.icon == null
            ? _buttonContentPadding
            : _buttonWithIconContentPadding,
        minimumSize: _buttonMinimumSize,
        iconSize: _defaultIconSize,
        shape: const StadiumBorder(),
        splashFactory: InkRipple.splashFactory,
      ),
      child: _buttonLabel(item.label, item.icon),
    );
  }

  // ToggleableButtonGroupItem.ButtonGroupContent.
  Widget _toggleable(_ToggleableItem item, int index) {
    return M3EToggleButton(
      value: item.value,
      onChanged: item.onChanged,
      statesController: _motions[index].own,
      contentPadding: item.icon == null
          ? _buttonContentPadding
          : _buttonWithIconContentPadding,
      child: _buttonLabel(item.label, item.icon),
    );
  }

  Widget _menuItem(BuildContext context, M3EButtonGroupItem item) {
    switch (item) {
      case _ClickableItem(:final onPressed, :final label, :final icon):
        return MenuItemButton(
          style: m3eMenuItemStyle,
          leadingIcon: icon,
          onPressed: onPressed == null
              ? null
              : () {
                  onPressed();
                  _menuState.dismiss();
                },
          child: Text(label),
        );
      case _ToggleableItem(:final value, :final onChanged, :final label):
        return MenuItemButton(
          style: m3eMenuItemStyle,
          leadingIcon: item.icon,
          onPressed: onChanged == null
              ? null
              : () {
                  onChanged(!value);
                  _menuState.dismiss();
                },
          child: Text(label),
        );
      case _CustomItem(:final menuContent):
        return menuContent(context, _menuState);
    }
  }

  @override
  Widget build(BuildContext context) {
    _reduceMotion = m3eReducedMotionOf(context);
    _motion = M3EMotionScheme.of(context);
    final items = widget.items;
    final visible = math.min(_visibleCount.value, items.length);
    final overflowing = visible < items.length;
    return RepaintBoundary(
      child: _ButtonGroupLayout(
        configs: [
          for (var i = 0; i < items.length; i++)
            switch (items[i]) {
              _CustomItem(
                :final weight,
                :final statesController,
                :final compressionLimit,
                :final alignment,
              ) =>
                _ItemConfig(
                  weight: weight,
                  // Without animateWidth an item keeps upstream's default
                  // parent data: its neighbours cannot squeeze it.
                  compressionLimit: statesController == null
                      ? 0
                      : compressionLimit ?? _defaultCompressionLimit,
                  alignment: alignment,
                  pressed: _motions[i].progress,
                ),
              final item => _ItemConfig(
                weight: item.weight,
                compressionLimit: _defaultCompressionLimit,
                pressed: _motions[i].progress,
              ),
            },
        ],
        pressed: _motionListenable,
        expandedRatio: widget.expandedRatio,
        spacing: widget.spacing,
        mainAxisAlignment: widget.mainAxisAlignment,
        verticalAlignment: widget.verticalAlignment,
        textDirection: Directionality.of(context),
        visibleCount: _visibleCount,
        children: [
          for (var i = 0; i < items.length; i++)
            ExcludeFocus(
              excluding: i >= visible,
              child: switch (items[i]) {
                final _ClickableItem item => _clickable(context, item, i),
                final _ToggleableItem item => _toggleable(item, i),
                final _CustomItem item => item.buttonGroupContent,
              },
            ),
          ExcludeFocus(
            excluding: !overflowing,
            child: M3EMenuBackScope(
              menuState: _menuState,
              isShowing: () => _menuState.isShowing,
              dismiss: _menuState.dismiss,
              child: MenuAnchor(
                controller: _menuController,
                onClose: _menuState.dismiss,
                menuChildren: [
                  for (var i = visible; i < items.length; i++)
                    _menuItem(context, items[i]),
                ],
                builder: (context, controller, child) =>
                    widget.overflowIndicator(context, _menuState),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

@immutable
class _ItemConfig {
  const _ItemConfig({
    required this.weight,
    required this.compressionLimit,
    this.alignment,
    this.pressed,
  });

  final double? weight;
  final double compressionLimit;
  final CrossAxisAlignment? alignment;
  final Animation<double>? pressed;

  bool get weighted => weight != null && weight! > 0;

  @override
  bool operator ==(Object other) =>
      other is _ItemConfig &&
      other.weight == weight &&
      other.compressionLimit == compressionLimit &&
      other.alignment == alignment &&
      identical(other.pressed, pressed);

  @override
  int get hashCode => Object.hash(weight, compressionLimit, alignment, pressed);
}

/// The layout of [M3EButtonGroup]: its items, then the overflow indicator.
class _ButtonGroupLayout extends MultiChildRenderObjectWidget {
  const _ButtonGroupLayout({
    required this.configs,
    required this.pressed,
    required this.expandedRatio,
    required this.spacing,
    required this.mainAxisAlignment,
    required this.verticalAlignment,
    required this.textDirection,
    required this.visibleCount,
    required super.children,
  });

  final List<_ItemConfig> configs;
  final Listenable pressed;
  final double expandedRatio;
  final double spacing;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment verticalAlignment;
  final TextDirection textDirection;
  final ValueNotifier<int> visibleCount;

  @override
  _RenderButtonGroup createRenderObject(BuildContext context) =>
      _RenderButtonGroup(
        configs: configs,
        pressed: pressed,
        expandedRatio: expandedRatio,
        spacing: spacing,
        mainAxisAlignment: mainAxisAlignment,
        verticalAlignment: verticalAlignment,
        textDirection: textDirection,
        visibleCount: visibleCount,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderButtonGroup renderObject,
  ) {
    renderObject
      ..configs = configs
      ..pressed = pressed
      ..expandedRatio = expandedRatio
      ..spacing = spacing
      ..mainAxisAlignment = mainAxisAlignment
      ..verticalAlignment = verticalAlignment
      ..textDirection = textDirection
      ..visibleCount = visibleCount;
  }
}

class _GroupParentData extends ContainerBoxParentData<RenderBox> {}

/// How the group's width goes to its items: ButtonGroupMeasurePolicy.
class _Allocation {
  _Allocation({
    required this.visible,
    required this.widths,
    required this.desiredWidths,
    required this.overflowing,
    required this.overflowMaxWidth,
    required this.shownItemSpace,
    required this.width,
  });

  /// How many items are shown.
  final int visible;

  /// The shown items' widths, the press animation applied.
  final List<double> widths;

  /// Every item's width before the press animation.
  final List<double> desiredWidths;

  /// Whether the overflow indicator is shown.
  final bool overflowing;

  /// The widest the overflow indicator may be.
  final double overflowMaxWidth;

  /// Where the overflow indicator starts.
  final double shownItemSpace;

  /// The group's width, before the constraints apply.
  final double width;
}

class _RenderButtonGroup extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _GroupParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _GroupParentData> {
  _RenderButtonGroup({
    required this._configs,
    required this._pressed,
    required this._expandedRatio,
    required this._spacing,
    required this._mainAxisAlignment,
    required this._verticalAlignment,
    required this._textDirection,
    required this.visibleCount,
  });

  /// Where the layout reports how many items it shows.
  ValueNotifier<int> visibleCount;

  List<_ItemConfig> get configs => _configs;
  List<_ItemConfig> _configs;
  set configs(List<_ItemConfig> value) {
    if (listEquals(value, _configs)) return;
    _configs = value;
    markNeedsLayout();
  }

  Listenable get pressed => _pressed;
  Listenable _pressed;
  set pressed(Listenable value) {
    if (identical(value, _pressed)) return;
    if (attached) _pressed.removeListener(markNeedsLayout);
    _pressed = value;
    if (attached) _pressed.addListener(markNeedsLayout);
    markNeedsLayout();
  }

  double get expandedRatio => _expandedRatio;
  double _expandedRatio;
  set expandedRatio(double value) {
    if (value == _expandedRatio) return;
    _expandedRatio = value;
    markNeedsLayout();
  }

  double get spacing => _spacing;
  double _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  MainAxisAlignment get mainAxisAlignment => _mainAxisAlignment;
  MainAxisAlignment _mainAxisAlignment;
  set mainAxisAlignment(MainAxisAlignment value) {
    if (value == _mainAxisAlignment) return;
    _mainAxisAlignment = value;
    markNeedsLayout();
  }

  CrossAxisAlignment get verticalAlignment => _verticalAlignment;
  CrossAxisAlignment _verticalAlignment;
  set verticalAlignment(CrossAxisAlignment value) {
    if (value == _verticalAlignment) return;
    _verticalAlignment = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  /// The items shown by the last layout, and whether the overflow
  /// indicator was.
  int _visible = 0;
  bool _overflowing = false;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _pressed.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _pressed.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _GroupParentData) {
      child.parentData = _GroupParentData();
    }
  }

  List<RenderBox> get _items {
    final result = <RenderBox>[];
    var child = firstChild;
    while (child != null && child != lastChild) {
      result.add(child);
      child = childAfter(child);
    }
    return result;
  }

  RenderBox get _overflowIndicator => lastChild!;

  double _pressProgress(int index) =>
      index < _configs.length ? _configs[index].pressed?.value ?? 0 : 0;

  double _compressionLimit(int index) =>
      index < _configs.length ? _configs[index].compressionLimit : 0;

  bool _weighted(int index) =>
      index < _configs.length && _configs[index].weighted;

  _Allocation _allocate(BoxConstraints constraints) {
    final items = _items;
    final count = items.length;
    final maxWidth = constraints.maxWidth;
    final widths = List<double>.filled(count, 0);

    // First the items without a weight, at their widest.
    var fixedSpace = 0.0;
    var totalWeight = 0.0;
    var weightedCount = 0;
    for (var i = 0; i < count; i++) {
      if (_weighted(i)) {
        totalWeight += _configs[i].weight!;
        weightedCount++;
      } else {
        final remaining = maxWidth - fixedSpace;
        final desired = items[i].getMaxIntrinsicWidth(constraints.maxHeight);
        widths[i] = desired;
        fixedSpace +=
            desired + math.min(spacing, math.max(remaining - desired, 0));
      }
    }
    // Then the weighted ones share what is left.
    if (weightedCount > 0) {
      final target = maxWidth.isFinite ? maxWidth : constraints.minWidth;
      final remainingToTarget = math.max(
        target - fixedSpace - spacing * (weightedCount - 1),
        0.0,
      );
      final unit = remainingToTarget / totalWeight;
      for (var i = 0; i < count; i++) {
        if (_weighted(i)) widths[i] = math.max(unit * _configs[i].weight!, 0);
      }
    }
    final desiredWidths = List<double>.of(widths);

    final desiredWidth =
        widths.fold(0.0, (sum, w) => sum + w) + spacing * (count - 1);
    var visible = 0;
    var mainSpace = 0.0;
    var shownItemSpace = 0.0;
    var overflowMaxWidth = 0.0;
    final overflowing = desiredWidth > maxWidth + _fitTolerance;
    if (!overflowing) {
      // Everything fits.
      visible = count;
      mainSpace = desiredWidth;
    } else {
      // Room for the overflow indicator, then as many items as fit.
      final overflowWidth = _overflowIndicator.getMaxIntrinsicWidth(
        constraints.maxHeight,
      );
      var remaining = maxWidth - overflowWidth;
      mainSpace = overflowWidth;
      while (visible < count && widths[visible] <= remaining + _fitTolerance) {
        mainSpace += widths[visible];
        shownItemSpace += widths[visible];
        remaining -= widths[visible] + spacing;
        visible++;
      }
      mainSpace += spacing * visible;
      shownItemSpace += spacing * visible;
      overflowMaxWidth = math.max(remaining + overflowWidth, 0);
    }

    // The press animation: a pressed item grows into its neighbours, by at
    // most their compression limits.
    if (count > 1) {
      for (var index = 0; index < visible; index++) {
        final progress = _pressProgress(index);
        if (progress == 0) continue;
        final double growth;
        if (index >= 1 && index < visible - 1) {
          // A middle item squeezes both neighbours.
          final target =
              progress *
              math.min(
                expandedRatio * widths[index] / 2,
                math.min(
                  _compressionLimit(index - 1),
                  _compressionLimit(index + 1),
                ),
              );
          final growthLeft = math.min(target, widths[index - 1]);
          final growthRight = math.min(target, widths[index + 1]);
          widths[index - 1] -= growthLeft;
          widths[index + 1] -= growthRight;
          growth = growthLeft + growthRight;
        } else if (index == 0) {
          // The first item squeezes the next.
          final target =
              progress *
              math.min(expandedRatio * widths[index], _compressionLimit(1));
          final growthRight = math.min(target, widths[1]);
          widths[1] -= growthRight;
          growth = growthRight;
        } else {
          // The last shown item squeezes the previous.
          final target =
              progress *
              math.min(
                expandedRatio * widths[index],
                _compressionLimit(index - 1),
              );
          final growthLeft = math.min(target, widths[index - 1]);
          widths[index - 1] -= growthLeft;
          growth = growthLeft;
        }
        widths[index] += growth;
      }
    }

    return _Allocation(
      visible: visible,
      widths: widths,
      desiredWidths: desiredWidths,
      overflowing: overflowing,
      overflowMaxWidth: overflowMaxWidth,
      shownItemSpace: shownItemSpace,
      width: math.max(math.max(mainSpace, 0), constraints.minWidth),
    );
  }

  BoxConstraints _itemConstraints(BoxConstraints constraints, double width) {
    final w = math.max(width, 0.0);
    return BoxConstraints(
      minWidth: w,
      maxWidth: w,
      minHeight: constraints.minHeight,
      maxHeight: constraints.maxHeight,
    );
  }

  double _align(CrossAxisAlignment alignment, double height, double space) =>
      switch (alignment) {
        CrossAxisAlignment.center => (space - height) / 2,
        CrossAxisAlignment.end => space - height,
        _ => 0,
      };

  @override
  double computeMinIntrinsicWidth(double height) {
    final items = _items;
    if (items.isEmpty) return 0;
    // Every item but the indicator can go into the menu.
    return math.min(
      computeMaxIntrinsicWidth(height),
      _overflowIndicator.getMaxIntrinsicWidth(height),
    );
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final items = _items;
    if (items.isEmpty) return 0;
    var width = spacing * (items.length - 1);
    for (final item in items) {
      width += item.getMaxIntrinsicWidth(height);
    }
    return width;
  }

  double _intrinsicHeight(double width, {required bool max}) {
    final allocation = _allocate(BoxConstraints(maxWidth: width));
    final items = _items;
    var height = 0.0;
    for (var i = 0; i < allocation.visible; i++) {
      final w = math.max(allocation.widths[i], 0.0);
      height = math.max(
        height,
        max
            ? items[i].getMaxIntrinsicHeight(w)
            : items[i].getMinIntrinsicHeight(w),
      );
    }
    return height;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _intrinsicHeight(width, max: false);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _intrinsicHeight(width, max: true);

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final allocation = _allocate(constraints);
    final items = _items;
    double? height;
    for (var i = 0; i < allocation.visible; i++) {
      final size = items[i].getDryLayout(
        _itemConstraints(constraints, allocation.widths[i]),
      );
      height = math.max(height ?? 0, size.height);
    }
    return constraints.constrain(
      Size(allocation.width, height ?? constraints.minHeight),
    );
  }

  @override
  void performLayout() {
    final constraints = this.constraints;
    final allocation = _allocate(constraints);
    final items = _items;
    final count = items.length;
    final visible = allocation.visible;

    double? height;
    for (var i = 0; i < count; i++) {
      final shown = i < visible;
      // Items in the menu are laid out at their own width, but neither
      // painted, hit nor seen by accessibility services.
      items[i].layout(
        _itemConstraints(
          constraints,
          shown ? allocation.widths[i] : allocation.desiredWidths[i],
        ),
        parentUsesSize: shown,
      );
      if (shown) height = math.max(height ?? 0, items[i].size.height);
    }
    final overflow = _overflowIndicator;
    overflow.layout(
      allocation.overflowing
          ? BoxConstraints(
              maxWidth: allocation.overflowMaxWidth,
              minHeight: constraints.minHeight,
              maxHeight: constraints.maxHeight,
            )
          : constraints.loosen(),
      parentUsesSize: true,
    );

    final groupHeight = height ?? constraints.minHeight;
    size = constraints.constrain(Size(allocation.width, groupHeight));

    // Horizontal positions, in reading direction.
    final xs = List<double>.filled(count, 0);
    var overflowX = 0.0;
    if (allocation.overflowing) {
      var x = 0.0;
      for (var i = 0; i < visible; i++) {
        xs[i] = x;
        x += allocation.widths[i] + spacing;
      }
      overflowX = allocation.shownItemSpace;
    } else if (count > 0) {
      final occupied =
          allocation.widths.fold(0.0, (sum, w) => sum + w) +
          spacing * (count - 1);
      final free = math.max(size.width - occupied, 0.0);
      final (leading, between) = switch (mainAxisAlignment) {
        MainAxisAlignment.start => (0.0, spacing),
        MainAxisAlignment.end => (free, spacing),
        MainAxisAlignment.center => (free / 2, spacing),
        MainAxisAlignment.spaceBetween =>
          count > 1 ? (0.0, spacing + free / (count - 1)) : (0.0, spacing),
        MainAxisAlignment.spaceAround => (
          free / count / 2,
          spacing + free / count,
        ),
        MainAxisAlignment.spaceEvenly => (
          free / (count + 1),
          spacing + free / (count + 1),
        ),
      };
      var x = leading;
      for (var i = 0; i < count; i++) {
        xs[i] = x;
        x += allocation.widths[i] + between;
      }
    }

    final rtl = textDirection == TextDirection.rtl;
    for (var i = 0; i < count; i++) {
      final item = items[i];
      final parentData = item.parentData! as _GroupParentData;
      if (i >= visible) {
        parentData.offset = Offset.zero;
        continue;
      }
      final x = rtl ? size.width - xs[i] - item.size.width : xs[i];
      final alignment = _configs.length > i ? _configs[i].alignment : null;
      parentData.offset = Offset(
        x,
        _align(alignment ?? verticalAlignment, item.size.height, groupHeight),
      );
    }
    (overflow.parentData! as _GroupParentData).offset = allocation.overflowing
        ? Offset(
            rtl ? size.width - overflowX - overflow.size.width : overflowX,
            _align(verticalAlignment, overflow.size.height, groupHeight),
          )
        : Offset.zero;

    if (visible != _visible || allocation.overflowing != _overflowing) {
      _visible = visible;
      _overflowing = allocation.overflowing;
      markNeedsSemanticsUpdate();
    }
    visibleCount.value = visible;
  }

  bool _shows(RenderBox child) {
    if (child == lastChild) return _overflowing;
    var index = 0;
    var current = firstChild;
    while (current != null && current != child) {
      index++;
      current = childAfter(current);
    }
    return index < _visible;
  }

  @override
  bool paintsChild(RenderBox child) => _shows(child);

  @override
  void paint(PaintingContext context, Offset offset) {
    var index = 0;
    var child = firstChild;
    while (child != null) {
      final shown = child == lastChild ? _overflowing : index < _visible;
      if (shown) {
        final parentData = child.parentData! as _GroupParentData;
        context.paintChild(child, offset + parentData.offset);
      }
      index++;
      child = childAfter(child);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    var current = lastChild;
    while (current != null) {
      final child = current;
      final parentData = child.parentData! as _GroupParentData;
      if (_shows(child)) {
        final hit = result.addWithPaintOffset(
          offset: parentData.offset,
          position: position,
          hitTest: (result, transformed) =>
              child.hitTest(result, position: transformed),
        );
        if (hit) return true;
      }
      current = parentData.previousSibling;
    }
    return false;
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    var index = 0;
    var child = firstChild;
    while (child != null) {
      final shown = child == lastChild ? _overflowing : index < _visible;
      if (shown) visitor(child);
      index++;
      child = childAfter(child);
    }
  }
}
