import 'dart:ui'
    show DisplayFeature, DisplayFeatureState, DisplayFeatureType, Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

// M3ENavigationSuiteScaffold: Compose's NavigationSuiteScaffold choice of
// navigation for the window, its layout, and the kit's floating bar in
// place of Material's bars.

const _destinations = [
  M3ENavDestination(icon: Icons.home_outlined, label: 'Home'),
  M3ENavDestination(icon: Icons.bar_chart, label: 'Stats'),
  M3ENavDestination(icon: Icons.settings_outlined, label: 'Settings'),
];

final _bodyKey = GlobalKey();

/// A window of [size] (logical pixels) with system bars of [padding].
void _window(
  WidgetTester tester,
  Size size, {
  EdgeInsets padding = EdgeInsets.zero,
  List<DisplayFeature> displayFeatures = const [],
}) {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  tester.view.padding = FakeViewPadding(
    left: padding.left * 2,
    top: padding.top * 2,
    right: padding.right * 2,
    bottom: padding.bottom * 2,
  );
  tester.view.viewPadding = tester.view.padding;
  tester.view.displayFeatures = displayFeatures;
  addTearDown(tester.view.reset);
}

/// The scaffold in an app, with its selection kept; [picked] records what
/// it reports. The body shows the current destination's name and the
/// padding it sees.
Widget _app({
  M3ENavBarVariant variant = M3ENavBarVariant.floating,
  M3ENavigationSuiteType? type,
  TextDirection textDirection = TextDirection.ltr,
  List<int>? picked,
}) {
  var current = 0;
  return MaterialApp(
    theme: M3ETheme.light(useDynamicColor: false),
    home: Directionality(
      textDirection: textDirection,
      child: StatefulBuilder(
        builder: (context, setState) => M3ENavigationSuiteScaffold(
          currentIndex: current,
          destinations: _destinations,
          onDestinationSelected: (index) {
            picked?.add(index);
            setState(() => current = index);
          },
          variant: variant,
          navigationSuiteType: type,
          body: Builder(
            key: _bodyKey,
            // Only as big as its text, so the contrast check reads the
            // page's text on the page.
            builder: (context) => Align(
              alignment: AlignmentDirectional.topStart,
              child: Text('Page ${_destinations[current].label}'),
            ),
          ),
        ),
      ),
    ),
  );
}

Rect _body(WidgetTester tester) => tester.getRect(find.byKey(_bodyKey));

EdgeInsets _bodyPadding(WidgetTester tester) =>
    MediaQuery.paddingOf(tester.element(find.byKey(_bodyKey)));

void main() {
  group('chooses the navigation as Compose does', () {
    Future<M3ENavigationSuiteType> typeFor(
      WidgetTester tester,
      Size size, [
      List<DisplayFeature> features = const [],
    ]) async {
      late M3ENavigationSuiteType type;
      _window(tester, size, displayFeatures: features);
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            type = M3ENavigationSuiteScaffoldDefaults.navigationSuiteType(
              context,
            );
            return const SizedBox();
          },
        ),
      );
      return type;
    }

    testWidgets('a short bar with labels under the icons under 600 wide', (
      tester,
    ) async {
      expect(
        await typeFor(tester, const Size(412, 915)),
        M3ENavigationSuiteType.shortNavigationBarCompact,
      );
      expect(
        await typeFor(tester, const Size(599, 900)),
        M3ENavigationSuiteType.shortNavigationBarCompact,
      );
      // Narrow wins over short.
      expect(
        await typeFor(tester, const Size(500, 300)),
        M3ENavigationSuiteType.shortNavigationBarCompact,
      );
    });

    testWidgets('a short bar with labels beside the icons in a wide window '
        'under 480 high', (tester) async {
      expect(
        await typeFor(tester, const Size(915, 412)),
        M3ENavigationSuiteType.shortNavigationBarMedium,
      );
      expect(
        await typeFor(tester, const Size(900, 479)),
        M3ENavigationSuiteType.shortNavigationBarMedium,
      );
    });

    testWidgets('the collapsed rail in a window 600 wide and 480 high', (
      tester,
    ) async {
      expect(
        await typeFor(tester, const Size(600, 480)),
        M3ENavigationSuiteType.wideNavigationRailCollapsed,
      );
      expect(
        await typeFor(tester, const Size(1280, 800)),
        M3ENavigationSuiteType.wideNavigationRailCollapsed,
      );
    });

    testWidgets('a short bar on a foldable half open with its fold across '
        '(tabletop), the rail with it upright (book)', (tester) async {
      const size = Size(840, 900);
      expect(
        await typeFor(tester, size, const [
          DisplayFeature(
            bounds: Rect.fromLTWH(0, 450, 840, 0),
            type: DisplayFeatureType.fold,
            state: DisplayFeatureState.postureHalfOpened,
          ),
        ]),
        M3ENavigationSuiteType.shortNavigationBarMedium,
      );
      expect(
        await typeFor(tester, size, const [
          DisplayFeature(
            bounds: Rect.fromLTWH(420, 0, 0, 900),
            type: DisplayFeatureType.fold,
            state: DisplayFeatureState.postureHalfOpened,
          ),
        ]),
        M3ENavigationSuiteType.wideNavigationRailCollapsed,
      );
      // Flat open, or a cutout: not tabletop.
      expect(
        await typeFor(tester, size, const [
          DisplayFeature(
            bounds: Rect.fromLTWH(0, 450, 840, 0),
            type: DisplayFeatureType.fold,
            state: DisplayFeatureState.postureFlat,
          ),
          DisplayFeature(
            bounds: Rect.fromLTWH(400, 0, 40, 20),
            type: DisplayFeatureType.cutout,
            state: DisplayFeatureState.unknown,
          ),
        ]),
        M3ENavigationSuiteType.wideNavigationRailCollapsed,
      );
    });
  });

  testWidgets('on a narrow window the floating bar floats over the page, '
      '16 above the bottom inset, and the page sees every inset', (
    tester,
  ) async {
    _window(
      tester,
      const Size(412, 915),
      padding: const EdgeInsets.only(top: 24, bottom: 48),
    );
    await tester.pumpWidget(_app());

    expect(find.byType(M3EShellNavBar), findsOneWidget);
    expect(find.byType(M3EWideNavigationRail), findsNothing);
    expect(_body(tester).height, 915);
    final bar = tester.getRect(find.byType(M3EShellNavBar));
    expect(bar.bottom, 915 - 48 - 16);
    expect(bar.center.dx, 206);
    expect(_bodyPadding(tester), const EdgeInsets.only(top: 24, bottom: 48));
  });

  testWidgets("on a narrow window Material's bar sits below the page, which "
      'no longer sees the bottom inset', (tester) async {
    _window(
      tester,
      const Size(412, 915),
      padding: const EdgeInsets.only(top: 24, bottom: 48),
    );
    final picked = <int>[];
    await tester.pumpWidget(
      _app(variant: M3ENavBarVariant.standard, picked: picked),
    );

    final bar = tester.getRect(find.byType(M3EShortNavigationBar));
    expect(bar.bottom, 915);
    expect(_body(tester).bottom, bar.top);
    expect(_bodyPadding(tester), const EdgeInsets.only(top: 24));
    // Labels under the icons.
    final icon = tester.getRect(find.byIcon(Icons.bar_chart));
    final label = tester.getRect(find.text('Stats'));
    expect(label.top, greaterThanOrEqualTo(icon.bottom));

    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(picked, [1]);
    expect(find.text('Page Stats'), findsOneWidget);
  });

  testWidgets("on a wide, short window Material's bar has its labels beside "
      'the icons', (tester) async {
    _window(tester, const Size(915, 412));
    await tester.pumpWidget(_app(variant: M3ENavBarVariant.standard));

    final icon = tester.getRect(find.byIcon(Icons.bar_chart));
    final label = tester.getRect(find.text('Stats'));
    expect(label.left, greaterThanOrEqualTo(icon.right));
    expect(label.center.dy, closeTo(icon.center.dy, 1));
  });

  testWidgets("on a wide window Material's rail sits beside the page, which "
      'no longer sees the start inset', (tester) async {
    _window(
      tester,
      const Size(1280, 800),
      padding: const EdgeInsets.only(left: 30, top: 24, bottom: 20),
    );
    final picked = <int>[];
    await tester.pumpWidget(_app(picked: picked));

    expect(find.byType(M3EShellNavBar), findsNothing);
    final rail = tester.getRect(find.byType(M3EWideNavigationRail));
    expect(rail.left, 0);
    expect(rail.height, 800);
    expect(_body(tester).left, rail.right);
    expect(_body(tester).right, 1280);
    expect(_bodyPadding(tester), const EdgeInsets.only(top: 24, bottom: 20));

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(picked, [2]);
    expect(find.text('Page Settings'), findsOneWidget);
  });

  testWidgets('the rail is on the start side', (tester) async {
    _window(tester, const Size(1280, 800));
    await tester.pumpWidget(_app(textDirection: TextDirection.rtl));

    final rail = tester.getRect(find.byType(M3EWideNavigationRail));
    expect(rail.right, 1280);
    expect(_body(tester).right, rail.left);
    expect(_body(tester).left, 0);
  });

  testWidgets('an expanded rail puts each label beside its icon', (
    tester,
  ) async {
    _window(tester, const Size(1280, 800));
    await tester.pumpWidget(
      _app(type: M3ENavigationSuiteType.wideNavigationRailExpanded),
    );
    await tester.pumpAndSettle();

    final icon = tester.getRect(find.byIcon(Icons.home_outlined));
    final label = tester.getRect(find.text('Home'));
    expect(label.left, greaterThanOrEqualTo(icon.right));
    expect(
      tester.getSize(find.byType(M3EWideNavigationRail)).width,
      greaterThanOrEqualTo(220),
    );
  });

  testWidgets('with no navigation the page fills the window', (tester) async {
    _window(tester, const Size(1280, 800));
    await tester.pumpWidget(_app(type: M3ENavigationSuiteType.none));

    expect(find.byType(M3EWideNavigationRail), findsNothing);
    expect(find.byType(M3EShortNavigationBar), findsNothing);
    expect(find.byType(M3EShellNavBar), findsNothing);
    expect(_body(tester), const Rect.fromLTWH(0, 0, 1280, 800));
  });

  testWidgets('the destinations are selectable tabs, the current one '
      'selected, in the rail and in the bar', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final (size, variant) in [
      (const Size(1280, 800), M3ENavBarVariant.floating),
      (const Size(412, 915), M3ENavBarVariant.standard),
    ]) {
      _window(tester, size);
      await tester.pumpWidget(_app(variant: variant));
      expect(
        find.semantics.byPredicate(
          (node) =>
              node.label == 'Home' &&
              node.role == SemanticsRole.tab &&
              node.flagsCollection.isSelected == Tristate.isTrue,
        ),
        findsOne,
      );
      expect(
        find.semantics.byPredicate(
          (node) =>
              node.label == 'Stats' &&
              node.role == SemanticsRole.tab &&
              node.flagsCollection.isSelected == Tristate.isFalse,
        ),
        findsOne,
      );
    }
    semantics.dispose();
  });

  testWidgets('the page keeps its state as the window changes the '
      'navigation', (tester) async {
    _window(tester, const Size(412, 915));
    const pageKey = ValueKey('page');
    Widget app(M3ENavigationSuiteType? type) => MaterialApp(
      home: M3ENavigationSuiteScaffold(
        currentIndex: 0,
        destinations: _destinations,
        onDestinationSelected: (_) {},
        navigationSuiteType: type,
        body: const _Page(key: pageKey),
      ),
    );
    await tester.pumpWidget(app(null));
    final page = tester.state(find.byKey(pageKey));

    // Unfolded: the rail replaces the floating bar.
    tester.view.physicalSize = const Size(1280, 800) * 2;
    await tester.pump();
    expect(find.byType(M3EWideNavigationRail), findsOneWidget);
    expect(tester.state(find.byKey(pageKey)), same(page));

    for (final type in [
      M3ENavigationSuiteType.shortNavigationBarMedium,
      M3ENavigationSuiteType.none,
      M3ENavigationSuiteType.wideNavigationRailExpanded,
    ]) {
      await tester.pumpWidget(app(type));
      expect(tester.state(find.byKey(pageKey)), same(page), reason: '$type');
    }
  });

  testWidgets("under Material's bar the page sees only the part of the "
      'keyboard the bar does not already lift it above', (tester) async {
    _window(tester, const Size(412, 915));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 2);
    const pageKey = ValueKey('page');
    await tester.pumpWidget(
      MaterialApp(
        home: M3ENavigationSuiteScaffold(
          currentIndex: 0,
          variant: M3ENavBarVariant.standard,
          destinations: _destinations,
          onDestinationSelected: (_) {},
          body: const _Page(key: pageKey),
        ),
      ),
    );
    final page = tester.getRect(find.byKey(pageKey));
    final bar = tester.getRect(find.byType(M3EShortNavigationBar));
    expect(page.bottom, bar.top);
    const keyboardTop = 915 - 300;
    expect(
      MediaQuery.viewInsetsOf(tester.element(find.byKey(pageKey))).bottom,
      page.bottom - keyboardTop,
    );
  });

  testWidgets('follows the window as it is resized', (tester) async {
    _window(tester, const Size(412, 915));
    await tester.pumpWidget(_app());
    expect(find.byType(M3EShellNavBar), findsOneWidget);

    tester.view.physicalSize = const Size(1280, 800) * 2;
    await tester.pump();
    expect(find.byType(M3EShellNavBar), findsNothing);
    expect(find.byType(M3EWideNavigationRail), findsOneWidget);
  });

  testWidgets('meets the tap target, label and contrast guidelines in each '
      'layout', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final (size, variant) in [
      (const Size(412, 915), M3ENavBarVariant.floating),
      (const Size(412, 915), M3ENavBarVariant.standard),
      (const Size(915, 412), M3ENavBarVariant.standard),
      (const Size(1280, 800), M3ENavBarVariant.floating),
    ]) {
      _window(tester, size);
      await tester.pumpWidget(_app(variant: variant));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }
    semantics.dispose();
  });
}

class _Page extends StatefulWidget {
  const _Page({super.key});

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
