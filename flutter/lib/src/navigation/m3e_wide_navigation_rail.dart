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
 * Modified for m3e_ui_kit: a Dart port of WideNavigationRail.kt
 * (WideNavigationRail, ModalWideNavigationRail, WideNavigationRailColors,
 * WideNavigationRailDefaults and the layout they share) and
 * WideNavigationRailState.kt from androidx.compose.material3 1.5.0, with
 * Scrim.kt's scrim, the values of the tokens files
 * NavigationRailCollapsedTokens.kt, NavigationRailExpandedTokens.kt,
 * NavigationRailBaselineItemTokens.kt and ScrimTokens.kt inlined, and the
 * springs of the theme's M3EMotionScheme (Compose's MotionScheme). The rail state's expand and collapse
 * become an `expanded` value and a dismissal callback; the expanded modal
 * rail shows in the root Overlay instead of a dialog window; the widgets jump
 * to their end state when the platform asks for reduced motion.
 */

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_compose_strings.dart';
import '../theme/m3e_motion.dart';

// NavigationRailCollapsedTokens and NavigationRailExpandedTokens.
const double _collapsedWidth = 96; // ContainerWidth
const double _expandedMinWidth = 220; // ContainerWidthMinimum
const double _expandedMaxWidth = 360; // ContainerWidthMaximum
const double _collapsedItemVerticalSpace = 4; // ItemVerticalSpace
const double _topSpace = 44; // TopSpace
const double _modalExpandedCornerRadius = 16; // ModalContainerShape: large

// NavigationRailBaselineItemTokens.
const double _topIconItemMinHeight = 64; // ContainerHeight
const double _headerPadding = 40; // HeaderSpaceMinimum

// WideNavigationRail.kt's WNRItemHorizontalPadding.
const double _itemHorizontalPadding = 20;

// Compose's LocalMinimumInteractiveComponentSize default, as the short bar.
const double _minimumInteractiveSize = 48;

// ScrimTokens.ContainerOpacity.
const double _scrimOpacity = 0.32;

// The modal rail's scrim shows once it is this far open (Compose's
// modalExpanded).
const double _modalExpandedThreshold = 0.3;

// AnchoredDraggableDefaults' velocity threshold, and the rail's positional
// threshold, for the dismissible modal rail's swipe.
const double _flingVelocityThreshold = 125;
const double _positionalThreshold = 0.5;

/// Compose's `Spring.DefaultDisplacementThreshold`, where its Float springs
/// end.
const double _floatVisibilityThreshold = 0.01;

/// Compose's `Dp.VisibilityThreshold` (0.1dp), as a fraction of the rail's
/// narrowest animated range (the 4dp item spacing would allow 0.025; the
/// width animations need finer).
const double _dpVisibilityThreshold = 0.001;

/// Springs [controller] to [target] from its value with its velocity (or
/// [velocity]), as a retargeted Compose `Animatable` does, and ends within
/// [threshold] of the target, snapping to it.
TickerFuture _animateSpring(
  AnimationController controller,
  double target,
  SpringDescription spring, {
  double threshold = _floatVisibilityThreshold,
  double? velocity,
}) {
  final omega = math.sqrt(spring.stiffness / spring.mass);
  return controller.animateWith(
    SpringSimulation(
      spring,
      controller.value,
      target,
      velocity ?? controller.velocity,
      tolerance: Tolerance(distance: threshold, velocity: threshold * omega),
      snapToEnd: true,
    ),
  );
}

/// Compose's `lerp`, which does not clamp [fraction].
double _lerp(double start, double stop, double fraction) =>
    start + (stop - start) * fraction;

/// The colors of a wide navigation rail. Mirrors Compose's
/// `WideNavigationRailColors`.
@immutable
class M3EWideNavigationRailColors {
  /// Creates a set of rail colors; [M3EWideNavigationRailDefaults.colors]
  /// gives the defaults.
  const M3EWideNavigationRailColors({
    required this.containerColor,
    required this.contentColor,
    required this.modalContainerColor,
    required this.modalScrimColor,
    required this.modalContentColor,
  });

  /// The background of a rail that is not modal, and of a modal rail while
  /// it is collapsed in the layout. Use [Colors.transparent] for no color.
  final Color containerColor;

  /// The color for the content of a rail that is not modal: the items'
  /// ripples and the header's icons and text.
  final Color contentColor;

  /// The background of an expanded modal rail.
  final Color modalContainerColor;

  /// The scrim over the app's content behind an expanded modal rail.
  final Color modalScrimColor;

  /// The color for the content of an expanded modal rail.
  final Color modalContentColor;

  /// A copy of these colors, with the given ones replaced.
  M3EWideNavigationRailColors copyWith({
    Color? containerColor,
    Color? contentColor,
    Color? modalContainerColor,
    Color? modalScrimColor,
    Color? modalContentColor,
  }) {
    return M3EWideNavigationRailColors(
      containerColor: containerColor ?? this.containerColor,
      contentColor: contentColor ?? this.contentColor,
      modalContainerColor: modalContainerColor ?? this.modalContainerColor,
      modalScrimColor: modalScrimColor ?? this.modalScrimColor,
      modalContentColor: modalContentColor ?? this.modalContentColor,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is M3EWideNavigationRailColors &&
        other.containerColor == containerColor &&
        other.contentColor == contentColor &&
        other.modalContainerColor == modalContainerColor &&
        other.modalScrimColor == modalScrimColor &&
        other.modalContentColor == modalContentColor;
  }

  @override
  int get hashCode => Object.hash(
    containerColor,
    contentColor,
    modalContainerColor,
    modalScrimColor,
    modalContentColor,
  );
}

/// Default values of [M3EWideNavigationRail] and
/// [M3EModalWideNavigationRail], from Compose's `WideNavigationRailDefaults`
/// and the navigation rail tokens.
abstract final class M3EWideNavigationRailDefaults {
  /// `NavigationRailCollapsedTokens.ContainerWidth`: a collapsed rail's
  /// width, not counting the start inset.
  static const double collapsedWidth = _collapsedWidth;

  /// `NavigationRailExpandedTokens.ContainerWidthMinimum`: an expanded rail
  /// is at least this wide.
  static const double expandedMinWidth = _expandedMinWidth;

  /// `NavigationRailExpandedTokens.ContainerWidthMaximum`: an expanded rail
  /// grows to fit its widest item, up to this width.
  static const double expandedMaxWidth = _expandedMaxWidth;

  /// The container shape: `NavigationRailCollapsedTokens.ContainerShape`, a
  /// plain rectangle.
  static const ShapeBorder shape = RoundedRectangleBorder();

  /// A modal rail's shape while collapsed in the layout: [shape].
  static const ShapeBorder modalCollapsedShape = shape;

  /// An expanded modal rail's shape:
  /// `NavigationRailExpandedTokens.ModalContainerShape`, the large corner
  /// (16dp) on all corners.
  static const ShapeBorder modalExpandedShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(_modalExpandedCornerRadius)),
  );

  /// The items are at the top, below the header, by default (Compose's
  /// `Arrangement.Top`).
  static const MainAxisAlignment arrangement = MainAxisAlignment.start;

  /// The space between the rail's top and its content:
  /// `NavigationRailCollapsedTokens.TopSpace`, 44dp. Compose's
  /// `ContentPadding`.
  static const EdgeInsetsGeometry contentPadding = EdgeInsets.only(
    top: _topSpace,
  );

  /// The insets a rail pads itself by: the top, bottom and start of
  /// [MediaQuery.paddingOf], like Compose's system bar insets
  /// (`systemBarsForVisualComponents.only(Vertical + Start)`).
  static EdgeInsets windowInsets(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return EdgeInsets.only(
      left: rtl ? 0 : padding.left,
      top: padding.top,
      right: rtl ? padding.right : 0,
      bottom: padding.bottom,
    );
  }

  /// The rail colors of [scheme], from the navigation rail and scrim tokens:
  /// a surface rail with onSurface content, a surfaceContainer modal rail
  /// with onSurface content, and the scrim role at 32% opacity.
  static M3EWideNavigationRailColors colors(ColorScheme scheme) {
    return M3EWideNavigationRailColors(
      containerColor: scheme.surface,
      contentColor: scheme.onSurface,
      modalContainerColor: scheme.surfaceContainer,
      modalScrimColor: scheme.scrim.withValues(alpha: _scrimOpacity),
      modalContentColor: scheme.onSurface,
    );
  }
}

/// Material 3 Expressive wide navigation rail: a port of Compose's
/// `WideNavigationRail`.
///
/// Wide navigation rails give access to an app's primary destinations on
/// tablet and desktop screens. Put three to seven
/// `M3EWideNavigationRailItem`s in [children] (at least three when
/// [expanded]), and optionally a [header] above them, such as a menu button
/// that toggles [expanded], a floating action button or a logo.
///
/// The rail is collapsed (96dp wide, with each item's icon above its label)
/// unless [expanded], when it is 220dp wide, or wider to fit its widest item
/// up to 360dp, with each label beside its icon. It springs between the two
/// on the theme's default spatial spring. The items pick up [expanded]
/// (see [expandedOf]), so they animate with it.
///
/// The rail fills the height it is given and pads itself for the top, bottom
/// and start system insets. Put it at the start of a [Row], beside the page
/// content in an [Expanded]: the content keeps the rest of the width as the
/// rail expands and collapses. For a rail that expands over the content, see
/// [M3EModalWideNavigationRail].
class M3EWideNavigationRail extends StatelessWidget {
  /// Creates a wide navigation rail of [children].
  const M3EWideNavigationRail({
    super.key,
    this.expanded = false,
    this.shape = M3EWideNavigationRailDefaults.shape,
    this.colors,
    this.header,
    this.windowInsets,
    this.arrangement = M3EWideNavigationRailDefaults.arrangement,
    this.contentPadding = M3EWideNavigationRailDefaults.contentPadding,
    required this.children,
  });

  /// Whether the rail is expanded. Compose keeps this in a
  /// `WideNavigationRailState`; here the app keeps it, and rebuilds the rail
  /// with the new value, which the rail animates to.
  final bool expanded;

  /// The container's shape. Defaults to a plain rectangle.
  final ShapeBorder shape;

  /// The rail's colors. Defaults to [M3EWideNavigationRailDefaults.colors]
  /// of the theme's color scheme; a rail that is not modal uses the
  /// container and content colors.
  final M3EWideNavigationRailColors? colors;

  /// An optional header above the items, such as a menu button, a floating
  /// action button or a logo. It is placed at the start of the rail with its
  /// own size, as Compose places it: pad it to center it in the collapsed
  /// rail (a 48dp button needs 24dp at its start). The items begin 40dp
  /// below it.
  final Widget? header;

  /// The insets the rail pads itself by. Defaults to
  /// [M3EWideNavigationRailDefaults.windowInsets]: the top, bottom and start
  /// system insets, which the rail's content then no longer sees.
  final EdgeInsetsGeometry? windowInsets;

  /// How the items share the height below the header. With
  /// [MainAxisAlignment.center] they are centered in the whole rail instead,
  /// header or not, as Compose does.
  final MainAxisAlignment arrangement;

  /// The space between the container and its content. Defaults to 44dp at
  /// the top.
  final EdgeInsetsGeometry contentPadding;

  /// The rail's items, typically `M3EWideNavigationRailItem`s.
  final List<Widget> children;

  /// Whether the closest enclosing [M3EWideNavigationRail] or
  /// [M3EModalWideNavigationRail] is expanded, or null outside one.
  ///
  /// A rail item uses it as its `railExpanded` by default. A modal rail that
  /// hides on collapse reports true: its items are only ever seen expanded.
  static bool? expandedOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_WideNavigationRailScope>()
        ?.expanded;
  }

  @override
  Widget build(BuildContext context) {
    return _RailContainer(
      isModal: false,
      expanded: expanded,
      scopeExpanded: expanded,
      colors:
          colors ??
          M3EWideNavigationRailDefaults.colors(Theme.of(context).colorScheme),
      shape: shape,
      header: header,
      windowInsets: windowInsets,
      arrangement: arrangement,
      contentPadding: contentPadding,
      children: children,
    );
  }
}

/// Material 3 Expressive modal wide navigation rail: a port of Compose's
/// `ModalWideNavigationRail`.
///
/// Collapsed, it is a collapsed [M3EWideNavigationRail] in the layout. When
/// [expanded], it expands over the app's content instead of pushing it
/// aside: a scrim covers the screen, and the rail opens on top of it at the
/// screen's start edge, so put the modal rail at the start of the screen
/// (the start of a [Row] that fills it). The scrim fades in once the rail is
/// a third open.
///
/// Tapping the scrim, pressing Escape or the system back button (unless
/// [dismissOnBackPress] is false) calls [onDismissRequest]: rebuild the
/// rail with [expanded] false to collapse it, as Compose's rail collapses
/// its own state. The expanded rail takes the keyboard focus, whether it
/// expands or is built expanded, and keeps Tab within it.
///
/// With [hideOnCollapse], the rail takes no space in the layout: it slides
/// in from offscreen when expanded and slides out when collapsed, and can
/// also be swiped closed.
///
/// The expanded rail shows in the root [Overlay], so the modal rail needs
/// one above it, as in a [MaterialApp]. Its items move from the collapsed
/// rail to the expanded one and back, keeping their state.
class M3EModalWideNavigationRail extends StatefulWidget {
  /// Creates a modal wide navigation rail of [children].
  const M3EModalWideNavigationRail({
    super.key,
    this.expanded = false,
    required this.onDismissRequest,
    this.hideOnCollapse = false,
    this.collapsedShape = M3EWideNavigationRailDefaults.modalCollapsedShape,
    this.expandedShape = M3EWideNavigationRailDefaults.modalExpandedShape,
    this.colors,
    this.header,
    this.expandedHeaderTopPadding = 0,
    this.windowInsets,
    this.arrangement = M3EWideNavigationRailDefaults.arrangement,
    this.dismissOnBackPress = true,
    this.contentPadding = M3EWideNavigationRailDefaults.contentPadding,
    this.semanticLabel,
    this.barrierLabel,
    required this.children,
  });

  /// Whether the rail is expanded over the content. Compose keeps this in a
  /// `WideNavigationRailState`; here the app keeps it, and rebuilds the rail
  /// with the new value.
  final bool expanded;

  /// Called when the user asks to collapse the expanded rail: by tapping the
  /// scrim, pressing Escape or the back button, or swiping a rail that
  /// [hideOnCollapse] closed. Rebuild the rail with [expanded] false.
  final VoidCallback onDismissRequest;

  /// Whether the rail slides offscreen when it collapses and is hidden,
  /// rather than staying on screen as a collapsed rail (the default).
  final bool hideOnCollapse;

  /// The shape of the rail while collapsed in the layout.
  final ShapeBorder collapsedShape;

  /// The shape of the expanded rail. Defaults to 16dp rounded corners.
  final ShapeBorder expandedShape;

  /// The rail's colors. Defaults to [M3EWideNavigationRailDefaults.colors]
  /// of the theme's color scheme: the collapsed rail uses the container and
  /// content colors, the expanded rail the modal ones, over the modal scrim
  /// color.
  final M3EWideNavigationRailColors? colors;

  /// An optional header above the items, shown in the collapsed and in the
  /// expanded rail. See [M3EWideNavigationRail.header].
  final Widget? header;

  /// Space above the header in the expanded rail, to line its content up
  /// with the collapsed rail's while it expands.
  final double expandedHeaderTopPadding;

  /// The insets the rail pads itself by. Defaults to
  /// [M3EWideNavigationRailDefaults.windowInsets]: for the collapsed rail,
  /// those where it is in the layout; for the expanded rail, which covers
  /// the screen from the root [Overlay], those of the root overlay (the
  /// window's), as Compose's rail in its own window.
  final EdgeInsetsGeometry? windowInsets;

  /// How the items share the height below the header. See
  /// [M3EWideNavigationRail.arrangement].
  final MainAxisAlignment arrangement;

  /// Whether the system back button calls [onDismissRequest] while the rail
  /// is expanded. Compose's `ModalWideNavigationRailProperties`. Either way,
  /// the expanded rail takes the back press: with false, it does nothing,
  /// and the route under the rail stays.
  final bool dismissOnBackPress;

  /// The space between the container and its content. Defaults to 44dp at
  /// the top.
  final EdgeInsetsGeometry contentPadding;

  /// The name accessibility services announce for the expanded rail.
  /// Defaults to Compose's "Navigation rail".
  final String? semanticLabel;

  /// The name of the scrim's dismiss action for accessibility services.
  /// Defaults to Compose's "Close rail".
  final String? barrierLabel;

  /// The rail's items, typically `M3EWideNavigationRailItem`s.
  final List<Widget> children;

  @override
  State<M3EModalWideNavigationRail> createState() =>
      _M3EModalWideNavigationRailState();
}

class _M3EModalWideNavigationRailState extends State<M3EModalWideNavigationRail>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  // The expanded rail and its scrim live in the root overlay for as long as
  // this widget does; the overlay child is empty while the rail is
  // collapsed (OverlayPortalController.show can't be called during build).
  final OverlayPortalController _portal = OverlayPortalController(
    debugLabel: 'M3EModalWideNavigationRail',
  );

  // Compose's positionProgress: 0 collapsed, 1 expanded, on the default
  // effects spring. The expanded rail shows while it is above 0.
  late final AnimationController _positionProgress;

  // Compose's ModalWideNavigationRailState (hideOnCollapse): how far the
  // rail has slid in, 0 offscreen to 1 in place, on the default spatial
  // spring, and where it is going.
  late final AnimationController _slide;
  late bool _slideTarget;

  // The scrim's alpha, on the default effects spring.
  late final AnimationController _scrimAlpha;
  late bool _scrimTarget;

  // Compose's movableContentOf: each child keeps its state as it moves
  // between the collapsed rail and the expanded one.
  final List<GlobalKey> _childKeys = [];

  final FocusScopeNode _modalFocus = FocusScopeNode(
    debugLabel: 'M3EModalWideNavigationRail',
  );
  FocusNode? _focusBeforeOpen;
  final GlobalKey _surfaceKey = GlobalKey();

  late bool _shownCollapsed;
  late bool _shownModalExpanded;

  bool get _isCollapsed => _positionProgress.value == 0;
  bool get _modalExpanded => _positionProgress.value >= _modalExpandedThreshold;
  bool get _isScrimVisible =>
      widget.hideOnCollapse ? _slideTarget : _modalExpanded;

  @override
  void initState() {
    super.initState();
    final value = widget.expanded ? 1.0 : 0.0;
    _positionProgress = AnimationController.unbounded(vsync: this, value: value)
      ..addListener(_onPositionTick);
    _slide = AnimationController.unbounded(vsync: this, value: value);
    _slideTarget = widget.expanded;
    _scrimTarget = _isScrimVisible;
    _scrimAlpha = AnimationController.unbounded(
      vsync: this,
      value: _scrimTarget ? 1.0 : 0.0,
    );
    _shownCollapsed = _isCollapsed;
    _shownModalExpanded = _modalExpanded;
    _portal.show();
    WidgetsBinding.instance.addObserver(this);
    // Compose creates the expanded rail's dialog, which takes the focus,
    // whenever the rail is not collapsed: on the first composition too.
    if (!_isCollapsed) _onOpened();
  }

  // The expanded rail pads itself by the root overlay's insets (the
  // window's), which OverlayPortal lays over the MediaQuery it inherits
  // here. A change to them that a Scaffold or a SafeArea strips from this
  // MediaQuery would not rebuild it, as Compose's dialog window follows its
  // insets: rebuild it on any change to the window's metrics.
  @override
  void didChangeMetrics() {
    if (!_isCollapsed) setState(() {});
  }

  @override
  void didUpdateWidget(M3EModalWideNavigationRail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hideOnCollapse != oldWidget.hideOnCollapse) {
      _slide.value = widget.expanded ? 1 : 0;
      _slideTarget = widget.expanded;
    }
    if (widget.expanded != oldWidget.expanded) {
      final target = widget.expanded ? 1.0 : 0.0;
      if (m3eReducedMotionOf(context)) {
        _positionProgress.value = target;
      } else {
        // Compose: animateFloatAsState with MotionSchemeKeyTokens
        // .DefaultEffects.
        _animateSpring(
          _positionProgress,
          target,
          M3EMotionScheme.of(context).defaultEffects,
        );
      }
      if (widget.hideOnCollapse) _setSlideTarget(widget.expanded);
    }
    _syncScrim();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _positionProgress.dispose();
    _slide.dispose();
    _scrimAlpha.dispose();
    _modalFocus.dispose();
    super.dispose();
  }

  void _onPositionTick() {
    final collapsed = _isCollapsed;
    final modalExpanded = _modalExpanded;
    if (collapsed != _shownCollapsed) {
      if (collapsed) {
        _onClosed();
      } else {
        _onOpened();
      }
    }
    if (collapsed != _shownCollapsed || modalExpanded != _shownModalExpanded) {
      setState(() {
        _shownCollapsed = collapsed;
        _shownModalExpanded = modalExpanded;
      });
    }
    _syncScrim();
  }

  void _onOpened() {
    _focusBeforeOpen = FocusManager.instance.primaryFocus;
    // Compose creates the scrim's animation with the expanded rail, at its
    // target.
    _scrimTarget = _isScrimVisible;
    _scrimAlpha.value = _scrimTarget ? 1 : 0;
    // The expanded rail takes the keyboard focus, as Compose's dialog
    // window does, so that Escape reaches it and Tab stays in it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isCollapsed) _modalFocus.requestFocus();
    });
  }

  void _onClosed() {
    final previous = _focusBeforeOpen;
    _focusBeforeOpen = null;
    if (previous != null &&
        previous.context != null &&
        previous.canRequestFocus) {
      previous.requestFocus();
    }
  }

  void _syncScrim() {
    final visible = _isScrimVisible;
    if (visible == _scrimTarget) return;
    _scrimTarget = visible;
    final target = visible ? 1.0 : 0.0;
    if (m3eReducedMotionOf(context)) {
      _scrimAlpha.value = target;
    } else {
      // Compose: animateFloatAsState with MotionSchemeKeyTokens
      // .DefaultEffects.
      _animateSpring(
        _scrimAlpha,
        target,
        M3EMotionScheme.of(context).defaultEffects,
      );
    }
  }

  /// Slides the dismissible rail in or out, as Compose's
  /// `ModalWideNavigationRailState.expand` and `collapse` do, and calls
  /// [onSettled] once it gets there.
  void _setSlideTarget(
    bool expanded, {
    double? velocity,
    VoidCallback? onSettled,
  }) {
    _slideTarget = expanded;
    _syncScrim();
    final target = expanded ? 1.0 : 0.0;
    if (m3eReducedMotionOf(context)) {
      _slide.value = target;
      onSettled?.call();
      return;
    }
    final future = _animateSpring(
      _slide,
      target,
      M3EMotionScheme.of(context).defaultSpatial,
      threshold: _dpVisibilityThreshold,
      velocity: velocity,
    );
    if (onSettled != null) future.then((_) => onSettled());
  }

  /// Asks the app to collapse the rail. Compose's rail collapses its own
  /// state; here the app rebuilds it with `expanded` false. If it keeps the
  /// rail expanded, a dismissible rail that slid out slides back in.
  void _requestDismiss() {
    widget.onDismissRequest();
    if (!widget.hideOnCollapse) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.expanded && !_slideTarget) _setSlideTarget(true);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// Compose's animateToDismiss, for a tap on the scrim: a dismissible rail
  /// slides out first.
  void _animateToDismiss() {
    if (widget.hideOnCollapse) {
      _setSlideTarget(false, onSettled: _requestDismiss);
    } else {
      _requestDismiss();
    }
  }

  double get _surfaceWidth {
    final box = _surfaceKey.currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize ? box.size.width : 0;
  }

  double get _dragSign =>
      Directionality.of(context) == TextDirection.rtl ? -1 : 1;

  void _onDragStart(DragStartDetails details) => _slide.stop();

  void _onDragUpdate(DragUpdateDetails details) {
    final width = _surfaceWidth;
    if (width == 0) return;
    // Compose's anchoredDraggable: the offset stays between its anchors.
    _slide.value = clampDouble(
      _slide.value + _dragSign * details.primaryDelta! / width,
      0,
      1,
    );
    // The target follows the drag, and the scrim with it.
    final target = _slide.value >= _positionalThreshold;
    if (target != _slideTarget) {
      _slideTarget = target;
      _syncScrim();
    }
  }

  void _onDragEnd(DragEndDetails details) {
    final width = _surfaceWidth;
    final velocity = _dragSign * (details.primaryVelocity ?? 0);
    final bool target;
    if (velocity.abs() >= _flingVelocityThreshold) {
      target = velocity > 0;
    } else {
      target = _slide.value >= _positionalThreshold;
    }
    _setSlideTarget(
      target,
      velocity: width == 0 ? 0 : velocity / width,
      // Compose's modalAnimateToDismiss after the fling.
      onSettled: target ? null : _requestDismiss,
    );
  }

  List<Widget> _keyedChildren() {
    while (_childKeys.length < widget.children.length) {
      _childKeys.add(GlobalKey(debugLabel: 'M3EModalWideNavigationRail item'));
    }
    return [
      for (final (index, child) in widget.children.indexed)
        KeyedSubtree(key: _childKeys[index], child: child),
    ];
  }

  M3EWideNavigationRailColors _colors(BuildContext context) {
    return widget.colors ??
        M3EWideNavigationRailDefaults.colors(Theme.of(context).colorScheme);
  }

  @override
  Widget build(BuildContext context) {
    _shownCollapsed = _isCollapsed;
    _shownModalExpanded = _modalExpanded;
    final hide = widget.hideOnCollapse;
    final portal = OverlayPortal(
      controller: _portal,
      overlayLocation: OverlayChildLocation.rootOverlay,
      overlayChildBuilder: _buildExpanded,
      child: hide
          // The expanded rail's semantics hang under this child's, which
          // Flutter drops if it has no area: a 1dp box, unpainted.
          ? const SizedBox.square(dimension: 1)
          // Kept while expanded, so the screen's layout doesn't change, but
          // out of the semantics tree then: only the expanded rail is read.
          : ExcludeSemantics(
              excluding: !_shownCollapsed,
              child: _RailContainer(
                isModal: false,
                expanded: false,
                scopeExpanded: widget.expanded,
                colors: _colors(context),
                shape: widget.collapsedShape,
                header: widget.header,
                windowInsets: widget.windowInsets,
                arrangement: widget.arrangement,
                contentPadding: widget.contentPadding,
                // The items show here only while collapsed, so they don't
                // affect the collapsed rail or the screen's layout.
                children: _shownCollapsed ? _keyedChildren() : const [],
              ),
            ),
    );
    // With hideOnCollapse the rail takes no space in the layout, as in
    // Compose: the 1dp box overflows a zero-width box, which takes no taps.
    // The tree is the same either way, so the portal keeps its state.
    return SizedBox(
      width: hide ? 0 : null,
      child: OverflowBox(
        alignment: AlignmentDirectional.centerStart,
        minWidth: hide ? 1 : null,
        maxWidth: hide ? 1 : null,
        fit: OverflowBoxFit.deferToChild,
        child: portal,
      ),
    );
  }

  Widget _buildExpanded(BuildContext context) {
    if (_isCollapsed) return const SizedBox.shrink();
    final colors = _colors(context);

    Widget rail = KeyedSubtree(
      key: _surfaceKey,
      child: _RailContainer(
        isModal: true,
        expanded: widget.hideOnCollapse || _modalExpanded,
        scopeExpanded: widget.hideOnCollapse || widget.expanded,
        colors: colors,
        shape: widget.expandedShape,
        header: Padding(
          padding: EdgeInsets.only(top: widget.expandedHeaderTopPadding),
          child: widget.header,
        ),
        windowInsets: widget.windowInsets,
        arrangement: widget.arrangement,
        contentPadding: widget.contentPadding,
        children: _keyedChildren(),
      ),
    );
    if (widget.hideOnCollapse) {
      rail = GestureDetector(
        // Compose's anchoredDraggable adds no accessibility actions; the
        // scrim's dismiss action and the back button close the rail.
        excludeFromSemantics: true,
        onHorizontalDragStart: _onDragStart,
        onHorizontalDragUpdate: _onDragUpdate,
        onHorizontalDragEnd: _onDragEnd,
        child: rail,
      );
      // Compose's draggableAnchors: offscreen at -width, in place at 0,
      // mirrored right-to-left.
      rail = SlideTransition(
        position: _slide.drive(
          Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero),
        ),
        textDirection: Directionality.of(context),
        child: rail,
      );
    }
    // Compose's paneTitle, which TalkBack announces as the rail opens.
    rail = Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label:
          widget.semanticLabel ??
          ComposeString.wideNavigationRailPaneTitle.of(context),
      child: rail,
    );

    Widget content = Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            // Compose's Scrim: traversalIndex = 1f, after the rail.
            sortKey: const OrdinalSortKey(1),
            child: _Scrim(
              alpha: _scrimAlpha,
              color: colors.modalScrimColor,
              label:
                  widget.barrierLabel ??
                  ComposeString.wideNavigationRailCloseRail.of(context),
              onTap: _animateToDismiss,
            ),
          ),
        ),
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          child: Semantics(sortKey: const OrdinalSortKey(0), child: rail),
        ),
      ],
    );
    // Compose's imePadding.
    content = Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: content,
    );
    content = Actions(
      actions: <Type, Action<Intent>>{
        // Escape, as Compose's onKeyEvent(Key.Escape).
        DismissIntent: CallbackAction<DismissIntent>(
          onInvoke: (_) {
            _requestDismiss();
            return null;
          },
        ),
      },
      child: FocusScope(node: _modalFocus, child: content),
    );
    // Compose's dialog always takes the back press while the rail is
    // expanded, and asks to collapse only if dismissOnBackPress: otherwise
    // the press does nothing, and the page under the rail stays.
    content = PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && widget.dismissOnBackPress) _requestDismiss();
      },
      child: content,
    );
    return RepaintBoundary(child: content);
  }
}

/// Compose's Scrim: a full-screen color that dismisses on a tap.
class _Scrim extends StatelessWidget {
  const _Scrim({
    required this.alpha,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final Animation<double> alpha;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: label,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onTap,
        child: CustomPaint(
          painter: _ScrimPainter(color: color, alpha: alpha),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _ScrimPainter extends CustomPainter {
  _ScrimPainter({required this.color, required this.alpha})
    : super(repaint: alpha);

  final Color color;
  final Animation<double> alpha;

  @override
  void paint(Canvas canvas, Size size) {
    final opacity = clampDouble(alpha.value, 0, 1);
    if (opacity == 0) return;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = color.withValues(alpha: color.a * opacity),
    );
  }

  @override
  bool shouldRepaint(_ScrimPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.alpha != alpha;
}

class _WideNavigationRailScope extends InheritedWidget {
  const _WideNavigationRailScope({
    required this.expanded,
    required super.child,
  });

  final bool expanded;

  @override
  bool updateShouldNotify(_WideNavigationRailScope oldWidget) =>
      expanded != oldWidget.expanded;
}

// ---------------------------------------------------------------------------
// Compose's WideNavigationRailLayout.
// ---------------------------------------------------------------------------

class _RailContainer extends StatefulWidget {
  const _RailContainer({
    required this.isModal,
    required this.expanded,
    required this.scopeExpanded,
    required this.colors,
    required this.shape,
    required this.header,
    required this.windowInsets,
    required this.arrangement,
    required this.contentPadding,
    required this.children,
  });

  final bool isModal;
  final bool expanded;

  /// What [M3EWideNavigationRail.expandedOf] reports to the items.
  final bool scopeExpanded;
  final M3EWideNavigationRailColors colors;
  final ShapeBorder shape;
  final Widget? header;
  final EdgeInsetsGeometry? windowInsets;
  final MainAxisAlignment arrangement;
  final EdgeInsetsGeometry contentPadding;
  final List<Widget> children;

  @override
  State<_RailContainer> createState() => _RailContainerState();
}

class _RailContainerState extends State<_RailContainer>
    with TickerProviderStateMixin {
  // Compose's minWidth and widthFullRange: 0 collapsed, 1 expanded, on the
  // default spatial spring (fast spatial for the modal rail).
  late final AnimationController _widthProgress;

  // Compose's itemVerticalSpacedBy and itemMinHeight, on the default spatial
  // spring.
  late final AnimationController _itemProgress;

  @override
  void initState() {
    super.initState();
    final value = widget.expanded ? 1.0 : 0.0;
    _widthProgress = AnimationController.unbounded(vsync: this, value: value);
    _itemProgress = AnimationController.unbounded(vsync: this, value: value);
  }

  @override
  void didUpdateWidget(_RailContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expanded == oldWidget.expanded) return;
    final target = widget.expanded ? 1.0 : 0.0;
    if (m3eReducedMotionOf(context)) {
      _widthProgress.value = target;
      _itemProgress.value = target;
      return;
    }
    _animateSpring(
      _widthProgress,
      target,
      widget.isModal
          ? M3EMotionScheme.of(context).fastSpatial
          : M3EMotionScheme.of(context).defaultSpatial,
      threshold: _dpVisibilityThreshold,
    );
    _animateSpring(
      _itemProgress,
      target,
      M3EMotionScheme.of(context).defaultSpatial,
      threshold: _dpVisibilityThreshold,
    );
  }

  @override
  void dispose() {
    _widthProgress.dispose();
    _itemProgress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);
    final colors = widget.colors;
    final background = widget.isModal
        ? colors.modalContainerColor
        : colors.containerColor;
    final foreground = widget.isModal
        ? colors.modalContentColor
        : colors.contentColor;
    final insets =
        (widget.windowInsets ??
                M3EWideNavigationRailDefaults.windowInsets(context))
            .resolve(textDirection);
    final padding = widget.contentPadding.resolve(textDirection);
    final header = widget.header;

    Widget layout = _RailLayout(
      hasHeader: header != null,
      expanded: widget.expanded,
      widthProgress: _widthProgress,
      itemProgress: _itemProgress,
      arrangement: widget.arrangement,
      topPadding: padding.top,
      bottomPadding: padding.bottom,
      textDirection: textDirection,
      children: [?header, ...widget.children],
    );
    if (widget.windowInsets == null) {
      // The rail pads itself for these, so its content doesn't again.
      layout = MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        removeLeft: textDirection == TextDirection.ltr,
        removeRight: textDirection == TextDirection.rtl,
        child: layout,
      );
    }

    return _WideNavigationRailScope(
      expanded: widget.scopeExpanded,
      child: RepaintBoundary(
        // Compose: selectableGroup and isTraversalGroup, so the rail's items
        // are read, and focused, together.
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: FocusTraversalGroup(
            child: Material(
              color: background,
              shape: widget.shape,
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: insets,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: _expandedMaxWidth,
                  ),
                  child: Padding(
                    padding: padding,
                    child: IconTheme.merge(
                      data: IconThemeData(color: foreground),
                      child: DefaultTextStyle.merge(
                        style: TextStyle(color: foreground),
                        child: layout,
                      ),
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
}

class _RailLayout extends MultiChildRenderObjectWidget {
  const _RailLayout({
    required this.hasHeader,
    required this.expanded,
    required this.widthProgress,
    required this.itemProgress,
    required this.arrangement,
    required this.topPadding,
    required this.bottomPadding,
    required this.textDirection,
    required super.children,
  });

  final bool hasHeader;
  final bool expanded;
  final Animation<double> widthProgress;
  final Animation<double> itemProgress;
  final MainAxisAlignment arrangement;
  final double topPadding;
  final double bottomPadding;
  final TextDirection textDirection;

  @override
  _RenderRailLayout createRenderObject(BuildContext context) {
    return _RenderRailLayout(
      hasHeader: hasHeader,
      expanded: expanded,
      widthProgress: widthProgress,
      itemProgress: itemProgress,
      arrangement: arrangement,
      topPadding: topPadding,
      bottomPadding: bottomPadding,
      textDirection: textDirection,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderRailLayout renderObject,
  ) {
    renderObject
      ..hasHeader = hasHeader
      ..expanded = expanded
      ..widthProgress = widthProgress
      ..itemProgress = itemProgress
      ..arrangement = arrangement
      ..topPadding = topPadding
      ..bottomPadding = bottomPadding
      ..textDirection = textDirection;
  }
}

class _RailParentData extends ContainerBoxParentData<RenderBox> {}

typedef _RailGeometry = ({Size size, List<double> ys});

class _RenderRailLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _RailParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _RailParentData> {
  _RenderRailLayout({
    required this._hasHeader,
    required this._expanded,
    required this._widthProgress,
    required this._itemProgress,
    required this._arrangement,
    required this._topPadding,
    required this._bottomPadding,
    required this._textDirection,
  });

  bool get hasHeader => _hasHeader;
  bool _hasHeader;
  set hasHeader(bool value) {
    if (_hasHeader == value) return;
    _hasHeader = value;
    markNeedsLayout();
  }

  bool get expanded => _expanded;
  bool _expanded;
  set expanded(bool value) {
    if (_expanded == value) return;
    _expanded = value;
    markNeedsLayout();
  }

  Animation<double> get widthProgress => _widthProgress;
  Animation<double> _widthProgress;
  set widthProgress(Animation<double> value) {
    if (_widthProgress == value) return;
    if (attached) _widthProgress.removeListener(markNeedsLayout);
    _widthProgress = value;
    if (attached) _widthProgress.addListener(markNeedsLayout);
    markNeedsLayout();
  }

  Animation<double> get itemProgress => _itemProgress;
  Animation<double> _itemProgress;
  set itemProgress(Animation<double> value) {
    if (_itemProgress == value) return;
    if (attached) _itemProgress.removeListener(markNeedsLayout);
    _itemProgress = value;
    if (attached) _itemProgress.addListener(markNeedsLayout);
    markNeedsLayout();
  }

  MainAxisAlignment get arrangement => _arrangement;
  MainAxisAlignment _arrangement;
  set arrangement(MainAxisAlignment value) {
    if (_arrangement == value) return;
    _arrangement = value;
    markNeedsLayout();
  }

  double get topPadding => _topPadding;
  double _topPadding;
  set topPadding(double value) {
    if (_topPadding == value) return;
    _topPadding = value;
    markNeedsLayout();
  }

  double get bottomPadding => _bottomPadding;
  double _bottomPadding;
  set bottomPadding(double value) {
    if (_bottomPadding == value) return;
    _bottomPadding = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  // Compose's currentWidth and actualMaxExpandedWidth, which keep a rail
  // that grew past its minimum expanded width from jumping as it collapses.
  double _currentWidth = 0;
  double _actualMaxExpandedWidth = 0;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _widthProgress.addListener(markNeedsLayout);
    _itemProgress.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _widthProgress.removeListener(markNeedsLayout);
    _itemProgress.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _RailParentData) {
      child.parentData = _RailParentData();
    }
  }

  List<RenderBox> get _children {
    final result = <RenderBox>[];
    var child = firstChild;
    while (child != null) {
      result.add(child);
      child = childAfter(child);
    }
    return result;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      computeMaxIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) {
    return _compute(
      BoxConstraints(maxWidth: _expandedMaxWidth, maxHeight: height),
      ChildLayoutHelper.dryLayoutChild,
      dry: true,
    ).size.width;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) {
    return _compute(
      BoxConstraints(maxWidth: width),
      ChildLayoutHelper.dryLayoutChild,
      dry: true,
    ).size.height;
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    return _compute(
      constraints,
      ChildLayoutHelper.dryLayoutChild,
      dry: true,
    ).size;
  }

  @override
  void performLayout() {
    final geometry = _compute(
      constraints,
      ChildLayoutHelper.layoutChild,
      dry: false,
    );
    size = geometry.size;
    final rtl = textDirection == TextDirection.rtl;
    final children = _children;
    for (var i = 0; i < children.length; i++) {
      final child = children[i];
      // Compose's placeRelative(0, y): at the start of the rail.
      (child.parentData! as _RailParentData).offset = Offset(
        rtl ? size.width - child.size.width : 0,
        geometry.ys[i],
      );
    }
  }

  // Compose's WideNavigationRailLayout measure policy. Without a height
  // bound (Compose's fillMaxHeight needs one), the rail is as tall as its
  // content.
  _RailGeometry _compute(
    BoxConstraints constraints,
    ChildLayouter layoutChild, {
    required bool dry,
  }) {
    final widthProgress = _widthProgress.value;
    final itemProgress = _itemProgress.value;
    final minWidth = _lerp(_collapsedWidth, _expandedMinWidth, widthProgress);
    final widthFullRange = _lerp(
      _collapsedWidth,
      _expandedMaxWidth,
      widthProgress,
    );
    final itemVerticalSpacedBy = _lerp(
      _collapsedItemVerticalSpace,
      0,
      itemProgress,
    );
    final itemMinHeight = _lerp(
      _topIconItemMinHeight,
      _minimumInteractiveSize,
      itemProgress,
    );

    var actualExpandedMinWidth = constraints.minWidth;
    final double actualMinWidth;
    if (constraints.minWidth == 0) {
      actualExpandedMinWidth = math.min(
        _expandedMinWidth,
        constraints.maxWidth,
      );
      actualMinWidth = math.min(minWidth, constraints.maxWidth);
    } else {
      actualMinWidth = constraints.minWidth;
    }

    final children = _children;
    // If there are no items, the rail is empty.
    if (children.isEmpty) {
      return (
        size: constraints.constrain(
          Size(
            actualMinWidth,
            constraints.hasBoundedHeight ? constraints.maxHeight : 0,
          ),
        ),
        ys: const [],
      );
    }

    final loose = constraints.loosen();
    final header = hasHeader ? children.first : null;
    final items = hasHeader ? children.sublist(1) : children;

    var constraintsOffset = 0.0;
    Size? headerSize;
    if (header != null) {
      headerSize = layoutChild(header, loose);
      constraintsOffset = headerSize.height;
    }

    final itemExpandedMaxWidth = loose.maxWidth - _itemHorizontalPadding;
    final itemMaxWidthConstraint = math.max(
      expanded ? itemExpandedMaxWidth : actualMinWidth,
      _minimumInteractiveSize,
    );
    final itemMaxHeightConstraint = math.max(loose.maxHeight, itemMinHeight);
    final fit = BoxConstraints(
      minWidth: _minimumInteractiveSize,
      maxWidth: itemMaxWidthConstraint,
      minHeight: itemMinHeight,
      maxHeight: itemMaxHeightConstraint,
    );
    var expandedItemMaxWidth = 0.0;
    final itemHeights = <double>[];
    for (final item in items) {
      // Compose offsets each item's constraints by the height of the one
      // before it (the header's for the first).
      final available = BoxConstraints(
        maxWidth: loose.maxWidth,
        maxHeight: math.max(0.0, loose.maxHeight - constraintsOffset),
      );
      final itemSize = layoutChild(item, fit.enforce(available));
      if (expanded && expandedItemMaxWidth < itemSize.width) {
        expandedItemMaxWidth = itemSize.width + _itemHorizontalPadding;
      }
      constraintsOffset = itemSize.height;
      itemHeights.add(itemSize.height);
    }

    var width = actualMinWidth;
    // A collapsed rail has a fixed width; an expanded one can be as wide as
    // its constraints allow.
    if (expanded) {
      final widestElementWidth = math.max(
        expandedItemMaxWidth,
        headerSize?.width ?? 0,
      );
      if (widestElementWidth > actualMinWidth &&
          widestElementWidth > actualExpandedMinWidth) {
        final widthConstrain = math.min(
          math.max(widestElementWidth, actualExpandedMinWidth),
          constraints.maxWidth,
        );
        // widthFullRange, so there's no jump in the animation when the
        // expanded width has to be wider than the minimum.
        width = math.min(widthFullRange, widthConstrain);
        if (!dry) _actualMaxExpandedWidth = width;
      }
    } else if (_actualMaxExpandedWidth > 0) {
      width = clampDouble(
        widthFullRange,
        actualMinWidth,
        math.max(_currentWidth, actualMinWidth),
      );
    }
    if (!dry) _currentWidth = width;

    final headerOffset = headerSize != null && headerSize.height > 0
        ? headerSize.height + _headerPadding
        : 0.0;
    final sizes = [
      for (var i = 0; i < itemHeights.length; i++)
        itemHeights[i] +
            (i < itemHeights.length - 1 ? itemVerticalSpacedBy : 0),
    ];
    final double height;
    if (constraints.hasBoundedHeight) {
      height = constraints.maxHeight;
    } else {
      height = constraints.constrainHeight(
        headerOffset + sizes.fold(0.0, (sum, size) => sum + size),
      );
    }

    final center = arrangement == MainAxisAlignment.center;
    // For centered items, the items are centered in the container, not in
    // the space below the header; height leaves out the vertical padding.
    final layoutSize = center
        ? height + topPadding + bottomPadding
        : height - headerOffset;
    final positions = _arrange(arrangement, layoutSize, sizes);
    // Centered items are offset by the top padding so they're centered.
    final offset = center ? -topPadding : headerOffset;

    return (
      size: constraints.constrain(Size(width, height)),
      ys: [if (header != null) 0.0, for (final y in positions) y + offset],
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }
}

/// Compose's `Arrangement.Vertical.arrange` for the [MainAxisAlignment]
/// that stands for each: the top of each of [sizes] in [totalSize].
List<double> _arrange(
  MainAxisAlignment arrangement,
  double totalSize,
  List<double> sizes,
) {
  final count = sizes.length;
  final free = totalSize - sizes.fold(0.0, (sum, size) => sum + size);
  final (double start, double gap) = switch (arrangement) {
    MainAxisAlignment.start => (0.0, 0.0),
    MainAxisAlignment.end => (free, 0.0),
    MainAxisAlignment.center => (free / 2, 0.0),
    MainAxisAlignment.spaceBetween => (
      0.0,
      count > 1 ? free / (count - 1) : 0.0,
    ),
    MainAxisAlignment.spaceAround => (
      count > 0 ? free / count / 2 : 0.0,
      count > 0 ? free / count : 0.0,
    ),
    MainAxisAlignment.spaceEvenly => (free / (count + 1), free / (count + 1)),
  };
  final positions = <double>[];
  var current = start;
  for (final size in sizes) {
    positions.add(current);
    current += size + gap;
  }
  return positions;
}
