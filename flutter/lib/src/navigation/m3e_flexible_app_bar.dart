/*
 * Copyright 2021 The Android Open Source Project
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
 * Modified for m3e_ui_kit: a Dart port of the Material 3 Expressive top app
 * bars of AppBar.kt from androidx.compose.material3 1.5.0: TopAppBar with a
 * subtitle and a titleHorizontalAlignment, MediumFlexibleTopAppBar and
 * LargeFlexibleTopAppBar (SingleRowTopAppBar, TwoRowsTopAppBar,
 * TopAppBarLayout and its measure policy), TopAppBarColors and the
 * TopAppBarDefaults values they use, with the tokens of AppBarTokens.kt,
 * AppBarSmallTokens.kt, AppBarMediumFlexibleTokens.kt and
 * AppBarLargeFlexibleTokens.kt inlined. The two-row bars are slivers: their
 * place in a CustomScrollView stands for Compose's TopAppBarScrollBehavior
 * and nested scrolling, and their snap (settleAppBar) springs the scroll
 * position or the floating bar on the default effects spring of the
 * theme's M3EMotionScheme (Compose's MotionScheme); content that scrolls less than a bar collapses leaves it
 * where the content ends. As a Scaffold's app bar, TopAppBar is the height
 * of its preferredSize, and clips a taller title instead of growing.
 * Compose's Oklab color lerp is the kit's M3EColorTween.
 */

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/m3e_motion.dart';

// AppBarSmallTokens.ContainerHeight, and the ContainerHeight and
// LargeContainerHeight of AppBarMediumFlexibleTokens and
// AppBarLargeFlexibleTokens.
const double _smallContainerHeight = 64;
const double _mediumFlexibleContainerHeight = 112;
const double _mediumFlexibleLargeContainerHeight = 136;
const double _largeFlexibleContainerHeight = 120;
const double _largeFlexibleLargeContainerHeight = 152;

// AppBar.kt: MediumTitleBottomPadding, LargeTitleBottomPadding,
// TopAppBarHorizontalPadding and TopAppBarTitleInset.
const double _mediumTitleBottomPadding = 24;
const double _largeTitleBottomPadding = 28;
const double _horizontalPadding = 4;
const double _titleInset = 16 - _horizontalPadding;

// AppBar.kt's TopTitleAlphaEasing, and Compose's FastOutLinearInEasing, which
// TopAppBarColors.containerColor eases the scrolled color in by.
const Curve _topTitleAlphaEasing = Cubic(0.8, 0, 0.8, 0.15);
const Curve _fastOutLinearInEasing = Cubic(0.4, 0, 1, 1);

/// Compose's `Spring.DefaultDisplacementThreshold`, where its Float springs
/// end.
const double _visibilityThreshold = 0.01;

// StandardIconButtonTokens.DisabledOpacity and RippleDefaults.RippleAlpha,
// for the icon buttons that take the bar's content colors.
const double _disabledContentOpacity = 0.38;
const double _pressedStateLayerOpacity = 0.1;
const double _focusedStateLayerOpacity = 0.1;
const double _hoveredStateLayerOpacity = 0.08;

/// A single-row bar turns its scrolled color once the content under it has
/// scrolled by more than this fraction of the bar's height: Compose's
/// `overlappedFraction > 0.01f` (SingleRowTopAppBar).
const double _overlappedFractionThreshold = 0.01;

/// How a two-row top app bar ([M3EMediumFlexibleTopAppBar],
/// [M3ELargeFlexibleTopAppBar]) responds to the scroll view it is in: the
/// three scroll behaviors of Compose's `TopAppBarDefaults`.
enum M3ETopAppBarScrollBehavior {
  /// `pinnedScrollBehavior`: the bar stays expanded at the top of the scroll
  /// view. A two-row bar then never changes its color either, as Compose's
  /// does not.
  pinned,

  /// `enterAlwaysScrollBehavior`: the bar collapses as the content scrolls
  /// up, and expands again as soon as it scrolls back down, wherever the
  /// content is.
  enterAlways,

  /// `exitUntilCollapsedScrollBehavior`: the bar collapses as the content
  /// scrolls up, and expands again only as the content comes back to its
  /// start.
  exitUntilCollapsed,
}

/// The colors of a top app bar. Mirrors Compose's `TopAppBarColors`;
/// [M3ETopAppBarDefaults.topAppBarColors] gives the defaults.
@immutable
class M3ETopAppBarColors {
  /// Creates a set of top app bar colors.
  const M3ETopAppBarColors({
    required this.containerColor,
    required this.scrolledContainerColor,
    required this.navigationIconContentColor,
    required this.titleContentColor,
    required this.actionIconContentColor,
    required this.subtitleContentColor,
  });

  /// The bar's color when nothing is scrolled under it and, for a two-row
  /// bar, when it is expanded.
  final Color containerColor;

  /// The bar's color when content is scrolled under it and, for a two-row
  /// bar, when it is collapsed.
  final Color scrolledContainerColor;

  /// The navigation icon's content color: icons, text and the state layers
  /// of standard icon buttons.
  final Color navigationIconContentColor;

  /// The title's color.
  final Color titleContentColor;

  /// The actions' content color: icons, text and the state layers of
  /// standard icon buttons.
  final Color actionIconContentColor;

  /// The subtitle's color.
  final Color subtitleContentColor;

  /// The container color at [colorTransitionFraction], from 0 (expanded)
  /// to 1 (collapsed): Compose's internal `containerColor(Float)`, which
  /// eases the scrolled color in with `FastOutLinearInEasing` and lerps the
  /// two in Oklab.
  Color containerColorAt(double colorTransitionFraction) => _lerpContainer(
    containerColor,
    scrolledContainerColor,
    _fastOutLinearInEasing.transform(
      clampDouble(colorTransitionFraction, 0, 1),
    ),
  );

  /// A copy of these colors, with the given ones replaced.
  M3ETopAppBarColors copyWith({
    Color? containerColor,
    Color? scrolledContainerColor,
    Color? navigationIconContentColor,
    Color? titleContentColor,
    Color? actionIconContentColor,
    Color? subtitleContentColor,
  }) {
    return M3ETopAppBarColors(
      containerColor: containerColor ?? this.containerColor,
      scrolledContainerColor:
          scrolledContainerColor ?? this.scrolledContainerColor,
      navigationIconContentColor:
          navigationIconContentColor ?? this.navigationIconContentColor,
      titleContentColor: titleContentColor ?? this.titleContentColor,
      actionIconContentColor:
          actionIconContentColor ?? this.actionIconContentColor,
      subtitleContentColor: subtitleContentColor ?? this.subtitleContentColor,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is M3ETopAppBarColors &&
      other.containerColor == containerColor &&
      other.scrolledContainerColor == scrolledContainerColor &&
      other.navigationIconContentColor == navigationIconContentColor &&
      other.titleContentColor == titleContentColor &&
      other.actionIconContentColor == actionIconContentColor &&
      other.subtitleContentColor == subtitleContentColor;

  @override
  int get hashCode => Object.hash(
    containerColor,
    scrolledContainerColor,
    navigationIconContentColor,
    titleContentColor,
    actionIconContentColor,
    subtitleContentColor,
  );
}

/// Compose's Oklab `lerp(Color, Color, Float)`, exact at its ends.
Color _lerpContainer(Color start, Color stop, double fraction) {
  if (fraction <= 0) return start;
  if (fraction >= 1) return stop;
  return M3EColorTween.lerpOklab(start, stop, fraction);
}

/// The default values of the top app bars. Mirrors the parts of Compose's
/// `TopAppBarDefaults` that [M3ETopAppBar], [M3EMediumFlexibleTopAppBar]
/// and [M3ELargeFlexibleTopAppBar] use.
abstract final class M3ETopAppBarDefaults {
  /// `TopAppBarExpandedHeight` (AppBarSmallTokens.ContainerHeight): the
  /// single-row bar's height.
  static const double topAppBarExpandedHeight = _smallContainerHeight;

  /// `MediumAppBarCollapsedHeight`: the medium bar's collapsed height.
  static const double mediumAppBarCollapsedHeight = _smallContainerHeight;

  /// `MediumFlexibleAppBarWithoutSubtitleExpandedHeight`
  /// (AppBarMediumFlexibleTokens.ContainerHeight).
  static const double mediumFlexibleAppBarWithoutSubtitleExpandedHeight =
      _mediumFlexibleContainerHeight;

  /// `MediumFlexibleAppBarWithSubtitleExpandedHeight`
  /// (AppBarMediumFlexibleTokens.LargeContainerHeight).
  static const double mediumFlexibleAppBarWithSubtitleExpandedHeight =
      _mediumFlexibleLargeContainerHeight;

  /// `LargeAppBarCollapsedHeight`: the large bar's collapsed height.
  static const double largeAppBarCollapsedHeight = _smallContainerHeight;

  /// `LargeFlexibleAppBarWithoutSubtitleExpandedHeight`
  /// (AppBarLargeFlexibleTokens.ContainerHeight).
  static const double largeFlexibleAppBarWithoutSubtitleExpandedHeight =
      _largeFlexibleContainerHeight;

  /// `LargeFlexibleAppBarWithSubtitleExpandedHeight`
  /// (AppBarLargeFlexibleTokens.LargeContainerHeight).
  static const double largeFlexibleAppBarWithSubtitleExpandedHeight =
      _largeFlexibleLargeContainerHeight;

  /// `snapAnimationSpec`: the default effects spring of [context]'s
  /// [M3EMotionScheme] (Compose's, the theme's `MotionScheme`), which a
  /// two-row bar snaps open or closed on.
  static SpringDescription snapAnimationSpring(BuildContext context) =>
      M3EMotionScheme.of(context).defaultEffects;

  /// `topAppBarColors`: the `AppBarTokens` colors (surface, surfaceContainer
  /// when scrolled, onSurface for the navigation icon and the title,
  /// onSurfaceVariant for the actions and the subtitle), with the given
  /// ones replaced.
  static M3ETopAppBarColors topAppBarColors(
    ColorScheme scheme, {
    Color? containerColor,
    Color? scrolledContainerColor,
    Color? navigationIconContentColor,
    Color? titleContentColor,
    Color? actionIconContentColor,
    Color? subtitleContentColor,
  }) {
    return M3ETopAppBarColors(
      containerColor: containerColor ?? scheme.surface,
      scrolledContainerColor: scrolledContainerColor ?? scheme.surfaceContainer,
      navigationIconContentColor:
          navigationIconContentColor ?? scheme.onSurface,
      titleContentColor: titleContentColor ?? scheme.onSurface,
      actionIconContentColor: actionIconContentColor ?? scheme.onSurfaceVariant,
      subtitleContentColor: subtitleContentColor ?? scheme.onSurfaceVariant,
    );
  }

  /// `windowInsets`: the system bars' top, left and right, from
  /// [MediaQuery.paddingOf].
  static EdgeInsets windowInsets(BuildContext context) =>
      MediaQuery.paddingOf(context).copyWith(bottom: 0);
}

bool _isHorizontalAlignment(CrossAxisAlignment alignment) =>
    alignment == CrossAxisAlignment.start ||
    alignment == CrossAxisAlignment.center ||
    alignment == CrossAxisAlignment.end;

// ---------------------------------------------------------------------------
// TopAppBar
// ---------------------------------------------------------------------------

/// Material 3 Expressive small top app bar: a [title] and an optional
/// [subtitle] under it, a [navigationIcon] at the start and [actions] at the
/// end, on one row.
///
/// Port of Compose's `TopAppBar` with a `subtitle` and a
/// `titleHorizontalAlignment` (and, with [CrossAxisAlignment.center], of
/// `CenterAlignedTopAppBar`). The bar is [expandedHeight] tall below the
/// [windowInsets]. A [Scaffold] caps its app bar at the [preferredSize],
/// which can't know the title's height: there the bar stays
/// [expandedHeight] tall and clips a taller title (at a large text scale,
/// say) at its bottom, where Compose's bar grows to fit it, so pass a larger
/// [expandedHeight] for a title that needs more. Where its height is not
/// capped, the bar grows to fit its title, as Compose's does. The title
/// (`titleLarge`) and the subtitle (`labelMedium`) start 16dp in, or 4dp
/// after the navigation icon; centered, they are centered on the whole bar
/// as long as they clear the icon and the actions. The navigation icon
/// starts 4dp in and the actions end 4dp in.
///
/// Use it as a [Scaffold.appBar]. Compose's bar keeps its container color
/// unless it has a scroll behavior: give it a [notificationPredicate], such
/// as [defaultScrollNotificationPredicate], and it springs to the
/// `scrolledContainerColor` while the Scaffold's body is scrolled under it,
/// as with Compose's `pinnedScrollBehavior`.
class M3ETopAppBar extends StatefulWidget implements PreferredSizeWidget {
  /// Creates a small top app bar titled [title].
  ///
  /// [titleHorizontalAlignment] must be [CrossAxisAlignment.start],
  /// [CrossAxisAlignment.center] or [CrossAxisAlignment.end].
  const M3ETopAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.navigationIcon,
    this.actions = const <Widget>[],
    this.titleHorizontalAlignment = CrossAxisAlignment.start,
    this.expandedHeight = M3ETopAppBarDefaults.topAppBarExpandedHeight,
    this.windowInsets,
    this.colors,
    this.notificationPredicate,
  }) : assert(
         titleHorizontalAlignment == CrossAxisAlignment.start ||
             titleHorizontalAlignment == CrossAxisAlignment.center ||
             titleHorizontalAlignment == CrossAxisAlignment.end,
         'titleHorizontalAlignment must be start, center or end',
       ),
       assert(
         expandedHeight >= 0 && expandedHeight < double.infinity,
         'The expandedHeight is expected to be specified and finite',
       );

  /// The title, typically a [Text], in `titleLarge` and the
  /// [M3ETopAppBarColors.titleContentColor].
  final Widget title;

  /// An optional subtitle under the title, typically a [Text], in
  /// `labelMedium` and the [M3ETopAppBarColors.subtitleContentColor].
  final Widget? subtitle;

  /// The widget at the start of the bar, typically an [IconButton].
  final Widget? navigationIcon;

  /// The widgets at the end of the bar, typically [IconButton]s, or an
  /// `M3EAppBarRow` that moves what does not fit into an overflow menu. They
  /// are laid out in a row in which each one may take what the ones before
  /// it left, as Compose's `Row` measures them.
  final List<Widget> actions;

  /// Where the title and the subtitle sit, in reading direction.
  final CrossAxisAlignment titleHorizontalAlignment;

  /// The bar's height, not counting the [windowInsets]: Compose's
  /// `expandedHeight`. Defaults to 64dp. It is also the [preferredSize] a
  /// [Scaffold] gives the bar, which there is never taller.
  final double expandedHeight;

  /// The insets the bar pads its content by. Defaults to
  /// [M3ETopAppBarDefaults.windowInsets]: the top, left and right of
  /// [MediaQuery.paddingOf].
  final EdgeInsets? windowInsets;

  /// The bar's colors. Defaults to [M3ETopAppBarDefaults.topAppBarColors].
  final M3ETopAppBarColors? colors;

  /// Which scroll notifications of the enclosing [Scaffold]'s
  /// [ScrollNotificationObserver] turn the bar its scrolled color. When null
  /// (the default) the bar keeps its container color, as Compose's bar does
  /// without a scroll behavior.
  final ScrollNotificationPredicate? notificationPredicate;

  @override
  Size get preferredSize => Size.fromHeight(expandedHeight);

  @override
  State<M3ETopAppBar> createState() => _M3ETopAppBarState();
}

class _M3ETopAppBarState extends State<M3ETopAppBar>
    with SingleTickerProviderStateMixin {
  ScrollNotificationObserverState? _observer;
  bool _scrolledUnder = false;

  /// From 0 (container color) to 1 (scrolled color): Compose's
  /// `animateColorAsState` of the bar's color, in Oklab between the two.
  late final AnimationController _scrolledProgress =
      AnimationController.unbounded(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _observer?.removeListener(_handleScrollNotification);
    _observer = ScrollNotificationObserver.maybeOf(context);
    _observer?.addListener(_handleScrollNotification);
  }

  @override
  void didUpdateWidget(M3ETopAppBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.notificationPredicate == null && _scrolledUnder) {
      _scrolledUnder = false;
      _animateColor();
    }
  }

  @override
  void dispose() {
    _observer?.removeListener(_handleScrollNotification);
    _scrolledProgress.dispose();
    super.dispose();
  }

  void _handleScrollNotification(ScrollNotification notification) {
    final predicate = widget.notificationPredicate;
    if (predicate == null ||
        notification is! ScrollUpdateNotification ||
        !predicate(notification)) {
      return;
    }
    final metrics = notification.metrics;
    final threshold = _overlappedFractionThreshold * widget.expandedHeight;
    final bool scrolledUnder;
    switch (metrics.axisDirection) {
      case AxisDirection.down:
        scrolledUnder = metrics.extentBefore > threshold;
      case AxisDirection.up:
        scrolledUnder = metrics.extentAfter > threshold;
      case AxisDirection.left || AxisDirection.right:
        return;
    }
    if (scrolledUnder == _scrolledUnder) return;
    _scrolledUnder = scrolledUnder;
    _animateColor();
  }

  void _animateColor() {
    final target = _scrolledUnder ? 1.0 : 0.0;
    if (m3eReducedMotionOf(context)) {
      _scrolledProgress.value = target;
      return;
    }
    _springTo(
      _scrolledProgress,
      target,
      M3EMotionScheme.of(context).defaultEffects,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    return RepaintBoundary(
      child: _TopAppBarContent(
        title: widget.title,
        subtitle: widget.subtitle,
        navigationIcon: widget.navigationIcon,
        actions: widget.actions,
        titleHorizontalAlignment: widget.titleHorizontalAlignment,
        colors:
            widget.colors ??
            M3ETopAppBarDefaults.topAppBarColors(theme.colorScheme),
        windowInsets: widget.windowInsets,
        // AppBarSmallTokens.TitleFont and SubtitleFont.
        smallTitleStyle: textTheme.titleLarge ?? const TextStyle(),
        smallSubtitleStyle: textTheme.labelMedium ?? const TextStyle(),
        topRowHeight: widget.expandedHeight,
        colorProgress: _scrolledProgress,
      ),
    );
  }
}

/// Springs [controller] to [target] from where it is, with its velocity, as
/// a retargeted Compose `Animatable` does; it ends within Compose's
/// visibility threshold and snaps there.
void _springTo(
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
        distance: _visibilityThreshold,
        velocity: _visibilityThreshold * omega,
      ),
      snapToEnd: true,
    ),
  );
}

// ---------------------------------------------------------------------------
// MediumFlexibleTopAppBar and LargeFlexibleTopAppBar
// ---------------------------------------------------------------------------

/// Material 3 Expressive medium flexible top app bar, a sliver: a top row
/// with the [navigationIcon], a small title and the [actions], over a second
/// row with the [title] (`headlineMedium`) and the [subtitle] (`labelLarge`),
/// which collapses as the content scrolls.
///
/// Port of Compose's `MediumFlexibleTopAppBar`. Put it first in a
/// [CustomScrollView]'s slivers, in place of Compose's
/// `TopAppBarScrollBehavior` and nested scrolling: by default it collapses
/// as `exitUntilCollapsedScrollBehavior` does (see [scrollBehavior]), from
/// [expandedHeight] (112dp, or 136dp with a subtitle) to [collapsedHeight]
/// (64dp), not counting the [windowInsets]. Its second row shrinks from the
/// bottom and clips the title, which sits 24dp from the row's bottom to its
/// baseline when the row has room. As it collapses, the title and the
/// subtitle fade out, the same title and subtitle in `titleLarge` and
/// `labelMedium` fade into the top row, and the container turns from the
/// `containerColor` to the `scrolledContainerColor`. Only the visible
/// titles are read by assistive tech: the top row's once the bar is half
/// collapsed, the second row's before. When the user's scroll leaves it part
/// way collapsed, it springs open or closed, whichever is nearer.
///
/// Unlike Compose's bar, whose collapse is independent of the content, this
/// one collapses with the scroll position: content that scrolls less than
/// the bar collapses leaves it part way collapsed at the content's end, as
/// Flutter's [SliverAppBar] does, rather than snap it closed.
class M3EMediumFlexibleTopAppBar extends StatelessWidget {
  /// Creates a medium flexible top app bar titled [title].
  ///
  /// [titleHorizontalAlignment] must be [CrossAxisAlignment.start],
  /// [CrossAxisAlignment.center] or [CrossAxisAlignment.end], and the
  /// expanded height must not be smaller than [collapsedHeight].
  const M3EMediumFlexibleTopAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.navigationIcon,
    this.actions = const <Widget>[],
    this.titleHorizontalAlignment = CrossAxisAlignment.start,
    this.collapsedHeight = M3ETopAppBarDefaults.mediumAppBarCollapsedHeight,
    this.expandedHeight,
    this.windowInsets,
    this.colors,
    this.scrollBehavior = M3ETopAppBarScrollBehavior.exitUntilCollapsed,
    this.snap = true,
  }) : assert(
         titleHorizontalAlignment == CrossAxisAlignment.start ||
             titleHorizontalAlignment == CrossAxisAlignment.center ||
             titleHorizontalAlignment == CrossAxisAlignment.end,
         'titleHorizontalAlignment must be start, center or end',
       ),
       assert(
         collapsedHeight >= 0 && collapsedHeight < double.infinity,
         'The collapsedHeight is expected to be specified and finite',
       ),
       assert(
         expandedHeight == null || expandedHeight < double.infinity,
         'The expandedHeight is expected to be specified and finite',
       ),
       assert(
         (expandedHeight ??
                 (subtitle == null
                     ? _mediumFlexibleContainerHeight
                     : _mediumFlexibleLargeContainerHeight)) >=
             collapsedHeight,
         'The expandedHeight is expected to be greater or equal to the '
         'collapsedHeight',
       );

  /// The title, typically a [Text]: in `headlineMedium` in the second row
  /// and `titleLarge` in the top row, both in the
  /// [M3ETopAppBarColors.titleContentColor]. Give it `maxLines: 1` to keep a
  /// long title to the bar's height; a taller title makes the second row
  /// taller, as in Compose.
  final Widget title;

  /// An optional subtitle under the title, typically a [Text]: in
  /// `labelLarge` in the second row and `labelMedium` in the top row, both
  /// in the [M3ETopAppBarColors.subtitleContentColor].
  final Widget? subtitle;

  /// The widget at the start of the top row, typically an [IconButton].
  final Widget? navigationIcon;

  /// The widgets at the end of the top row, typically [IconButton]s, or an
  /// `M3EAppBarRow`.
  final List<Widget> actions;

  /// Where the titles and the subtitles sit, in reading direction.
  final CrossAxisAlignment titleHorizontalAlignment;

  /// The bar's height when collapsed, not counting the [windowInsets].
  /// Defaults to [M3ETopAppBarDefaults.mediumAppBarCollapsedHeight].
  final double collapsedHeight;

  /// The bar's height when expanded, not counting the [windowInsets]. When
  /// null, [M3ETopAppBarDefaults.mediumFlexibleAppBarWithSubtitleExpandedHeight]
  /// with a subtitle, and
  /// [M3ETopAppBarDefaults.mediumFlexibleAppBarWithoutSubtitleExpandedHeight]
  /// without.
  final double? expandedHeight;

  /// The insets the bar pads its content by. Defaults to
  /// [M3ETopAppBarDefaults.windowInsets].
  final EdgeInsets? windowInsets;

  /// The bar's colors. Defaults to [M3ETopAppBarDefaults.topAppBarColors].
  final M3ETopAppBarColors? colors;

  /// How the bar responds to the scroll view. Defaults to
  /// [M3ETopAppBarScrollBehavior.exitUntilCollapsed].
  final M3ETopAppBarScrollBehavior scrollBehavior;

  /// Whether the bar springs open or closed when the user's drag or fling
  /// leaves it part way collapsed, as Compose's default `snapAnimationSpec`
  /// makes it: not under a finger, and not after a scroll the app makes or a
  /// mouse wheel's. Defaults to true.
  final bool snap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return _TwoRowsTopAppBar(
      title: title,
      subtitle: subtitle,
      navigationIcon: navigationIcon,
      actions: actions,
      titleHorizontalAlignment: titleHorizontalAlignment,
      collapsedHeight: collapsedHeight,
      expandedHeight:
          expandedHeight ??
          (subtitle == null
              ? M3ETopAppBarDefaults
                    .mediumFlexibleAppBarWithoutSubtitleExpandedHeight
              : M3ETopAppBarDefaults
                    .mediumFlexibleAppBarWithSubtitleExpandedHeight),
      windowInsets: windowInsets,
      colors: colors,
      scrollBehavior: scrollBehavior,
      snap: snap,
      // AppBarMediumFlexibleTokens.TitleFont and SubtitleFont.
      titleStyle: textTheme.headlineMedium ?? const TextStyle(),
      subtitleStyle: textTheme.labelLarge ?? const TextStyle(),
      titleBottomPadding: _mediumTitleBottomPadding,
    );
  }
}

/// Material 3 Expressive large flexible top app bar, a sliver: a top row
/// with the [navigationIcon], a small title and the [actions], over a second
/// row with the [title] (`displaySmall`) and the [subtitle] (`titleMedium`),
/// which collapses as the content scrolls.
///
/// Port of Compose's `LargeFlexibleTopAppBar`; it behaves as
/// [M3EMediumFlexibleTopAppBar] does, from [expandedHeight] (120dp, or 152dp
/// with a subtitle) to [collapsedHeight] (64dp), with the title 28dp from
/// the second row's bottom to its baseline when the row has room.
///
/// Unlike Compose's bar, it collapses with the scroll position: content
/// that scrolls less than the bar collapses leaves it part way collapsed at
/// the content's end, as Flutter's [SliverAppBar] does.
class M3ELargeFlexibleTopAppBar extends StatelessWidget {
  /// Creates a large flexible top app bar titled [title].
  ///
  /// [titleHorizontalAlignment] must be [CrossAxisAlignment.start],
  /// [CrossAxisAlignment.center] or [CrossAxisAlignment.end], and the
  /// expanded height must not be smaller than [collapsedHeight].
  const M3ELargeFlexibleTopAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.navigationIcon,
    this.actions = const <Widget>[],
    this.titleHorizontalAlignment = CrossAxisAlignment.start,
    this.collapsedHeight = M3ETopAppBarDefaults.largeAppBarCollapsedHeight,
    this.expandedHeight,
    this.windowInsets,
    this.colors,
    this.scrollBehavior = M3ETopAppBarScrollBehavior.exitUntilCollapsed,
    this.snap = true,
  }) : assert(
         titleHorizontalAlignment == CrossAxisAlignment.start ||
             titleHorizontalAlignment == CrossAxisAlignment.center ||
             titleHorizontalAlignment == CrossAxisAlignment.end,
         'titleHorizontalAlignment must be start, center or end',
       ),
       assert(
         collapsedHeight >= 0 && collapsedHeight < double.infinity,
         'The collapsedHeight is expected to be specified and finite',
       ),
       assert(
         expandedHeight == null || expandedHeight < double.infinity,
         'The expandedHeight is expected to be specified and finite',
       ),
       assert(
         (expandedHeight ??
                 (subtitle == null
                     ? _largeFlexibleContainerHeight
                     : _largeFlexibleLargeContainerHeight)) >=
             collapsedHeight,
         'The expandedHeight is expected to be greater or equal to the '
         'collapsedHeight',
       );

  /// The title, typically a [Text]: in `displaySmall` in the second row and
  /// `titleLarge` in the top row, both in the
  /// [M3ETopAppBarColors.titleContentColor]. Give it `maxLines: 1` to keep a
  /// long title to the bar's height; a taller title makes the second row
  /// taller, as in Compose.
  final Widget title;

  /// An optional subtitle under the title, typically a [Text]: in
  /// `titleMedium` in the second row and `labelMedium` in the top row, both
  /// in the [M3ETopAppBarColors.subtitleContentColor].
  final Widget? subtitle;

  /// The widget at the start of the top row, typically an [IconButton].
  final Widget? navigationIcon;

  /// The widgets at the end of the top row, typically [IconButton]s, or an
  /// `M3EAppBarRow`.
  final List<Widget> actions;

  /// Where the titles and the subtitles sit, in reading direction.
  final CrossAxisAlignment titleHorizontalAlignment;

  /// The bar's height when collapsed, not counting the [windowInsets].
  /// Defaults to [M3ETopAppBarDefaults.largeAppBarCollapsedHeight].
  final double collapsedHeight;

  /// The bar's height when expanded, not counting the [windowInsets]. When
  /// null, [M3ETopAppBarDefaults.largeFlexibleAppBarWithSubtitleExpandedHeight]
  /// with a subtitle, and
  /// [M3ETopAppBarDefaults.largeFlexibleAppBarWithoutSubtitleExpandedHeight]
  /// without.
  final double? expandedHeight;

  /// The insets the bar pads its content by. Defaults to
  /// [M3ETopAppBarDefaults.windowInsets].
  final EdgeInsets? windowInsets;

  /// The bar's colors. Defaults to [M3ETopAppBarDefaults.topAppBarColors].
  final M3ETopAppBarColors? colors;

  /// How the bar responds to the scroll view. Defaults to
  /// [M3ETopAppBarScrollBehavior.exitUntilCollapsed].
  final M3ETopAppBarScrollBehavior scrollBehavior;

  /// Whether the bar springs open or closed when the user's drag or fling
  /// leaves it part way collapsed, as Compose's default `snapAnimationSpec`
  /// makes it. See [M3EMediumFlexibleTopAppBar.snap]. Defaults to true.
  final bool snap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return _TwoRowsTopAppBar(
      title: title,
      subtitle: subtitle,
      navigationIcon: navigationIcon,
      actions: actions,
      titleHorizontalAlignment: titleHorizontalAlignment,
      collapsedHeight: collapsedHeight,
      expandedHeight:
          expandedHeight ??
          (subtitle == null
              ? M3ETopAppBarDefaults
                    .largeFlexibleAppBarWithoutSubtitleExpandedHeight
              : M3ETopAppBarDefaults
                    .largeFlexibleAppBarWithSubtitleExpandedHeight),
      windowInsets: windowInsets,
      colors: colors,
      scrollBehavior: scrollBehavior,
      snap: snap,
      // AppBarLargeFlexibleTokens.TitleFont and SubtitleFont.
      titleStyle: textTheme.displaySmall ?? const TextStyle(),
      subtitleStyle: textTheme.titleMedium ?? const TextStyle(),
      titleBottomPadding: _largeTitleBottomPadding,
    );
  }
}

/// Compose's private `TwoRowsTopAppBar`, as a sliver.
class _TwoRowsTopAppBar extends StatefulWidget {
  const _TwoRowsTopAppBar({
    required this.title,
    required this.subtitle,
    required this.navigationIcon,
    required this.actions,
    required this.titleHorizontalAlignment,
    required this.collapsedHeight,
    required this.expandedHeight,
    required this.windowInsets,
    required this.colors,
    required this.scrollBehavior,
    required this.snap,
    required this.titleStyle,
    required this.subtitleStyle,
    required this.titleBottomPadding,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? navigationIcon;
  final List<Widget> actions;
  final CrossAxisAlignment titleHorizontalAlignment;
  final double collapsedHeight;
  final double expandedHeight;
  final EdgeInsets? windowInsets;
  final M3ETopAppBarColors? colors;
  final M3ETopAppBarScrollBehavior scrollBehavior;
  final bool snap;
  final TextStyle titleStyle;
  final TextStyle subtitleStyle;
  final double titleBottomPadding;

  @override
  State<_TwoRowsTopAppBar> createState() => _TwoRowsTopAppBarState();
}

class _TwoRowsTopAppBarState extends State<_TwoRowsTopAppBar>
    with SingleTickerProviderStateMixin {
  ScrollableState? _scrollable;
  ScrollPosition? _position;

  /// Springs an `enterAlways` bar's floating offset open or closed.
  late final AnimationController _floatingSnap = AnimationController.unbounded(
    vsync: this,
  )..addListener(_applyFloatingSnap);

  // Compose settles the bar after the user's drag or fling only (from
  // onPostFling): not after a scroll the app makes or a wheel's tick, and
  // not under a finger. A scroll that starts while a pointer is down on the
  // scroll view is the user's; a finger that catches the bar's snap (or a
  // fling) pauses the settle until it lifts.
  final Set<int> _pointers = <int>{};
  bool _userScrolling = false;
  bool _snapping = false;
  bool _settlePending = false;
  bool _settleScheduled = false;

  @override
  void initState() {
    super.initState();
    GestureBinding.instance.pointerRouter.addGlobalRoute(_handlePointer);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scrollable = Scrollable.maybeOf(context);
    final position = _scrollable?.position;
    if (position != _position) {
      _position?.isScrollingNotifier.removeListener(_handleIsScrolling);
      _position = position;
      _position?.isScrollingNotifier.addListener(_handleIsScrolling);
    }
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_handlePointer);
    _position?.isScrollingNotifier.removeListener(_handleIsScrolling);
    _floatingSnap.dispose();
    super.dispose();
  }

  /// Keeps [_pointers]: the pointers down on the scroll view.
  void _handlePointer(PointerEvent event) {
    switch (event) {
      case PointerDownEvent() || PointerPanZoomStartEvent():
        if (_isOnScrollView(event.position)) _pointers.add(event.pointer);
      case PointerUpEvent() || PointerCancelEvent() || PointerPanZoomEndEvent():
        if (_pointers.remove(event.pointer) && _pointers.isEmpty) {
          _scheduleSettle();
        }
      default:
    }
  }

  bool _isOnScrollView(Offset globalPosition) {
    final box = _scrollable?.context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return false;
    return (Offset.zero & box.size).contains(box.globalToLocal(globalPosition));
  }

  _RenderSliverTopAppBar? get _sliver {
    final renderObject = context.findRenderObject();
    if (renderObject is! _RenderSliverTopAppBar ||
        !renderObject.attached ||
        renderObject.geometry == null) {
      return null;
    }
    return renderObject;
  }

  void _handleIsScrolling() {
    final position = _position;
    if (position == null) return;
    // As Flutter's floating SliverAppBar: the direction a scroll started in,
    // and the one it ended in, which a scroll with no frame in between
    // (a jump, or a quick drag) leaves to the next layout.
    _sliver?.updateScrollStartDirection(position.userScrollDirection);
    if (position.isScrollingNotifier.value) {
      _floatingSnap.stop();
      _userScrolling = _pointers.isNotEmpty;
    } else {
      // The user's scroll ended (its drag, or its fling), or a finger
      // caught the bar's snap: settle once no finger is down.
      if (_userScrolling || _snapping) _settlePending = true;
      _userScrolling = false;
      _snapping = false;
      _scheduleSettle();
    }
  }

  void _scheduleSettle() {
    if (!_settlePending || _settleScheduled) return;
    _settleScheduled = true;
    // After the next layout, which places the bar at the scroll's last
    // offset, and out of the scroll position's own activity change.
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        _settleScheduled = false;
        _settle();
      }, debugLabel: 'settleAppBar')
      ..ensureVisualUpdate();
  }

  /// Compose's `settleAppBar`: when the user's scroll leaves the bar part
  /// way collapsed, it springs open when less than half collapsed, else
  /// closed. Compose's fling decay before it is the scroll view's own fling
  /// here.
  void _settle() {
    if (!mounted) return;
    final position = _position;
    final sliver = _sliver;
    if (!widget.snap) _settlePending = false;
    if (!_settlePending ||
        _pointers.isNotEmpty ||
        position == null ||
        sliver == null ||
        position.isScrollingNotifier.value) {
      return;
    }
    _settlePending = false;
    final behavior = widget.scrollBehavior;
    final range = sliver.collapseRange;
    if (behavior == M3ETopAppBarScrollBehavior.pinned || range <= 0) return;
    final collapsed = sliver.collapsedOffset;
    final fraction = collapsed / range;
    if (fraction < 0.01 || fraction >= 1) return;
    final expand = fraction < 0.5;
    final jump = m3eReducedMotionOf(context);
    if (behavior == M3ETopAppBarScrollBehavior.exitUntilCollapsed) {
      // The bar collapses with the scroll offset: snap the scroll position.
      _snapScrollPosition(
        position,
        expand
            ? position.pixels - collapsed
            : position.pixels + range - collapsed,
        jump,
      );
      return;
    }
    // enterAlways: the bar floats over the content, except at its start,
    // where it can only be as collapsed as the content is scrolled.
    final scrollOffset = sliver.lastScrollOffset;
    final floating = sliver.floatingShrinkOffset;
    if (expand) {
      if (floating >= scrollOffset) {
        _snapScrollPosition(position, position.pixels - collapsed, jump);
      } else {
        _snapFloating(sliver, 0, jump);
      }
    } else if (scrollOffset >= range) {
      _snapFloating(sliver, range, jump);
    } else {
      _snapScrollPosition(position, position.pixels + range - floating, jump);
    }
  }

  void _snapScrollPosition(ScrollPosition position, double target, bool jump) {
    // Content that scrolls less than the bar collapses cannot take it
    // closed: leave the bar where the content's end puts it, as Flutter's
    // SliverAppBar does, rather than start a snap that stops part way.
    final tolerance = position.physics.toleranceFor(position).distance;
    if (target > position.maxScrollExtent + tolerance) return;
    final to = clampDouble(
      target,
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    final distance = (to - position.pixels).abs();
    if (distance < precisionErrorTolerance) return;
    if (jump) {
      position.jumpTo(to);
      return;
    }
    final curve = _SpringCurve.forDistance(
      M3EMotionScheme.of(context).defaultEffects,
      distance,
    );
    unawaited(position.animateTo(to, duration: curve.duration, curve: curve));
    _snapping = position.isScrollingNotifier.value;
  }

  void _snapFloating(_RenderSliverTopAppBar sliver, double target, bool jump) {
    if (jump) {
      sliver.floatingShrinkOffset = target;
      return;
    }
    _floatingSnap.value = sliver.floatingShrinkOffset;
    _springTo(
      _floatingSnap,
      target,
      M3EMotionScheme.of(context).defaultEffects,
    );
  }

  void _applyFloatingSnap() {
    _sliver?.floatingShrinkOffset = _floatingSnap.value;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _SliverTopAppBar(
      scrollBehavior: widget.scrollBehavior,
      child: _TopAppBarContent(
        title: widget.title,
        subtitle: widget.subtitle,
        navigationIcon: widget.navigationIcon,
        actions: widget.actions,
        titleHorizontalAlignment: widget.titleHorizontalAlignment,
        colors:
            widget.colors ??
            M3ETopAppBarDefaults.topAppBarColors(theme.colorScheme),
        windowInsets: widget.windowInsets,
        // AppBarSmallTokens.TitleFont and SubtitleFont, for the top row.
        smallTitleStyle: theme.textTheme.titleLarge ?? const TextStyle(),
        smallSubtitleStyle: theme.textTheme.labelMedium ?? const TextStyle(),
        topRowHeight: widget.collapsedHeight,
        expandedHeight: widget.expandedHeight,
        titleStyle: widget.titleStyle,
        subtitleStyle: widget.subtitleStyle,
        titleBottomPadding: widget.titleBottomPadding,
      ),
    );
  }
}

/// A spring's path from rest to its target, as a [Curve] over [duration]:
/// what Compose's `AnimationState.animateTo(target, spring)` from rest
/// traces, for a scroll position's [ScrollPosition.animateTo]. It ends
/// within Compose's visibility threshold of the target, in pixels.
class _SpringCurve extends Curve {
  const _SpringCurve._(this._simulation, this._seconds);

  factory _SpringCurve.forDistance(SpringDescription spring, double distance) {
    final threshold = _visibilityThreshold / distance;
    final omega = math.sqrt(spring.stiffness / spring.mass);
    final simulation = SpringSimulation(
      spring,
      0,
      1,
      0,
      tolerance: Tolerance(distance: threshold, velocity: threshold * omega),
    );
    var seconds = 0.0;
    while (!simulation.isDone(seconds) && seconds < 10) {
      seconds += 0.001;
    }
    return _SpringCurve._(simulation, math.max(seconds, 0.001));
  }

  final SpringSimulation _simulation;
  final double _seconds;

  Duration get duration => Duration(
    microseconds: (_seconds * Duration.microsecondsPerSecond).round(),
  );

  @override
  double transformInternal(double t) => _simulation.x(t * _seconds);
}

// ---------------------------------------------------------------------------
// The bars' content
// ---------------------------------------------------------------------------

/// The slots of [_TopAppBarLayout] as a top app bar's widgets, with their
/// content colors and text styles: Compose's `TopAppBarLayout` content.
class _TopAppBarContent extends StatelessWidget {
  const _TopAppBarContent({
    required this.title,
    required this.subtitle,
    required this.navigationIcon,
    required this.actions,
    required this.titleHorizontalAlignment,
    required this.colors,
    required this.windowInsets,
    required this.smallTitleStyle,
    required this.smallSubtitleStyle,
    required this.topRowHeight,
    this.expandedHeight,
    this.titleStyle,
    this.subtitleStyle,
    this.titleBottomPadding = 0,
    this.colorProgress,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? navigationIcon;
  final List<Widget> actions;
  final CrossAxisAlignment titleHorizontalAlignment;
  final M3ETopAppBarColors colors;
  final EdgeInsets? windowInsets;
  final TextStyle smallTitleStyle;
  final TextStyle smallSubtitleStyle;
  final double topRowHeight;

  /// Null for a single-row bar.
  final double? expandedHeight;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final double titleBottomPadding;

  /// A single-row bar's progress to its scrolled color.
  final Animation<double>? colorProgress;

  @override
  Widget build(BuildContext context) {
    final twoRows = expandedHeight != null;
    final textDirection = Directionality.of(context);

    // Compose's ProvideContentColorTextStyle: the text style, and the color
    // as the content color of text and icons.
    Widget styled(Widget child, TextStyle style, Color color) =>
        IconTheme.merge(
          data: IconThemeData(color: color),
          child: DefaultTextStyle.merge(
            style: style.copyWith(color: color),
            child: child,
          ),
        );

    Widget layout = _TopAppBarLayout(
      navigationIcon: Padding(
        padding: const EdgeInsetsDirectional.only(start: _horizontalPadding),
        child: _ContentColor(
          color: colors.navigationIconContentColor,
          child: navigationIcon ?? const SizedBox.shrink(),
        ),
      ),
      actions: Padding(
        padding: const EdgeInsetsDirectional.only(end: _horizontalPadding),
        child: _ContentColor(
          color: colors.actionIconContentColor,
          child: _ActionsRow(children: actions),
        ),
      ),
      smallTitle: styled(title, smallTitleStyle, colors.titleContentColor),
      smallSubtitle: subtitle == null
          ? null
          : styled(subtitle!, smallSubtitleStyle, colors.subtitleContentColor),
      title: twoRows
          ? styled(title, titleStyle!, colors.titleContentColor)
          : null,
      subtitle: twoRows && subtitle != null
          ? styled(subtitle!, subtitleStyle!, colors.subtitleContentColor)
          : null,
      insets: windowInsets ?? M3ETopAppBarDefaults.windowInsets(context),
      textDirection: textDirection,
      topRowHeight: topRowHeight,
      expandedHeight: expandedHeight,
      titleHorizontalAlignment: titleHorizontalAlignment,
      titleBottomPadding: titleBottomPadding,
      containerColor: colors.containerColor,
      scrolledContainerColor: colors.scrolledContainerColor,
      colorProgress: colorProgress,
    );
    // Compose's `semantics { isTraversalGroup = true }` on the bar. A
    // container above the layout, not the layout itself, so that the
    // layout's own relayout moves its children's semantics with them.
    layout = Semantics(
      container: true,
      explicitChildNodes: true,
      child: layout,
    );
    if (windowInsets == null) {
      layout = MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeLeft: true,
        removeRight: true,
        child: layout,
      );
    }
    return layout;
  }
}

/// Compose's `LocalContentColor` for a navigation icon or the actions: the
/// color of icons, text and standard icon buttons, whose disabled color and
/// ripple it also gives (`IconButtonDefaults.iconButtonColors()` and
/// `ripple()`); a toggled icon button is primary, as Compose's
/// `IconToggleButton`. The [Material] keeps their ink above the bar's color.
class _ContentColor extends StatelessWidget {
  const _ContentColor({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final ambient = IconButtonTheme.of(context).style ?? const ButtonStyle();
    return Material(
      type: MaterialType.transparency,
      child: IconButtonTheme(
        data: IconButtonThemeData(
          style: ambient.copyWith(
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return color.withValues(alpha: _disabledContentOpacity);
              }
              if (states.contains(WidgetState.selected)) return primary;
              return color;
            }),
            overlayColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.pressed)) {
                return color.withValues(alpha: _pressedStateLayerOpacity);
              }
              if (states.contains(WidgetState.focused)) {
                return color.withValues(alpha: _focusedStateLayerOpacity);
              }
              if (states.contains(WidgetState.hovered)) {
                return color.withValues(alpha: _hoveredStateLayerOpacity);
              }
              return null;
            }),
          ),
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: color),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: color),
            child: child,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The actions' row
// ---------------------------------------------------------------------------

/// The `Row(horizontalArrangement = End, verticalAlignment =
/// CenterVertically)` Compose puts the actions in: each child may take the
/// width the ones before it left, so an `M3EAppBarRow` among them knows how
/// much room it has. Flutter's [Row] would give it an unbounded width.
class _ActionsRow extends MultiChildRenderObjectWidget {
  const _ActionsRow({required super.children});

  @override
  _RenderActionsRow createRenderObject(BuildContext context) =>
      _RenderActionsRow(Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderActionsRow renderObject,
  ) {
    renderObject.textDirection = Directionality.of(context);
  }
}

class _ActionsRowParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderActionsRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ActionsRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ActionsRowParentData> {
  _RenderActionsRow(this._textDirection);

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ActionsRowParentData) {
      child.parentData = _ActionsRowParentData();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    var width = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      width += child.getMinIntrinsicWidth(height);
    }
    return width;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    var width = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      width += child.getMaxIntrinsicWidth(height);
    }
    return width;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    var height = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      height = math.max(height, child.getMinIntrinsicHeight(double.infinity));
    }
    return height;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    var height = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      height = math.max(height, child.getMaxIntrinsicHeight(double.infinity));
    }
    return height;
  }

  Size _measure(BoxConstraints constraints, ChildLayouter layoutChild) {
    var remaining = constraints.maxWidth;
    var width = 0.0;
    var height = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final size = layoutChild(
        child,
        BoxConstraints(maxWidth: remaining, maxHeight: constraints.maxHeight),
      );
      width += size.width;
      height = math.max(height, size.height);
      remaining = math.max(0, remaining - size.width);
    }
    return constraints.constrain(Size(width, height));
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _measure(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  void performLayout() {
    size = _measure(constraints, ChildLayoutHelper.layoutChild);
    var x = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final childSize = child.size;
      (child.parentData! as _ActionsRowParentData).offset = Offset(
        _textDirection == TextDirection.ltr
            ? x
            : size.width - x - childSize.width,
        (size.height - childSize.height) / 2,
      );
      x += childSize.width;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

// ---------------------------------------------------------------------------
// TopAppBarLayout
// ---------------------------------------------------------------------------

enum _TopAppBarSlot {
  navigationIcon,
  actions,
  smallTitle,
  smallSubtitle,
  title,
  subtitle,
}

/// Compose's `TopAppBarLayout`, once for a single-row bar and twice (the
/// top row and, under it, the title row) for a two-row bar.
class _TopAppBarLayout
    extends SlottedMultiChildRenderObjectWidget<_TopAppBarSlot, RenderBox> {
  const _TopAppBarLayout({
    required this.navigationIcon,
    required this.actions,
    required this.smallTitle,
    required this.smallSubtitle,
    required this.title,
    required this.subtitle,
    required this.insets,
    required this.textDirection,
    required this.topRowHeight,
    required this.expandedHeight,
    required this.titleHorizontalAlignment,
    required this.titleBottomPadding,
    required this.containerColor,
    required this.scrolledContainerColor,
    required this.colorProgress,
  });

  final Widget navigationIcon;
  final Widget actions;
  final Widget smallTitle;
  final Widget? smallSubtitle;
  final Widget? title;
  final Widget? subtitle;
  final EdgeInsets insets;
  final TextDirection textDirection;
  final double topRowHeight;
  final double? expandedHeight;
  final CrossAxisAlignment titleHorizontalAlignment;
  final double titleBottomPadding;
  final Color containerColor;
  final Color scrolledContainerColor;
  final Animation<double>? colorProgress;

  @override
  Iterable<_TopAppBarSlot> get slots => _TopAppBarSlot.values;

  @override
  Widget? childForSlot(_TopAppBarSlot slot) => switch (slot) {
    _TopAppBarSlot.navigationIcon => navigationIcon,
    _TopAppBarSlot.actions => actions,
    _TopAppBarSlot.smallTitle => smallTitle,
    _TopAppBarSlot.smallSubtitle => smallSubtitle,
    _TopAppBarSlot.title => title,
    _TopAppBarSlot.subtitle => subtitle,
  };

  @override
  _RenderTopAppBar createRenderObject(BuildContext context) => _RenderTopAppBar(
    insets: insets,
    textDirection: textDirection,
    topRowHeight: topRowHeight,
    expandedHeight: expandedHeight,
    titleHorizontalAlignment: titleHorizontalAlignment,
    titleBottomPadding: titleBottomPadding,
    containerColor: containerColor,
    scrolledContainerColor: scrolledContainerColor,
    colorProgress: colorProgress,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderTopAppBar renderObject) {
    renderObject
      ..insets = insets
      ..textDirection = textDirection
      ..topRowHeight = topRowHeight
      ..expandedHeight = expandedHeight
      ..titleHorizontalAlignment = titleHorizontalAlignment
      ..titleBottomPadding = titleBottomPadding
      ..containerColor = containerColor
      ..scrolledContainerColor = scrolledContainerColor
      ..colorProgress = colorProgress;
  }
}

/// A title column's measure: its size with its 4dp side paddings, where
/// its title and subtitle sit in it, and its last baseline.
typedef _TitleMeasure = ({
  Size size,
  Offset titleOffset,
  Offset subtitleOffset,
  double lastBaseline,
});

/// Compose's `LastBaseline` of [box], from its top: the lowest last-line
/// baseline of the text in it (Compose merges the line by max), or null when
/// it has no text, as a composable without one.
double? _lastBaselineIn(RenderBox box) {
  double? lowest;
  void visit(RenderObject node) {
    if (node is RenderParagraph) {
      final baseline = node.hasSize ? _lastLineBaseline(node) : null;
      if (baseline != null) {
        final y = MatrixUtils.transformPoint(
          node.getTransformTo(box),
          Offset(0, baseline),
        ).dy;
        lowest = math.max(lowest ?? y, y);
      }
      // Its inline widgets sit on its lines.
      return;
    }
    node.visitChildren(visit);
  }

  visit(box);
  return lowest;
}

/// What [_lastLineBaseline] measured each paragraph for, and the baseline.
final Expando<(Object, double?)> _lastLineBaselines = Expando(
  'lastLineBaseline',
);

/// The alphabetic baseline of [paragraph]'s last line, from its top: its
/// first baseline, plus the distance to its last line in the line metrics
/// of its own text as it laid it out (Flutter reports a paragraph's first
/// baseline only).
double? _lastLineBaseline(RenderParagraph paragraph) {
  final constraints = paragraph.constraints;
  final key = (
    paragraph.text,
    constraints,
    paragraph.size,
    paragraph.textScaler,
    paragraph.maxLines,
    paragraph.overflow,
    paragraph.softWrap,
    paragraph.strutStyle,
    paragraph.textHeightBehavior,
    paragraph.textWidthBasis,
    paragraph.textDirection,
    paragraph.locale,
  );
  final cached = _lastLineBaselines[paragraph];
  if (cached != null && cached.$1 == key) return cached.$2;

  final ellipsis = paragraph.overflow == TextOverflow.ellipsis;
  final painter = TextPainter(
    text: paragraph.text,
    textAlign: paragraph.textAlign,
    textDirection: paragraph.textDirection,
    textScaler: paragraph.textScaler,
    maxLines: paragraph.maxLines,
    ellipsis: ellipsis ? '\u2026' : null,
    locale: paragraph.locale,
    strutStyle: paragraph.strutStyle,
    textWidthBasis: paragraph.textWidthBasis,
    textHeightBehavior: paragraph.textHeightBehavior,
    hyphens: paragraph.hyphens,
  );
  // Inline widgets at their laid-out sizes. A widget's own baseline is for
  // its parent to ask: one aligned on the baseline sits on it by its
  // bottom.
  final placeholders = <PlaceholderSpan>[];
  paragraph.text.visitChildren((span) {
    if (span is PlaceholderSpan) placeholders.add(span);
    return true;
  });
  if (placeholders.isNotEmpty) {
    final sizes = <Size>[];
    paragraph.visitChildren(
      (child) => sizes.add(
        child is RenderBox && child.hasSize ? child.size : Size.zero,
      ),
    );
    painter.setPlaceholderDimensions([
      for (final (index, span) in placeholders.indexed)
        PlaceholderDimensions(
          size: index < sizes.length ? sizes[index] : Size.zero,
          alignment: span.alignment,
          baseline: span.baseline,
          baselineOffset: index < sizes.length ? sizes[index].height : 0,
        ),
    ]);
  }
  painter.layout(
    minWidth: constraints.minWidth,
    maxWidth: paragraph.softWrap || ellipsis
        ? constraints.maxWidth
        : double.infinity,
  );
  // The paragraph's own (first) baseline, as it reports it, and the lines
  // below it.
  final lines = painter.computeLineMetrics();
  final baseline = lines.isEmpty
      ? null
      : painter.computeDistanceToActualBaseline(TextBaseline.alphabetic) +
            lines.last.baseline -
            lines.first.baseline;
  painter.dispose();
  _lastLineBaselines[paragraph] = (key, baseline);
  return baseline;
}

class _RenderTopAppBar extends RenderBox
    with SlottedContainerRenderObjectMixin<_TopAppBarSlot, RenderBox> {
  _RenderTopAppBar({
    required this._insets,
    required this._textDirection,
    required this._topRowHeight,
    required this._expandedHeight,
    required this._titleHorizontalAlignment,
    required this._titleBottomPadding,
    required this._containerColor,
    required this._scrolledContainerColor,
    required this._colorProgress,
  });

  EdgeInsets get insets => _insets;
  EdgeInsets _insets;
  set insets(EdgeInsets value) {
    if (_insets == value) return;
    _insets = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  /// A single-row bar's height, or a two-row bar's collapsed height.
  double get topRowHeight => _topRowHeight;
  double _topRowHeight;
  set topRowHeight(double value) {
    if (_topRowHeight == value) return;
    _topRowHeight = value;
    markNeedsLayout();
  }

  /// A two-row bar's expanded height; null for a single-row bar.
  double? get expandedHeight => _expandedHeight;
  double? _expandedHeight;
  set expandedHeight(double? value) {
    if (_expandedHeight == value) return;
    final wasTwoRows = _twoRows;
    _expandedHeight = value;
    if (wasTwoRows != _twoRows) markNeedsCompositingBitsUpdate();
    markNeedsLayout();
  }

  CrossAxisAlignment get titleHorizontalAlignment => _titleHorizontalAlignment;
  CrossAxisAlignment _titleHorizontalAlignment;
  set titleHorizontalAlignment(CrossAxisAlignment value) {
    assert(_isHorizontalAlignment(value));
    if (_titleHorizontalAlignment == value) return;
    _titleHorizontalAlignment = value;
    markNeedsLayout();
  }

  double get titleBottomPadding => _titleBottomPadding;
  double _titleBottomPadding;
  set titleBottomPadding(double value) {
    if (_titleBottomPadding == value) return;
    _titleBottomPadding = value;
    markNeedsLayout();
  }

  Color get containerColor => _containerColor;
  Color _containerColor;
  set containerColor(Color value) {
    if (_containerColor == value) return;
    _containerColor = value;
    markNeedsPaint();
  }

  Color get scrolledContainerColor => _scrolledContainerColor;
  Color _scrolledContainerColor;
  set scrolledContainerColor(Color value) {
    if (_scrolledContainerColor == value) return;
    _scrolledContainerColor = value;
    markNeedsPaint();
  }

  Animation<double>? get colorProgress => _colorProgress;
  Animation<double>? _colorProgress;
  set colorProgress(Animation<double>? value) {
    if (_colorProgress == value) return;
    if (attached) _colorProgress?.removeListener(markNeedsPaint);
    _colorProgress = value;
    if (attached) _colorProgress?.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  bool get _twoRows => _expandedHeight != null;

  RenderBox? get _navigationIcon => childForSlot(_TopAppBarSlot.navigationIcon);
  RenderBox? get _actions => childForSlot(_TopAppBarSlot.actions);
  RenderBox? get _smallTitle => childForSlot(_TopAppBarSlot.smallTitle);
  RenderBox? get _smallSubtitle => childForSlot(_TopAppBarSlot.smallSubtitle);
  RenderBox? get _title => childForSlot(_TopAppBarSlot.title);
  RenderBox? get _subtitle => childForSlot(_TopAppBarSlot.subtitle);

  /// The bar's height with its top row only (a two-row bar collapsed).
  double get naturalMinExtent => _naturalMinExtent;
  double _naturalMinExtent = 0;

  /// The bar's height with its title row at full height (a two-row bar
  /// expanded).
  double get naturalMaxExtent => _naturalMaxExtent;
  double _naturalMaxExtent = 0;

  /// Compose's `collapsedFraction`: how far a two-row bar's title row has
  /// shrunk, from 0 to 1.
  double get collapsedFraction => _collapsedFraction;
  double _collapsedFraction = 0;

  Rect _topRow = Rect.zero;
  Rect _bottomRow = Rect.zero;
  bool _hideTopTitleSemantics = false;

  bool get _hideBottomTitleSemantics => !_hideTopTitleSemantics;

  final LayerHandle<ClipRectLayer> _topClip = LayerHandle<ClipRectLayer>();
  final LayerHandle<ClipRectLayer> _bottomClip = LayerHandle<ClipRectLayer>();
  final LayerHandle<OpacityLayer> _topOpacity = LayerHandle<OpacityLayer>();
  final LayerHandle<OpacityLayer> _bottomOpacity = LayerHandle<OpacityLayer>();

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _colorProgress?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _colorProgress?.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void dispose() {
    _topClip.layer = null;
    _bottomClip.layer = null;
    _topOpacity.layer = null;
    _bottomOpacity.layer = null;
    super.dispose();
  }

  // The titles of a two-row bar fade in opacity layers.
  @override
  bool get alwaysNeedsCompositing => _twoRows;

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    void visit(RenderBox? child) {
      if (child != null) visitor(child);
    }

    visit(_navigationIcon);
    if (!_hideTopTitleSemantics) {
      visit(_smallTitle);
      visit(_smallSubtitle);
    }
    visit(_actions);
    if (_twoRows && !_hideBottomTitleSemantics) {
      visit(_title);
      visit(_subtitle);
    }
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      child == _title || child == _subtitle ? _bottomRow : _topRow;

  double _sumIntrinsicWidths(double height, bool max) {
    var width = 0.0;
    for (final child in children) {
      width += max
          ? child.getMaxIntrinsicWidth(height)
          : child.getMinIntrinsicWidth(height);
    }
    return width + 2 * _horizontalPadding;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _sumIntrinsicWidths(height, false);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _sumIntrinsicWidths(height, true);

  double _intrinsicHeight(double width) {
    double columnHeight(RenderBox? title, RenderBox? subtitle) =>
        (title?.getMaxIntrinsicHeight(width) ?? 0) +
        (subtitle?.getMaxIntrinsicHeight(width) ?? 0);
    var top = math.max(
      _topRowHeight,
      columnHeight(_smallTitle, _smallSubtitle),
    );
    for (final child in [_navigationIcon, _actions]) {
      if (child != null) {
        top = math.max(top, child.getMaxIntrinsicHeight(double.infinity));
      }
    }
    final bottom = _twoRows
        ? math.max(
            _expandedHeight! - _topRowHeight,
            columnHeight(_title, _subtitle),
          )
        : 0.0;
    return _insets.top + top + bottom;
  }

  @override
  double computeMinIntrinsicHeight(double width) => _intrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _intrinsicHeight(width);

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    assert(
      debugCannotComputeDryLayout(
        reason: 'A top app bar lays out its titles to find their baselines.',
      ),
    );
    return Size.zero;
  }

  /// Where a child of [width] sits in [space], from the start, as
  /// [_titleHorizontalAlignment] aligns it in reading direction.
  double _alignWithin(double width, double space) {
    final free = space - width;
    final ltr = _textDirection == TextDirection.ltr;
    return switch (_titleHorizontalAlignment) {
      CrossAxisAlignment.center => free / 2,
      CrossAxisAlignment.end => ltr ? free : 0,
      _ => ltr ? 0 : free,
    };
  }

  /// Lays out a title and its subtitle in Compose's title Column (a Box
  /// without a subtitle): 4dp of padding at each side, the two aligned by
  /// [_titleHorizontalAlignment]. With [measureBaseline], the last baseline
  /// is the lower of the two's (Compose's `LastBaseline` merges by max), and
  /// 0 when neither has text, as Compose takes an unspecified one.
  _TitleMeasure _measureTitle(
    RenderBox? title,
    RenderBox? subtitle,
    double maxWidth, {
    bool measureBaseline = false,
  }) {
    final inner = BoxConstraints(
      maxWidth: math.max(0, maxWidth - 2 * _horizontalPadding),
    );
    title?.layout(inner, parentUsesSize: true);
    subtitle?.layout(inner, parentUsesSize: true);
    final titleSize = title?.size ?? Size.zero;
    final subtitleSize = subtitle?.size ?? Size.zero;
    final columnWidth = math.max(titleSize.width, subtitleSize.width);

    double? lastBaselineOf(RenderBox? child, double top) {
      if (child == null || !measureBaseline) return null;
      final baseline = _lastBaselineIn(child);
      return baseline == null ? null : top + baseline;
    }

    final baselines = [
      lastBaselineOf(title, 0),
      lastBaselineOf(subtitle, titleSize.height),
    ].whereType<double>();
    return (
      size: Size(
        math.min(columnWidth + 2 * _horizontalPadding, math.max(0, maxWidth)),
        titleSize.height + subtitleSize.height,
      ),
      titleOffset: Offset(
        _horizontalPadding + _alignWithin(titleSize.width, columnWidth),
        0,
      ),
      subtitleOffset: Offset(
        _horizontalPadding + _alignWithin(subtitleSize.width, columnWidth),
        titleSize.height,
      ),
      lastBaseline: baselines.isEmpty ? 0 : baselines.reduce(math.max),
    );
  }

  /// Compose's title x: aligned on the whole row (left to right, as Compose
  /// aligns before `placeRelative`), then moved clear of [start] and [end].
  double _titleX(double width, double rowWidth, double start, double end) {
    var x = switch (_titleHorizontalAlignment) {
      CrossAxisAlignment.center => (rowWidth - width) / 2,
      CrossAxisAlignment.end => rowWidth - width,
      _ => 0.0,
    };
    if (x < start) {
      x = start;
    } else if (x + width > rowWidth - end) {
      x = rowWidth - end - width;
    }
    return x;
  }

  /// `placeRelative`: [x] from the start, mirrored right to left.
  double _physicalX(double x, double width, double rowWidth) =>
      _insets.left +
      (_textDirection == TextDirection.ltr ? x : rowWidth - x - width);

  void _place(RenderBox? child, Offset offset) {
    if (child != null) (child.parentData! as BoxParentData).offset = offset;
  }

  void _placeTitle(
    _TitleMeasure measure,
    RenderBox? title,
    RenderBox? subtitle,
    Offset origin,
  ) {
    _place(title, origin + measure.titleOffset);
    _place(subtitle, origin + measure.subtitleOffset);
  }

  Offset _offsetOf(RenderBox child) =>
      (child.parentData! as BoxParentData).offset;

  @override
  void performLayout() {
    final constraints = this.constraints;
    assert(constraints.hasBoundedWidth, 'A top app bar needs a bounded width');
    final width = constraints.maxWidth;
    final rowWidth = math.max(0.0, width - _insets.left - _insets.right);
    final loose = BoxConstraints(maxWidth: rowWidth);

    final navigationIcon = _navigationIcon!;
    final actions = _actions!;
    navigationIcon.layout(loose, parentUsesSize: true);
    actions.layout(loose, parentUsesSize: true);
    final navigationWidth = navigationIcon.size.width;
    final actionsWidth = actions.size.width;
    final titleStart = math.max(_titleInset, navigationWidth);
    final small = _measureTitle(
      _smallTitle,
      _smallSubtitle,
      math.max(0, rowWidth - titleStart - actionsWidth),
    );
    final topRowHeight = math.max(_topRowHeight, small.size.height);
    _naturalMinExtent = _insets.top + topRowHeight;

    _TitleMeasure? large;
    var titleRowHeight = 0.0;
    if (_twoRows) {
      // The title row has an empty navigation icon and empty actions: their
      // 4dp paddings.
      large = _measureTitle(
        _title,
        _subtitle,
        math.max(
          0,
          rowWidth -
              math.max(_titleInset, _horizontalPadding) -
              _horizontalPadding,
        ),
        measureBaseline: true,
      );
      titleRowHeight = math.max(
        _expandedHeight! - _topRowHeight,
        large.size.height,
      );
    }
    _naturalMaxExtent = _naturalMinExtent + titleRowHeight;

    final double height;
    if (_twoRows) {
      height = constraints.hasBoundedHeight
          ? constraints.maxHeight
          : _naturalMaxExtent;
    } else {
      height = constraints.constrainHeight(_naturalMinExtent);
    }
    size = Size(constraints.constrainWidth(width), height);

    // The top row, under the top inset. A bar given less height than its
    // title needs (a Scaffold caps its app bar at its preferred height)
    // keeps the row it has: the icons centred on it, the title from its top,
    // and the rest clipped at the bar's bottom.
    final top = _insets.top;
    final shownTopRow = clampDouble(height - top, 0, topRowHeight);
    _topRow = Rect.fromLTWH(_insets.left, top, rowWidth, shownTopRow);
    _place(
      navigationIcon,
      Offset(
        _physicalX(0, navigationWidth, rowWidth),
        top + (shownTopRow - navigationIcon.size.height) / 2,
      ),
    );
    _place(
      actions,
      Offset(
        _physicalX(rowWidth - actionsWidth, actionsWidth, rowWidth),
        top + (shownTopRow - actions.size.height) / 2,
      ),
    );
    _placeTitle(
      small,
      _smallTitle,
      _smallSubtitle,
      Offset(
        _physicalX(
          _titleX(small.size.width, rowWidth, titleStart, actionsWidth),
          small.size.width,
          rowWidth,
        ),
        top + math.max(0, (shownTopRow - small.size.height) / 2),
      ),
    );

    if (large == null) {
      _collapsedFraction = 0;
      _bottomRow = Rect.zero;
    } else {
      // The title row shrinks from the bottom as the bar collapses: Compose's
      // scrolledOffset, its heightOffset.
      final rowHeight = math.max(0.0, height - _naturalMinExtent);
      _collapsedFraction = titleRowHeight == 0
          ? 0
          : clampDouble(1 - rowHeight / titleRowHeight, 0, 1);
      _bottomRow = Rect.fromLTWH(
        _insets.left,
        _naturalMinExtent,
        rowWidth,
        rowHeight,
      );
      final double y;
      if (_titleBottomPadding == 0) {
        y = rowHeight - large.size.height;
      } else {
        // The padding is from the title's last baseline to the row's bottom,
        // made smaller when the row has no room for it.
        final paddingFromBottom =
            _titleBottomPadding - (large.size.height - large.lastBaseline);
        final heightWithPadding = paddingFromBottom + large.size.height;
        final adjustedBottomPadding = heightWithPadding > titleRowHeight
            ? paddingFromBottom - (heightWithPadding - titleRowHeight)
            : paddingFromBottom;
        y = rowHeight - large.size.height - math.max(0, adjustedBottomPadding);
      }
      _placeTitle(
        large,
        _title,
        _subtitle,
        Offset(
          _physicalX(
            _titleX(
              large.size.width,
              rowWidth,
              math.max(_titleInset, _horizontalPadding),
              _horizontalPadding,
            ),
            large.size.width,
            rowWidth,
          ),
          _naturalMinExtent + y,
        ),
      );
    }

    // Only one row's title is read at a time: the top row's from half
    // collapsed on.
    final hideTop = _twoRows && _collapsedFraction < 0.5;
    if (hideTop != _hideTopTitleSemantics) {
      _hideTopTitleSemantics = hideTop;
      markNeedsSemanticsUpdate();
    }
  }

  Color get _backgroundColor {
    if (_twoRows) {
      return _lerpContainer(
        _containerColor,
        _scrolledContainerColor,
        _fastOutLinearInEasing.transform(_collapsedFraction),
      );
    }
    return _lerpContainer(
      _containerColor,
      _scrolledContainerColor,
      clampDouble(_colorProgress?.value ?? 0, 0, 1),
    );
  }

  /// The title alpha of the top row (TopTitleAlphaEasing of the collapsed
  /// fraction) and of the title row (1 minus it).
  double get _topTitleAlpha =>
      _twoRows ? _topTitleAlphaEasing.transform(_collapsedFraction) : 1;

  double get _bottomTitleAlpha => 1 - _collapsedFraction;

  void _paintTitles(
    PaintingContext context,
    Offset offset,
    LayerHandle<OpacityLayer> handle,
    double alpha,
    RenderBox? title,
    RenderBox? subtitle,
  ) {
    void paintBoth(PaintingContext context, Offset offset) {
      for (final child in [title, subtitle]) {
        if (child != null) context.paintChild(child, offset + _offsetOf(child));
      }
    }

    if (alpha <= 0) {
      handle.layer = null;
    } else if (alpha >= 1) {
      handle.layer = null;
      paintBoth(context, offset);
    } else {
      handle.layer = context.pushOpacity(
        offset,
        (alpha * 255).round(),
        paintBoth,
        oldLayer: handle.layer,
      );
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    context.canvas.drawRect(offset & size, Paint()..color = _backgroundColor);
    // Each row clips its content after the insets, as Compose's
    // `clipToBounds()`.
    _topClip.layer = context.pushClipRect(needsCompositing, offset, _topRow, (
      context,
      offset,
    ) {
      for (final child in [_navigationIcon, _actions]) {
        if (child != null) {
          context.paintChild(child, offset + _offsetOf(child));
        }
      }
      _paintTitles(
        context,
        offset,
        _topOpacity,
        _topTitleAlpha,
        _smallTitle,
        _smallSubtitle,
      );
    }, oldLayer: _topClip.layer);
    if (_twoRows && _bottomRow.height > 0) {
      _bottomClip.layer = context.pushClipRect(
        needsCompositing,
        offset,
        _bottomRow,
        (context, offset) => _paintTitles(
          context,
          offset,
          _bottomOpacity,
          _bottomTitleAlpha,
          _title,
          _subtitle,
        ),
        oldLayer: _bottomClip.layer,
      );
    } else {
      _bottomClip.layer = null;
      _bottomOpacity.layer = null;
    }
  }

  // Compose's empty `pointerInput` on the bar: touches do not reach what is
  // under it.
  @override
  bool hitTestSelf(Offset position) => true;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    bool hit(RenderBox? child, Rect clip) {
      if (child == null || !clip.contains(position)) return false;
      return result.addWithPaintOffset(
        offset: _offsetOf(child),
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
    }

    return hit(_subtitle, _bottomRow) ||
        hit(_title, _bottomRow) ||
        hit(_smallSubtitle, _topRow) ||
        hit(_smallTitle, _topRow) ||
        hit(_actions, _topRow) ||
        hit(_navigationIcon, _topRow);
  }
}

// ---------------------------------------------------------------------------
// The two-row bars' sliver
// ---------------------------------------------------------------------------

class _SliverTopAppBar extends SingleChildRenderObjectWidget {
  const _SliverTopAppBar({
    required this.scrollBehavior,
    required Widget super.child,
  });

  final M3ETopAppBarScrollBehavior scrollBehavior;

  @override
  _RenderSliverTopAppBar createRenderObject(BuildContext context) =>
      _RenderSliverTopAppBar(scrollBehavior: scrollBehavior);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSliverTopAppBar renderObject,
  ) {
    renderObject.scrollBehavior = scrollBehavior;
  }
}

/// A two-row bar's sliver: pinned at its collapsed height, it collapses with
/// the scroll offset (`exitUntilCollapsed`), floats back in on any scroll
/// down (`enterAlways`, after Flutter's floating pinned header), or stays
/// expanded (`pinned`). Its extents are the bar's own: the bar measures its
/// rows first, so a title taller than its row makes the row taller, as in
/// Compose.
class _RenderSliverTopAppBar extends RenderSliverPersistentHeader {
  _RenderSliverTopAppBar({required this._scrollBehavior});

  M3ETopAppBarScrollBehavior get scrollBehavior => _scrollBehavior;
  M3ETopAppBarScrollBehavior _scrollBehavior;
  set scrollBehavior(M3ETopAppBarScrollBehavior value) {
    if (_scrollBehavior == value) return;
    _scrollBehavior = value;
    _lastActualScrollOffset = null;
    _effectiveScrollOffset = null;
    markNeedsLayout();
  }

  double _minExtent = 0;
  double _maxExtent = 0;

  @override
  double get minExtent => _minExtent;

  @override
  double get maxExtent => _maxExtent;

  /// How far the bar can collapse: Compose's `-heightOffsetLimit`.
  double get collapseRange => _maxExtent - _minExtent;

  /// How far the bar has collapsed: Compose's `-heightOffset`.
  double get collapsedOffset =>
      clampDouble(lastShrinkOffset, 0, math.max(0, collapseRange));

  /// The scroll offset of the last layout.
  double get lastScrollOffset => _lastActualScrollOffset ?? 0;

  // The floating (enterAlways) state, after
  // RenderSliverFloatingPersistentHeader.
  double? _lastActualScrollOffset;
  double? _effectiveScrollOffset;
  ScrollDirection? _lastStartedScrollDirection;

  /// The scroll direction a scroll started in, which lets a floating bar
  /// expand on a pointer scroll down.
  // ignore: use_setters_to_change_properties
  void updateScrollStartDirection(ScrollDirection direction) {
    _lastStartedScrollDirection = direction;
  }

  /// An `enterAlways` bar's shrink offset, which its snap springs.
  double get floatingShrinkOffset => _effectiveScrollOffset ?? 0;
  set floatingShrinkOffset(double value) {
    if (_effectiveScrollOffset == value) return;
    _effectiveScrollOffset = value;
    markNeedsLayout();
  }

  /// The bar under the semantics container that wraps it.
  _RenderTopAppBar? get _bar {
    RenderObject? node = child;
    while (node != null) {
      if (node is _RenderTopAppBar) return node;
      node = node is RenderObjectWithChildMixin<RenderBox> ? node.child : null;
    }
    return null;
  }

  @override
  void performLayout() {
    final bar = _bar;
    if (bar != null) {
      // Measure the rows at their natural heights first.
      child!.layout(
        BoxConstraints.tightFor(width: constraints.crossAxisExtent),
        parentUsesSize: true,
      );
      _maxExtent = bar.naturalMaxExtent;
      _minExtent = _scrollBehavior == M3ETopAppBarScrollBehavior.pinned
          ? _maxExtent
          : bar.naturalMinExtent;
    } else {
      _minExtent = 0;
      _maxExtent = 0;
    }
    if (_scrollBehavior == M3ETopAppBarScrollBehavior.enterAlways) {
      _layoutFloating();
    } else {
      _layoutPinned();
    }
    _lastActualScrollOffset = constraints.scrollOffset;
  }

  /// RenderSliverPinnedPersistentHeader's layout.
  void _layoutPinned() {
    final constraints = this.constraints;
    final maxExtent = this.maxExtent;
    layoutChild(
      constraints.scrollOffset,
      maxExtent,
      overlapsContent: constraints.overlap > 0.0,
    );
    final effectiveRemainingPaintExtent = math.max(
      0.0,
      constraints.remainingPaintExtent - constraints.overlap,
    );
    final layoutExtent = clampDouble(
      maxExtent - constraints.scrollOffset,
      0.0,
      effectiveRemainingPaintExtent,
    );
    geometry = SliverGeometry(
      scrollExtent: maxExtent,
      paintOrigin: constraints.overlap,
      paintExtent: math.min(childExtent, effectiveRemainingPaintExtent),
      layoutExtent: layoutExtent,
      maxPaintExtent: maxExtent,
      maxScrollObstructionExtent: minExtent,
      cacheExtent: layoutExtent > 0.0
          ? -constraints.cacheOrigin + layoutExtent
          : layoutExtent,
      hasVisualOverflow: true,
    );
  }

  /// RenderSliverFloatingPinnedPersistentHeader's layout, with the floating
  /// offset kept within the collapse range: Flutter's lets it grow to the
  /// max extent, so a pinned bar would only start to expand after a scroll
  /// back down of its collapsed height, where Compose's `enterAlways` bar
  /// expands at once.
  void _layoutFloating() {
    final constraints = this.constraints;
    final maxExtent = this.maxExtent;
    final limit = math.min(
      constraints.scrollOffset,
      math.max(0.0, collapseRange),
    );
    final lastScrollOffset = _lastActualScrollOffset;
    final effective = _effectiveScrollOffset;
    if (lastScrollOffset != null && effective != null) {
      var delta = lastScrollOffset - constraints.scrollOffset;
      final allowFloatingExpansion =
          constraints.userScrollDirection == ScrollDirection.forward ||
          _lastStartedScrollDirection == ScrollDirection.forward;
      if (!allowFloatingExpansion && delta > 0.0) delta = 0.0;
      _effectiveScrollOffset = clampDouble(effective - delta, 0.0, limit);
    } else {
      _effectiveScrollOffset = limit;
    }
    final shrink = _effectiveScrollOffset!;
    layoutChild(
      shrink,
      maxExtent,
      overlapsContent: shrink < constraints.scrollOffset,
    );
    final minAllowedExtent = constraints.remainingPaintExtent > minExtent
        ? minExtent
        : constraints.remainingPaintExtent;
    final clampedPaintExtent = clampDouble(
      maxExtent - shrink,
      minAllowedExtent,
      constraints.remainingPaintExtent,
    );
    geometry = SliverGeometry(
      scrollExtent: maxExtent,
      paintOrigin: math.min(constraints.overlap, 0.0),
      paintExtent: clampedPaintExtent,
      layoutExtent: clampDouble(
        maxExtent - constraints.scrollOffset,
        0.0,
        clampedPaintExtent,
      ),
      maxPaintExtent: maxExtent,
      maxScrollObstructionExtent: minExtent,
      hasVisualOverflow: true,
    );
  }

  @override
  double childMainAxisPosition(RenderBox child) => 0.0;

  // A pinned header's: what is shown on screen in the bar does not scroll
  // the content.
  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    final localBounds = descendant != null
        ? MatrixUtils.transformRect(
            descendant.getTransformTo(this),
            rect ?? descendant.paintBounds,
          )
        : rect;
    final trimmed = localBounds?.intersect(
      switch (applyGrowthDirectionToAxisDirection(
        constraints.axisDirection,
        constraints.growthDirection,
      )) {
        AxisDirection.up => Rect.fromLTRB(
          -double.infinity,
          -double.infinity,
          double.infinity,
          childExtent,
        ),
        AxisDirection.left => Rect.fromLTRB(
          -double.infinity,
          -double.infinity,
          childExtent,
          double.infinity,
        ),
        AxisDirection.right => Rect.fromLTRB(
          0,
          -double.infinity,
          double.infinity,
          double.infinity,
        ),
        AxisDirection.down => Rect.fromLTRB(
          -double.infinity,
          0,
          double.infinity,
          double.infinity,
        ),
      },
    );
    super.showOnScreen(
      descendant: this,
      rect: trimmed,
      duration: duration,
      curve: curve,
    );
  }
}
