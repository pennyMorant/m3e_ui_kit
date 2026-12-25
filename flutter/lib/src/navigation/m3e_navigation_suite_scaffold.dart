/*
 * Copyright 2023 The Android Open Source Project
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
 * Modified for m3e_ui_kit: a Dart port of NavigationSuiteScaffold.kt from
 * androidx.compose.material3:material3-adaptive-navigation-suite 1.5.0
 * (NavigationSuiteScaffoldDefaults.navigationSuiteType, the layout of
 * NavigationSuiteScaffoldLayout and the insets its content consumes, and
 * the items NavigationSuite shows for each type), with androidx.window's
 * window size class breakpoints and androidx.compose.material3.adaptive's
 * tabletop posture, built on the kit's ports of the short navigation bar
 * and the wide navigation rail, and its floating bar in place of
 * Material's bars.
 */
import 'dart:math' as math;
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:material_ui/material_ui.dart';

import 'm3e_nav_bar.dart';
import 'm3e_nav_destination.dart';
import 'm3e_shell_nav_bar.dart';
import 'm3e_shell_nav_bar_style.dart';
import 'm3e_short_navigation_bar.dart';
import 'm3e_wide_navigation_rail.dart';
import 'm3e_wide_navigation_rail_item.dart';

/// Which navigation [M3ENavigationSuiteScaffold] shows: the types of
/// Compose's `NavigationSuiteType` that its `NavigationSuite` draws.
enum M3ENavigationSuiteType {
  /// A bar at the bottom, labels under the icons: Compose's
  /// `ShortNavigationBarCompact`, for a narrow window.
  shortNavigationBarCompact,

  /// A bar at the bottom, labels beside the icons: Compose's
  /// `ShortNavigationBarMedium`, for a wide but short window.
  shortNavigationBarMedium,

  /// A collapsed wide navigation rail at the start: Compose's
  /// `WideNavigationRailCollapsed`.
  wideNavigationRailCollapsed,

  /// An expanded wide navigation rail at the start: Compose's
  /// `WideNavigationRailExpanded`.
  wideNavigationRailExpanded,

  /// No navigation: Compose's `NavigationSuiteType.None`.
  none;

  /// Whether this is one of the bars.
  bool get isNavigationBar =>
      this == shortNavigationBarCompact || this == shortNavigationBarMedium;
}

/// The defaults of [M3ENavigationSuiteScaffold]: Compose's
/// `NavigationSuiteScaffoldDefaults`.
abstract final class M3ENavigationSuiteScaffoldDefaults {
  /// Window size class breakpoints (androidx.window's `WindowSizeClass`): a
  /// window narrower than this is compact.
  static const double compactWidthBreakpoint = 600;

  /// A window shorter than this is compact.
  static const double compactHeightBreakpoint = 480;

  /// Material's navigation for the window [context] is in, as Compose's
  /// `navigationSuiteType(currentWindowAdaptiveInfo())` chooses it: a bar
  /// with labels under the icons in a window under 600 wide; a bar with
  /// labels beside the icons in a wider window that is under 480 high, or
  /// on a foldable half open with its fold across (tabletop); the collapsed
  /// wide navigation rail otherwise.
  ///
  /// It depends on the window's size and display features
  /// ([MediaQuery.sizeOf], [MediaQuery.displayFeaturesOf]), so a widget that
  /// calls it rebuilds when they change.
  static M3ENavigationSuiteType navigationSuiteType(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    if (size.width < compactWidthBreakpoint) {
      return M3ENavigationSuiteType.shortNavigationBarCompact;
    }
    if (isTabletop(MediaQuery.displayFeaturesOf(context)) ||
        size.height < compactHeightBreakpoint) {
      return M3ENavigationSuiteType.shortNavigationBarMedium;
    }
    return M3ENavigationSuiteType.wideNavigationRailCollapsed;
  }

  /// Whether a foldable with these [displayFeatures] is in tabletop
  /// posture, as Compose's `Posture.isTabletop` says: a fold or hinge half
  /// open and running across the window (wider than it is high, as
  /// androidx.window's `FoldingFeature.orientation` reads it).
  static bool isTabletop(List<DisplayFeature> displayFeatures) =>
      displayFeatures.any(
        (feature) =>
            (feature.type == DisplayFeatureType.fold ||
                feature.type == DisplayFeatureType.hinge) &&
            feature.state == DisplayFeatureState.postureHalfOpened &&
            feature.bounds.width > feature.bounds.height,
      );

  /// The page's color: Compose's `containerColor`, the color scheme's
  /// background, which is its surface.
  static Color containerColor(ColorScheme scheme) => scheme.surface;
}

/// A page with its navigation, which follows the window's size as Material's
/// `NavigationSuiteScaffold` does: a bar at the bottom of a narrow window,
/// and a navigation rail beside the page in a wide one.
///
/// Which navigation shows is [navigationSuiteType], by default Material's
/// choice for the window
/// ([M3ENavigationSuiteScaffoldDefaults.navigationSuiteType]).
///
/// With [M3ENavBarVariant.standard] it is a port of Compose's
/// `NavigationSuiteScaffold`: [M3EShortNavigationBar] below the page, or
/// [M3EWideNavigationRail] at its start. With [M3ENavBarVariant.floating],
/// the default, the kit's floating bar ([M3EShellNavBar]) stands in for
/// Material's bars: it floats over [body], 16 above the bottom inset, so
/// leave room for it at the bottom of the page. Material's rail is used in
/// both.
///
/// [body] does not see the insets the navigation covers: under a bar, the
/// bottom one, and as much of the keyboard as the bar already lifts it
/// above; beside the rail, the start one. Under the floating bar it sees
/// them all. It keeps its state as the window changes the navigation.
///
/// The KMP kit's `M3ENavigationSuiteScaffold` is the same scaffold, over
/// Compose's own.
class M3ENavigationSuiteScaffold extends StatelessWidget {
  /// Creates a page with navigation for [destinations].
  const M3ENavigationSuiteScaffold({
    super.key,
    required this.currentIndex,
    required this.destinations,
    required this.onDestinationSelected,
    this.variant = M3ENavBarVariant.floating,
    this.navigationSuiteType,
    this.floatingStyle = const M3EShellNavBarStyle(),
    required this.body,
  });

  /// The index of the current destination in [destinations].
  final int currentIndex;

  /// The destinations, from the start side.
  final List<M3ENavDestination> destinations;

  /// Called with the index of the destination the user picks; rebuild with
  /// it as [currentIndex] to select it. The floating bar calls it only for a
  /// destination other than [currentIndex], Material's bars and rail for
  /// any tap.
  final ValueChanged<int> onDestinationSelected;

  /// The bar for a narrow window: the kit's floating bar (the default) or
  /// Material's.
  final M3ENavBarVariant variant;

  /// Which navigation shows; Material's choice for the window when null.
  final M3ENavigationSuiteType? navigationSuiteType;

  /// The floating bar's look and switches.
  final M3EShellNavBarStyle floatingStyle;

  /// The page.
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final type =
        navigationSuiteType ??
        M3ENavigationSuiteScaffoldDefaults.navigationSuiteType(context);
    final floating =
        type.isNavigationBar && variant == M3ENavBarVariant.floating;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final media = MediaQuery.of(context);
    final scheme = Theme.of(context).colorScheme;

    Icon iconOf(int index, M3ENavDestination destination) => Icon(
      index == currentIndex ? destination.selectedIcon : destination.icon,
    );

    final Widget? navigation = switch (type) {
      _ when floating => Align(
        alignment: Alignment.bottomCenter,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: M3EShellNavBar(
              currentIndex: currentIndex,
              destinations: destinations,
              onDestinationSelected: onDestinationSelected,
              style: floatingStyle,
            ),
          ),
        ),
      ),
      M3ENavigationSuiteType.shortNavigationBarCompact ||
      M3ENavigationSuiteType.shortNavigationBarMedium => M3EShortNavigationBar(
        children: [
          for (final (index, destination) in destinations.indexed)
            M3EShortNavigationBarItem(
              selected: index == currentIndex,
              onTap: () => onDestinationSelected(index),
              icon: iconOf(index, destination),
              label: Text(destination.label),
              iconPosition:
                  type == M3ENavigationSuiteType.shortNavigationBarCompact
                  ? M3ENavigationItemIconPosition.top
                  : M3ENavigationItemIconPosition.start,
              tooltip: destination.tooltip,
            ),
        ],
      ),
      M3ENavigationSuiteType.wideNavigationRailCollapsed ||
      M3ENavigationSuiteType.wideNavigationRailExpanded =>
        M3EWideNavigationRail(
          expanded: type == M3ENavigationSuiteType.wideNavigationRailExpanded,
          children: [
            for (final (index, destination) in destinations.indexed)
              M3EWideNavigationRailItem(
                selected: index == currentIndex,
                onTap: () => onDestinationSelected(index),
                icon: iconOf(index, destination),
                label: Text(destination.label),
                tooltip: destination.tooltip,
              ),
          ],
        ),
      M3ENavigationSuiteType.none => null,
    };

    // The insets the navigation covers, which the page no longer sees:
    // Compose's navigationSuiteScaffoldConsumeWindowInsets.
    final MediaQueryData bodyMedia;
    if (floating || type == M3ENavigationSuiteType.none) {
      bodyMedia = media;
    } else if (type.isNavigationBar) {
      // The bar's bottom inset and its height, from every kind of inset:
      // a keyboard is that much less in the page's way.
      final covered =
          media.viewPadding.bottom +
          M3EShortNavigationBarDefaults.containerHeight;
      bodyMedia = media
          .removePadding(removeBottom: true)
          .removeViewPadding(removeBottom: true)
          .copyWith(
            viewInsets: media.viewInsets.copyWith(
              bottom: math.max(0, media.viewInsets.bottom - covered),
            ),
          );
    } else {
      bodyMedia = media
          .removePadding(removeLeft: !rtl, removeRight: rtl)
          .removeViewPadding(removeLeft: !rtl, removeRight: rtl);
    }

    return Material(
      color: M3ENavigationSuiteScaffoldDefaults.containerColor(scheme),
      // The page keeps its place in the tree whatever the navigation, as
      // Compose's content keeps its slot, so a change of window keeps its
      // state.
      child: CustomMultiChildLayout(
        delegate: _NavigationSuiteLayout(
          bar: type.isNavigationBar && !floating,
          rail: !type.isNavigationBar && navigation != null,
          rtl: rtl,
        ),
        children: [
          LayoutId(
            id: _Slot.body,
            child: MediaQuery(data: bodyMedia, child: body),
          ),
          if (navigation != null)
            LayoutId(id: _Slot.navigation, child: navigation),
        ],
      ),
    );
  }
}

enum _Slot { body, navigation }

/// Compose's `NavigationSuiteScaffoldLayout`: the page above a bar, or
/// beside a rail at the start; or under the floating bar, which covers the
/// whole page and draws only where the bar is.
class _NavigationSuiteLayout extends MultiChildLayoutDelegate {
  _NavigationSuiteLayout({
    required this.bar,
    required this.rail,
    required this.rtl,
  });

  final bool bar;
  final bool rail;
  final bool rtl;

  @override
  void performLayout(Size size) {
    final hasNavigation = hasChild(_Slot.navigation);
    if (bar && hasNavigation) {
      final navigation = layoutChild(
        _Slot.navigation,
        BoxConstraints.loose(size),
      );
      final top = size.height - navigation.height;
      positionChild(_Slot.navigation, Offset(0, top));
      layoutChild(
        _Slot.body,
        BoxConstraints.tight(Size(size.width, math.max(0, top))),
      );
      positionChild(_Slot.body, Offset.zero);
    } else if (rail && hasNavigation) {
      final navigation = layoutChild(
        _Slot.navigation,
        BoxConstraints.loose(size),
      );
      final width = navigation.width;
      positionChild(_Slot.navigation, Offset(rtl ? size.width - width : 0, 0));
      layoutChild(
        _Slot.body,
        BoxConstraints.tight(
          Size(math.max(0, size.width - width), size.height),
        ),
      );
      positionChild(_Slot.body, Offset(rtl ? 0 : width, 0));
    } else {
      layoutChild(_Slot.body, BoxConstraints.tight(size));
      positionChild(_Slot.body, Offset.zero);
      if (hasNavigation) {
        layoutChild(_Slot.navigation, BoxConstraints.tight(size));
        positionChild(_Slot.navigation, Offset.zero);
      }
    }
  }

  @override
  bool shouldRelayout(_NavigationSuiteLayout oldDelegate) =>
      bar != oldDelegate.bar ||
      rail != oldDelegate.rail ||
      rtl != oldDelegate.rtl;
}
