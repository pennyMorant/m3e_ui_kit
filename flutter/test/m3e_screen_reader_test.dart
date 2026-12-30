// What screen readers are told of the kit's components, as the KMP kit's
// (kmp/m3e-uikit/.../ui/M3EScreenReaderUiTest.kt): titles that are
// headings, a value with each bar, a word for each wait, a search key, and
// progress that is a node of its own and full past its end.

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child) => MaterialApp(
  theme: M3ETheme.light(useDynamicColor: false),
  home: Scaffold(body: child),
);

void main() {
  testWidgets('form card and card list titles are headings', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            const M3EFormCard(title: 'Account', child: Text('Body')),
            M3ESegmentedCardList(
              title: 'General',
              children: [M3ESettingRow(title: 'Row', onTap: () {})],
            ),
          ],
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Account')),
      isSemantics(isHeader: true),
    );
    expect(
      tester.getSemantics(find.text('General')),
      isSemantics(isHeader: true),
    );
    expect(
      tester.getSemantics(find.text('Body')),
      isSemantics(isHeader: false),
    );
    handle.dispose();
  });

  testWidgets('the form card is a Material, so ink on it shows, as on the '
      'KMP card\'s Surface', (tester) async {
    await tester.pumpWidget(
      _app(
        M3EFormCard(
          title: 'Account',
          child: InkWell(onTap: () {}, child: const Text('Row')),
        ),
      ),
    );
    final ink = Material.of(tester.element(find.text('Row')));
    final card = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(M3EFormCard),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(ink.color, card.color);
    expect(
      find.ancestor(
        of: find.byWidget(card),
        matching: find.byType(M3EFormCard),
      ),
      findsOneWidget,
    );
    expect(
      (ink as RenderObject).paintBounds.size,
      tester.getSize(find.byWidget(card)),
    );
  });

  testWidgets('the bottom sheet\'s title is a heading', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showM3EBottomSheet<void>(
              context,
              title: 'Filters',
              builder: (_) => const Text('Body'),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Filters')),
      isSemantics(isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('the bottom sheet opens on the root navigator, over a tab\'s', (
    tester,
  ) async {
    // A shell whose tab has a navigator of its own, under a bar.
    await tester.pumpWidget(
      MaterialApp(
        theme: M3ETheme.light(useDynamicColor: false),
        home: Scaffold(
          bottomNavigationBar: const SizedBox(height: 80, child: Text('Bar')),
          body: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (context) => TextButton(
                onPressed: () => showM3EBottomSheet<void>(
                  context,
                  title: 'Filters',
                  builder: (_) => const Text('Body'),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final root = tester.state<NavigatorState>(find.byType(Navigator).first);
    expect(Navigator.of(tester.element(find.text('Filters'))), same(root));
    // Over the bar, which the tab's navigator does not cover.
    expect(
      tester
          .getRect(find.byType(BottomSheet))
          .contains(tester.getCenter(find.text('Bar'))),
      isTrue,
    );
  });

  testWidgets('each bar says its amount as its value', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        M3ECapsuleBarChart(
          data: const [
            M3EBarDatum(label: 'Mon', value: 1, formattedValue: r'$12'),
            M3EBarDatum(label: 'Tue', value: 2, formattedValue: r'$30'),
          ],
          selectedIndex: 0,
          onSelected: (_) {},
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Tue')),
      isSemantics(
        label: 'Tue',
        value: r'$30',
        isInMutuallyExclusiveGroup: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Mon').last),
      isSemantics(
        label: 'Mon',
        value: r'$12',
        isInMutuallyExclusiveGroup: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('the page skeleton is one node that says it is in progress', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(const SizedBox(height: 600, child: M3EPageSkeleton())),
    );
    expect(find.bySemanticsLabel(RegExp('.')), findsNothing);
    final node = tester.getSemantics(find.byType(M3EPageSkeleton));
    expect(node, isSemantics(value: 'In progress'));
    expect(node.childrenCount, 0);
    handle.dispose();
  });

  testWidgets('the search field has a search key that calls onSearch and '
      'keeps the keyboard', (tester) async {
    final searched = <String>[];
    await tester.pumpWidget(
      _app(
        M3ESearchBar(query: 'rent', onChanged: (_) {}, onSearch: searched.add),
      ),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.textInputAction, TextInputAction.search);
    // A word corrected as a result is tapped would change the results.
    expect(field.autocorrect, isFalse);
    await tester.showKeyboard(find.byType(TextField));
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(searched, ['rent']);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('the linear progress is a node of its own in a parent whose '
      'texts merge into it, as the ring is', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        // As a pressable card: a node of its own, its texts merged in.
        Semantics(
          container: true,
          child: Column(
            children: [
              const Text('Budget'),
              M3EGappedLinearProgress(value: 0.62),
            ],
          ),
        ),
      ),
    );
    // Its own node, which the title does not join; the title is its
    // parent's.
    final node = find.semantics.byValue('62%').evaluate().single;
    expect(node.label, '');
    expect(node.parent!.label, 'Budget');
    handle.dispose();
  });

  for (final (name, progress) in <(String, Widget Function(double))>[
    ('linear', (v) => M3EGappedLinearProgress(value: v)),
    ('ring', (v) => M3EAnimatedRingProgress(value: v)),
  ]) {
    testWidgets('the $name progress is full past its end, as the KMP '
        'kit\'s, and empty for NaN', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (value, said) in [
        (double.infinity, '100%'),
        (double.nan, '0%'),
        (double.negativeInfinity, '0%'),
      ]) {
        await tester.pumpWidget(_app(Center(child: progress(value))));
        expect(
          find.bySemanticsLabel(RegExp('.')).evaluate().isEmpty &&
              find.semantics.byValue(said).evaluate().isNotEmpty,
          isTrue,
          reason: '$value',
        );
      }
      handle.dispose();
    });
  }

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('the confirm dialog\'s route is named by its title, as the '
        'KMP dialog\'s pane title, but on iOS (${platform.name})', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = platform;
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showM3EConfirmDialog(
                context,
                title: 'Delete entry?',
                message: 'This cannot be undone.',
                confirmLabel: 'Delete',
                cancelLabel: 'Cancel',
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final names = find.semantics
          .byFlag(SemanticsFlag.namesRoute)
          .evaluate()
          .map((node) => node.label)
          .toList();
      expect(
        names,
        platform == TargetPlatform.iOS ? isEmpty : ['Delete entry?'],
      );
      expect(find.bySemanticsLabel('Alert'), findsNothing);
      handle.dispose();
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
