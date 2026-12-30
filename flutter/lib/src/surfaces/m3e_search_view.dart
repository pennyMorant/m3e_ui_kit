// Copyright 2022 The Android Open Source Project
// Copyright 2026 pennyMorant
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//
// Ported to Dart, and modified, from androidx material3 1.5.0:
// SearchBar.kt's ExpandedFullScreenContainedSearchBar and
// ExpandedDockedSearchBarWithGap, and the parts of it they are made of.

import 'dart:math' as math;
import 'dart:ui' show clampDouble, lerpDouble;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../platform/m3e_strings.dart';
import '../primitives/m3e_hoisted_text.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_springs.dart';

/// A search bar that opens into a search of its own: Compose's `SearchBar`
/// with its `ExpandedFullScreenContainedSearchBar` in a narrow window, where
/// the bar goes to the top of a page of its own, over the app's navigation,
/// and its `ExpandedDockedSearchBarWithGap` in a wide one, where [child]
/// drops down from the bar.
///
/// The app owns the [query] and whether the search is [expanded], as it does
/// the text of the kit's other fields. Back, Escape, and in a wide window a
/// tap outside, ask it to close; a choice in [child] closes it by the app's
/// setting [expanded] to false:
///
/// ```dart
/// M3ESearchView(
///   query: _query,
///   onChanged: (query) => setState(() => _query = query),
///   expanded: _searching,
///   onExpandedChanged: (open) => setState(() => _searching = open),
///   child: ListView(children: [for (final place in _found) PlaceTile(place)]),
/// )
/// ```
///
/// For a field that filters the page it is on, use `M3ESearchBar`.
class M3ESearchView extends StatefulWidget {
  /// Creates a search bar with the search it opens into.
  const M3ESearchView({
    super.key,
    required this.query,
    required this.onChanged,
    required this.expanded,
    required this.onExpandedChanged,
    required this.child,
    this.hintText,
    this.onSearch,
    this.trailing,
    this.docked,
  });

  /// The text the field shows.
  final String query;

  /// Called with the field's new text on each edit, and with `''` when the
  /// clear button is tapped.
  final ValueChanged<String> onChanged;

  /// Whether the search is open.
  final bool expanded;

  /// Called when the user opens or closes it: rebuild it with the value as
  /// [expanded].
  final ValueChanged<bool> onExpandedChanged;

  /// What has been found, or can be searched for: usually a list. It has the
  /// room the keyboard leaves, and in a wide window half of its height.
  final Widget child;

  /// The hint shown while the field is empty, and the bar's name. `null`,
  /// the default, is "Search...", or in Chinese "搜索" / "搜尋".
  final String? hintText;

  /// Called with the query when the keyboard's search key is pressed. The
  /// search stays open.
  final ValueChanged<String>? onSearch;

  /// What ends the closed bar, such as an account's picture.
  final Widget? trailing;

  /// Whether [child] drops down from the bar instead of taking the window.
  /// `null`, the default, is for a window at least 600dp wide and 480dp
  /// high, Material's medium size: a phone on its side has no room for it
  /// above the keyboard.
  final bool? docked;

  /// The bar's height, in logical pixels: Compose's
  /// `SearchBarDefaults.InputFieldHeight`.
  static const double height = 56;

  @override
  State<M3ESearchView> createState() => _M3ESearchViewState();
}

class _M3ESearchViewState extends State<M3ESearchView>
    with TickerProviderStateMixin, M3EHoistedTextState<M3ESearchView> {
  /// The layer the search is in while it is open, and on its way out.
  _SearchRoute? _route;

  /// Has the layer built anew with this widget, whose parts are in it.
  final _Rebuilds _rebuilds = _Rebuilds();
  final FocusNode _focus = FocusNode();

  /// Compose's `SearchBarState`: where the bar is, from its place, 0, to the
  /// search's, 1, and how much its content shows.
  late final AnimationController _bar = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _content = AnimationController(vsync: this);

  /// `FullScreenExpandedHorizontalPadding`.
  static const double _sides = 8;

  /// `AppBarWithSearchVerticalPadding` and `SearchBarVerticalPadding`.
  static const double _above = 4;
  static const double _below = 8;

  @override
  String get fieldValue => widget.query;

  @override
  void onFieldEdit(String text) => widget.onChanged(text);

  @override
  void showFieldValue() {
    // The field is in the layer.
    if (controller.text != fieldValue) _afterBuild(super.showFieldValue);
  }

  bool get _docked {
    if (widget.docked case final docked?) return docked;
    final window = MediaQuery.sizeOf(context);
    return window.width >= 600 && window.height >= 480;
  }

  @override
  void initState() {
    super.initState();
    _bar.addStatusListener((status) {
      if (!status.isAnimating) _settled();
    });
    if (widget.expanded) {
      _bar.value = _content.value = 1;
      _afterBuild(_follow);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The theme, or the window: the bar may be elsewhere then.
    MediaQuery.sizeOf(context);
    _afterBuild(_rebuilds.notify);
  }

  @override
  void didUpdateWidget(M3ESearchView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _afterBuild(
      oldWidget.expanded == widget.expanded ? _rebuilds.notify : _follow,
    );
  }

  @override
  void dispose() {
    final route = _route;
    if (route != null) {
      _route = null;
      // Not while the tree is taken down.
      WidgetsBinding.instance.addPostFrameCallback((_) => route.remove());
    }
    _bar.dispose();
    _content.dispose();
    _focus.dispose();
    _rebuilds.dispose();
    super.dispose();
  }

  /// The layer is another part of the tree, which this one's build must not
  /// change.
  void _afterBuild(VoidCallback action) {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) action();
      })
      ..ensureVisualUpdate();
  }

  /// Opens or closes the search, as the app has it.
  void _follow() {
    if (widget.expanded) {
      if (_route == null) {
        final navigator = Navigator.of(context, rootNavigator: true);
        final route = _route = _SearchRoute(this);
        // The app may leave the search by its navigator.
        navigator.push(route).then((_) {
          if (!mounted || _route != route) return;
          setState(() => _route = null);
          _bar.value = _content.value = 0;
          if (widget.expanded) widget.onExpandedChanged(false);
        });
        setState(() {});
      }
      _afterBuild(() {
        if (widget.expanded) _focus.requestFocus();
      });
    } else {
      _focus.unfocus();
    }
    _rebuilds.notify();
    _move();
  }

  /// The bar is back in its place: the layer goes.
  void _settled() {
    if (widget.expanded || _bar.value > 0.5) return;
    final route = _route;
    if (route == null) return;
    setState(() => _route = null);
    route.remove();
  }

  void _move() {
    final target = widget.expanded ? 1.0 : 0.0;
    if (m3eReducedMotionOf(context)) {
      _bar.value = _content.value = target;
      _settled();
      return;
    }
    final motion = M3EMotionScheme.of(context);
    m3eAnimateSpring(
      _bar,
      target,
      // rememberContainedSearchBarState and rememberSearchBarWithGapState.
      _docked && widget.expanded ? motion.defaultSpatial : motion.fastSpatial,
      visibilityThreshold: 0.001,
    );
    if (widget.expanded) {
      _content.animateTo(
        1,
        // AnimationForContentFadeInSpec: 100 ms, after 50.
        duration: const Duration(milliseconds: 150),
        curve: const Interval(1 / 3, 1, curve: Cubic(0.3, 0, 1, 1)),
      );
    } else {
      _content.animateTo(
        0,
        duration: const Duration(milliseconds: 100),
        curve: const Cubic(0, 0, 0, 1),
      );
    }
  }

  void _close() {
    M3EHaptics.selectionClick();
    widget.onExpandedChanged(false);
  }

  /// The bar's surface: an icon, what is after it, and what ends it.
  Widget _capsule(Widget child) => Material(
    color: Theme.of(context).colorScheme.surfaceContainerHigh,
    shape: const StadiumBorder(),
    clipBehavior: Clip.antiAlias,
    child: SizedBox(height: M3ESearchView.height, child: child),
  );

  TextStyle _textStyle(ColorScheme cs) =>
      Theme.of(context).textTheme.bodyLarge!.copyWith(color: cs.onSurface);

  Widget _closedBar(String hint) {
    final cs = Theme.of(context).colorScheme;
    final empty = widget.query.isEmpty;
    return _capsule(
      Row(
        // A tap anywhere on the bar.
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: MergeSemantics(
              child: Semantics(
                button: true,
                expanded: widget.expanded,
                label: hint,
                value: empty ? null : widget.query,
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () {
                    M3EHaptics.selectionClick();
                    widget.onExpandedChanged(true);
                  },
                  child: ExcludeSemantics(
                    child: Row(
                      children: [
                        const SizedBox(width: 16),
                        Icon(Icons.search_rounded, color: cs.onSurface),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            empty ? hint : widget.query,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _textStyle(cs).copyWith(
                              color: empty ? cs.onSurfaceVariant : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (widget.trailing case final trailing?)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(color: cs.onSurfaceVariant),
                  child: trailing,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _openBar(String hint) {
    final cs = Theme.of(context).colorScheme;
    const none = InputBorder.none;
    return _capsule(
      Row(
        children: [
          const SizedBox(width: 4),
          IconButton(
            onPressed: _close,
            tooltip: M3EString.back.of(context),
            color: cs.onSurface,
            // From the closed bar's magnifier, and back to it.
            icon: AnimatedBuilder(
              animation: _bar,
              builder: (context, _) {
                final shown = clampDouble(_bar.value, 0, 1);
                return Stack(
                  children: [
                    Opacity(
                      opacity: shown,
                      child: const Icon(Icons.arrow_back_rounded),
                    ),
                    Opacity(
                      opacity: 1 - shown,
                      child: const Icon(Icons.search_rounded),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Semantics(
              label: hint,
              child: TextField(
                controller: controller,
                focusNode: _focus,
                maxLines: 1,
                textInputAction: TextInputAction.search,
                // As M3ESearchBar: a word that is corrected as a result is
                // tapped would change the results.
                autocorrect: false,
                onSubmitted: widget.onSearch,
                onEditingComplete: () {},
                style: _textStyle(cs),
                cursorColor: cs.primary,
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                  border: none,
                  enabledBorder: none,
                  focusedBorder: none,
                  hint: ExcludeSemantics(
                    child: Text(
                      hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _textStyle(cs)
                          .copyWith(color: cs.onSurfaceVariant),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (widget.query.isNotEmpty)
            IconButton(
              onPressed: () {
                M3EHaptics.selectionClick();
                widget.onChanged('');
                _focus.requestFocus();
              },
              tooltip: M3EString.clear.of(context),
              color: cs.onSurfaceVariant,
              icon: const Icon(Icons.close_rounded),
            ),
          SizedBox(width: widget.query.isEmpty ? 16 : 4),
        ],
      ),
    );
  }

  /// The search, over the window: built by its route.
  Widget _layer(BuildContext layer) {
    final cs = Theme.of(context).colorScheme;
    // The window's own insets: the page the bar is on may have taken them.
    final media = MediaQuery.of(layer);
    final hint = widget.hintText ?? M3EString.search.of(context);
    final keyboard = media.viewInsets.bottom;
    final bar = _openBar(hint);
    final result = MediaQuery(
      data: media.copyWith(
        padding: EdgeInsets.only(
          bottom: _docked
              ? 0
              : math.max(0, media.viewPadding.bottom - keyboard),
        ),
        viewInsets: EdgeInsets.zero,
      ),
      child: widget.child,
    );
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            widget.onExpandedChanged(false),
      },
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && widget.expanded) widget.onExpandedChanged(false);
        },
        child: Semantics(
          scopesRoute: true,
          explicitChildNodes: true,
          namesRoute: true,
          label: hint,
          child: IgnorePointer(
            ignoring: !widget.expanded,
            child: InheritedTheme.captureAll(
              context,
              Directionality(
                textDirection: Directionality.of(context),
                child: Material(
                  type: MaterialType.transparency,
                  child: LayoutBuilder(
                    builder: (layer, constraints) {
                      final window = constraints.biggest;
                      final home = _home(layer);
                      return _docked
                          ? _dropDown(cs, window, home, keyboard, bar, result)
                          : _page(
                              cs,
                              media,
                              window,
                              home,
                              keyboard,
                              bar,
                              result,
                            );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Where the closed bar is, in the window's layer.
  Rect _home(BuildContext layer) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return Rect.zero;
    final navigator = Navigator.of(
      context,
      rootNavigator: true,
    ).context.findRenderObject();
    return MatrixUtils.transformRect(
      box.getTransformTo(navigator),
      Offset.zero & box.size,
    );
  }

  /// `FullScreenSearchBarLayout`, contained.
  Widget _page(
    ColorScheme cs,
    MediaQueryData media,
    Size window,
    Rect home,
    double keyboard,
    Widget bar,
    Widget result,
  ) {
    final left = media.padding.left + _sides;
    final width = window.width - left - media.padding.right - _sides;
    final top = media.padding.top + _above;
    return AnimatedBuilder(
      animation: _bar,
      builder: (context, content) {
        final progress = clampDouble(_bar.value, 0, 1);
        final y = lerpDouble(home.top, top, progress)!;
        return Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(
                color: cs.surfaceContainerLow.withValues(alpha: progress),
              ),
            ),
            Positioned(
              left: media.padding.left,
              right: media.padding.right,
              top: top + M3ESearchView.height + _below,
              bottom: keyboard,
              child: Transform.translate(
                offset: Offset(0, y - top),
                child: content,
              ),
            ),
            Positioned(
              left: lerpDouble(home.left, left, _bar.value),
              width: math.max(0, lerpDouble(home.width, width, _bar.value)!),
              top: y,
              child: bar,
            ),
          ],
        );
      },
      child: FadeTransition(opacity: _content, child: result),
    );
  }

  /// `ExpandedDockedSearchBarWithGap`: 2dp under the bar, half of the
  /// window's height with it, and at least 240dp of it.
  Widget _dropDown(
    ColorScheme cs,
    Size window,
    Rect home,
    double keyboard,
    Widget bar,
    Widget result,
  ) {
    final top = home.bottom + 2;
    final half = window.height / 2;
    final height = math.min(
      math.max(half, math.min(240, half)) - M3ESearchView.height - 2,
      math.max(0.0, window.height - keyboard - top),
    );
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: () => widget.onExpandedChanged(false),
            child: AnimatedBuilder(
              animation: _bar,
              builder: (context, _) => ColoredBox(
                color: cs.scrim.withValues(
                  alpha: 0.32 * clampDouble(_bar.value, 0, 1),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: home.left,
          width: home.width,
          top: top,
          height: height,
          // It comes from behind the bar.
          child: ClipRect(
            child: AnimatedBuilder(
              animation: _bar,
              builder: (context, child) => FractionalTranslation(
                translation: Offset(0, (_bar.value - 1) / 2),
                child: child,
              ),
              child: FadeTransition(
                opacity: _content,
                child: Material(
                  color: cs.surfaceContainerHigh,
                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                  clipBehavior: Clip.antiAlias,
                  child: result,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: home.left,
          width: home.width,
          top: home.top,
          child: bar,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final hint = widget.hintText ?? M3EString.search.of(context);
    // The open bar takes its place.
    return Visibility.maintain(
      visible: _route == null,
      child: _closedBar(hint),
    );
  }
}

class _Rebuilds extends ChangeNotifier {
  void notify() => notifyListeners();
}

/// The layer of an open [M3ESearchView], over the window: modal, as
/// Compose's dialog, for a screen reader and the focus too. The view moves
/// it and takes it away.
class _SearchRoute extends PopupRoute<void> {
  _SearchRoute(this.view);

  final _M3ESearchViewState view;

  void remove() => navigator?.removeRoute(this);

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => false;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => ListenableBuilder(
    listenable: view._rebuilds,
    builder: (context, _) =>
        view.mounted ? view._layer(context) : const SizedBox.shrink(),
  );
}
