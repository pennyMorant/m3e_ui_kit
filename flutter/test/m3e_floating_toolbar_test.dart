// The floating toolbars, as Compose's FloatingToolbar.kt: expanding, the
// exit-always scroll behavior, semantics and keyboard focus.

import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _scheme => _theme.colorScheme;

const _screen = Size(800, 600);

/// An app showing [toolbar] over [body], [M3EFloatingToolbarDefaults
/// .screenOffset] from the screen's edge at [alignment].
Widget _app(
  Widget toolbar, {
  Widget? body,
  AlignmentGeometry alignment = Alignment.bottomCenter,
  TextDirection textDirection = TextDirection.ltr,
  bool accessibleNavigation = false,
  bool disableAnimations = false,
  Locale? locale,
}) {
  return MaterialApp(
    theme: _theme,
    locale: locale,
    supportedLocales: [?locale, const Locale('en', 'US')],
    localizationsDelegates: const [_AnyLocaleMaterial(), _AnyLocaleCupertino()],
    home: Directionality(
      textDirection: textDirection,
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            accessibleNavigation: accessibleNavigation,
            disableAnimations: disableAnimations,
          ),
          child: Scaffold(
            body: Stack(
              children: [
                ?body,
                Align(
                  alignment: alignment,
                  child: Padding(
                    padding: const EdgeInsets.all(
                      M3EFloatingToolbarDefaults.screenOffset,
                    ),
                    child: toolbar,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Material's and Cupertino's English strings in any locale, so a Chinese
/// app runs.
class _AnyLocaleMaterial extends LocalizationsDelegate<MaterialLocalizations> {
  const _AnyLocaleMaterial();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(const DefaultMaterialLocalizations());

  @override
  bool shouldReload(_AnyLocaleMaterial old) => false;
}

class _AnyLocaleCupertino
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _AnyLocaleCupertino();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      SynchronousFuture(const DefaultCupertinoLocalizations());

  @override
  bool shouldReload(_AnyLocaleCupertino old) => false;
}

IconButton _button(IconData icon, String label, [VoidCallback? onPressed]) =>
    IconButton(onPressed: onPressed ?? () {}, icon: Icon(icon), tooltip: label);

/// A toolbar that rebuilds when [expanded] changes.
Widget _listening(
  ValueListenable<bool> expanded,
  Widget Function(bool expanded) build,
) => ValueListenableBuilder<bool>(
  valueListenable: expanded,
  builder: (context, value, _) => build(value),
);

Widget _horizontal(
  bool expanded, {
  M3EFloatingToolbarColors? colors,
  M3EFloatingToolbarScrollBehavior? scrollBehavior,
  double expandedShadowElevation = 0,
  double collapsedShadowElevation = 0,
  bool leading = true,
  bool trailing = true,
}) => M3EHorizontalFloatingToolbar(
  expanded: expanded,
  colors: colors,
  scrollBehavior: scrollBehavior,
  expandedShadowElevation: expandedShadowElevation,
  collapsedShadowElevation: collapsedShadowElevation,
  leadingChildren: leading ? [_button(Icons.undo, 'Undo')] : null,
  trailingChildren: trailing ? [_button(Icons.redo, 'Redo')] : null,
  children: [_button(Icons.edit, 'Edit'), _button(Icons.share, 'Share')],
);

Widget _withFab(
  bool expanded, {
  Axis axis = Axis.horizontal,
  bool fabAtStart = false,
  bool vibrant = false,
  VoidCallback? onFab,
  M3EFloatingToolbarScrollBehavior? scrollBehavior,
}) {
  final colors = vibrant
      ? M3EFloatingToolbarDefaults.vibrantFloatingToolbarColors(_scheme)
      : null;
  final fab = vibrant
      ? M3EFloatingToolbarFab.vibrant(
          onPressed: onFab ?? () {},
          semanticLabel: 'Add',
          child: const Icon(Icons.add),
        )
      : M3EFloatingToolbarFab.standard(
          onPressed: onFab ?? () {},
          semanticLabel: 'Add',
          child: const Icon(Icons.add),
        );
  final children = [_button(Icons.edit, 'Edit'), _button(Icons.share, 'Share')];
  return axis == Axis.horizontal
      ? M3EHorizontalFloatingToolbar.withFab(
          expanded: expanded,
          floatingActionButton: fab,
          colors: colors,
          scrollBehavior: scrollBehavior,
          floatingActionButtonPosition: fabAtStart
              ? M3EFloatingToolbarHorizontalFabPosition.start
              : M3EFloatingToolbarHorizontalFabPosition.end,
          children: children,
        )
      : M3EVerticalFloatingToolbar.withFab(
          expanded: expanded,
          floatingActionButton: fab,
          colors: colors,
          scrollBehavior: scrollBehavior,
          floatingActionButtonPosition: fabAtStart
              ? M3EFloatingToolbarVerticalFabPosition.top
              : M3EFloatingToolbarVerticalFabPosition.bottom,
          children: children,
        );
}

Finder _byTypeName(String name) =>
    find.byWidgetPredicate((widget) => widget.runtimeType.toString() == name);

Finder get _toolbar => find.byWidgetPredicate(
  (widget) =>
      widget is M3EHorizontalFloatingToolbar ||
      widget is M3EVerticalFloatingToolbar,
);

/// The button (its 48dp box) showing [icon].
Finder _iconButton(IconData icon) =>
    find.ancestor(of: find.byIcon(icon), matching: find.byType(IconButton));

/// The part of the toolbar that the exit-always behavior moves.
Finder get _moving =>
    find.descendant(of: _toolbar, matching: find.byType(RepaintBoundary)).first;

/// The expand box around the leading or trailing group showing [icon].
Finder _expandBox(IconData icon) => find.ancestor(
  of: find.byIcon(icon),
  matching: _byTypeName('_ExpandShrink'),
);

/// The container of a toolbar without a floating action button.
PhysicalShape _container(WidgetTester tester) => tester.widget<PhysicalShape>(
  find.descendant(of: _toolbar, matching: find.byType(PhysicalShape)).first,
);

/// The semantics node named [name], by label or (for a tooltip) tooltip.
SemanticsFinder _named(String name) => find.semantics.byPredicate((node) {
  if (node.isMergedIntoParent) return false;
  final data = node.getSemanticsData();
  return data.label == name || data.tooltip == name;
});

SemanticsData _data(String name) =>
    _named(name).evaluate().single.getSemanticsData();

Color _iconColor(WidgetTester tester, IconData icon) => tester
    .widget<RichText>(
      find.descendant(of: find.byIcon(icon), matching: find.byType(RichText)),
    )
    .text
    .style!
    .color!;

/// The expressive fast-spatial spring's peak, from 0 to 1.
double _fastSpatialPeak() {
  final spring = SpringSimulation(Springs.expressiveFastSpatial, 0, 1, 0);
  var peak = 0.0;
  for (var t = 0.0; t < 1; t += 0.001) {
    peak = math.max(peak, spring.x(t));
  }
  return peak;
}

void main() {
  group('horizontal toolbar', () {
    testWidgets('is 64 high with 8 around its content, fully rounded, in '
        'the standard colors, the extra groups hidden while collapsed', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_horizontal(false)));

      final toolbar = tester.getRect(_toolbar);
      final edit = tester.getRect(_iconButton(Icons.edit));
      final share = tester.getRect(_iconButton(Icons.share));
      expect(toolbar.height, 64);
      expect(toolbar.width, 8 + edit.width + share.width + 8);
      expect(edit.topLeft, toolbar.topLeft + const Offset(8, 8));
      expect(share.left, edit.right);
      // Centred at the bottom, 16 above the screen's edge.
      expect(toolbar.bottom, _screen.height - 16);
      expect(toolbar.center.dx, _screen.width / 2);

      final container = _container(tester);
      expect(container.color, _scheme.surfaceContainer);
      expect(container.elevation, 0);
      expect(
        (container.clipper as ShapeBorderClipper).shape,
        const StadiumBorder(),
      );
      expect(_iconColor(tester, Icons.edit), _scheme.onSurface);

      expect(find.byIcon(Icons.undo), findsNothing);
      expect(find.byIcon(Icons.redo), findsNothing);
    });

    testWidgets('expanding springs the groups open on the expressive '
        'fast-spatial spring: leading from its start, trailing from its end', (
      tester,
    ) async {
      final expanded = ValueNotifier(false);
      addTearDown(expanded.dispose);
      await tester.pumpWidget(_app(_listening(expanded, _horizontal)));

      expanded.value = true;
      await tester.pump();
      final widths = <double>[];
      var sawLeadingPinnedLeft = false;
      var sawTrailingPinnedRight = false;
      for (var frame = 0; frame < 120; frame++) {
        await tester.pump(const Duration(milliseconds: 8));
        final box = tester.getRect(_expandBox(Icons.undo));
        final undo = tester.getRect(_iconButton(Icons.undo));
        final redoBox = tester.getRect(_expandBox(Icons.redo));
        final redo = tester.getRect(_iconButton(Icons.redo));
        widths.add(box.width);
        if (box.width > 1 && box.width < 47) {
          expect(undo.left, closeTo(box.left, 1e-6));
          expect(redo.right, closeTo(redoBox.right, 1e-6));
          sawLeadingPinnedLeft = true;
          sawTrailingPinnedRight = true;
        }
        if (!tester.binding.hasScheduledFrame) break;
      }
      expect(sawLeadingPinnedLeft, isTrue);
      expect(sawTrailingPinnedRight, isTrue);
      // The spring overshoots by its damping ratio's peak, then settles.
      expect(widths.reduce(math.max), closeTo(48 * _fastSpatialPeak(), 0.5));
      expect(widths.last, 48);
      expect(tester.getSize(_toolbar).width, 8 + 4 * 48 + 8);
    });
  });

  group('toolbar with a floating action button', () {
    testWidgets('keyboard: Tab reaches the toolbar buttons and the button, '
        'which Enter presses', (tester) async {
      var presses = 0;
      await tester.pumpWidget(_app(_withFab(true, onFab: () => presses++)));

      final focused = <String>[];
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final focus = FocusManager.instance.primaryFocus!;
        final context = focus.context!;
        final fab = context
            .findAncestorWidgetOfExactType<M3EFloatingToolbarFab>();
        final tooltip = context.findAncestorWidgetOfExactType<Tooltip>();
        focused.add(fab != null ? 'fab' : tooltip?.message ?? '?');
      }
      expect(focused, ['Edit', 'Share', 'fab']);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(presses, 1);
    });
  });

  group('accessibility', () {
    const collapse = CustomSemanticsAction(label: 'Collapse toolbar');
    const expand = CustomSemanticsAction(label: 'Expand toolbar');

    List<int> actionsOf(WidgetTester tester, String name) =>
        _data(name).customSemanticsActionIds ?? const [];

    testWidgets('touch exploration keeps the toolbar expanded; each content '
        'button offers to collapse it, and then to expand it again', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(_horizontal(false), accessibleNavigation: true),
      );
      expect(find.byIcon(Icons.undo), findsOneWidget);

      final collapseId = CustomSemanticsAction.getIdentifier(collapse);
      final expandId = CustomSemanticsAction.getIdentifier(expand);
      expect(actionsOf(tester, 'Edit'), [collapseId]);
      expect(actionsOf(tester, 'Share'), [collapseId]);
      // The leading and trailing groups do not carry it, as upstream.
      expect(actionsOf(tester, 'Undo'), isEmpty);
      final edit = _data('Edit');
      expect(edit.flagsCollection.isButton, isTrue);
      expect(edit.hasAction(SemanticsAction.tap), isTrue);

      tester.semantics.customAction(_named('Edit'), collapse);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.undo), findsNothing);
      expect(actionsOf(tester, 'Edit'), [expandId]);

      tester.semantics.customAction(_named('Edit'), expand);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.undo), findsOneWidget);
      handle.dispose();
    });

    testWidgets('beside a button, the button carries the action, and a '
        'collapsed toolbar has neither semantics nor focus', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(_withFab(false)));
      await tester.pumpAndSettle();

      final fab = _data('Add');
      expect(fab.flagsCollection.isButton, isTrue);
      expect(fab.hasAction(SemanticsAction.tap), isTrue);
      expect(fab.customSemanticsActionIds, [
        CustomSemanticsAction.getIdentifier(expand),
      ]);
      expect(_named('Edit'), findsNothing);
      expect(
        Focus.of(tester.element(find.byIcon(Icons.edit))).canRequestFocus,
        isFalse,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        FocusManager.instance.primaryFocus!.context!
            .findAncestorWidgetOfExactType<M3EFloatingToolbarFab>(),
        isNotNull,
      );
      handle.dispose();
    });

    testWidgets('a content child holding several buttons keeps a node for '
        'each, in a node of its own that carries the action', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          M3EHorizontalFloatingToolbar(
            expanded: true,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _button(Icons.undo, 'Undo'),
                  _button(Icons.redo, 'Redo'),
                ],
              ),
              _button(Icons.edit, 'Edit'),
            ],
          ),
        ),
      );
      final collapseId = CustomSemanticsAction.getIdentifier(collapse);
      final undo = _named('Undo').evaluate().single;
      final redo = _named('Redo').evaluate().single;
      expect(undo, isNot(same(redo)));
      for (final button in [undo, redo]) {
        final data = button.getSemanticsData();
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.hasAction(SemanticsAction.tap), isTrue);
      }
      // Both buttons sit in the group's node, which carries the action.
      final group = undo.parent!;
      expect(redo.parent, same(group));
      expect(group.getSemanticsData().customSemanticsActionIds, [collapseId]);
      // A single button still carries it in its own node.
      expect(actionsOf(tester, 'Edit'), [collapseId]);

      tester.semantics.customAction(
        find.semantics.byPredicate((node) => identical(node, group)),
        collapse,
      );
      await tester.pumpAndSettle();
      expect(_data('Edit').customSemanticsActionIds, [
        CustomSemanticsAction.getIdentifier(expand),
      ]);
      handle.dispose();
    });
  });

  group('exit-always scroll behavior', () {
    late M3EFloatingToolbarScrollBehavior behavior;
    late ScrollController controller;

    setUp(() {
      controller = ScrollController();
    });

    tearDown(() {
      controller.dispose();
      behavior.dispose();
    });

    Widget list() => NotificationListener<ScrollNotification>(
      onNotification: behavior.handleScrollNotification,
      child: ListView(
        controller: controller,
        children: [
          for (var i = 0; i < 60; i++)
            SizedBox(height: 100, child: Text('Row $i')),
        ],
      ),
    );

    /// Drags the list by [dy] slowly, so it does not fling, and holds before
    /// lifting.
    Future<void> slowDrag(
      WidgetTester tester,
      double dy, {
      bool lift = true,
    }) async {
      final start = controller.offset;
      final gesture = await tester.startGesture(const Offset(400, 200));
      await gesture.moveBy(Offset(0, dy.sign * kDragSlopDefault));
      await tester.pump(const Duration(milliseconds: 100));
      // The list takes the slop too; the rest makes up [dy].
      final rest = dy + (controller.offset - start);
      const steps = 10;
      for (var i = 0; i < steps; i++) {
        await gesture.moveBy(Offset(0, rest / steps));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(seconds: 1));
      if (lift) await gesture.up();
    }

    testWidgets('pulling the content up moves the toolbar down by as much, '
        'until it has left the screen; pulling it down brings it back', (
      tester,
    ) async {
      behavior = M3EFloatingToolbarScrollBehavior.exitAlways(
        exitDirection: M3EFloatingToolbarExitDirection.bottom,
      );
      await tester.pumpWidget(
        _app(_horizontal(true, scrollBehavior: behavior), body: list()),
      );
      final resting = tester.getRect(_moving);
      // The rest of the screen below its top.
      final limit = _screen.height - resting.top;

      final gesture = await tester.startGesture(const Offset(400, 200));
      await gesture.moveBy(const Offset(0, -kDragSlopDefault));
      await gesture.moveBy(const Offset(0, -10));
      await tester.pump();
      final scrolled = controller.offset;
      expect(scrolled, inExclusiveRange(0, limit));
      expect(behavior.state.offset, -scrolled);
      expect(behavior.state.offsetLimit, -limit);
      expect(behavior.state.contentOffset, -scrolled);
      expect(tester.getRect(_moving), resting.shift(Offset(0, scrolled)));
      // The layout itself stays: only the painting moves.
      expect(tester.getRect(_toolbar), resting);

      await gesture.moveBy(const Offset(0, -200));
      await tester.pump();
      expect(behavior.state.offset, -limit);
      expect(tester.getRect(_moving).top, _screen.height);

      await gesture.moveBy(const Offset(0, 40));
      await tester.pump();
      expect(behavior.state.offset, -limit + 40);
      expect(tester.getRect(_moving).top, _screen.height - 40);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a scroll ending with the toolbar partly hidden springs it '
        'to the nearer end on the theme\'s default effects spring', (
      tester,
    ) async {
      behavior = M3EFloatingToolbarScrollBehavior.exitAlways(
        exitDirection: M3EFloatingToolbarExitDirection.bottom,
      );
      // None given: the theme's default effects spring.
      expect(behavior.snapAnimationSpec, isNull);
      await tester.pumpWidget(
        _app(_horizontal(true, scrollBehavior: behavior), body: list()),
      );
      final resting = tester.getRect(_moving);
      final limit = _screen.height - resting.top; // 80

      // A third of the way: back to shown.
      await slowDrag(tester, -limit / 3);
      expect(behavior.state.offset, closeTo(-limit / 3, 0.01));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(behavior.state.offset, inExclusiveRange(-limit / 3, 0));
      await tester.pumpAndSettle();
      expect(behavior.state.offset, 0);
      expect(tester.getRect(_moving), resting);

      // Two thirds of the way: on to hidden.
      await slowDrag(tester, -limit * 2 / 3);
      expect(behavior.state.offset, closeTo(-limit * 2 / 3, 0.01));
      await tester.pumpAndSettle();
      expect(behavior.state.offset, -limit);
      expect(tester.getRect(_moving).top, _screen.height);
    });

    /// Flings the toolbar down and stops two frames into its settling, with
    /// the toolbar partly hidden.
    Future<void> flingPartway(WidgetTester tester) async {
      await tester.fling(find.byIcon(Icons.edit), const Offset(0, 60), 600);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 16));
      expect(
        behavior.state.offset,
        inExclusiveRange(behavior.state.offsetLimit, 0),
      );
    }

    testWidgets('removing the toolbar while it settles stops the settling', (
      tester,
    ) async {
      behavior = M3EFloatingToolbarScrollBehavior.exitAlways(
        exitDirection: M3EFloatingToolbarExitDirection.bottom,
      );
      final shown = ValueNotifier(true);
      addTearDown(shown.dispose);
      await tester.pumpWidget(
        _app(
          _listening(
            shown,
            (shown) => shown
                ? M3EHorizontalFloatingToolbar(
                    expanded: true,
                    scrollBehavior: behavior,
                    children: [_button(Icons.edit, 'Edit')],
                  )
                : const SizedBox.shrink(),
          ),
        ),
      );
      await flingPartway(tester);

      shown.value = false;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull);
      expect(_toolbar, findsNothing);
      // Upstream cancels the settling with the toolbar's scope: the offset
      // stays where it was.
      final offset = behavior.state.offset;
      await tester.pumpAndSettle();
      expect(behavior.state.offset, offset);
    });

    testWidgets('turning touch exploration on while the toolbar settles '
        'stops the settling', (tester) async {
      behavior = M3EFloatingToolbarScrollBehavior.exitAlways(
        exitDirection: M3EFloatingToolbarExitDirection.bottom,
      );
      final touchExploration = ValueNotifier(false);
      addTearDown(touchExploration.dispose);
      await tester.pumpWidget(
        ValueListenableBuilder<bool>(
          valueListenable: touchExploration,
          builder: (context, value, _) => _app(
            M3EHorizontalFloatingToolbar(
              expanded: true,
              scrollBehavior: behavior,
              children: [_button(Icons.edit, 'Edit')],
            ),
            accessibleNavigation: value,
          ),
        ),
      );
      await flingPartway(tester);

      touchExploration.value = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull);
      // The behavior is off: the toolbar sits at its place.
      final offset = behavior.state.offset;
      await tester.pumpAndSettle();
      expect(behavior.state.offset, offset);
      expect(tester.getRect(_moving).bottom, _screen.height - 16);
    });

    testWidgets('an offscreen toolbar takes no keyboard focus', (tester) async {
      behavior = M3EFloatingToolbarScrollBehavior.exitAlways(
        exitDirection: M3EFloatingToolbarExitDirection.bottom,
      );
      await tester.pumpWidget(
        _app(_horizontal(true, scrollBehavior: behavior), body: list()),
      );
      bool editFocusable() =>
          Focus.of(tester.element(find.byIcon(Icons.edit))).canRequestFocus;
      final excluded = find.descendant(
        of: _toolbar,
        matching: find.byWidgetPredicate(
          (widget) => widget is ExcludeFocus && widget.excluding,
        ),
      );
      expect(excluded, findsNothing);
      expect(editFocusable(), isTrue);

      behavior.state.offset = -10;
      await tester.pump();
      expect(excluded, findsOneWidget);
      expect(editFocusable(), isFalse);

      behavior.state.offset = 0;
      await tester.pump();
      expect(excluded, findsNothing);
      expect(editFocusable(), isTrue);
    });

    testWidgets('horizontal scrolling leaves it be; touch exploration turns '
        'it off', (tester) async {
      behavior = M3EFloatingToolbarScrollBehavior.exitAlways(
        exitDirection: M3EFloatingToolbarExitDirection.bottom,
      );
      final horizontal = ScrollController();
      addTearDown(horizontal.dispose);
      await tester.pumpWidget(
        _app(
          _horizontal(true, scrollBehavior: behavior),
          body: NotificationListener<ScrollNotification>(
            onNotification: behavior.handleScrollNotification,
            child: ListView(
              controller: horizontal,
              scrollDirection: Axis.horizontal,
              children: [
                for (var i = 0; i < 30; i++) const SizedBox(width: 100),
              ],
            ),
          ),
        ),
      );
      final resting = tester.getRect(_moving);
      await tester.drag(find.byType(ListView), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(horizontal.offset, greaterThan(0));
      expect(behavior.state.offset, 0);
      expect(tester.getRect(_moving), resting);

      behavior.state.offset = -30;
      await tester.pumpWidget(
        _app(
          _horizontal(true, scrollBehavior: behavior),
          body: list(),
          accessibleNavigation: true,
        ),
      );
      expect(tester.getRect(_moving), resting);
      await tester.drag(find.byIcon(Icons.edit), const Offset(0, 50));
      await tester.pumpAndSettle();
      expect(behavior.state.offset, -30);
    });
  });

  group('vertical nested scroll', () {
    testWidgets('collapses after 40 of scrolling down the content and '
        'expands after 40 back', (tester) async {
      final events = <String>[];
      final expanded = ValueNotifier(true);
      addTearDown(expanded.dispose);
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          _listening(expanded, _withFab),
          alignment: AlignmentDirectional.bottomEnd,
          body: ValueListenableBuilder<bool>(
            valueListenable: expanded,
            builder: (context, value, child) =>
                M3EFloatingToolbarVerticalNestedScroll(
                  expanded: value,
                  onExpand: () {
                    events.add('expand');
                    expanded.value = true;
                  },
                  onCollapse: () {
                    events.add('collapse');
                    expanded.value = false;
                  },
                  child: child!,
                ),
            child: ListView(
              controller: controller,
              children: [
                for (var i = 0; i < 60; i++) const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      );

      controller.jumpTo(30);
      await tester.pump();
      expect(events, isEmpty);
      controller.jumpTo(40);
      await tester.pump();
      expect(events, ['collapse']);
      expect(expanded.value, isFalse);

      // Back by less than 40 keeps it collapsed; 40 expands it.
      controller.jumpTo(10);
      await tester.pump();
      expect(events, ['collapse']);
      controller.jumpTo(0);
      await tester.pump();
      expect(events, ['collapse', 'expand']);
      await tester.pumpAndSettle();

      // Reversed content runs the other way, and so does the threshold.
      events.clear();
      final reversed = ScrollController();
      addTearDown(reversed.dispose);
      await tester.pumpWidget(
        _app(
          const SizedBox(),
          body: M3EFloatingToolbarVerticalNestedScroll(
            expanded: true,
            onExpand: () => events.add('expand'),
            onCollapse: () => events.add('collapse'),
            child: ListView(
              controller: reversed,
              reverse: true,
              children: [
                for (var i = 0; i < 60; i++) const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      );
      reversed.jumpTo(40);
      await tester.pump();
      expect(events, ['collapse']);
    });
  });
}
