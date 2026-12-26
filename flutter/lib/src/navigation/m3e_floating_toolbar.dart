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
 * Modified for m3e_ui_kit: a Dart port of FloatingToolbar.kt from
 * androidx.compose.material3 1.5.0 (HorizontalFloatingToolbar and
 * VerticalFloatingToolbar with and without a floating action button,
 * FloatingToolbarDefaults, FloatingToolbarColors, FloatingToolbarState and
 * the exit-always FloatingToolbarScrollBehavior), with the values of
 * FloatingToolbarTokens.kt, FabBaselineTokens.kt, FabMediumTokens.kt and
 * ElevationTokens.kt inlined and the springs of the theme's M3EMotionScheme
 * (Compose's MotionScheme).
 * Compose's nested scroll connections become scroll notification handlers,
 * and the widgets jump to their end state when the platform asks for reduced
 * motion.
 */

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../controls/m3e_toggle_button.dart';
import '../platform/m3e_compose_strings.dart';
import '../theme/m3e_motion.dart';

// FloatingToolbarTokens.
const double _containerHeight = 64; // ContainerHeight
const double _containerLeadingSpace = 8; // ContainerLeadingSpace
const double _containerTrailingSpace = 8; // ContainerTrailingSpace
const double _containerExternalPadding = 16; // ContainerExternalPadding

// FloatingToolbarDefaults.FabSizeRange: FabBaselineTokens.ContainerWidth up
// to FabMediumTokens.ContainerWidth.
const double _fabSizeCollapsedMin = 56;
const double _fabSizeExpandedMax = 80;
// FloatingToolbarDefaults.ToolbarToFabGap.
const double _toolbarToFabGap = 8;

// ElevationTokens.
const double _elevationLevel0 = 0;
const double _elevationLevel1 = 1;
const double _elevationLevel2 = 3;
const double _elevationLevel3 = 6;

// FabBaselineTokens.ContainerShape: ShapeKeyTokens.CornerLarge, Material's
// default large shape.
const double _fabCornerRadius = 16;

// RippleDefaults.RippleAlpha (StateTokens).
const double _pressedStateLayerOpacity = 0.1;
const double _focusStateLayerOpacity = 0.1;
const double _hoverStateLayerOpacity = 0.08;

/// Compose's `Spring.DefaultDisplacementThreshold`, where Float springs end.
const double _defaultVisibilityThreshold = 0.01;

/// `Dp.VisibilityThreshold`, where a Dp spring (`animateDpAsState`) ends.
const double _dpVisibilityThreshold = 0.1;

/// The elevation animation's tween specs (`ElevationDefaults` in
/// internal/Elevation.kt): 120ms FastOutSlowIn into a state, 150ms (120ms
/// from hover) with `OutgoingSpecEasing` back to the default.
const Duration _elevationIncomingDuration = Duration(milliseconds: 120);
const Duration _elevationOutgoingDuration = Duration(milliseconds: 150);
const Duration _elevationHoverOutgoingDuration = Duration(milliseconds: 120);
const Curve _elevationOutgoingEasing = Cubic(0.40, 0.00, 0.60, 1.00);

/// Springs [controller] to [target] from its value and velocity, as a
/// retargeted Compose `Animatable` does, ending once it is within
/// [visibilityThreshold] of the target (the velocity scaled by the spring's
/// natural frequency too), and snapping there.
TickerFuture _animateSpring(
  AnimationController controller,
  double target,
  SpringDescription spring, {
  double visibilityThreshold = _defaultVisibilityThreshold,
}) {
  final omega = math.sqrt(spring.stiffness / spring.mass);
  return controller.animateWith(
    SpringSimulation(
      spring,
      controller.value,
      target,
      controller.velocity,
      tolerance: Tolerance(
        distance: visibilityThreshold,
        velocity: visibilityThreshold * omega,
      ),
      snapToEnd: true,
    ),
  );
}

/// Compose's `lerp(Dp, Dp, Float)`, which does not clamp [fraction].
double _lerpDouble(double start, double stop, double fraction) =>
    start + (stop - start) * fraction;

// ---------------------------------------------------------------------------
// Positions, directions and colors
// ---------------------------------------------------------------------------

/// Where the floating action button of
/// [M3EHorizontalFloatingToolbar.withFab] sits: Compose's
/// `FloatingToolbarHorizontalFabPosition`.
enum M3EFloatingToolbarHorizontalFabPosition {
  /// At the start of the toolbar (left in left-to-right layouts).
  start,

  /// At the end of the toolbar (right in left-to-right layouts).
  end,
}

/// Where the floating action button of [M3EVerticalFloatingToolbar.withFab]
/// sits: Compose's `FloatingToolbarVerticalFabPosition`.
enum M3EFloatingToolbarVerticalFabPosition {
  /// Above the toolbar.
  top,

  /// Below the toolbar.
  bottom,
}

/// The direction a floating toolbar leaves the screen in when an
/// [M3EFloatingToolbarScrollBehavior] hides it: Compose's
/// `FloatingToolbarExitDirection`.
enum M3EFloatingToolbarExitDirection {
  /// Towards the bottom of the screen.
  bottom,

  /// Towards the top of the screen.
  top,

  /// Towards the start of the screen (left in left-to-right layouts).
  start,

  /// Towards the end of the screen (right in left-to-right layouts).
  end,
}

/// The container and content colors of a floating toolbar and of the
/// floating action button beside it: Compose's `FloatingToolbarColors`.
@immutable
class M3EFloatingToolbarColors {
  /// Creates a set of floating toolbar colors;
  /// [M3EFloatingToolbarDefaults.standardFloatingToolbarColors] and
  /// [M3EFloatingToolbarDefaults.vibrantFloatingToolbarColors] give the
  /// defaults.
  const M3EFloatingToolbarColors({
    required this.toolbarContainerColor,
    required this.toolbarContentColor,
    required this.fabContainerColor,
    required this.fabContentColor,
  });

  /// The toolbar's container color.
  final Color toolbarContainerColor;

  /// The color of the toolbar's content: its icons and text take it from the
  /// ambient [IconTheme] and [DefaultTextStyle], as Compose's take
  /// `LocalContentColor`.
  final Color toolbarContentColor;

  /// The container color of a floating action button beside the toolbar.
  final Color fabContainerColor;

  /// The content color of a floating action button beside the toolbar.
  final Color fabContentColor;

  /// A copy of these colors with the given ones replaced.
  M3EFloatingToolbarColors copyWith({
    Color? toolbarContainerColor,
    Color? toolbarContentColor,
    Color? fabContainerColor,
    Color? fabContentColor,
  }) {
    return M3EFloatingToolbarColors(
      toolbarContainerColor:
          toolbarContainerColor ?? this.toolbarContainerColor,
      toolbarContentColor: toolbarContentColor ?? this.toolbarContentColor,
      fabContainerColor: fabContainerColor ?? this.fabContainerColor,
      fabContentColor: fabContentColor ?? this.fabContentColor,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is M3EFloatingToolbarColors &&
        other.toolbarContainerColor == toolbarContainerColor &&
        other.toolbarContentColor == toolbarContentColor &&
        other.fabContainerColor == fabContainerColor &&
        other.fabContentColor == fabContentColor;
  }

  @override
  int get hashCode => Object.hash(
    toolbarContainerColor,
    toolbarContentColor,
    fabContainerColor,
    fabContentColor,
  );
}

/// Default values of the floating toolbars: Compose's
/// `FloatingToolbarDefaults`.
abstract final class M3EFloatingToolbarDefaults {
  /// `FloatingToolbarTokens.ContainerHeight`: a horizontal toolbar's minimum
  /// height and a vertical one's minimum width, 64.
  static const double containerSize = _containerHeight;

  /// The shadow elevation of an expanded toolbar without a floating action
  /// button: Level0 (none).
  static const double containerExpandedElevation = _elevationLevel0;

  /// The shadow elevation of a collapsed toolbar without a floating action
  /// button: Level0 (none).
  static const double containerCollapsedElevation = _elevationLevel0;

  /// The shadow elevation of an expanded toolbar beside a floating action
  /// button: Level1. It applies to the toolbar only; the button has its own.
  static const double containerExpandedElevationWithFab = _elevationLevel1;

  /// The shadow elevation of a collapsed toolbar beside a floating action
  /// button: Level0 (none).
  static const double containerCollapsedElevationWithFab = _elevationLevel0;

  /// `FloatingToolbarTokens.ContainerShape`: fully rounded.
  static const ShapeBorder containerShape = StadiumBorder();

  /// The padding around the toolbar's content: 8 on every side, for 24dp
  /// icons in icon buttons that keep the 48dp touch target.
  static const EdgeInsetsGeometry contentPadding =
      EdgeInsetsDirectional.fromSTEB(
        _containerLeadingSpace,
        _containerLeadingSpace,
        _containerTrailingSpace,
        _containerTrailingSpace,
      );

  /// `FloatingToolbarTokens.ContainerExternalPadding`: the toolbar's
  /// recommended distance from the edge of the screen, 16.
  static const double screenOffset = _containerExternalPadding;

  /// The spring of the expand and collapse animation: the fast spatial
  /// spring of [context]'s [M3EMotionScheme] (Compose's `animationSpec()`,
  /// the theme's `MotionScheme.fastSpatialSpec()`).
  static SpringDescription animationSpec(BuildContext context) =>
      M3EMotionScheme.of(context).fastSpatial;

  /// The scroll distance after which [M3EFloatingToolbarVerticalNestedScroll]
  /// expands or collapses a toolbar: 40.
  static const double scrollDistanceThreshold = 40;

  /// The standard colors: a surfaceContainer toolbar with onSurface content,
  /// and a primaryContainer floating action button with onPrimaryContainer
  /// content. Any color given replaces its default.
  static M3EFloatingToolbarColors standardFloatingToolbarColors(
    ColorScheme scheme, {
    Color? toolbarContainerColor,
    Color? toolbarContentColor,
    Color? fabContainerColor,
    Color? fabContentColor,
  }) {
    return M3EFloatingToolbarColors(
      toolbarContainerColor: toolbarContainerColor ?? scheme.surfaceContainer,
      toolbarContentColor: toolbarContentColor ?? scheme.onSurface,
      fabContainerColor: fabContainerColor ?? scheme.primaryContainer,
      fabContentColor: fabContentColor ?? scheme.onPrimaryContainer,
    );
  }

  /// The vibrant colors: a primaryContainer toolbar with onPrimaryContainer
  /// content, and a tertiaryContainer floating action button with
  /// onTertiaryContainer content. Any color given replaces its default.
  static M3EFloatingToolbarColors vibrantFloatingToolbarColors(
    ColorScheme scheme, {
    Color? toolbarContainerColor,
    Color? toolbarContentColor,
    Color? fabContainerColor,
    Color? fabContentColor,
  }) {
    return M3EFloatingToolbarColors(
      toolbarContainerColor: toolbarContainerColor ?? scheme.primaryContainer,
      toolbarContentColor: toolbarContentColor ?? scheme.onPrimaryContainer,
      fabContainerColor: fabContainerColor ?? scheme.tertiaryContainer,
      fabContentColor: fabContentColor ?? scheme.onTertiaryContainer,
    );
  }
}

// ---------------------------------------------------------------------------
// FloatingToolbarState and the exit-always scroll behavior
// ---------------------------------------------------------------------------

/// The offset of a floating toolbar that an [M3EFloatingToolbarScrollBehavior]
/// moves off the screen and back: Compose's `FloatingToolbarState`.
///
/// It notifies its listeners when [offset] changes.
class M3EFloatingToolbarState extends ChangeNotifier {
  /// Creates a toolbar state, as Compose's `rememberFloatingToolbarState`.
  ///
  /// [initialOffset] should be between [initialOffsetLimit] and zero.
  M3EFloatingToolbarState({
    double initialOffsetLimit = -double.maxFinite,
    double initialOffset = 0,
    double initialContentOffset = 0,
  }) : offsetLimit = initialOffsetLimit,
       _offset = initialOffset,
       contentOffset = initialContentOffset;

  /// How far, in logical pixels and as a negative number, the toolbar may
  /// move: [offset] stays between this and zero. The toolbar sets it to the
  /// distance between its leading edge and the edge of the screen it exits
  /// towards.
  double offsetLimit;

  /// How far the toolbar has moved towards its exit direction, in logical
  /// pixels: zero when fully shown, [offsetLimit] when fully hidden.
  ///
  /// Values set are clamped between [offsetLimit] and zero.
  double get offset => _offset;
  double _offset;
  set offset(double value) {
    final coerced = clampDouble(value, math.min(offsetLimit, 0.0), 0);
    if (coerced == _offset) return;
    _offset = coerced;
    notifyListeners();
  }

  /// The total distance the content under the toolbar has scrolled, in
  /// logical pixels, negative when it moved up.
  double contentOffset;

  /// How far the toolbar is hidden, from 0 (shown) to 1 (hidden).
  double get _collapsedFraction => offsetLimit != 0 ? offset / offsetLimit : 0;
}

/// Moves a floating toolbar off the screen as the content under it scrolls:
/// Compose's `FloatingToolbarScrollBehavior`, as
/// `FloatingToolbarDefaults.exitAlwaysScrollBehavior` makes it.
///
/// Compose connects it to the content with `Modifier.nestedScroll`; in
/// Flutter, pass [handleScrollNotification] to a
/// [NotificationListener]<[ScrollNotification]> around the scrolling
/// content (not around the toolbar), and the behavior to the toolbar:
///
/// ```dart
/// NotificationListener<ScrollNotification>(
///   onNotification: behavior.handleScrollNotification,
///   child: ListView(...),
/// )
/// ```
///
/// Scroll notifications bubble up from every scrollable below the listener,
/// nested ones included, as nested scroll events reach Compose's connection.
/// Only vertical scrolling moves the toolbar, as upstream.
///
/// The toolbar can also be dragged along its exit direction. When a scroll
/// or a drag ends with the toolbar partly hidden, it settles: it keeps
/// moving with what velocity is left, then springs to fully shown or fully
/// hidden, whichever is nearer. Touch exploration (TalkBack, VoiceOver)
/// turns the behavior off, as upstream.
///
/// Create it in a [State] and [dispose] it with that state.
class M3EFloatingToolbarScrollBehavior {
  /// Creates a behavior that hides the toolbar as soon as the content is
  /// pulled up and shows it as soon as the content is pulled down: Compose's
  /// `exitAlwaysScrollBehavior`.
  ///
  /// The toolbar leaves towards [exitDirection]. Without a [state], the
  /// behavior makes its own, which [dispose] disposes. [snapAnimationSpec]
  /// is the spring that settles a partly hidden toolbar: when null, the
  /// default effects spring of the toolbar's [M3EMotionScheme], as
  /// Compose's default is the theme's. Compose's fling decay, `flingAnimationSpec`,
  /// is Android's spline fling ([ClampingScrollSimulation]) here.
  M3EFloatingToolbarScrollBehavior.exitAlways({
    required this.exitDirection,
    M3EFloatingToolbarState? state,
    this.snapAnimationSpec,
  }) : state = state ?? M3EFloatingToolbarState(),
       _ownsState = state == null;

  /// The direction the toolbar leaves the screen in.
  final M3EFloatingToolbarExitDirection exitDirection;

  /// The toolbar's offset, which scrolling and dragging update.
  final M3EFloatingToolbarState state;

  /// The spring that settles a partly hidden toolbar to shown or hidden, or
  /// null for the theme's default effects spring.
  final SpringDescription? snapAnimationSpec;

  final bool _ownsState;

  /// The toolbar that settles the offset, with its ticker.
  _ExitAlwaysScrollableState? _host;

  /// The velocity left when a fling ran into the end of the content: what
  /// Compose's `onPostFling` gets as `available`.
  double _leftoverVelocity = 0;

  /// Moves the toolbar by the distance the content scrolled: Compose's
  /// `onPostScroll` and `onPostFling`. Pass it to a [NotificationListener]
  /// around the scrolling content; it never stops a notification.
  bool handleScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    final reversed = axisDirectionIsReversed(
      notification.metrics.axisDirection,
    );
    switch (notification) {
      case ScrollUpdateNotification(:final scrollDelta, :final dragDetails):
        // Compose's `consumed.y` is in screen space: negative when the
        // content moves up.
        final delta = scrollDelta ?? 0;
        final consumed = reversed ? delta : -delta;
        if (dragDetails != null) _host?._stopSettling();
        _host?._updateOffsetLimit();
        state.contentOffset += consumed;
        state.offset += consumed;
      case OverscrollNotification(:final velocity, :final dragDetails):
        if (dragDetails == null) {
          _leftoverVelocity = reversed ? velocity : -velocity;
        }
      case ScrollEndNotification():
        final velocity = _leftoverVelocity;
        _leftoverVelocity = 0;
        if (velocity > 0 &&
            (state.offset == 0 || state.offset == state.offsetLimit)) {
          // Reset the total content offset to zero when scrolling all the
          // way down, as upstream, to drop float inaccuracies.
          state.contentOffset = 0;
        }
        _settle(velocity);
      default:
        break;
    }
    return false;
  }

  void _settle(double velocity) {
    final host = _host;
    if (host != null) {
      host._settle(velocity);
    } else {
      _settleImmediately(state, velocity);
    }
  }

  /// Releases the state the behavior made, if it made one.
  void dispose() {
    if (_ownsState) state.dispose();
  }
}

/// Settles [state] without animating: the fling's end, then the nearer of
/// shown and hidden.
void _settleImmediately(M3EFloatingToolbarState state, double velocity) {
  final fraction = state._collapsedFraction;
  if (fraction < 0.01 || fraction == 1) return;
  if (velocity.abs() > 1) {
    final fling = ClampingScrollSimulation(position: 0, velocity: velocity);
    state.offset += fling.x(double.maxFinite);
  }
  if (state.offset < 0 && state.offset > state.offsetLimit) {
    state.offset = state._collapsedFraction < 0.5 ? 0 : state.offsetLimit;
  }
}

/// Expands and collapses a floating toolbar as the vertical scrollables
/// below it scroll: Compose's
/// `FloatingToolbarDefaults.floatingToolbarVerticalNestedScroll` modifier.
///
/// Wrap the scrolling content (not the toolbar) in it. Scrolling down
/// through the content (towards its end) by
/// [expandScrollDistanceThreshold] calls [onCollapse]; scrolling back by
/// [collapseScrollDistanceThreshold] calls [onExpand], as upstream's code
/// does. Compose's `reverseLayout` flag is not needed: Flutter's scroll
/// notifications already say which way the content runs.
///
/// Typically for a toolbar with a floating action button at a side of the
/// screen, which then keeps only its button while the content is read.
class M3EFloatingToolbarVerticalNestedScroll extends StatefulWidget {
  /// Watches [child]'s vertical scrolling for a toolbar that is [expanded].
  const M3EFloatingToolbarVerticalNestedScroll({
    super.key,
    required this.expanded,
    required this.onExpand,
    required this.onCollapse,
    this.expandScrollDistanceThreshold =
        M3EFloatingToolbarDefaults.scrollDistanceThreshold,
    this.collapseScrollDistanceThreshold =
        M3EFloatingToolbarDefaults.scrollDistanceThreshold,
    required this.child,
  });

  /// Whether the toolbar is expanded now.
  final bool expanded;

  /// Called when the toolbar should expand.
  final VoidCallback onExpand;

  /// Called when the toolbar should collapse.
  final VoidCallback onCollapse;

  /// The scroll distance, in logical pixels, after the last collapse at
  /// which scrolling back expands the toolbar.
  final double expandScrollDistanceThreshold;

  /// The scroll distance, in logical pixels, after the last expansion at
  /// which scrolling on collapses the toolbar.
  final double collapseScrollDistanceThreshold;

  /// The scrolling content.
  final Widget child;

  @override
  State<M3EFloatingToolbarVerticalNestedScroll> createState() =>
      _M3EFloatingToolbarVerticalNestedScrollState();
}

class _M3EFloatingToolbarVerticalNestedScrollState
    extends State<M3EFloatingToolbarVerticalNestedScroll> {
  double _contentOffset = 0;
  double _threshold = 0;

  @override
  void initState() {
    super.initState();
    _updateThreshold();
  }

  @override
  void didUpdateWidget(M3EFloatingToolbarVerticalNestedScroll oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expanded != widget.expanded ||
        oldWidget.expandScrollDistanceThreshold !=
            widget.expandScrollDistanceThreshold ||
        oldWidget.collapseScrollDistanceThreshold !=
            widget.collapseScrollDistanceThreshold) {
      _updateThreshold();
    }
  }

  void _updateThreshold() {
    _threshold = widget.expanded
        ? _contentOffset - widget.collapseScrollDistanceThreshold
        : _contentOffset + widget.expandScrollDistanceThreshold;
  }

  bool _onScrollUpdate(ScrollUpdateNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    // Upstream's `consumed.y * reverseLayoutFactor`: negative towards the
    // end of the content, whichever way it runs.
    final scrollDelta = -(notification.scrollDelta ?? 0);
    _contentOffset += scrollDelta;
    if (scrollDelta < 0 && _contentOffset <= _threshold) {
      _threshold = _contentOffset + widget.expandScrollDistanceThreshold;
      widget.onCollapse();
    } else if (scrollDelta > 0 && _contentOffset >= _threshold) {
      _threshold = _contentOffset - widget.collapseScrollDistanceThreshold;
      widget.onExpand();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollUpdateNotification>(
      onNotification: _onScrollUpdate,
      child: widget.child,
    );
  }
}

// ---------------------------------------------------------------------------
// HorizontalFloatingToolbar and VerticalFloatingToolbar
// ---------------------------------------------------------------------------

/// Material 3 Expressive horizontal floating toolbar: a pill of actions in a
/// row that floats over the content. A port of Compose's
/// `HorizontalFloatingToolbar`.
///
/// The default constructor lays [children] out in a row, at least 64 high
/// with 8 of padding, between [leadingChildren] and [trailingChildren],
/// which are shown only while [expanded]: they grow from and shrink to
/// nothing on the theme's fast spatial spring.
///
/// [M3EHorizontalFloatingToolbar.withFab] puts a floating action button
/// (typically an [M3EFloatingToolbarFab]) beside the toolbar instead. When
/// collapsed, only the button shows, at 80; when expanded, the toolbar slides
/// out from behind it and the button shrinks to 56.
///
/// Place it over the content, [M3EFloatingToolbarDefaults.screenOffset]
/// from the edge of the screen: for example in a [Stack] that fills the
/// screen, in an [Align] with [Alignment.bottomCenter] and a [Padding] of
/// 16 below. Give it a [scrollBehavior] to move it off the screen as the
/// content scrolls.
///
/// The toolbar stays expanded, and does not move with [scrollBehavior], while
/// a touch exploration service (TalkBack, VoiceOver) is on, as upstream; the
/// content (or the floating action button) then offers a custom
/// accessibility action to collapse it and expand it again. A child of
/// [children] that is a single button carries the action in its own node,
/// as upstream; any other child (a row of buttons, a button group) carries
/// it in a node of its own around its buttons' nodes, since Flutter cannot
/// add it to each button inside, as Compose's `childSemantics` does.
class M3EHorizontalFloatingToolbar extends StatelessWidget {
  /// Creates a horizontal floating toolbar of [children], with optional
  /// [leadingChildren] and [trailingChildren] shown while [expanded].
  const M3EHorizontalFloatingToolbar({
    super.key,
    required this.expanded,
    this.colors,
    this.contentPadding = M3EFloatingToolbarDefaults.contentPadding,
    this.scrollBehavior,
    this.shape = M3EFloatingToolbarDefaults.containerShape,
    this.leadingChildren,
    this.trailingChildren,
    this.expandedShadowElevation =
        M3EFloatingToolbarDefaults.containerExpandedElevation,
    this.collapsedShadowElevation =
        M3EFloatingToolbarDefaults.containerCollapsedElevation,
    this.expandActionLabel,
    this.collapseActionLabel,
    required this.children,
  }) : floatingActionButton = null,
       floatingActionButtonPosition =
           M3EFloatingToolbarHorizontalFabPosition.end,
       animationSpec = null;

  /// Creates a horizontal floating toolbar of [children] beside
  /// [floatingActionButton], typically an [M3EFloatingToolbarFab] of the
  /// same variant as [colors].
  ///
  /// The toolbar sizes the button: 80 when collapsed, 56 when expanded.
  /// [animationSpec] is the spring of the expand and collapse animation;
  /// when null, [M3EFloatingToolbarDefaults.animationSpec], the theme's.
  ///
  /// At the side of the screen, expand and collapse the toolbar with
  /// [M3EFloatingToolbarVerticalNestedScroll]. Centred along the top or
  /// bottom edge, keep it expanded and give it a [scrollBehavior] instead,
  /// so the button never sits off centre.
  const M3EHorizontalFloatingToolbar.withFab({
    super.key,
    required this.expanded,
    required Widget this.floatingActionButton,
    this.colors,
    this.contentPadding = M3EFloatingToolbarDefaults.contentPadding,
    this.scrollBehavior,
    this.shape = M3EFloatingToolbarDefaults.containerShape,
    this.floatingActionButtonPosition =
        M3EFloatingToolbarHorizontalFabPosition.end,
    this.animationSpec,
    this.expandedShadowElevation =
        M3EFloatingToolbarDefaults.containerExpandedElevationWithFab,
    this.collapsedShadowElevation =
        M3EFloatingToolbarDefaults.containerCollapsedElevationWithFab,
    this.expandActionLabel,
    this.collapseActionLabel,
    required this.children,
  }) : leadingChildren = null,
       trailingChildren = null;

  /// Whether the toolbar is expanded: showing [leadingChildren] and
  /// [trailingChildren], or, beside a floating action button, the toolbar
  /// itself.
  final bool expanded;

  /// The toolbar's colors. Defaults to
  /// [M3EFloatingToolbarDefaults.standardFloatingToolbarColors].
  final M3EFloatingToolbarColors? colors;

  /// The padding around the content.
  final EdgeInsetsGeometry contentPadding;

  /// Moves the whole toolbar off the screen as the content scrolls; none by
  /// default.
  final M3EFloatingToolbarScrollBehavior? scrollBehavior;

  /// The toolbar's shape; fully rounded by default.
  final ShapeBorder shape;

  /// Shown before [children] while [expanded], in a row.
  final List<Widget>? leadingChildren;

  /// Shown after [children] while [expanded], in a row.
  final List<Widget>? trailingChildren;

  /// The toolbar's shadow elevation when expanded.
  final double expandedShadowElevation;

  /// The toolbar's shadow elevation when collapsed.
  final double collapsedShadowElevation;

  /// The floating action button beside the toolbar, if made with
  /// [M3EHorizontalFloatingToolbar.withFab].
  final Widget? floatingActionButton;

  /// Where [floatingActionButton] sits.
  final M3EFloatingToolbarHorizontalFabPosition floatingActionButtonPosition;

  /// The spring of the expand and collapse animation beside a floating
  /// action button, or null for the theme's
  /// ([M3EFloatingToolbarDefaults.animationSpec]).
  final SpringDescription? animationSpec;

  /// The label of the custom accessibility action that expands the toolbar.
  /// Defaults to "Expand toolbar" (in English or Chinese).
  final String? expandActionLabel;

  /// The label of the custom accessibility action that collapses the
  /// toolbar. Defaults to "Collapse toolbar" (in English or Chinese).
  final String? collapseActionLabel;

  /// The toolbar's main content, in a row: typically icon buttons.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return _FloatingToolbar(
      axis: Axis.horizontal,
      expanded: expanded,
      colors: colors,
      contentPadding: contentPadding,
      scrollBehavior: scrollBehavior,
      shape: shape,
      leadingChildren: leadingChildren,
      trailingChildren: trailingChildren,
      expandedShadowElevation: expandedShadowElevation,
      collapsedShadowElevation: collapsedShadowElevation,
      floatingActionButton: floatingActionButton,
      fabAtStart:
          floatingActionButtonPosition ==
          M3EFloatingToolbarHorizontalFabPosition.start,
      animationSpec: animationSpec,
      expandActionLabel: expandActionLabel,
      collapseActionLabel: collapseActionLabel,
      children: children,
    );
  }
}

/// Material 3 Expressive vertical floating toolbar: a pill of actions in a
/// column that floats over the content. A port of Compose's
/// `VerticalFloatingToolbar`.
///
/// The default constructor lays [children] out in a column, at least 64 wide
/// with 8 of padding, between [leadingChildren] (above) and
/// [trailingChildren] (below), which are shown only while [expanded]: they
/// grow from and shrink to nothing on the theme's fast spatial spring.
///
/// [M3EVerticalFloatingToolbar.withFab] puts a floating action button
/// (typically an [M3EFloatingToolbarFab]) above or below the toolbar
/// instead. When collapsed, only the button shows, at 80; when expanded, the
/// toolbar slides out from behind it and the button shrinks to 56.
///
/// Place it over the content, [M3EFloatingToolbarDefaults.screenOffset]
/// from the edge of the screen, and give it a [scrollBehavior] to move it
/// off the screen as the content scrolls. Touch exploration keeps it
/// expanded, and its content offers the accessibility actions, as for
/// [M3EHorizontalFloatingToolbar].
class M3EVerticalFloatingToolbar extends StatelessWidget {
  /// Creates a vertical floating toolbar of [children], with optional
  /// [leadingChildren] and [trailingChildren] shown while [expanded].
  const M3EVerticalFloatingToolbar({
    super.key,
    required this.expanded,
    this.colors,
    this.contentPadding = M3EFloatingToolbarDefaults.contentPadding,
    this.scrollBehavior,
    this.shape = M3EFloatingToolbarDefaults.containerShape,
    this.leadingChildren,
    this.trailingChildren,
    this.expandedShadowElevation =
        M3EFloatingToolbarDefaults.containerExpandedElevation,
    this.collapsedShadowElevation =
        M3EFloatingToolbarDefaults.containerCollapsedElevation,
    this.expandActionLabel,
    this.collapseActionLabel,
    required this.children,
  }) : floatingActionButton = null,
       floatingActionButtonPosition =
           M3EFloatingToolbarVerticalFabPosition.bottom,
       animationSpec = null;

  /// Creates a vertical floating toolbar of [children] above or below
  /// [floatingActionButton], typically an [M3EFloatingToolbarFab] of the
  /// same variant as [colors].
  ///
  /// The toolbar sizes the button: 80 when collapsed, 56 when expanded.
  /// [animationSpec] is the spring of the expand and collapse animation;
  /// when null, [M3EFloatingToolbarDefaults.animationSpec], the theme's.
  ///
  /// Along the top or bottom of the screen, expand and collapse the toolbar
  /// with [M3EFloatingToolbarVerticalNestedScroll]. Centred along a side,
  /// keep it expanded and give it a [scrollBehavior] instead.
  const M3EVerticalFloatingToolbar.withFab({
    super.key,
    required this.expanded,
    required Widget this.floatingActionButton,
    this.colors,
    this.contentPadding = M3EFloatingToolbarDefaults.contentPadding,
    this.scrollBehavior,
    this.shape = M3EFloatingToolbarDefaults.containerShape,
    this.floatingActionButtonPosition =
        M3EFloatingToolbarVerticalFabPosition.bottom,
    this.animationSpec,
    this.expandedShadowElevation =
        M3EFloatingToolbarDefaults.containerExpandedElevationWithFab,
    this.collapsedShadowElevation =
        M3EFloatingToolbarDefaults.containerCollapsedElevationWithFab,
    this.expandActionLabel,
    this.collapseActionLabel,
    required this.children,
  }) : leadingChildren = null,
       trailingChildren = null;

  /// Whether the toolbar is expanded: showing [leadingChildren] and
  /// [trailingChildren], or, beside a floating action button, the toolbar
  /// itself.
  final bool expanded;

  /// The toolbar's colors. Defaults to
  /// [M3EFloatingToolbarDefaults.standardFloatingToolbarColors].
  final M3EFloatingToolbarColors? colors;

  /// The padding around the content.
  final EdgeInsetsGeometry contentPadding;

  /// Moves the whole toolbar off the screen as the content scrolls; none by
  /// default.
  final M3EFloatingToolbarScrollBehavior? scrollBehavior;

  /// The toolbar's shape; fully rounded by default.
  final ShapeBorder shape;

  /// Shown above [children] while [expanded], in a column.
  final List<Widget>? leadingChildren;

  /// Shown below [children] while [expanded], in a column.
  final List<Widget>? trailingChildren;

  /// The toolbar's shadow elevation when expanded.
  final double expandedShadowElevation;

  /// The toolbar's shadow elevation when collapsed.
  final double collapsedShadowElevation;

  /// The floating action button beside the toolbar, if made with
  /// [M3EVerticalFloatingToolbar.withFab].
  final Widget? floatingActionButton;

  /// Where [floatingActionButton] sits.
  final M3EFloatingToolbarVerticalFabPosition floatingActionButtonPosition;

  /// The spring of the expand and collapse animation beside a floating
  /// action button, or null for the theme's
  /// ([M3EFloatingToolbarDefaults.animationSpec]).
  final SpringDescription? animationSpec;

  /// The label of the custom accessibility action that expands the toolbar.
  /// Defaults to "Expand toolbar" (in English or Chinese).
  final String? expandActionLabel;

  /// The label of the custom accessibility action that collapses the
  /// toolbar. Defaults to "Collapse toolbar" (in English or Chinese).
  final String? collapseActionLabel;

  /// The toolbar's main content, in a column: typically icon buttons.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return _FloatingToolbar(
      axis: Axis.vertical,
      expanded: expanded,
      colors: colors,
      contentPadding: contentPadding,
      scrollBehavior: scrollBehavior,
      shape: shape,
      leadingChildren: leadingChildren,
      trailingChildren: trailingChildren,
      expandedShadowElevation: expandedShadowElevation,
      collapsedShadowElevation: collapsedShadowElevation,
      floatingActionButton: floatingActionButton,
      fabAtStart:
          floatingActionButtonPosition ==
          M3EFloatingToolbarVerticalFabPosition.top,
      animationSpec: animationSpec,
      expandActionLabel: expandActionLabel,
      collapseActionLabel: collapseActionLabel,
      children: children,
    );
  }
}

/// The public toolbars' shared body: what Compose's four public composables
/// do before calling their layouts.
class _FloatingToolbar extends StatefulWidget {
  const _FloatingToolbar({
    required this.axis,
    required this.expanded,
    required this.colors,
    required this.contentPadding,
    required this.scrollBehavior,
    required this.shape,
    required this.leadingChildren,
    required this.trailingChildren,
    required this.expandedShadowElevation,
    required this.collapsedShadowElevation,
    required this.floatingActionButton,
    required this.fabAtStart,
    required this.animationSpec,
    required this.expandActionLabel,
    required this.collapseActionLabel,
    required this.children,
  });

  final Axis axis;
  final bool expanded;
  final M3EFloatingToolbarColors? colors;
  final EdgeInsetsGeometry contentPadding;
  final M3EFloatingToolbarScrollBehavior? scrollBehavior;
  final ShapeBorder shape;
  final List<Widget>? leadingChildren;
  final List<Widget>? trailingChildren;
  final double expandedShadowElevation;
  final double collapsedShadowElevation;
  final Widget? floatingActionButton;
  final bool fabAtStart;
  final SpringDescription? animationSpec;
  final String? expandActionLabel;
  final String? collapseActionLabel;
  final List<Widget> children;

  @override
  State<_FloatingToolbar> createState() => _FloatingToolbarState();
}

class _FloatingToolbarState extends State<_FloatingToolbar> {
  /// Compose's `forceCollapse`: set by the custom accessibility actions.
  bool _forceCollapse = false;

  void _onA11yForceCollapse(bool force) {
    setState(() => _forceCollapse = force);
  }

  @override
  Widget build(BuildContext context) {
    // Flutter's counterpart of Compose's touch exploration state.
    final touchExploration = MediaQuery.accessibleNavigationOf(context);
    final expanded = !_forceCollapse && (touchExploration || widget.expanded);
    final scrollBehavior = touchExploration ? null : widget.scrollBehavior;
    final colors =
        widget.colors ??
        M3EFloatingToolbarDefaults.standardFloatingToolbarColors(
          Theme.of(context).colorScheme,
        );
    final actions = <CustomSemanticsAction, VoidCallback>{
      if (expanded)
        CustomSemanticsAction(
          label:
              widget.collapseActionLabel ??
              ComposeString.floatingToolbarCollapse.of(context),
        ): () =>
            _onA11yForceCollapse(true)
      else
        CustomSemanticsAction(
          label:
              widget.expandActionLabel ??
              ComposeString.floatingToolbarExpand.of(context),
        ): () =>
            _onA11yForceCollapse(false),
    };

    final fab = widget.floatingActionButton;
    Widget toolbar = fab == null
        ? _ToolbarLayout(
            axis: widget.axis,
            expanded: expanded,
            actions: actions,
            colors: colors,
            contentPadding: widget.contentPadding,
            shape: widget.shape,
            leadingChildren: widget.leadingChildren,
            trailingChildren: widget.trailingChildren,
            expandedShadowElevation: widget.expandedShadowElevation,
            collapsedShadowElevation: widget.collapsedShadowElevation,
            children: widget.children,
          )
        : _ToolbarWithFab(
            axis: widget.axis,
            expanded: expanded,
            actions: actions,
            colors: colors,
            contentPadding: widget.contentPadding,
            shape: widget.shape,
            fab: fab,
            fabAtStart: widget.fabAtStart,
            animationSpec:
                widget.animationSpec ??
                M3EFloatingToolbarDefaults.animationSpec(context),
            expandedShadowElevation: widget.expandedShadowElevation,
            collapsedShadowElevation: widget.collapsedShadowElevation,
            children: widget.children,
          );
    // The expand and collapse animations repaint only the toolbar.
    toolbar = RepaintBoundary(child: toolbar);
    if (scrollBehavior != null) {
      toolbar = _ExitAlwaysScrollable(
        behavior: scrollBehavior,
        // Upstream keeps an offscreen toolbar out of keyboard focus only
        // when it has no floating action button.
        excludeFocusWhenMoved: fab == null,
        child: toolbar,
      );
    }
    return toolbar;
  }
}

/// Gives each of [children] the toolbar's custom accessibility action.
///
/// Upstream's content buttons (`IconButton`, `Surface(onClick)`) take the
/// action from the content's `parentSemantics` through `childSemantics`, so
/// every button keeps its own node with the action. Flutter cannot reach
/// into a child's nodes from outside: a child that is a single button is
/// merged with the action into one node instead; any other child (a row of
/// buttons, a button group) gets a node of its own that carries the action
/// around its buttons' nodes, which merging would fold into one.
List<Widget> _withToolbarActions(
  List<Widget> children,
  Map<CustomSemanticsAction, VoidCallback> actions,
) => [
  for (final child in children)
    if (_isSingleButton(child))
      MergeSemantics(
        child: Semantics(customSemanticsActions: actions, child: child),
      )
    else
      Semantics(
        container: true,
        explicitChildNodes: true,
        customSemanticsActions: actions,
        child: child,
      ),
];

/// Whether [widget] is one button, behind any tooltip, semantics or key:
/// one semantics node that the toolbar's action can merge into.
bool _isSingleButton(Widget widget) {
  var current = widget;
  while (true) {
    switch (current) {
      case Tooltip(:final child?):
      case Semantics(:final child?):
      case KeyedSubtree(:final child):
        current = child;
      case IconButton() ||
          ButtonStyleButton() ||
          FloatingActionButton() ||
          M3EToggleButton() ||
          M3EFloatingToolbarFab():
        return true;
      default:
        return false;
    }
  }
}

// ---------------------------------------------------------------------------
// HorizontalFloatingToolbarLayout and VerticalFloatingToolbarLayout
// ---------------------------------------------------------------------------

class _ToolbarLayout extends StatefulWidget {
  const _ToolbarLayout({
    required this.axis,
    required this.expanded,
    required this.actions,
    required this.colors,
    required this.contentPadding,
    required this.shape,
    required this.leadingChildren,
    required this.trailingChildren,
    required this.expandedShadowElevation,
    required this.collapsedShadowElevation,
    required this.children,
  });

  final Axis axis;
  final bool expanded;
  final Map<CustomSemanticsAction, VoidCallback> actions;
  final M3EFloatingToolbarColors colors;
  final EdgeInsetsGeometry contentPadding;
  final ShapeBorder shape;
  final List<Widget>? leadingChildren;
  final List<Widget>? trailingChildren;
  final double expandedShadowElevation;
  final double collapsedShadowElevation;
  final List<Widget> children;

  @override
  State<_ToolbarLayout> createState() => _ToolbarLayoutState();
}

class _ToolbarLayoutState extends State<_ToolbarLayout>
    with SingleTickerProviderStateMixin {
  // Compose's animateDpAsState of the shadow elevation, on the fast-spatial
  // spring.
  late double _elevationTarget;
  late final AnimationController _elevation;

  @override
  void initState() {
    super.initState();
    _elevationTarget = _targetElevation;
    _elevation = AnimationController.unbounded(
      vsync: this,
      value: _elevationTarget,
    );
  }

  double get _targetElevation => widget.expanded
      ? widget.expandedShadowElevation
      : widget.collapsedShadowElevation;

  @override
  void didUpdateWidget(_ToolbarLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    final target = _targetElevation;
    if (target == _elevationTarget) return;
    _elevationTarget = target;
    if (m3eReducedMotionOf(context)) {
      _elevation.value = target;
    } else {
      _animateSpring(
        _elevation,
        target,
        M3EFloatingToolbarDefaults.animationSpec(context),
        visibilityThreshold: _dpVisibilityThreshold,
      );
    }
  }

  @override
  void dispose() {
    _elevation.dispose();
    super.dispose();
  }

  Widget _group(List<Widget> children) => Flex(
    direction: widget.axis,
    mainAxisSize: MainAxisSize.min,
    // Compose's inner Row and Column align their children to the top and
    // the start.
    crossAxisAlignment: CrossAxisAlignment.start,
    children: children,
  );

  @override
  Widget build(BuildContext context) {
    final horizontal = widget.axis == Axis.horizontal;
    final leading = widget.leadingChildren;
    final trailing = widget.trailingChildren;
    final contentColor = widget.colors.toolbarContentColor;

    Widget toolbar = Flex(
      direction: widget.axis,
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (leading != null)
          _AnimatedVisibility(
            visible: widget.expanded,
            axis: widget.axis,
            // A horizontal leading group expands from its start and shrinks
            // towards its end; a vertical one does both at its bottom.
            expandFromEnd: !horizontal,
            shrinkTowardsEnd: true,
            child: _group(leading),
          ),
        _group(_withToolbarActions(widget.children, widget.actions)),
        if (trailing != null)
          _AnimatedVisibility(
            visible: widget.expanded,
            axis: widget.axis,
            expandFromEnd: horizontal,
            shrinkTowardsEnd: false,
            child: _group(trailing),
          ),
      ],
    );
    toolbar = IconTheme.merge(
      data: IconThemeData(color: contentColor),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: contentColor),
        child: toolbar,
      ),
    );
    toolbar = ConstrainedBox(
      constraints: horizontal
          ? const BoxConstraints(minHeight: _containerHeight)
          : const BoxConstraints(minWidth: _containerHeight),
      child: Padding(padding: widget.contentPadding, child: toolbar),
    );
    final textDirection = Directionality.of(context);
    return AnimatedBuilder(
      animation: _elevation,
      child: toolbar,
      builder: (context, child) => PhysicalShape(
        clipper: ShapeBorderClipper(
          shape: widget.shape,
          textDirection: textDirection,
        ),
        clipBehavior: Clip.antiAlias,
        // The fast-spatial spring overshoots; a shadow has no negative
        // elevation.
        elevation: math.max(0.0, _elevation.value),
        color: widget.colors.toolbarContainerColor,
        child: child,
      ),
    );
  }
}

/// Compose's `AnimatedVisibility` with the toolbar's
/// `horizontalEnterTransition`/`horizontalExitTransition` (or the vertical
/// ones): the child's size along [axis] springs from zero to full and back on
/// the fast-spatial spring, clipped, and the child leaves the tree once
/// hidden.
class _AnimatedVisibility extends StatefulWidget {
  const _AnimatedVisibility({
    required this.visible,
    required this.axis,
    required this.expandFromEnd,
    required this.shrinkTowardsEnd,
    required this.child,
  });

  final bool visible;
  final Axis axis;

  /// Whether the child is pinned to the right (bottom) of its growing box
  /// as it expands, rather than to the left (top).
  final bool expandFromEnd;

  /// Whether the child is pinned to the right (bottom) of its shrinking box
  /// as it shrinks.
  final bool shrinkTowardsEnd;

  final Widget child;

  @override
  State<_AnimatedVisibility> createState() => _AnimatedVisibilityState();
}

class _AnimatedVisibilityState extends State<_AnimatedVisibility>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress;

  /// The alignment latched when an animation starts, as Compose's
  /// `currentAlignment`.
  bool _alignEnd = false;
  late bool _gone;

  @override
  void initState() {
    super.initState();
    _progress = AnimationController.unbounded(
      vsync: this,
      value: widget.visible ? 1 : 0,
    )..addListener(_onTick);
    _gone = !widget.visible;
  }

  @override
  void didUpdateWidget(_AnimatedVisibility oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.visible == widget.visible) return;
    if (!_progress.isAnimating) {
      _alignEnd = widget.visible
          ? widget.expandFromEnd
          : widget.shrinkTowardsEnd;
    }
    _gone = false;
    final target = widget.visible ? 1.0 : 0.0;
    if (m3eReducedMotionOf(context)) {
      _progress.value = target;
    } else {
      _animateSpring(
        _progress,
        target,
        M3EFloatingToolbarDefaults.animationSpec(context),
      );
    }
  }

  void _onTick() {
    final gone =
        !widget.visible && !_progress.isAnimating && _progress.value <= 0;
    if (gone != _gone && mounted) setState(() => _gone = gone);
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_gone) return const SizedBox.shrink();
    return _ExpandShrink(
      axis: widget.axis,
      progress: _progress,
      alignEnd: _alignEnd,
      child: widget.child,
    );
  }
}

class _ExpandShrink extends SingleChildRenderObjectWidget {
  const _ExpandShrink({
    required this.axis,
    required this.progress,
    required this.alignEnd,
    super.child,
  });

  final Axis axis;
  final Animation<double> progress;
  final bool alignEnd;

  @override
  _RenderExpandShrink createRenderObject(BuildContext context) =>
      _RenderExpandShrink(axis: axis, progress: progress, alignEnd: alignEnd);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderExpandShrink renderObject,
  ) {
    renderObject
      ..axis = axis
      ..progress = progress
      ..alignEnd = alignEnd;
  }
}

/// Lays its child out at full size and takes [progress] of it along [axis],
/// clipped: Compose's expand and shrink, whose alignment is resolved
/// left-to-right whatever the layout direction (upstream aligns with
/// `LayoutDirection.Ltr`).
class _RenderExpandShrink extends RenderShiftedBox {
  _RenderExpandShrink({
    required this._axis,
    required this._progress,
    required this._alignEnd,
  }) : super(null);

  Axis get axis => _axis;
  Axis _axis;
  set axis(Axis value) {
    if (value == _axis) return;
    _axis = value;
    markNeedsLayout();
  }

  Animation<double> get progress => _progress;
  Animation<double> _progress;
  set progress(Animation<double> value) {
    if (identical(value, _progress)) return;
    if (attached) _progress.removeListener(markNeedsLayout);
    _progress = value;
    if (attached) _progress.addListener(markNeedsLayout);
    markNeedsLayout();
  }

  bool get alignEnd => _alignEnd;
  bool _alignEnd;
  set alignEnd(bool value) {
    if (value == _alignEnd) return;
    _alignEnd = value;
    markNeedsLayout();
  }

  final LayerHandle<ClipRectLayer> _clipLayer = LayerHandle<ClipRectLayer>();

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _progress.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  void dispose() {
    _clipLayer.layer = null;
    super.dispose();
  }

  // Compose's IntSize converter keeps a spring's undershoot at zero.
  double get _factor => math.max(progress.value, 0.0);

  Size _sizeFor(Size full) => axis == Axis.horizontal
      ? Size(full.width * _factor, full.height)
      : Size(full.width, full.height * _factor);

  @override
  double computeMinIntrinsicWidth(double height) =>
      super.computeMinIntrinsicWidth(height) *
      (axis == Axis.horizontal ? _factor : 1);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      super.computeMaxIntrinsicWidth(height) *
      (axis == Axis.horizontal ? _factor : 1);

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(width) *
      (axis == Axis.vertical ? _factor : 1);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(width) *
      (axis == Axis.vertical ? _factor : 1);

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(_sizeFor(child.getDryLayout(constraints)));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    final full = child.size;
    size = constraints.constrain(_sizeFor(full));
    (child.parentData! as BoxParentData).offset = !alignEnd
        ? Offset.zero
        : axis == Axis.horizontal
        ? Offset(size.width - full.width, 0)
        : Offset(0, size.height - full.height);
  }

  bool get _clips {
    final child = this.child;
    return child != null &&
        (child.size != size ||
            (child.parentData! as BoxParentData).offset != Offset.zero);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) return;
    if (!_clips) {
      _clipLayer.layer = null;
      super.paint(context, offset);
      return;
    }
    _clipLayer.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      oldLayer: _clipLayer.layer,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (!(Offset.zero & size).contains(position)) return false;
    return super.hitTestChildren(result, position: position);
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      _clips ? Offset.zero & size : null;
}

// ---------------------------------------------------------------------------
// HorizontalFloatingToolbarWithFabLayout and
// VerticalFloatingToolbarWithFabLayout
// ---------------------------------------------------------------------------

class _ToolbarWithFab extends StatefulWidget {
  const _ToolbarWithFab({
    required this.axis,
    required this.expanded,
    required this.actions,
    required this.colors,
    required this.contentPadding,
    required this.shape,
    required this.fab,
    required this.fabAtStart,
    required this.animationSpec,
    required this.expandedShadowElevation,
    required this.collapsedShadowElevation,
    required this.children,
  });

  final Axis axis;
  final bool expanded;
  final Map<CustomSemanticsAction, VoidCallback> actions;
  final M3EFloatingToolbarColors colors;
  final EdgeInsetsGeometry contentPadding;
  final ShapeBorder shape;
  final Widget fab;
  final bool fabAtStart;
  final SpringDescription animationSpec;
  final double expandedShadowElevation;
  final double collapsedShadowElevation;
  final List<Widget> children;

  @override
  State<_ToolbarWithFab> createState() => _ToolbarWithFabState();
}

class _ToolbarWithFabState extends State<_ToolbarWithFab>
    with SingleTickerProviderStateMixin {
  // Compose's `expandedProgress`: 1 expanded, 0 collapsed; the spring
  // overshoots both.
  late final AnimationController _progress;

  /// Whether the toolbar has finished collapsing: its content then takes no
  /// focus and no semantics, as upstream's zero-size content gets none on
  /// screen.
  late bool _hidden;

  @override
  void initState() {
    super.initState();
    _progress = AnimationController.unbounded(
      vsync: this,
      value: widget.expanded ? 1 : 0,
    )..addListener(_onTick);
    _hidden = !widget.expanded;
  }

  @override
  void didUpdateWidget(_ToolbarWithFab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expanded == widget.expanded) return;
    final target = widget.expanded ? 1.0 : 0.0;
    if (widget.expanded) _hidden = false;
    if (m3eReducedMotionOf(context)) {
      _progress.value = target;
    } else {
      _animateSpring(_progress, target, widget.animationSpec);
    }
  }

  void _onTick() {
    final hidden =
        !widget.expanded && !_progress.isAnimating && _progress.value <= 0;
    if (hidden != _hidden && mounted) setState(() => _hidden = hidden);
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final contentColor = widget.colors.toolbarContentColor;
    Widget toolbar = Padding(
      padding: widget.contentPadding,
      child: SingleChildScrollView(
        scrollDirection: widget.axis,
        primary: false,
        child: IconTheme.merge(
          data: IconThemeData(color: contentColor),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: contentColor),
            child: Flex(
              direction: widget.axis,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: widget.children,
            ),
          ),
        ),
      ),
    );
    toolbar = ExcludeFocus(
      excluding: _hidden,
      child: ExcludeSemantics(excluding: _hidden, child: toolbar),
    );
    // Upstream's floating action button box carries the toolbar's custom
    // action, which the button's `childSemantics` takes into its own node.
    final fab = MergeSemantics(
      child: Semantics(
        customSemanticsActions: widget.actions,
        child: widget.fab,
      ),
    );
    return _ToolbarWithFabLayout(
      axis: widget.axis,
      progress: _progress,
      fabAtStart: widget.fabAtStart,
      textDirection: Directionality.of(context),
      shape: widget.shape,
      containerColor: widget.colors.toolbarContainerColor,
      expandedShadowElevation: widget.expandedShadowElevation,
      collapsedShadowElevation: widget.collapsedShadowElevation,
      children: [toolbar, fab],
    );
  }
}

class _ToolbarWithFabLayout extends MultiChildRenderObjectWidget {
  const _ToolbarWithFabLayout({
    required this.axis,
    required this.progress,
    required this.fabAtStart,
    required this.textDirection,
    required this.shape,
    required this.containerColor,
    required this.expandedShadowElevation,
    required this.collapsedShadowElevation,
    required super.children,
  });

  final Axis axis;
  final Animation<double> progress;
  final bool fabAtStart;
  final TextDirection textDirection;
  final ShapeBorder shape;
  final Color containerColor;
  final double expandedShadowElevation;
  final double collapsedShadowElevation;

  @override
  _RenderToolbarWithFab createRenderObject(BuildContext context) =>
      _RenderToolbarWithFab(
        axis: axis,
        progress: progress,
        fabAtStart: fabAtStart,
        textDirection: textDirection,
        shape: shape,
        containerColor: containerColor,
        expandedShadowElevation: expandedShadowElevation,
        collapsedShadowElevation: collapsedShadowElevation,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderToolbarWithFab renderObject,
  ) {
    renderObject
      ..axis = axis
      ..progress = progress
      ..fabAtStart = fabAtStart
      ..textDirection = textDirection
      ..shape = shape
      ..containerColor = containerColor
      ..expandedShadowElevation = expandedShadowElevation
      ..collapsedShadowElevation = collapsedShadowElevation;
  }
}

class _ToolbarWithFabParentData extends ContainerBoxParentData<RenderBox> {}

/// Compose's `Layout` of a toolbar and its floating action button: the
/// button is sized by the expand progress (80 collapsed, 56 expanded), the
/// toolbar takes the progress of its full length beside it, and the layout
/// keeps the size of the expanded pair.
class _RenderToolbarWithFab extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ToolbarWithFabParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ToolbarWithFabParentData> {
  _RenderToolbarWithFab({
    required this._axis,
    required this._progress,
    required this._fabAtStart,
    required this._textDirection,
    required this._shape,
    required this._containerColor,
    required this._expandedShadowElevation,
    required this._collapsedShadowElevation,
  });

  Axis get axis => _axis;
  Axis _axis;
  set axis(Axis value) {
    if (value == _axis) return;
    _axis = value;
    markNeedsLayout();
  }

  Animation<double> get progress => _progress;
  Animation<double> _progress;
  set progress(Animation<double> value) {
    if (identical(value, _progress)) return;
    if (attached) _progress.removeListener(markNeedsLayout);
    _progress = value;
    if (attached) _progress.addListener(markNeedsLayout);
    markNeedsLayout();
  }

  bool get fabAtStart => _fabAtStart;
  bool _fabAtStart;
  set fabAtStart(bool value) {
    if (value == _fabAtStart) return;
    _fabAtStart = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  ShapeBorder get shape => _shape;
  ShapeBorder _shape;
  set shape(ShapeBorder value) {
    if (value == _shape) return;
    _shape = value;
    markNeedsPaint();
  }

  Color get containerColor => _containerColor;
  Color _containerColor;
  set containerColor(Color value) {
    if (value == _containerColor) return;
    _containerColor = value;
    markNeedsPaint();
  }

  double get expandedShadowElevation => _expandedShadowElevation;
  double _expandedShadowElevation;
  set expandedShadowElevation(double value) {
    if (value == _expandedShadowElevation) return;
    _expandedShadowElevation = value;
    markNeedsPaint();
  }

  double get collapsedShadowElevation => _collapsedShadowElevation;
  double _collapsedShadowElevation;
  set collapsedShadowElevation(double value) {
    if (value == _collapsedShadowElevation) return;
    _collapsedShadowElevation = value;
    markNeedsPaint();
  }

  final LayerHandle<ClipPathLayer> _clipLayer = LayerHandle<ClipPathLayer>();

  bool get _horizontal => axis == Axis.horizontal;

  RenderBox get _toolbar => firstChild!;
  RenderBox get _fab => childAfter(firstChild!)!;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _progress.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  void dispose() {
    _clipLayer.layer = null;
    super.dispose();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ToolbarWithFabParentData) {
      child.parentData = _ToolbarWithFabParentData();
    }
  }

  /// Compose's `defaultMinSize`: 80 across the toolbar unless the parent
  /// asks for a minimum already.
  BoxConstraints _withDefaultMinSize(BoxConstraints c) {
    if (_horizontal) {
      return c.minHeight == 0
          ? c.copyWith(minHeight: math.min(_fabSizeExpandedMax, c.maxHeight))
          : c;
    }
    return c.minWidth == 0
        ? c.copyWith(minWidth: math.min(_fabSizeExpandedMax, c.maxWidth))
        : c;
  }

  /// The button is at its smallest when the progress is 1; the spring
  /// overshoots past both ends.
  double get _fabSize => math.max(
    0.0,
    _lerpDouble(_fabSizeCollapsedMin, _fabSizeExpandedMax, 1 - progress.value),
  );

  /// The toolbar's full length, its max intrinsic size along the axis for a
  /// 64 cross size.
  double _maxToolbarLength() => _horizontal
      ? _toolbar.getMaxIntrinsicWidth(_containerHeight)
      : _toolbar.getMaxIntrinsicHeight(_containerHeight);

  BoxConstraints _toolbarConstraints(BoxConstraints c, double maxLength) {
    final target = maxLength * progress.value;
    if (_horizontal) {
      final maxWidth = clampDouble(target, 0, c.maxWidth);
      return BoxConstraints(
        minWidth: math.min(c.minWidth, maxWidth),
        maxWidth: maxWidth,
        minHeight: math.min(_containerHeight, c.minHeight),
        maxHeight: c.maxHeight,
      );
    }
    final maxHeight = clampDouble(target, 0, c.maxHeight);
    return BoxConstraints(
      minWidth: math.min(_containerHeight, c.minWidth),
      maxWidth: c.maxWidth,
      minHeight: math.min(c.minHeight, maxHeight),
      maxHeight: maxHeight,
    );
  }

  /// The size upstream's layout reports, before the constraints apply.
  Size _layoutSize(BoxConstraints c, double maxLength) => _horizontal
      ? Size(maxLength + _toolbarToFabGap + _fabSizeCollapsedMin, c.minHeight)
      : Size(c.minWidth, maxLength + _toolbarToFabGap + _fabSizeCollapsedMin);

  @override
  double computeMinIntrinsicWidth(double height) =>
      computeMaxIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) => _horizontal
      ? _maxToolbarLength() + _toolbarToFabGap + _fabSizeCollapsedMin
      : _fabSizeExpandedMax;

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _horizontal
      ? _fabSizeExpandedMax
      : _maxToolbarLength() + _toolbarToFabGap + _fabSizeCollapsedMin;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final c = _withDefaultMinSize(constraints);
    return c.constrain(_layoutSize(c, _maxToolbarLength()));
  }

  @override
  void performLayout() {
    final c = _withDefaultMinSize(constraints);
    final toolbar = _toolbar;
    final fab = _fab;

    fab.layout(
      BoxConstraints.tight(Size.square(_fabSize)),
      parentUsesSize: true,
    );
    final maxLength = _maxToolbarLength();
    toolbar.layout(_toolbarConstraints(c, maxLength), parentUsesSize: true);

    final layoutSize = _layoutSize(c, maxLength);
    final width = layoutSize.width;
    final height = layoutSize.height;
    size = c.constrain(layoutSize);
    // Compose centres a layout that its constraints resize.
    final origin = Offset((size.width - width) / 2, (size.height - height) / 2);

    final Offset fabPosition;
    final Offset toolbarPosition;
    if (_horizontal) {
      var fabX = fabAtStart ? 0.0 : width - fab.size.width;
      var toolbarX = fabAtStart
          ? width - maxLength
          : maxLength - toolbar.size.width;
      // placeRelative mirrors the children in right-to-left layouts.
      if (textDirection == TextDirection.rtl) {
        fabX = width - fabX - fab.size.width;
        toolbarX = width - toolbarX - toolbar.size.width;
      }
      fabPosition = Offset(fabX, (height - fab.size.height) / 2);
      toolbarPosition = Offset(toolbarX, (height - toolbar.size.height) / 2);
    } else {
      final fabY = fabAtStart ? 0.0 : height - fab.size.height;
      final toolbarY = fabAtStart
          ? height - maxLength
          : maxLength - toolbar.size.height;
      fabPosition = Offset((width - fab.size.width) / 2, fabY);
      toolbarPosition = Offset((width - toolbar.size.width) / 2, toolbarY);
    }
    (fab.parentData! as _ToolbarWithFabParentData).offset =
        origin + fabPosition;
    (toolbar.parentData! as _ToolbarWithFabParentData).offset =
        origin + toolbarPosition;
  }

  Path _toolbarPath(Rect rect) =>
      shape.getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(PaintingContext context, Offset offset) {
    final toolbar = _toolbar;
    final toolbarOffset =
        offset + (toolbar.parentData! as _ToolbarWithFabParentData).offset;
    final bounds = Offset.zero & toolbar.size;
    final path = _toolbarPath(toolbarOffset & toolbar.size);
    // Upstream's toolbar layer: a shadow lerped from the collapsed to the
    // expanded elevation by the progress (at most 1), clipped to the shape.
    final elevation = math.max(
      0.0,
      _lerpDouble(
        collapsedShadowElevation,
        expandedShadowElevation,
        math.min(progress.value, 1.0),
      ),
    );
    if (!toolbar.size.isEmpty) {
      final canvas = context.canvas;
      if (elevation > 0) {
        canvas.drawShadow(
          path,
          const Color(0xFF000000),
          elevation,
          containerColor.a != 1,
        );
      }
      canvas.drawPath(path, Paint()..color = containerColor);
      _clipLayer.layer = context.pushClipPath(
        needsCompositing,
        toolbarOffset,
        bounds,
        _toolbarPath(bounds),
        (context, offset) => context.paintChild(toolbar, offset),
        clipBehavior: Clip.antiAlias,
        oldLayer: _clipLayer.layer,
      );
    } else {
      _clipLayer.layer = null;
    }
    final fab = _fab;
    context.paintChild(
      fab,
      offset + (fab.parentData! as _ToolbarWithFabParentData).offset,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final fab = _fab;
    final fabOffset = (fab.parentData! as _ToolbarWithFabParentData).offset;
    final hitFab = result.addWithPaintOffset(
      offset: fabOffset,
      position: position,
      hitTest: (result, transformed) =>
          fab.hitTest(result, position: transformed),
    );
    if (hitFab) return true;
    final toolbar = _toolbar;
    final toolbarOffset =
        (toolbar.parentData! as _ToolbarWithFabParentData).offset;
    final local = position - toolbarOffset;
    final bounds = Offset.zero & toolbar.size;
    // The layer's clip keeps touches outside the shape from the toolbar.
    if (!bounds.contains(local) || !_toolbarPath(bounds).contains(local)) {
      return false;
    }
    return result.addWithPaintOffset(
      offset: toolbarOffset,
      position: position,
      hitTest: (result, transformed) =>
          toolbar.hitTest(result, position: transformed),
    );
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) {
    if (child != firstChild) return null;
    final toolbar = _toolbar;
    return (toolbar.parentData! as _ToolbarWithFabParentData).offset &
        toolbar.size;
  }
}

// ---------------------------------------------------------------------------
// FloatingToolbarDefaults.StandardFloatingActionButton and
// VibrantFloatingActionButton
// ---------------------------------------------------------------------------

/// The floating action button of a floating toolbar, styled to match it:
/// Compose's `FloatingToolbarDefaults.StandardFloatingActionButton` and
/// `FloatingToolbarDefaults.VibrantFloatingActionButton`.
///
/// A [FloatingActionButton] with a 16dp corner radius and the toolbar's
/// floating action button colors, whose shadow is at Level2 (3) and rises to
/// Level3 (6) on hover. It fills the size the toolbar gives it (80 when
/// collapsed, 56 when expanded) and is at least 56 on its own; its content,
/// typically an [Icon], is centred.
class M3EFloatingToolbarFab extends StatefulWidget {
  /// A button in the colors of
  /// [M3EFloatingToolbarDefaults.standardFloatingToolbarColors]:
  /// primaryContainer with onPrimaryContainer content.
  const M3EFloatingToolbarFab.standard({
    super.key,
    required this.onPressed,
    this.shape,
    this.containerColor,
    this.contentColor,
    this.semanticLabel,
    required this.child,
  }) : _vibrant = false;

  /// A button in the colors of
  /// [M3EFloatingToolbarDefaults.vibrantFloatingToolbarColors]:
  /// tertiaryContainer with onTertiaryContainer content.
  const M3EFloatingToolbarFab.vibrant({
    super.key,
    required this.onPressed,
    this.shape,
    this.containerColor,
    this.contentColor,
    this.semanticLabel,
    required this.child,
  }) : _vibrant = true;

  /// Called when the button is tapped.
  final VoidCallback onPressed;

  /// The button's shape; a 16dp rounded rectangle by default.
  final ShapeBorder? shape;

  /// The container color; defaults to the variant's floating action button
  /// container color.
  final Color? containerColor;

  /// The content color; defaults to the variant's floating action button
  /// content color.
  final Color? contentColor;

  /// The button's accessibility label, when [child] has none.
  final String? semanticLabel;

  /// The button's content, typically an [Icon].
  final Widget child;

  final bool _vibrant;

  @override
  State<M3EFloatingToolbarFab> createState() => _M3EFloatingToolbarFabState();
}

enum _FabInteraction { hover, focus, press }

class _M3EFloatingToolbarFabState extends State<M3EFloatingToolbarFab>
    with SingleTickerProviderStateMixin {
  // FloatingActionButtonDefaults.elevation(Level2, Level2, Level2, Level3).
  static const double _defaultElevation = _elevationLevel2;
  static const double _pressedElevation = _elevationLevel2;
  static const double _focusedElevation = _elevationLevel2;
  static const double _hoveredElevation = _elevationLevel3;

  late final AnimationController _elevation;
  double _elevationTarget = _defaultElevation;

  @override
  void initState() {
    super.initState();
    _elevation = AnimationController.unbounded(
      vsync: this,
      value: _defaultElevation,
    );
  }

  /// The interactions in progress, in the order they began; the last one
  /// sets the elevation, as upstream's.
  final List<_FabInteraction> _interactions = [];
  _FabInteraction? _lastTarget;

  static double _elevationFor(_FabInteraction? interaction) =>
      switch (interaction) {
        _FabInteraction.press => _pressedElevation,
        _FabInteraction.hover => _hoveredElevation,
        _FabInteraction.focus => _focusedElevation,
        null => _defaultElevation,
      };

  void _setInteraction(_FabInteraction interaction, bool active) {
    _interactions.remove(interaction);
    if (active) _interactions.add(interaction);
    final to = _interactions.isEmpty ? null : _interactions.last;
    final from = _lastTarget;
    _lastTarget = to;
    final target = _elevationFor(to);
    if (target == _elevationTarget) return;
    _elevationTarget = target;
    if (m3eReducedMotionOf(context)) {
      _elevation.value = target;
      return;
    }
    // Compose's animateElevation: the incoming spec into a state, the
    // outgoing one of the state left back to the default.
    if (to != null) {
      _elevation.animateTo(
        target,
        duration: _elevationIncomingDuration,
        curve: Curves.fastOutSlowIn,
      );
    } else if (from != null) {
      _elevation.animateTo(
        target,
        duration: from == _FabInteraction.hover
            ? _elevationHoverOutgoingDuration
            : _elevationOutgoingDuration,
        curve: _elevationOutgoingEasing,
      );
    } else {
      _elevation.value = target;
    }
  }

  @override
  void dispose() {
    _elevation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = widget._vibrant
        ? M3EFloatingToolbarDefaults.vibrantFloatingToolbarColors(
            theme.colorScheme,
          )
        : M3EFloatingToolbarDefaults.standardFloatingToolbarColors(
            theme.colorScheme,
          );
    final containerColor = widget.containerColor ?? colors.fabContainerColor;
    final contentColor = widget.contentColor ?? colors.fabContentColor;
    final shape =
        widget.shape ??
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(_fabCornerRadius)),
        );

    return Semantics(
      container: true,
      button: true,
      label: widget.semanticLabel,
      child: AnimatedBuilder(
        animation: _elevation,
        builder: (context, child) => Material(
          color: containerColor,
          shadowColor: const Color(0xFF000000),
          surfaceTintColor: Colors.transparent,
          elevation: math.max(0.0, _elevation.value),
          shape: shape,
          clipBehavior: Clip.antiAlias,
          animationDuration: Duration.zero,
          child: child,
        ),
        child: InkWell(
          onTap: widget.onPressed,
          customBorder: shape,
          splashFactory: InkRipple.splashFactory,
          splashColor: contentColor.withValues(
            alpha: _pressedStateLayerOpacity,
          ),
          highlightColor: Colors.transparent,
          focusColor: contentColor.withValues(alpha: _focusStateLayerOpacity),
          hoverColor: contentColor.withValues(alpha: _hoverStateLayerOpacity),
          onHover: (hovering) =>
              _setInteraction(_FabInteraction.hover, hovering),
          onFocusChange: (focused) =>
              _setInteraction(_FabInteraction.focus, focused),
          onHighlightChanged: (pressed) =>
              _setInteraction(_FabInteraction.press, pressed),
          child: ConstrainedBox(
            // FabBaselineTokens.ContainerWidth and ContainerHeight.
            constraints: const BoxConstraints(
              minWidth: _fabSizeCollapsedMin,
              minHeight: _fabSizeCollapsedMin,
            ),
            child: Center(
              child: IconTheme.merge(
                data: IconThemeData(color: contentColor),
                child: DefaultTextStyle.merge(
                  // ExtendedFabPrimaryTokens.LabelTextFont.
                  style: (theme.textTheme.labelLarge ?? const TextStyle())
                      .copyWith(color: contentColor),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// ExitAlwaysFloatingToolbarScrollBehavior.floatingScrollBehaviorModifier
// ---------------------------------------------------------------------------

/// Moves the toolbar by its scroll behavior's offset, lets it be dragged
/// along its exit direction, and settles it: upstream's
/// `floatingScrollBehaviorModifier` and `settleFloatingToolbar`.
class _ExitAlwaysScrollable extends StatefulWidget {
  const _ExitAlwaysScrollable({
    required this.behavior,
    required this.excludeFocusWhenMoved,
    required this.child,
  });

  final M3EFloatingToolbarScrollBehavior behavior;
  final bool excludeFocusWhenMoved;
  final Widget child;

  @override
  State<_ExitAlwaysScrollable> createState() => _ExitAlwaysScrollableState();
}

enum _SettlePhase { idle, fling, snap }

class _ExitAlwaysScrollableState extends State<_ExitAlwaysScrollable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _settler;
  _SettlePhase _phase = _SettlePhase.idle;
  double _lastFlingValue = 0;
  int _generation = 0;

  final GlobalKey _offsetKey = GlobalKey();

  /// Whether the toolbar sits at its place (offset zero): only then can it
  /// take keyboard focus, as upstream.
  bool _inPlace = true;

  M3EFloatingToolbarState get _state => widget.behavior.state;

  @override
  void initState() {
    super.initState();
    _settler = AnimationController.unbounded(vsync: this)
      ..addListener(_onSettleTick);
    widget.behavior._host = this;
    _state.addListener(_onStateChanged);
    _inPlace = _state.offset == 0;
  }

  @override
  void didUpdateWidget(_ExitAlwaysScrollable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.behavior, widget.behavior)) {
      _stopSettling();
      if (identical(oldWidget.behavior._host, this)) {
        oldWidget.behavior._host = null;
      }
      oldWidget.behavior.state.removeListener(_onStateChanged);
      widget.behavior._host = this;
      _state.addListener(_onStateChanged);
      _inPlace = _state.offset == 0;
    }
  }

  @override
  void dispose() {
    // Upstream's settling is a coroutine that its scope cancels with the
    // toolbar; stopping it here keeps the cancelled fling from snapping
    // with the disposed controller.
    _stopSettling();
    if (identical(widget.behavior._host, this)) widget.behavior._host = null;
    _state.removeListener(_onStateChanged);
    _settler.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    final inPlace = _state.offset == 0;
    if (inPlace != _inPlace) setState(() => _inPlace = inPlace);
  }

  _RenderScrollOffset? get _renderOffset =>
      _offsetKey.currentContext?.findRenderObject() as _RenderScrollOffset?;

  void _updateOffsetLimit() => _renderOffset?.updateOffsetLimit();

  void _stopSettling() {
    _generation++;
    _phase = _SettlePhase.idle;
    _settler.stop();
  }

  /// Upstream's `settleFloatingToolbar`: flings with [velocity] (positive
  /// towards showing the toolbar) while the toolbar takes it, then springs
  /// to the nearer of shown and hidden.
  void _settle(double velocity) {
    _stopSettling();
    final fraction = _state._collapsedFraction;
    if (fraction < 0.01 || fraction == 1) return;
    if (m3eReducedMotionOf(context)) {
      _settleImmediately(_state, velocity);
      return;
    }
    final generation = _generation;
    if (velocity.abs() > 1) {
      _phase = _SettlePhase.fling;
      _lastFlingValue = 0;
      _settler
          .animateWith(
            ClampingScrollSimulation(position: 0, velocity: velocity),
          )
          .whenCompleteOrCancel(() {
            // Runs a microtask later: a newer settle, or dispose, may have
            // taken over by then.
            if (mounted && generation == _generation) _snap(generation);
          });
    } else {
      _snap(generation);
    }
  }

  void _snap(int generation) {
    _phase = _SettlePhase.idle;
    final state = _state;
    if (!(state.offset < 0 && state.offset > state.offsetLimit)) return;
    final target = state._collapsedFraction < 0.5 ? 0.0 : state.offsetLimit;
    _phase = _SettlePhase.snap;
    _settler.value = state.offset;
    _animateSpring(
      _settler,
      target,
      widget.behavior.snapAnimationSpec ??
          M3EMotionScheme.of(context).defaultEffects,
    ).whenCompleteOrCancel(() {
      if (generation == _generation) _phase = _SettlePhase.idle;
    });
  }

  void _onSettleTick() {
    switch (_phase) {
      case _SettlePhase.fling:
        final value = _settler.value;
        final delta = value - _lastFlingValue;
        final initial = _state.offset;
        _state.offset = initial + delta;
        final consumed = (initial - _state.offset).abs();
        _lastFlingValue = value;
        // Stop once the toolbar stops taking the motion.
        if ((delta.abs() - consumed).abs() > 0.5) _settler.stop();
      case _SettlePhase.snap:
        _state.offset = _settler.value;
      case _SettlePhase.idle:
        break;
    }
  }

  bool get _horizontalExit =>
      widget.behavior.exitDirection == M3EFloatingToolbarExitDirection.start ||
      widget.behavior.exitDirection == M3EFloatingToolbarExitDirection.end;

  /// Turns a drag delta or velocity along the exit axis into one along the
  /// offset (positive towards showing), as upstream's `DraggableState` does.
  double _toOffsetDelta(double delta) {
    var value = delta;
    if (_horizontalExit && Directionality.of(context) == TextDirection.rtl) {
      value = -value;
    }
    return switch (widget.behavior.exitDirection) {
      M3EFloatingToolbarExitDirection.start ||
      M3EFloatingToolbarExitDirection.top => value,
      M3EFloatingToolbarExitDirection.end ||
      M3EFloatingToolbarExitDirection.bottom => -value,
    };
  }

  void _onDragStart(DragStartDetails details) {
    _stopSettling();
    _updateOffsetLimit();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _state.offset += _toOffsetDelta(details.primaryDelta ?? 0);
  }

  void _onDragEnd(DragEndDetails details) {
    // Upstream settles with the raw drag velocity, which points the wrong
    // way for the bottom and end directions; it is turned like the deltas.
    _settle(_toOffsetDelta(details.primaryVelocity ?? 0));
  }

  void _configureDrag(DragGestureRecognizer recognizer) {
    recognizer
      ..onlyAcceptDragOnThreshold = true
      ..onStart = _onDragStart
      ..onUpdate = _onDragUpdate
      ..onEnd = _onDragEnd;
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = _horizontalExit;
    Widget child = _ScrollOffset(
      key: _offsetKey,
      state: _state,
      exitDirection: widget.behavior.exitDirection,
      textDirection: Directionality.of(context),
      // Upstream's `draggable` starts only past the touch slop, also where
      // nothing else in the toolbar competes for the pointer.
      child: RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        gestures: {
          if (horizontal)
            HorizontalDragGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<
                  HorizontalDragGestureRecognizer
                >(
                  () => HorizontalDragGestureRecognizer(debugOwner: this),
                  _configureDrag,
                )
          else
            VerticalDragGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<
                  VerticalDragGestureRecognizer
                >(
                  () => VerticalDragGestureRecognizer(debugOwner: this),
                  _configureDrag,
                ),
        },
        child: widget.child,
      ),
    );
    if (widget.excludeFocusWhenMoved) {
      child = ExcludeFocus(excluding: !_inPlace, child: child);
    }
    return child;
  }
}

class _ScrollOffset extends SingleChildRenderObjectWidget {
  const _ScrollOffset({
    super.key,
    required this.state,
    required this.exitDirection,
    required this.textDirection,
    super.child,
  });

  final M3EFloatingToolbarState state;
  final M3EFloatingToolbarExitDirection exitDirection;
  final TextDirection textDirection;

  @override
  _RenderScrollOffset createRenderObject(BuildContext context) =>
      _RenderScrollOffset(
        state: state,
        exitDirection: exitDirection,
        textDirection: textDirection,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderScrollOffset renderObject,
  ) {
    renderObject
      ..state = state
      ..exitDirection = exitDirection
      ..textDirection = textDirection;
  }
}

/// Paints its child moved by the state's offset towards the exit direction,
/// and measures how far that is from the edge of the screen: upstream's
/// `layout { placeWithLayer }` and `onGloballyPositioned`.
///
/// Upstream measures the limit to the edge of the toolbar's parent layout.
/// A Flutter toolbar's render parent is usually an [Align] or a [Padding]
/// that ends short of the screen's edge, so the port measures to the edge
/// of the screen, which is where the parent of upstream's samples ends.
class _RenderScrollOffset extends RenderProxyBox {
  _RenderScrollOffset({
    required this._state,
    required this._exitDirection,
    required this._textDirection,
  });

  M3EFloatingToolbarState get state => _state;
  M3EFloatingToolbarState _state;
  set state(M3EFloatingToolbarState value) {
    if (identical(value, _state)) return;
    if (attached) _state.removeListener(_onOffsetChanged);
    _state = value;
    if (attached) _state.addListener(_onOffsetChanged);
    _onOffsetChanged();
  }

  M3EFloatingToolbarExitDirection get exitDirection => _exitDirection;
  M3EFloatingToolbarExitDirection _exitDirection;
  set exitDirection(M3EFloatingToolbarExitDirection value) {
    if (value == _exitDirection) return;
    _exitDirection = value;
    _onOffsetChanged();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    _onOffsetChanged();
  }

  // Moving the toolbar repaints only this layer; the toolbar below is its
  // own repaint boundary.
  @override
  bool get isRepaintBoundary => true;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _state.addListener(_onOffsetChanged);
  }

  @override
  void detach() {
    _state.removeListener(_onOffsetChanged);
    super.detach();
  }

  void _onOffsetChanged() {
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  bool get _rtl => textDirection == TextDirection.rtl;

  Offset get _translation {
    final offset = state.offset;
    return switch (exitDirection) {
      M3EFloatingToolbarExitDirection.start => Offset(
        _rtl ? -offset : offset,
        0,
      ),
      M3EFloatingToolbarExitDirection.end => Offset(_rtl ? offset : -offset, 0),
      M3EFloatingToolbarExitDirection.top => Offset(0, offset),
      M3EFloatingToolbarExitDirection.bottom => Offset(0, -offset),
    };
  }

  /// Sets the state's offset limit to the distance from the toolbar's
  /// leading edge (where it rests) to the edge of the screen it exits
  /// towards.
  void updateOffsetLimit() {
    if (!attached || !hasSize) return;
    RenderBox? screen;
    for (RenderObject? node = this; node != null; node = node.parent) {
      if (node is RenderBox) screen = node;
    }
    if (screen == null || !screen.hasSize) return;
    final rect = MatrixUtils.transformRect(
      getTransformTo(screen),
      Offset.zero & size,
    );
    final bounds = Offset.zero & screen.size;
    final limit = switch (exitDirection) {
      M3EFloatingToolbarExitDirection.start =>
        _rtl ? bounds.right - rect.left : rect.right - bounds.left,
      M3EFloatingToolbarExitDirection.end =>
        _rtl ? rect.right - bounds.left : bounds.right - rect.left,
      M3EFloatingToolbarExitDirection.top => rect.bottom - bounds.top,
      M3EFloatingToolbarExitDirection.bottom => bounds.bottom - rect.top,
    };
    state.offsetLimit = -limit;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    updateOffsetLimit();
    final child = this.child;
    if (child != null) context.paintChild(child, offset + _translation);
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    // The moved toolbar can lie outside this box's own bounds.
    if (hitTestChildren(result, position: position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintOffset(
      offset: _translation,
      position: position,
      hitTest: (result, transformed) =>
          child.hitTest(result, position: transformed),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final translation = _translation;
    transform.translateByDouble(translation.dx, translation.dy, 0, 1);
  }
}
