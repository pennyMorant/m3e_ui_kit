import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:m3e_ui_kit_example/catalog_page.dart';
import 'package:m3e_ui_kit_example/kit_page.dart';
import 'package:m3e_ui_kit_example/main.dart';
import 'package:m3e_ui_kit_example/overview_page.dart';
import 'package:m3e_ui_kit_example/theme_page.dart';
import 'package:material_ui/material_ui.dart';

/// Smoke tests: the example opens every tab, sub-tab, dialog, sheet and
/// snackbar on a phone-sized screen, in light and dark, with no exception
/// and no overflow (a RenderFlex overflow is reported as an exception).
void main() {
  for (final brightness in Brightness.values) {
    group('${brightness.name}:', () {
      setUp(() => M3EHaptics.enabled = true);
      tearDown(() => M3EHaptics.enabled = true);

      testWidgets('the Overview tab', (tester) async {
        await _pumpApp(tester, brightness);
        expect(_appBarTitle('Overview'), findsOneWidget);
        expect(find.text('NET RESERVE'), findsOneWidget);
        expect(find.text(r'$3,195.25'), findsOneWidget);

        await tester.tap(find.text('Animate Metrics'));
        await tester.pumpAndSettle();
        expect(find.text(r'$4,820.50'), findsOneWidget);
        // The ring follows the hero's progress.
        expect(find.text('91%'), findsOneWidget);
        _expectClean(tester);

        // The stat cards and the bar chart, as the KMP tab's.
        await tester.tap(find.text('WEEKLY NET'));
        await tester.pump();
        expect(find.text('Weekly net tapped'), findsOneWidget);
        expect(find.text(r'$420.00'), findsOneWidget);
        await tester.tap(find.text('Mon'));
        await tester.pumpAndSettle();
        expect(find.text(r'$180.00'), findsOneWidget);
        _expectClean(tester);

        await _scrollToEnd(tester, find.byType(OverviewPage));
        await tester.tap(find.text('Tabular Currency Text'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        expect(
          find.descendant(
            of: find.byType(M3EFloatingSnackBar),
            matching: find.text('Tabular Currency Text'),
          ),
          findsOneWidget,
        );
        expect(find.text('Dismiss'), findsOneWidget);
        // It goes by itself after 4s, as the KMP sample's.
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        expect(find.byType(M3EFloatingSnackBar), findsNothing);
        _expectClean(tester);
      });

      testWidgets('the Kit tab and its sub-tabs', (tester) async {
        await _pumpApp(tester, brightness);
        await _goToTab(tester, 'Kit');
        expect(_appBarTitle('Kit'), findsOneWidget);
        expect(find.text('Selectable Pill Group'), findsOneWidget);
        expect(find.text('Extra Deduction Simulator'), findsOneWidget);
        expect(find.text(r'$2500'), findsOneWidget);

        await tester.enterText(
          find.descendant(
            of: find.byType(M3ESearchBar),
            matching: find.byType(TextField),
          ),
          'chips',
        );
        await _settle(tester);
        expect(find.text('chips'), findsOneWidget);

        await tester.tap(find.text('Q3'));
        await _settle(tester);

        await tester.tap(find.text('Show Loading State'));
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 1500));
        await _settle(tester);
        expect(find.text('Show Loading State'), findsOneWidget);
        _expectClean(tester);

        await tester.tap(find.text('Preview Floating SnackBar'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.text('Floating SnackBar clears NavBar!'), findsOneWidget);
        // Shown again while it fades out, it comes back.
        await tester.tap(find.text('Dismiss'));
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tap(find.text('Preview Floating SnackBar'));
        await tester.pump(const Duration(milliseconds: 50));
        _expectClean(tester);
        await _settle(tester);
        expect(find.text('Floating SnackBar clears NavBar!'), findsOneWidget);
        await tester.tap(find.text('Dismiss'));
        await _settle(tester);
        expect(find.byType(M3EFloatingSnackBar), findsNothing);

        await tester.tap(find.text('Menu'));
        await _settle(tester);
        await tester.tap(find.text('Show totals'));
        await _settle(tester);
        await tester.tap(find.text('Category'));
        await _settle(tester);
        expect(find.text('Show totals'), findsNothing);
        _expectClean(tester);

        await tester.tap(find.text('Option Sheet'));
        await _settle(tester);
        await tester.tap(find.text('Amount'));
        await _settle(tester);
        expect(find.text('Sort by'), findsNothing);
        expect(find.text('Sorted by Amount'), findsOneWidget);
        await tester.tap(find.text('Dismiss'));
        await _settle(tester);
        _expectClean(tester);

        await tester.tap(find.text('States'));
        await _settle(tester);
        expect(find.text('No Records Yet'), findsOneWidget);
        expect(find.text('Sync Interrupted'), findsOneWidget);
        expect(find.text('Selectable Pill Group'), findsNothing);
        _expectClean(tester);

        await tester.tap(find.text('Skeleton'));
        // The skeleton pulses for as long as it is shown.
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(M3EPageSkeleton), findsOneWidget);
        expect(find.text('No Records Yet'), findsNothing);
        _expectClean(tester);

        await _scrollToEnd(tester, find.byType(KitPage));
        expect(find.text('Standard Nav Bar'), findsOneWidget);
        expect(find.byType(M3EAppLoadingScreen), findsOneWidget);
        final standardBar = find.byType(M3EShortNavigationBar);
        expect(standardBar, findsOneWidget);
        // In its card, the bar does not pad for the system navigation bar's
        // 48; the test font's wide labels take a second line, 16 more.
        expect(
          tester.getSize(standardBar).height,
          lessThan(M3EShortNavigationBarDefaults.containerHeight + 48),
        );
        await tester.tap(
          find.descendant(of: standardBar, matching: find.text('Theme')),
        );
        await tester.pump(const Duration(seconds: 1));
        // The standard bar only changes its own selection, not the tab.
        expect(_appBarTitle('Kit'), findsOneWidget);
        _expectClean(tester);
      });

      testWidgets('the Catalog tab and each of its pages', (tester) async {
        await _pumpApp(tester, brightness);
        await _goToTab(tester, 'Catalog');
        expect(_appBarTitle('Catalog'), findsOneWidget);
        for (final (_, entries) in catalog) {
          for (final entry in entries) {
            final row = find.widgetWithText(M3ESettingRow, entry.title);
            await tester.scrollUntilVisible(
              row,
              200,
              scrollable: _listOf(find.byType(CatalogPage)),
            );
            // Clear of the floating bar.
            await Scrollable.ensureVisible(tester.element(row), alignment: 0.4);
            await _settle(tester);
            expect(row.hitTestable(), findsOneWidget, reason: entry.title);
            await tester.tap(row);
            await _settle(tester);
            expect(row.hitTestable(), findsNothing, reason: entry.title);
            _expectClean(tester);
            final page = find.byType(ListView);
            if (!entry.isWholePage && page.evaluate().isNotEmpty) {
              await tester.drag(page.last, const Offset(0, -2000));
              await _settle(tester);
              _expectClean(tester);
            }
            Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
            await _settle(tester);
            expect(row.hitTestable(), findsOneWidget, reason: entry.title);
            _expectClean(tester);
          }
        }
      });

      testWidgets('the Theme tab and its settings', (tester) async {
        await _pumpApp(tester, brightness);
        await _goToTab(tester, 'Theme');
        expect(_appBarTitle('Theme'), findsOneWidget);
        expect(find.text('Appearance Mode'), findsOneWidget);
        expect(find.text('Android 13+ Dynamic Color'), findsOneWidget);
        expect(find.text('Haptic Feedback'), findsOneWidget);

        // The other appearance turns the whole app over.
        final other = brightness == Brightness.light ? 'Dark' : 'Light';
        await tester.tap(find.text(other));
        await tester.pumpAndSettle();
        expect(_brightness(tester), isNot(brightness));
        _expectClean(tester);
        await tester.tap(find.text('System'));
        await tester.pumpAndSettle();
        expect(_brightness(tester), brightness);

        // A seed swatch turns dynamic colour off and reseeds the scheme.
        final primaryBefore = _scheme(tester).primary;
        await tester.tap(_seedSwatch('Terracotta'));
        await tester.pumpAndSettle();
        expect(_scheme(tester).primary, isNot(primaryBefore));
        expect(
          tester
              .widget<M3EToggleRow>(
                find.widgetWithText(M3EToggleRow, 'Android 13+ Dynamic Color'),
              )
              .value,
          isFalse,
        );

        // The haptics switch is the kit's global one.
        await tester.tap(find.text('Haptic Feedback'));
        await tester.pumpAndSettle();
        expect(M3EHaptics.enabled, isFalse);
        _expectClean(tester);

        await tester.scrollUntilVisible(
          find.text('negativeAccent'),
          200,
          scrollable: _listOf(find.byType(ThemePage)),
        );
        _expectClean(tester);
        await _scrollToEnd(tester, find.byType(ThemePage));
        expect(find.textContaining('inverseSurface  #'), findsOneWidget);
        _expectClean(tester);
      });

      testWidgets('the dialogs, from the Kit tab and the FAB menu', (
        tester,
      ) async {
        await _pumpApp(tester, brightness);
        await _goToTab(tester, 'Kit');

        await tester.tap(find.widgetWithText(FilledButton, 'Dialog'));
        await _settle(tester);
        expect(find.text('M3E Expressive Dialog'), findsOneWidget);
        _expectClean(tester);
        await tester.tap(find.text('Got it'));
        await _settle(tester);
        expect(find.text('M3E Expressive Dialog'), findsNothing);

        await tester.tap(find.byIcon(Icons.add_rounded));
        await _settle(tester);
        expect(find.text('Confirm Dialog'), findsOneWidget);
        _expectClean(tester);
        await tester.tap(find.text('Destructive'));
        await _settle(tester);
        expect(find.text('Delete Snapshot?'), findsOneWidget);
        _expectClean(tester);
        await tester.tap(find.text('Delete'));
        await _settle(tester);
        expect(find.text('Delete Snapshot?'), findsNothing);
        expect(find.text('Snapshot deleted'), findsOneWidget);
        _expectClean(tester);
      });

      testWidgets('the FAB menu closes on its scrim', (tester) async {
        await _pumpApp(tester, brightness);
        await tester.tap(find.byIcon(Icons.add_rounded));
        await tester.pumpAndSettle();
        expect(find.text('Bottom Sheet'), findsOneWidget);
        // A tap on the scrim over the app bar.
        await tester.tapAt(const Offset(40, 60));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.add_rounded), findsOneWidget);
        expect(find.text('Bottom Sheet').hitTestable(), findsNothing);
        _expectClean(tester);
      });

      testWidgets('the quick entry sheet', (tester) async {
        await _pumpApp(tester, brightness);
        await _goToTab(tester, 'Kit');

        await tester.tap(find.widgetWithText(FilledButton, 'Bottom Sheet'));
        await _settle(tester);
        expect(find.text('Quick Entry Sheet'), findsOneWidget);
        expect(find.text('145.00'), findsOneWidget);
        _expectClean(tester);

        TextField field<T extends Widget>() => tester.widget<TextField>(
          find.descendant(of: find.byType(T), matching: find.byType(TextField)),
        );
        await tester.enterText(find.byWidget(field<M3EInputField>()), 'Fuel');
        await tester.enterText(find.byWidget(field<M3EAmountField>()), '62.40');
        await _settle(tester);
        expect(find.text('Fuel'), findsOneWidget);
        expect(find.text('62.40'), findsOneWidget);
        await _settle(tester);
        await tester.tap(find.text('Save Entry'));
        await _settle(tester);
        expect(find.text('Quick Entry Sheet'), findsNothing);
        expect(find.text(r'Saved $62.40'), findsOneWidget);
        _expectClean(tester);
      });
    });
  }
}

/// A phone's screen (412x915dp at 3x, a Pixel 8's) with a status bar and
/// 3-button navigation, in [brightness].
Future<void> _pumpApp(WidgetTester tester, Brightness brightness) async {
  tester.view.physicalSize = const Size(1236, 2745);
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: 72, bottom: 144);
  tester.view.viewPadding = const FakeViewPadding(top: 72, bottom: 144);
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  await tester.pumpWidget(const ExampleApp());
  await tester.pumpAndSettle();
  expect(_brightness(tester), brightness);
  _expectClean(tester);
}

Future<void> _goToTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byType(M3EShellNavBar),
      matching: find.byTooltip(label),
    ),
  );
  await _settle(tester);
}

/// Pumps two seconds of frames: long enough for the kit's springs and
/// transitions, while the Kit tab's app loading screen, which never
/// settles, keeps going.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Drags the tab's list to its end, so every item has been built and laid
/// out.
Future<void> _scrollToEnd(WidgetTester tester, Finder list) async {
  final scrollable = _listOf(list);
  final position = tester.state<ScrollableState>(scrollable).position;
  while (position.pixels < position.maxScrollExtent) {
    await tester.drag(scrollable, const Offset(0, -300));
    await tester.pump(const Duration(seconds: 1));
    _expectClean(tester);
  }
}

/// The scrollable list of a tab.
Finder _listOf(Finder tab) =>
    find.descendant(of: tab, matching: find.byType(Scrollable)).first;

/// The tappable circle above a seed's name.
Finder _seedSwatch(String name) => find.descendant(
  of: find.ancestor(of: find.text(name), matching: find.byType(Column)).first,
  matching: find.byType(InkWell),
);

Finder _appBarTitle(String title) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(title));

ColorScheme _scheme(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(M3EShellAppBar))).colorScheme;

Brightness _brightness(WidgetTester tester) => _scheme(tester).brightness;

void _expectClean(WidgetTester tester) {
  expect(tester.takeException(), isNull);
}
