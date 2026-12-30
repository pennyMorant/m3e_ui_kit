// Renders each example of doc_snippets_controls.dart and works it once, so
// the guide shows code that compiles and does what the text says.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'doc_snippets_controls.dart' as snippets;

Widget _app(Widget body) => MaterialApp(
  theme: M3ETheme.light(useDynamicColor: false),
  home: Scaffold(body: body),
);

Future<void> _show(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(_app(SingleChildScrollView(child: child)));
  await tester.pumpAndSettle();
}

void main() {
  setUp(M3EHaptics.resetThrottle);

  testWidgets('step slider card', (tester) async {
    await _show(tester, const snippets.StepSliderCardDemo());
    expect(find.text('Monthly budget'), findsOneWidget);
    expect(find.text(r'$500'), findsOneWidget);
    final track = tester.getRect(find.byType(Slider));
    await tester.tapAt(track.centerRight - const Offset(1, 0));
    await tester.pumpAndSettle();
    expect(find.text(r'$1000'), findsOneWidget);
    expect(tester.widget<Slider>(find.byType(Slider)).divisions, 10);
  });

  testWidgets('setting rows', (tester) async {
    var opened = 0;
    await _show(
      tester,
      snippets.SettingRowsDemo(openCurrencyPicker: () => opened++),
    );
    await tester.tap(find.text('Currency'));
    expect(opened, 1);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    await tester.tap(find.text('Daily reminder'));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(find.byType(M3ESettingRow), findsOneWidget);
    expect(find.byType(M3EToggleRow), findsOneWidget);
  });

  testWidgets('search bar', (tester) async {
    await _show(tester, const snippets.SearchBarDemo());
    expect(find.text('Search entries'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'coffee');
    await tester.pump();
    expect(find.text('Search entries'), findsNothing);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    expect(find.text('Search entries'), findsOneWidget);
    expect(find.byType(M3ESearchBar), findsOneWidget);
  });

  testWidgets('search view', (tester) async {
    await _show(tester, const snippets.SearchViewDemo());
    await tester.tap(find.text('Search places'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vienna'));
    await tester.pumpAndSettle();
    expect(find.text('Berlin'), findsNothing);
    expect(find.text('Vienna'), findsOneWidget);
  });

  testWidgets('carousel', (tester) async {
    final handle = tester.ensureSemantics();
    await _show(
      tester,
      const SizedBox(
        width: 380,
        child: snippets.CarouselDemo(
          albums: ['Coast', 'Forest', 'Desert', 'Glacier', 'Canyon'],
        ),
      ),
    );
    // Large, medium and small: the last has its name, though its caption has
    // faded.
    for (final album in ['Coast', 'Forest', 'Desert']) {
      expect(find.semantics.byLabel(album), findsOne);
    }
    handle.dispose();
  });

  testWidgets('bottom sheet', (tester) async {
    final sorted = <String>[];
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => snippets.chooseSort(context, sorted.add),
            child: const Text('Sort'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();
    expect(find.text('Sort by'), findsOneWidget);
    await tester.tap(find.text('Amount'));
    await tester.pumpAndSettle();
    expect(sorted, ['amount']);
    expect(find.text('Sort by'), findsNothing);

    // Dismissed: nothing to sort by.
    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(400, 20));
    await tester.pumpAndSettle();
    expect(sorted, ['amount']);
  });

  testWidgets('floating snack bar', (tester) async {
    var undone = 0;
    await tester.pumpWidget(
      _app(snippets.FloatingSnackBarDemo(undo: () => undone++)),
    );
    expect(find.text('Entry saved'), findsOneWidget);
    // At the bottom, 96dp up.
    final card = tester.getRect(
      find
          .descendant(
            of: find.byType(M3EFloatingSnackBar),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(600 - card.bottom, 96);
    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(undone, 1);
    expect(find.text('Entry saved'), findsNothing);
  });

  testWidgets('app loading screen', (tester) async {
    await tester.pumpWidget(_app(snippets.appLoadingSnippet()));
    // Its loading indicator turns for ever: no settling.
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(M3EAppLoadingScreen), findsOneWidget);
    expect(find.byIcon(Icons.wallet_rounded), findsOneWidget);
    expect(find.byType(LoadingIndicator), findsOneWidget);
  });

  testWidgets('list items', (tester) async {
    await _show(tester, const snippets.ListItemDemo());
    await tester.tap(find.text('Savings'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<M3ESegmentedListItem>(find.byType(M3ESegmentedListItem))
          .map((item) => item.selected),
      [false, true, false],
    );
  });

  testWidgets('dropdown menu', (tester) async {
    var shared = 0;
    await _show(tester, snippets.MenuDemo(onShare: () => shared++));
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.byIcon(Icons.more_vert_rounded));
    await tap(find.text('Show totals'));
    await tap(find.text('Amount'));
    expect(find.text('Share'), findsNothing);
    await tap(find.byIcon(Icons.more_vert_rounded));
    expect(
      tester
          .widgetList<M3EDropdownMenuItem>(find.byType(M3EDropdownMenuItem))
          .map((item) => item.selected),
      [false, false, true, false],
    );
    await tap(find.text('Share'));
    expect(shared, 1);
  });

  testWidgets('radio button', (tester) async {
    await _show(tester, const snippets.RadioButtonDemo());
    String? group() => tester
        .widget<RadioGroup<String>>(find.byType(RadioGroup<String>))
        .groupValue;
    await tester.tap(find.text('Yearly'));
    await tester.pumpAndSettle();
    expect(group(), 'Yearly');
    await tester.tap(find.byType(M3ERadioButton<String>).first);
    await tester.pumpAndSettle();
    expect(group(), 'Weekly');
  });

  testWidgets('swipe to dismiss', (tester) async {
    await _show(
      tester,
      const SizedBox(height: 300, child: snippets.SwipeDemo()),
    );
    await tester.drag(find.text('Lunch'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Lunch'), findsNothing);
    expect(find.text('Taxi'), findsOneWidget);
    await tester.drag(find.text('Taxi'), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Taxi'), findsOneWidget);
  });

  testWidgets('slider', (tester) async {
    await _show(tester, const snippets.SlidersDemo());
    M3ESlider slider(int index) =>
        tester.widgetList<M3ESlider>(find.byType(M3ESlider)).elementAt(index);
    await tester.drag(find.byType(M3ESlider).first, const Offset(100, 0));
    await tester.drag(find.byType(M3ESlider).last, const Offset(0, -60));
    await tester.pump();
    expect(slider(0).value, greaterThan(0));
    expect(slider(1).value, greaterThan(0.5));
  });

  testWidgets('rich tooltip', (tester) async {
    var opened = 0;
    await _show(tester, snippets.RichTooltipDemo(onLearnMore: () => opened++));
    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Learn more'));
    await tester.pumpAndSettle();
    expect(opened, 1);
    expect(find.text('Budget left'), findsNothing);
  });

  testWidgets('bottom sheet scaffold', (tester) async {
    await tester.pumpWidget(
      _app(
        snippets.BottomSheetScaffoldDemo(
          tracks: [for (var i = 1; i <= 30; i++) 'Track $i'],
        ),
      ),
    );
    final before = tester.getTopLeft(find.text('Track 1')).dy;
    await tester.tap(find.text('Show the queue'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Track 1')).dy, lessThan(before - 300));
  });

  testWidgets('tabs', (tester) async {
    await _show(tester, SizedBox(height: 300, child: snippets.tabsSnippet()));
    await tester.tap(find.text('Income'));
    await tester.pumpAndSettle();
    expect(find.text('No income'), findsOneWidget);
    expect(find.text('No expenses'), findsNothing);
  });

  testWidgets('pull to refresh', (tester) async {
    var reloads = 0;
    await _show(
      tester,
      SizedBox(
        height: 400,
        child: snippets.pullToRefreshSnippet([
          'Coffee',
          'Lunch',
        ], () async => reloads++),
      ),
    );
    await tester.drag(find.text('Coffee'), const Offset(0, 250));
    await tester.pumpAndSettle();
    expect(reloads, 1);
  });

  testWidgets('option sheet', (tester) async {
    await _show(tester, const snippets.OptionSheetDemo());
    await tester.tap(find.text('Sort by Date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Category'));
    await tester.pumpAndSettle();
    expect(find.text('Sort by Category'), findsOneWidget);
  });

  testWidgets('snack bar host', (tester) async {
    var restored = 0;
    await tester.pumpWidget(
      snippets.HostedApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => snippets.deleteEntry(context, () => restored++),
            child: const Text('Delete'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Entry deleted'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(restored, 1);
    expect(find.text('Entry deleted'), findsNothing);
  });
}
