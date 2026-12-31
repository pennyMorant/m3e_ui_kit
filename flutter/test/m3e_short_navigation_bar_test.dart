import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

const _destinations = [
  M3ENavDestination(
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_filled,
    label: 'Home',
  ),
  M3ENavDestination(
    icon: Icons.explore_outlined,
    selectedIcon: Icons.explore,
    label: 'Explore',
  ),
  M3ENavDestination(
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    label: 'Settings',
  ),
];

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);

/// An app with [bar] as its Scaffold's bottom bar, under a system [inset].
Widget _app(
  Widget bar, {
  EdgeInsets inset = EdgeInsets.zero,
  TextDirection textDirection = TextDirection.ltr,
}) {
  return MaterialApp(
    theme: _theme,
    home: Directionality(
      textDirection: textDirection,
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(padding: inset, viewPadding: inset),
          child: Scaffold(bottomNavigationBar: bar),
        ),
      ),
    ),
  );
}

/// A bar over [_destinations] that keeps its own selection, records taps in
/// [taps], and shows each item's selected icon when it's selected, like
/// [M3ENavBar] does.
Widget _statefulBar({
  required List<int> taps,
  int initialIndex = 0,
  M3EShortNavigationBarArrangement arrangement =
      M3EShortNavigationBarArrangement.equalWeight,
  M3ENavigationItemIconPosition iconPosition =
      M3ENavigationItemIconPosition.top,
  Set<int> disabled = const {},
  String? Function(int index)? tooltip,
}) {
  var index = initialIndex;
  return StatefulBuilder(
    builder: (context, setState) => M3EShortNavigationBar(
      arrangement: arrangement,
      children: [
        for (final (i, destination) in _destinations.indexed)
          M3EShortNavigationBarItem(
            selected: i == index,
            onTap: () {
              taps.add(i);
              setState(() => index = i);
            },
            icon: Icon(
              i == index ? destination.selectedIcon : destination.icon,
            ),
            label: Text(destination.label),
            iconPosition: iconPosition,
            enabled: !disabled.contains(i),
            tooltip: tooltip?.call(i),
          ),
      ],
    ),
  );
}

Finder _item(int index) => find.byType(M3EShortNavigationBarItem).at(index);

void main() {
  testWidgets('M3ENavBar standard shows the short navigation bar with the '
      'selected icon for the selected destination', (tester) async {
    await tester.pumpWidget(
      _app(
        M3ENavBar(
          currentIndex: 1,
          destinations: _destinations,
          onDestinationSelected: (_) {},
          variant: M3ENavBarVariant.standard,
        ),
      ),
    );

    expect(find.byType(M3EShortNavigationBar), findsOneWidget);
    expect(find.byType(M3EShortNavigationBarItem), findsNWidgets(3));
    for (final destination in _destinations) {
      expect(find.text(destination.label), findsOneWidget);
    }
    // Selected: the selected icon only. Others: the regular icon only.
    expect(find.byIcon(Icons.explore), findsOneWidget);
    expect(find.byIcon(Icons.explore_outlined), findsNothing);
    expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    expect(find.byIcon(Icons.home_filled), findsNothing);
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
  });

  testWidgets('M3ENavBar standard reports the tapped destination', (
    tester,
  ) async {
    final selections = <int>[];
    await tester.pumpWidget(
      _app(
        M3ENavBar(
          currentIndex: 0,
          destinations: _destinations,
          onDestinationSelected: selections.add,
          variant: M3ENavBarVariant.standard,
        ),
      ),
    );

    await tester.tap(find.text('Settings'));
    await tester.tap(find.byIcon(Icons.explore_outlined));
    expect(selections, [2, 1]);
  });

  testWidgets('disposes its spring when removed mid-animation', (tester) async {
    await tester.pumpWidget(_app(_statefulBar(taps: [])));
    await tester.tap(find.text('Settings'));
    await tester.pump(const Duration(milliseconds: 50));

    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('items are selectable tabs named by their label', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        _statefulBar(
          taps: [],
          disabled: {2},
          tooltip: (i) => i == 1 ? 'Browse' : null,
        ),
      ),
    );

    expect(
      tester.getSemantics(_item(0)),
      isSemantics(
        label: 'Home',
        role: SemanticsRole.tab,
        isSelected: true,
        hasSelectedState: true,
        hasTapAction: true,
        isEnabled: true,
        hasEnabledState: true,
        isFocusable: true,
      ),
    );
    expect(
      tester.getSemantics(_item(1)),
      isSemantics(
        label: 'Explore',
        tooltip: 'Browse',
        role: SemanticsRole.tab,
        isSelected: false,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(_item(2)),
      isSemantics(
        label: 'Settings',
        role: SemanticsRole.tab,
        isSelected: false,
        isEnabled: false,
        hasEnabledState: true,
        hasTapAction: false,
      ),
    );

    // The semantic tap selects the item.
    tester.semantics.tap(find.semantics.byLabel('Explore'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(_item(1)),
      isSemantics(label: 'Explore', isSelected: true),
    );
    semantics.dispose();
  });

  testWidgets('a disabled item ignores taps', (tester) async {
    final taps = <int>[];
    await tester.pumpWidget(_app(_statefulBar(taps: taps, disabled: {2})));

    await tester.tap(find.text('Settings'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(taps, isEmpty);
    expect(find.byIcon(Icons.home_filled), findsOneWidget);
  });
}
