import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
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
        _expectClean(tester);

        await _scrollToEnd(tester, find.byType(OverviewPage));
        await tester.tap(find.text('Tabular Currency Text'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        expect(
          find.descendant(
            of: find.byType(SnackBar),
            matching: find.text('Tabular Currency Text'),
          ),
          findsOneWidget,
        );
        expect(find.text('Dismiss'), findsOneWidget);
        // It goes by itself after 2.8s, as the KMP sample's.
        await tester.pump(const Duration(milliseconds: 2800));
        await tester.pumpAndSettle();
        expect(find.byType(SnackBar), findsNothing);
        _expectClean(tester);
      });

      testWidgets('the Kit tab and its sub-tabs', (tester) async {
        await _pumpApp(tester, brightness);
        await _goToTab(tester, 'Kit');
        expect(_appBarTitle('Kit'), findsOneWidget);
        expect(find.text('Selectable Pill Group'), findsOneWidget);

        await tester.tap(find.text('Q3'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Show Loading State'));
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 1500));
        await tester.pumpAndSettle();
        expect(find.text('Show Loading State'), findsOneWidget);
        _expectClean(tester);

        await tester.tap(find.text('Preview Floating SnackBar'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.text('Floating SnackBar clears NavBar!'), findsOneWidget);
        await tester.tap(find.text('Dismiss'));
        await tester.pumpAndSettle();
        expect(find.byType(SnackBar), findsNothing);

        await tester.tap(find.text('States'));
        await tester.pumpAndSettle();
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
        final standardBar = find.byType(M3EShortNavigationBar);
        expect(standardBar, findsOneWidget);
        // In its card, the bar does not pad for the system navigation bar.
        expect(
          tester.getSize(standardBar).height,
          M3EShortNavigationBarDefaults.containerHeight,
        );
        await tester.tap(
          find.descendant(of: standardBar, matching: find.text('Theme')),
        );
        await tester.pump(const Duration(seconds: 1));
        // The standard bar only changes its own selection, not the tab.
        expect(_appBarTitle('Kit'), findsOneWidget);
        _expectClean(tester);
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
              .widget<SwitchListTile>(
                find.widgetWithText(
                  SwitchListTile,
                  'Android 13+ Dynamic Color',
                ),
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
        await tester.pumpAndSettle();
        expect(find.text('M3E Expressive Dialog'), findsOneWidget);
        _expectClean(tester);
        await tester.tap(find.text('Got it'));
        await tester.pumpAndSettle();
        expect(find.text('M3E Expressive Dialog'), findsNothing);

        await tester.tap(find.byIcon(Icons.add_rounded));
        await tester.pumpAndSettle();
        expect(find.text('Confirm Dialog'), findsOneWidget);
        _expectClean(tester);
        await tester.tap(find.text('Destructive'));
        await tester.pumpAndSettle();
        expect(find.text('Delete Snapshot?'), findsOneWidget);
        _expectClean(tester);
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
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
        await tester.pumpAndSettle();
        expect(find.text('Quick Entry Sheet'), findsOneWidget);
        expect(find.text('145.00'), findsOneWidget);
        _expectClean(tester);

        await tester.enterText(find.widgetWithText(TextField, 'Note'), 'Fuel');
        await tester.enterText(
          find.widgetWithText(TextField, 'Amount'),
          '62.40',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save Entry'));
        await tester.pumpAndSettle();
        expect(find.text('Quick Entry Sheet'), findsNothing);
        expect(find.text(r'Saved $62.40'), findsOneWidget);
        _expectClean(tester);
      });
    });
  }
}

/// A phone's screen (412x915dp at 3x, a Pixel 8's) with a status bar and
/// 3-button navigation, in [brightness].
///
/// The test font draws every glyph a full em wide, which makes labels about
/// half as wide again as Roboto draws them; on a 360dp screen the floating
/// bar's labels would overflow here, though not on a device.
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
      of: find.byType(ExpressiveFloatingNavBar),
      matching: find.byTooltip(label),
    ),
  );
  await tester.pumpAndSettle();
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
