import 'package:flutter/foundation.dart';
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

/// Drives an [M3EFloatingFabMenu] pumped by [_pumpFabMenu].
class _FabMenuHarness {
  _FabMenuHarness(this.expanded);

  bool expanded;
  int toggles = 0;
  late StateSetter rebuild;

  void setExpanded(bool value) => rebuild(() => expanded = value);
}

List<M3EFabMenuAction> _fabActions() => [
  M3EFabMenuAction(label: 'New Note', icon: Icons.edit_outlined, onTap: () {}),
  M3EFabMenuAction(
    label: 'Scan',
    icon: Icons.qr_code_scanner_rounded,
    onTap: () {},
  ),
];

/// Pumps an [M3EFloatingFabMenu] where it belongs: at the bottom end of a
/// [Stack] over the content. Its button flips the harness's `expanded`.
Future<_FabMenuHarness> _pumpFabMenu(
  WidgetTester tester, {
  bool expanded = false,
  List<M3EFabMenuAction>? actions,
  bool disableAnimations = false,
}) async {
  final harness = _FabMenuHarness(expanded);
  await tester.pumpWidget(
    MaterialApp(
      theme: M3ETheme.light(),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: disableAnimations),
          child: Scaffold(
            body: Stack(
              children: [
                const SizedBox.expand(),
                Align(
                  alignment: AlignmentDirectional.bottomEnd,
                  child: StatefulBuilder(
                    builder: (context, setState) {
                      harness.rebuild = setState;
                      return M3EFloatingFabMenu(
                        expanded: harness.expanded,
                        onToggle: () {
                          harness.toggles++;
                          setState(() => harness.expanded = !harness.expanded);
                        },
                        actions: actions ?? _fabActions(),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  return harness;
}

/// The toggle button's container, inside its fixed 64dp slot.
Finder _fabContainer() => find.descendant(
  of: find.byType(M3EToggleFab),
  matching: find.byType(Material),
);

double _fabCornerRadius(WidgetTester tester) {
  final shape =
      tester.widget<Material>(_fabContainer()).shape! as RoundedRectangleBorder;
  return (shape.borderRadius as BorderRadius).topLeft.x;
}

/// The color [finder]'s text or icon glyph is painted with.
Color? _glyphColor(WidgetTester tester, Finder finder) => tester
    .widget<RichText>(
      find.descendant(of: finder, matching: find.byType(RichText)),
    )
    .text
    .style
    ?.color;

void main() {
  testWidgets('M3ETheme registers M3ETypography and semantic surfaces', (
    tester,
  ) async {
    late M3ETypography typography;
    late ColorScheme scheme;
    final theme = M3ETheme.light(useDynamicColor: false);

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Builder(
          builder: (context) {
            typography = context.m3eTypography;
            scheme = Theme.of(context).colorScheme;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    // The theme carries the extension, and context.m3eTypography reads it
    // rather than building its fallback from the text theme.
    final registered = theme.extension<M3ETypography>();
    expect(registered, isNotNull);
    expect(identical(typography, registered), isTrue);
    // It is the typography M3ETheme builds: the kit's text theme without the
    // scheme's text colours the text theme takes.
    final built = M3ETypography.from(M3ETextTheme.build());
    expect(typography.amountInput, built.amountInput);
    expect(typography.amountInput.fontSize, 36);
    expect(typography.amountInput.color, isNull);
    expect(typography.listTitle, built.listTitle);
    expect(typography.body, built.body);

    // The semantic surfaces are the scheme's roles, as the KMP kit's
    // M3EExtendedColors.
    expect(scheme.heroSurface, scheme.primaryFixed);
    expect(scheme.onHeroSurface, scheme.onPrimaryFixed);
    expect(scheme.accentCardSurface, scheme.tertiaryFixed);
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

  group('M3EFloatingFabMenu', () {
    testWidgets('renders arbitrary action items', (tester) async {
      var called = false;
      const teal = Color(0xFF00695C);
      const white = Color(0xFFFFFFFF);
      await _pumpFabMenu(
        tester,
        expanded: true,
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
            backgroundColor: teal,
            foregroundColor: white,
          ),
        ],
      );
      final cs = Theme.of(tester.element(find.byType(M3EFabMenu))).colorScheme;
      Material itemMaterial(String label) => tester.widget<Material>(
        find
            .ancestor(of: find.text(label), matching: find.byType(Material))
            .first,
      );

      // Items default to primaryContainer with onPrimaryContainer content;
      // an action's colors become the item's container and content colors.
      expect(itemMaterial('New Note').color, cs.primaryContainer);
      expect(_glyphColor(tester, find.text('New Note')), cs.onPrimaryContainer);
      expect(
        _glyphColor(tester, find.byIcon(Icons.edit_outlined)),
        cs.onPrimaryContainer,
      );
      expect(itemMaterial('Scan').color, teal);
      expect(_glyphColor(tester, find.text('Scan')), white);

      await tester.tap(find.text('New Note'));
      expect(called, isTrue);
    });

    testWidgets('keeps the FAB margins and stacks the items above the button', (
      tester,
    ) async {
      await _pumpFabMenu(tester, expanded: true);
      final screen = tester.getRect(find.byType(Scaffold));
      final button = tester.getRect(find.byType(M3EToggleFab));
      final items = find.byType(M3EFabMenuItem);
      final newNote = tester.getRect(items.at(0));
      final scan = tester.getRect(items.at(1));

      // 16dp from the end and below the button.
      expect(button.right, screen.right - 16);
      expect(button.bottom, screen.bottom - 16);
      // End-aligned 56dp pills, 4dp apart, ending 8dp above the button.
      expect(newNote.height, 56);
      expect(scan.height, 56);
      expect(newNote.right, button.right);
      expect(scan.right, button.right);
      expect(scan.top - newNote.bottom, 4);
      expect(button.top - scan.bottom, 8);
      // 24dp start and end padding, a 24dp icon and 8dp before the label.
      final label = tester.getSize(find.text('New Note'));
      expect(newNote.width, 24 + 24 + 8 + label.width + 24);
    });

    testWidgets(
      'hides the items while collapsed and shows them once expanded',
      (tester) async {
        final harness = await _pumpFabMenu(tester);
        final items = find.byType(M3EFabMenuItem);
        expect(items, findsNWidgets(2));
        for (var i = 0; i < 2; i++) {
          expect(tester.getSize(items.at(i)).width, 0);
        }
        expect(find.text('New Note').hitTestable(), findsNothing);
        expect(find.text('Scan').hitTestable(), findsNothing);

        harness.setExpanded(true);
        await tester.pumpAndSettle();
        expect(find.text('New Note').hitTestable(), findsOneWidget);
        expect(find.text('Scan').hitTestable(), findsOneWidget);

        harness.setExpanded(false);
        await tester.pumpAndSettle();
        expect(find.text('New Note').hitTestable(), findsNothing);
        expect(find.text('Scan').hitTestable(), findsNothing);
        for (var i = 0; i < 2; i++) {
          expect(tester.getSize(items.at(i)).width, 0);
        }
      },
    );

    testWidgets('reveals the items one at a time from the bottom up', (
      tester,
    ) async {
      final harness = await _pumpFabMenu(
        tester,
        actions: [
          for (final label in ['Top', 'Middle', 'Bottom'])
            M3EFabMenuAction(label: label, icon: Icons.add, onTap: () {}),
        ],
      );
      final items = find.byType(M3EFabMenuItem);

      harness.setExpanded(true);
      var bottomOpenedFirst = false;
      for (var frame = 0; frame < 30; frame++) {
        await tester.pump(const Duration(milliseconds: 8));
        final open = [
          for (var i = 0; i < 3; i++) tester.getSize(items.at(i)).width > 0,
        ];
        // An item never opens before the ones below it.
        expect((open[0] && !open[1]) || (open[1] && !open[2]), isFalse);
        if (open[2] && !open[0]) bottomOpenedFirst = true;
      }
      expect(bottomOpenedFirst, isTrue);
      await tester.pumpAndSettle();
    });

    testWidgets('the button calls onToggle', (tester) async {
      final harness = await _pumpFabMenu(tester);

      await tester.tap(find.byType(M3EToggleFab));
      await tester.pumpAndSettle();
      expect(harness.toggles, 1);
      expect(find.text('Scan').hitTestable(), findsOneWidget);

      await tester.tap(find.byType(M3EToggleFab));
      await tester.pumpAndSettle();
      expect(harness.toggles, 2);
      expect(find.text('Scan').hitTestable(), findsNothing);
    });

    testWidgets('the button is a 64dp FAB closed and a 56dp round close '
        'button open', (tester) async {
      final harness = await _pumpFabMenu(tester);
      final cs = Theme.of(tester.element(find.byType(M3EFabMenu))).colorScheme;
      Material container() => tester.widget<Material>(_fabContainer());

      expect(tester.getSize(find.byType(M3EToggleFab)), const Size(64, 64));
      expect(tester.getSize(_fabContainer()), const Size(64, 64));
      expect(_fabCornerRadius(tester), 22);
      expect(container().color, isSameColorAs(cs.primaryContainer));
      expect(container().elevation, 6);
      expect(
        tester.getSize(find.byIcon(Icons.add_rounded)),
        const Size(24, 24),
      );
      expect(
        _glyphColor(tester, find.byIcon(Icons.add_rounded)),
        isSameColorAs(cs.onPrimaryContainer),
      );

      harness.setExpanded(true);
      await tester.pumpAndSettle();
      // The slot keeps its size; the close button sits in its top end corner.
      expect(tester.getSize(find.byType(M3EToggleFab)), const Size(64, 64));
      expect(tester.getSize(_fabContainer()), const Size(56, 56));
      expect(
        tester.getTopRight(_fabContainer()),
        tester.getTopRight(find.byType(M3EToggleFab)),
      );
      expect(_fabCornerRadius(tester), 28);
      expect(container().color, isSameColorAs(cs.primary));
      expect(find.byIcon(Icons.add_rounded), findsNothing);
      expect(
        tester.getSize(find.byIcon(Icons.close_rounded)),
        const Size(20, 20),
      );
      expect(
        _glyphColor(tester, find.byIcon(Icons.close_rounded)),
        isSameColorAs(cs.onPrimary),
      );
    });

    testWidgets('labels the button and only exposes the shown items', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final harness = await _pumpFabMenu(tester);

      expect(
        tester.getSemantics(find.bySemanticsLabel('Quick actions')),
        isSemantics(
          // Compose's toggleable and Surface(onClick) set no role.
          isButton: false,
          hasTapAction: true,
          hasCheckedState: true,
          isChecked: false,
        ),
      );
      expect(find.bySemanticsLabel('New Note'), findsNothing);

      harness.setExpanded(true);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Quick actions'), findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Close actions')),
        isSemantics(
          isButton: false,
          hasTapAction: true,
          hasCheckedState: true,
          isChecked: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('New Note')),
        isSemantics(isButton: false, hasTapAction: true),
      );
      semantics.dispose();
    });

    testWidgets('jumps to the end state when animations are disabled', (
      tester,
    ) async {
      final harness = await _pumpFabMenu(tester, disableAnimations: true);

      harness.setExpanded(true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.getSize(_fabContainer()), const Size(56, 56));
      expect(find.text('New Note').hitTestable(), findsOneWidget);
      expect(find.text('Scan').hitTestable(), findsOneWidget);

      harness.setExpanded(false);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.getSize(_fabContainer()), const Size(64, 64));
      expect(find.text('New Note').hitTestable(), findsNothing);
    });

    testWidgets('disposes every animation it creates', (tester) async {
      final live = <Object>{};
      void track(ObjectEvent event) {
        final object = event.object;
        if (object is! CurvedAnimation && object is! AnimationController) {
          return;
        }
        if (event is ObjectCreated) live.add(object);
        if (event is ObjectDisposed) live.remove(object);
      }

      FlutterMemoryAllocations.instance.addListener(track);
      addTearDown(
        () => FlutterMemoryAllocations.instance.removeListener(track),
      );

      final harness = await _pumpFabMenu(tester);
      for (var i = 0; i < 4; i++) {
        harness.setExpanded(!harness.expanded);
        await tester.pumpAndSettle();
      }
      // Ripples on the button and an item.
      await tester.tap(find.byType(M3EToggleFab));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New Note'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());

      expect(live, isEmpty, reason: '${live.length} animations leaked');
    });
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
      expect(find.byType(M3EShortNavigationBar), findsNothing);
    });

    testWidgets('standard shows the short navigation bar', (tester) async {
      final selections = <int>[];
      await tester.pumpWidget(host(M3ENavBarVariant.standard, selections));

      expect(find.byType(ExpressiveFloatingNavBar), findsNothing);
      expect(find.byType(M3EShortNavigationBar), findsOneWidget);
      expect(find.byType(M3EShortNavigationBarItem), findsNWidgets(3));

      await tester.tap(find.text('Settings'));
      expect(selections, [2]);
    });
  });
}
