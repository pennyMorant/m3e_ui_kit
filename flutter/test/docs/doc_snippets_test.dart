// Renders each example of the guide in docs/ (doc_snippets.dart) and works
// it once, so the guide shows code that compiles and does what the text says.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'doc_snippets.dart' as snippets;

Future<void> _show(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: M3ETheme.light(useDynamicColor: false),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _showBuilt(
  WidgetTester tester,
  Widget Function(BuildContext context) build,
) => _show(tester, Builder(builder: build));

void main() {
  setUp(() {
    M3EDynamicColor.reset();
    M3EHaptics.resetThrottle();
  });

  group('theming', () {
    testWidgets('the app', (tester) async {
      // A device without dynamic colour: the plugin answers with nothing.
      const channel = MethodChannel('m3e_ui_kit/dynamic_color');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (call) async => null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      await snippets.main();
      await tester.pumpAndSettle();
      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('Hello'), findsOneWidget);
    });

    testWidgets('theme options', (tester) async {
      await tester.pumpWidget(snippets.themeOptionsSnippet());
      expect(find.text('Themed'), findsOneWidget);
      final context = tester.element(find.text('Themed'));
      expect(Theme.of(context).brightness, Brightness.dark);
    });

    testWidgets('the kit\'s type scale for Material\'s widgets', (
      tester,
    ) async {
      await tester.pumpWidget(snippets.kitTypeScaleSnippet());
      final context = tester.element(find.text('Themed'));
      expect(Theme.of(context).textTheme.bodyLarge!.letterSpacing, 0);
    });

    testWidgets('the standard motion scheme', (tester) async {
      await tester.pumpWidget(snippets.motionSchemeSnippet());
      final context = tester.element(find.text('Themed'));
      expect(M3EMotionScheme.of(context), M3EMotionScheme.standard);
    });

    test('seed scheme', () {
      final scheme = snippets.seedSchemeSnippet();
      expect(scheme.brightness, Brightness.light);
      expect(scheme.surface.computeLuminance(), greaterThan(0.5));
    });

    testWidgets('extended colours, type, radius, reduced motion', (
      tester,
    ) async {
      await _showBuilt(
        tester,
        (context) => Column(
          children: [
            snippets.extendedColorsSnippet(context),
            snippets.typographySnippet(context),
            snippets.radiusSnippet(context),
            snippets.reducedMotionSnippet(context, selected: true),
          ],
        ),
      );
      expect(find.text('This month'), findsOneWidget);
      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('12 entries'), findsOneWidget);
    });

    testWidgets('haptics', (tester) async {
      var saved = 0;
      await _show(tester, snippets.hapticsSnippet(() => saved++));
      await tester.tap(find.text('Save'));
      expect(saved, 1);
    });

    test('haptics setting', () {
      addTearDown(() => M3EHaptics.enabled = true);
      snippets.hapticsSettingSnippet(hapticsOn: false);
      expect(M3EHaptics.enabled, isFalse);
    });
  });

  group('controls', () {
    testWidgets('confirm button', (tester) async {
      await _show(tester, const snippets.ConfirmButtonDemo());
      await tester.tap(find.text('Save'));
      await tester.pump();
      final button = tester.widget<M3EConfirmButton>(
        find.byType(M3EConfirmButton),
      );
      expect(button.state, M3EConfirmButtonState.loading);
    });

    testWidgets('pill segmented control', (tester) async {
      await _show(tester, const snippets.PillSegmentedControlDemo());
      await tester.tap(find.text('Year'));
      await tester.pumpAndSettle();
      final control = tester.widget<M3EPillSegmentedControl<String>>(
        find.byType(M3EPillSegmentedControl<String>),
      );
      expect(control.value, 'Year');
    });

    testWidgets('selectable pill wrap', (tester) async {
      await _show(tester, const snippets.SelectablePillWrapDemo());
      await tester.tap(find.text('Rent'));
      await tester.pumpAndSettle();
      final wrap = tester.widget<M3ESelectablePillGroup<String>>(
        find.byType(M3ESelectablePillGroup<String>),
      );
      expect(wrap.selectedValue, 'Rent');
    });

    testWidgets('expandable pill tile', (tester) async {
      await _show(tester, const snippets.ExpandablePillTileDemo());
      await tester.tap(find.text('Currency'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('EUR'));
      await tester.pumpAndSettle();
      final tile = tester.widget<M3EExpandablePillTile<String>>(
        find.byType(M3EExpandablePillTile<String>),
      );
      expect(tile.selectedValue, 'EUR');
    });

    testWidgets('segmented card list', (tester) async {
      var opened = 0;
      await _show(tester, snippets.segmentedCardListSnippet(() => opened++));
      await tester.tap(find.text('Currency'));
      expect(opened, 1);
      expect(find.text('General'), findsOneWidget);
    });

    testWidgets('form', (tester) async {
      await _show(tester, const snippets.FormDemo());
      await tester.enterText(find.byType(TextField).first, '12.50');
      await tester.enterText(find.byType(TextField).last, 'Coffee');
      await tester.pump();
      expect(find.text('12.50'), findsOneWidget);
      expect(find.text('Coffee'), findsOneWidget);
      expect(find.text('New expense'), findsOneWidget);
    });

    testWidgets('password', (tester) async {
      String? signedIn;
      await _show(
        tester,
        snippets.PasswordDemo(signIn: (text) => signedIn = text),
      );
      bool hidden() =>
          tester.widget<EditableText>(find.byType(EditableText)).obscureText;
      await tester.enterText(find.byType(TextField), 'secret');
      await tester.pump();
      expect(hidden(), isTrue);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(hidden(), isFalse);
      await tester.testTextInput.receiveAction(TextInputAction.go);
      expect(signedIn, 'secret');
    });

    testWidgets('add FAB', (tester) async {
      var added = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: M3ETheme.light(useDynamicColor: false),
          home: snippets.addFabSnippet(() => added++),
        ),
      );
      await tester.tap(find.byType(M3EAddFab));
      expect(added, 1);
    });
  });

  group('navigation', () {
    Future<void> showPage(WidgetTester tester, Widget page) async {
      await tester.pumpWidget(
        MaterialApp(theme: M3ETheme.light(useDynamicColor: false), home: page),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('floating nav bar and spring tab stack', (tester) async {
      await showPage(tester, const snippets.NavBarDemo());
      expect(find.text('Home page'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      final bar = tester.widget<M3ENavBar>(find.byType(M3ENavBar));
      expect(bar.currentIndex, 2);
      expect(find.text('Settings page'), findsOneWidget);
    });

    testWidgets('standard nav bar', (tester) async {
      await showPage(tester, const snippets.StandardNavBarDemo());
      await tester.tap(find.text('Stats'));
      await tester.pumpAndSettle();
      expect(find.text('Stats page'), findsOneWidget);
    });

    testWidgets('floating FAB menu', (tester) async {
      var expenses = 0;
      await showPage(
        tester,
        Scaffold(
          body: snippets.FloatingFabMenuDemo(
            addExpense: () => expenses++,
            addIncome: () {},
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Quick actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Expense'));
      await tester.pumpAndSettle();
      expect(expenses, 1);
    });

    testWidgets('app bars', (tester) async {
      var edits = 0;
      await showPage(
        tester,
        Builder(
          builder: (context) => snippets.appBarsSnippet(context, () => edits++),
        ),
      );
      expect(find.text('Groceries'), findsOneWidget);
      await tester.tap(find.byTooltip('Edit'));
      expect(edits, 1);
    });
  });

  group('dialogs and states', () {
    testWidgets('confirm dialog', (tester) async {
      var deleted = 0;
      await _showBuilt(
        tester,
        (context) => TextButton(
          onPressed: () => snippets.confirmDelete(context, () => deleted++),
          child: const Text('Delete entry'),
        ),
      );
      await tester.tap(find.text('Delete entry'));
      await tester.pumpAndSettle();
      expect(find.text('Delete this entry?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(deleted, 1);
      expect(find.text('Delete this entry?'), findsNothing);
    });

    testWidgets('empty and error states', (tester) async {
      var added = 0;
      var reloaded = 0;
      await _show(
        tester,
        Column(
          children: [
            snippets.emptyStateSnippet(() => added++),
            snippets.errorStateSnippet(() => reloaded++),
          ],
        ),
      );
      await tester.tap(find.text('Add expense'));
      await tester.tap(find.text('Retry'));
      await tester.tap(find.text('Try again'));
      expect(added, 1);
      expect(reloaded, 2);
    });
  });

  group('data display', () {
    testWidgets('currency text, progress, badges, loading', (tester) async {
      await _showBuilt(
        tester,
        (context) => Column(
          children: [
            snippets.currencyTextSnippet(context),
            snippets.progressSnippet(),
            snippets.badgesSnippet(),
            snippets.loadingSnippet(loading: false),
            snippets.expressiveShapesSnippet(context),
          ],
        ),
      );
      expect(find.text(r'$1,234.56', findRichText: true), findsOneWidget);
      expect(find.text('Loaded'), findsOneWidget);
      expect(find.text('Ticket'), findsOneWidget);
    });

    testWidgets('page skeleton', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: M3ETheme.light(useDynamicColor: false),
          home: Scaffold(body: snippets.loadingSnippet(loading: true)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(M3EPageSkeleton), findsOneWidget);
    });
  });
}
