import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

const _destinations = [
  ExpressiveNavBarDestination(
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_filled,
    label: 'Home',
  ),
  ExpressiveNavBarDestination(
    icon: Icons.explore_outlined,
    selectedIcon: Icons.explore,
    label: 'Explore',
  ),
  ExpressiveNavBarDestination(
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    label: 'Settings',
  ),
];

/// Left edge of the sliding indicator pill inside the navbar.
double _pillLeft(WidgetTester tester) {
  final pill = find.descendant(
    of: find.byType(ExpressiveFloatingNavBar),
    matching: find.byType(Positioned),
  );
  return tester.widget<Positioned>(pill.first).left!;
}

void main() {
  testWidgets('M3ETheme registers M3ETypography and semantic surfaces', (
    tester,
  ) async {
    late M3ETypography typography;
    late Color heroSurface;

    await tester.pumpWidget(
      MaterialApp(
        theme: M3ETheme.light(),
        home: Builder(
          builder: (context) {
            typography = context.m3eTypography;
            heroSurface = Theme.of(context).colorScheme.heroSurface;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(typography.amountInput.fontSize, 36);
    expect(heroSurface, isNotNull);
  });

  testWidgets('ExpressiveFloatingNavBar drags and commits only on release', (
    tester,
  ) async {
    final selections = <int>[];
    const items = [
      ExpressiveNavBarDestination(
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_filled,
        label: 'Home',
      ),
      ExpressiveNavBarDestination(
        icon: Icons.explore_outlined,
        selectedIcon: Icons.explore,
        label: 'Explore',
      ),
      ExpressiveNavBarDestination(
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings,
        label: 'Settings',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: M3ETheme.light(),
        home: Scaffold(
          body: Center(
            child: ExpressiveFloatingNavBar(
              currentIndex: 0,
              destinations: items,
              onDestinationSelected: selections.add,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final rect = tester.getRect(find.byType(ExpressiveFloatingNavBar));
    final gesture = await tester.startGesture(
      Offset(rect.left + 32, rect.center.dy),
    );
    await gesture.moveTo(Offset(rect.right - 24, rect.center.dy));
    await tester.pump();
    expect(selections, isEmpty);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(selections, [2]);
  });

  testWidgets(
    'M3EConfirmButton transitions cleanly across idle/loading/success',
    (tester) async {
      var tapped = false;
      var state = M3EConfirmButtonState.idle;
      late StateSetter rebuild;

      await tester.pumpWidget(
        MaterialApp(
          theme: M3ETheme.light(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                rebuild = setState;
                return M3EConfirmButton(
                  label: 'Save',
                  loadingLabel: 'Saving...',
                  successLabel: 'Done',
                  state: state,
                  onPressed: () => tapped = true,
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      expect(tapped, isTrue);

      rebuild(() => state = M3EConfirmButtonState.loading);
      await tester.pump();
      expect(find.text('Saving...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      rebuild(() => state = M3EConfirmButtonState.success);
      await tester.pumpAndSettle();
      expect(find.text('Done'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('M3ESegmentedCardList skips hidden SizedBox.shrink slots', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: M3ETheme.dark(),
        home: const Scaffold(
          body: M3ESegmentedCardList(
            title: 'Section',
            children: [
              ListTile(leading: M3EIconBadge(Icons.star), title: Text('One')),
              SizedBox.shrink(),
              ListTile(leading: M3EIconBadge(Icons.bolt), title: Text('Two')),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Section'), findsOneWidget);
    expect(find.text('One'), findsOneWidget);
    expect(find.text('Two'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('M3EFloatingFabMenu renders arbitrary action items', (
    tester,
  ) async {
    var called = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: M3ETheme.light(),
        home: Scaffold(
          floatingActionButton: M3EFloatingFabMenu(
            expanded: true,
            onToggle: () {},
            actions: [
              M3EFabMenuAction(
                label: 'New Note',
                icon: Icons.edit_outlined,
                onTap: () => called = true,
              ),
              M3EFabMenuAction(
                label: 'Scan',
                icon: Icons.qr_code_scanner_rounded,
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('New Note'));
    expect(called, isTrue);
  });

  testWidgets(
    'ExpressiveFloatingNavBar animates an external index change from the '
    'slot the pill is resting on',
    (tester) async {
      var index = 0;
      late StateSetter rebuild;
      await tester.pumpWidget(
        MaterialApp(
          theme: M3ETheme.light(),
          home: Scaffold(
            body: Center(
              child: StatefulBuilder(
                builder: (context, setState) {
                  rebuild = setState;
                  return ExpressiveFloatingNavBar(
                    currentIndex: index,
                    destinations: _destinations,
                    onDestinationSelected: (i) => setState(() => index = i),
                    style: const ExpressiveNavBarStyle(
                      showSelectedLabel: false,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final slot0 = _pillLeft(tester);

      await tester.tap(find.byTooltip('Explore'));
      await tester.pumpAndSettle();
      final slot1 = _pillLeft(tester);
      expect(slot1, greaterThan(slot0));

      // A programmatic change (e.g. a PageView swipe) must start from slot 1,
      // not jump back to slot 0 where the previous tap animation began.
      rebuild(() => index = 2);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(_pillLeft(tester), greaterThanOrEqualTo(slot1));

      await tester.pumpAndSettle();
      expect(_pillLeft(tester), greaterThan(slot1));
    },
  );

  testWidgets(
    'ExpressiveFloatingNavBar exposes the current destination as selected '
    'even when labels are hidden',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          theme: M3ETheme.light(),
          home: Scaffold(
            body: Center(
              child: ExpressiveFloatingNavBar(
                currentIndex: 1,
                destinations: _destinations,
                onDestinationSelected: (_) {},
                style: const ExpressiveNavBarStyle(showSelectedLabel: false),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Explore')).first),
        isSemantics(isSelected: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Home')).first),
        isSemantics(isSelected: false),
      );
      semantics.dispose();
    },
  );

  testWidgets('M3EFloatingFabMenu disposes every animation it creates', (
    tester,
  ) async {
    final live = <Object>{};
    void track(ObjectEvent event) {
      if (event.object is! CurvedAnimation) return;
      if (event is ObjectCreated) live.add(event.object);
      if (event is ObjectDisposed) live.remove(event.object);
    }

    FlutterMemoryAllocations.instance.addListener(track);
    addTearDown(() => FlutterMemoryAllocations.instance.removeListener(track));

    var expanded = false;
    late StateSetter rebuild;
    await tester.pumpWidget(
      MaterialApp(
        theme: M3ETheme.light(),
        home: Scaffold(
          floatingActionButton: StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return M3EFloatingFabMenu(
                expanded: expanded,
                onToggle: () {},
                actions: [
                  M3EFabMenuAction(
                    label: 'New Note',
                    icon: Icons.edit_outlined,
                    onTap: () {},
                  ),
                  M3EFabMenuAction(
                    label: 'Scan',
                    icon: Icons.qr_code_scanner_rounded,
                    onTap: () {},
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    for (var i = 0; i < 4; i++) {
      rebuild(() => expanded = !expanded);
      await tester.pumpAndSettle();
    }
    await tester.pumpWidget(const SizedBox.shrink());

    expect(live, isEmpty, reason: '${live.length} CurvedAnimations leaked');
  });

  group('M3EHaptics', () {
    late List<Object?> vibrations;
    var now = DateTime(2026);

    setUp(() {
      vibrations = [];
      now = DateTime(2026);
      M3EHaptics.enabled = true;
      M3EHaptics.resetThrottle();
      M3EHaptics.clock = () => now;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'HapticFeedback.vibrate') {
              vibrations.add(call.arguments);
            }
            return null;
          });
    });

    tearDown(() {
      M3EHaptics.enabled = true;
      M3EHaptics.clock = DateTime.now;
      M3EHaptics.resetThrottle();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    test('drops haptics closer together than 55ms, like the KMP kit', () {
      M3EHaptics.selectionClick();
      now = now.add(const Duration(milliseconds: 54));
      M3EHaptics.lightImpact();
      now = now.add(const Duration(milliseconds: 1));
      M3EHaptics.mediumImpact();

      expect(vibrations, [
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.mediumImpact',
      ]);
    });

    test('plays nothing while disabled', () {
      M3EHaptics.enabled = false;
      M3EHaptics.heavyImpact();
      expect(vibrations, isEmpty);
    });
  });

  test('M3EEasing uses the control points of Compose EaseOut/InCubic', () {
    expect(M3EEasing.easeOutCubic, const Cubic(0.33, 1.0, 0.68, 1.0));
    expect(M3EEasing.easeInCubic, const Cubic(0.32, 0.0, 0.67, 0.0));
    // Flutter's same-named curve differs, which is why the kit avoids it.
    expect(
      M3EEasing.easeOutCubic.transform(0.2),
      isNot(closeTo(Curves.easeOutCubic.transform(0.2), 0.01)),
    );
  });

  testWidgets('M3ECurrencyText slides the new value in and only fades the '
      'old one out', (tester) async {
    Widget build(String value) => MaterialApp(
      theme: M3ETheme.light(),
      home: Scaffold(
        body: M3ECurrencyText(
          formatted: value,
          style: const TextStyle(fontSize: 24),
          color: Colors.black,
        ),
      ),
    );

    await tester.pumpWidget(build('12.00'));
    await tester.pumpWidget(build('15.00'));
    await tester.pump(const Duration(milliseconds: 60));

    // Only SlideTransitions inside the switcher, not the route's own.
    Finder slideAbove(String wholePart) => find.ancestor(
      of: find.textContaining(wholePart),
      matching: find.descendant(
        of: find.byType(M3ECurrencyText),
        matching: find.byType(SlideTransition),
      ),
    );
    expect(find.textContaining('12'), findsOneWidget);
    expect(slideAbove('15'), findsOneWidget);
    expect(slideAbove('12'), findsNothing);
    await tester.pumpAndSettle();
  });

  group('M3ENavBar', () {
    Widget host(M3ENavBarVariant? variant, List<int> selections) => MaterialApp(
      theme: M3ETheme.light(),
      home: Scaffold(
        bottomNavigationBar: variant == null
            ? M3ENavBar(
                currentIndex: 0,
                destinations: _destinations,
                onDestinationSelected: selections.add,
              )
            : M3ENavBar(
                currentIndex: 0,
                destinations: _destinations,
                onDestinationSelected: selections.add,
                variant: variant,
              ),
      ),
    );

    testWidgets('defaults to the floating bar', (tester) async {
      await tester.pumpWidget(host(null, []));
      expect(find.byType(ExpressiveFloatingNavBar), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('standard shows the official NavigationBar', (tester) async {
      final selections = <int>[];
      await tester.pumpWidget(host(M3ENavBarVariant.standard, selections));

      expect(find.byType(ExpressiveFloatingNavBar), findsNothing);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(3));

      await tester.tap(find.text('Settings'));
      expect(selections, [2]);
    });
  });
}
