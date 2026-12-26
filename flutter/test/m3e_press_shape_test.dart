// The kit's Material buttons against the KMP kit's (kmp/m3e-uikit/.../ui/
// M3EPressShapeUiTest.kt), which are Compose's Expressive buttons,
// `Button(shapes = …)` and `IconButton(shapes = …)`: fully round at rest,
// their corners squeezing in while pressed on the theme's default effects
// spring (Button.kt's shapeByInteraction), and round again on release.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'support/springs.dart';

Widget _app(
  Widget child, {
  ThemeData? theme,
  bool reduceMotion = false,
  PreferredSizeWidget? appBar,
}) => MaterialApp(
  theme: theme ?? M3ETheme.light(useDynamicColor: false),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(reduceMotion: reduceMotion),
    child: child!,
  ),
  home: Scaffold(
    appBar: appBar,
    body: Center(child: SizedBox(width: 320, child: child)),
  ),
);

/// A button of the kit's: how to show it, where it is, how high it is
/// drawn and its corners while pressed.
typedef _Case = ({
  String name,
  Future<void> Function(WidgetTester tester, {ThemeData? theme, bool reduce})
  show,
  Finder button,
  double height,
  double pressedRadius,
  bool closesOnTap,
});

Future<void> _showDialog(
  WidgetTester tester, {
  ThemeData? theme,
  bool reduce = false,
}) async {
  await tester.pumpWidget(
    _app(
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showM3EConfirmDialog(
            context,
            title: 'Delete?',
            message: 'It goes for good.',
            cancelLabel: 'Keep',
            confirmLabel: 'Delete',
          ),
          child: const Text('Open'),
        ),
      ),
      theme: theme,
      reduceMotion: reduce,
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

final List<_Case> _cases = [
  (
    name: 'M3EConfirmButton, 52dp, to 12dp (ButtonDefaults.shapesFor)',
    show: (tester, {theme, reduce = false}) => tester.pumpWidget(
      _app(
        M3EConfirmButton(label: 'Save', onPressed: () {}),
        theme: theme,
        reduceMotion: reduce,
      ),
    ),
    button: find.byType(FilledButton),
    height: 52,
    pressedRadius: 12,
    closesOnTap: false,
  ),
  (
    name: 'the confirm dialog\'s confirm button, 46dp, to 8dp',
    show: _showDialog,
    button: find.ancestor(
      of: find.text('Delete'),
      matching: find.byType(FilledButton),
    ),
    height: 46,
    pressedRadius: 8,
    closesOnTap: true,
  ),
  (
    name: 'the confirm dialog\'s cancel button, 46dp, to 8dp',
    show: _showDialog,
    button: find.ancestor(
      of: find.text('Keep'),
      matching: find.byType(FilledButton),
    ),
    height: 46,
    pressedRadius: 8,
    closesOnTap: true,
  ),
  (
    name: 'M3EErrorStateCard\'s retry, 40dp, to 8dp',
    show: (tester, {theme, reduce = false}) => tester.pumpWidget(
      _app(
        M3EErrorStateCard(
          title: 'Offline',
          message: 'Try again.',
          retryLabel: 'Retry',
          onRetry: () {},
        ),
        theme: theme,
        reduceMotion: reduce,
      ),
    ),
    button: find.byType(FilledButton),
    height: 40,
    pressedRadius: 8,
    closesOnTap: false,
  ),
  (
    name: 'M3EInlineErrorCard\'s retry, 40dp, to 8dp',
    show: (tester, {theme, reduce = false}) => tester.pumpWidget(
      _app(
        M3EInlineErrorCard(
          message: 'Offline',
          retryLabel: 'Retry',
          onRetry: () {},
        ),
        theme: theme,
        reduceMotion: reduce,
      ),
    ),
    button: find.byType(FilledButton),
    height: 40,
    pressedRadius: 8,
    closesOnTap: false,
  ),
  (
    name: 'M3EEmptyStateCard\'s action, 40dp, to 8dp',
    show: (tester, {theme, reduce = false}) => tester.pumpWidget(
      _app(
        M3EEmptyStateCard(
          title: 'Nothing yet',
          subtitle: 'Add your first entry.',
          actionLabel: 'Add',
          onAction: () {},
        ),
        theme: theme,
        reduceMotion: reduce,
      ),
    ),
    button: find.byType(FilledButton),
    height: 40,
    pressedRadius: 8,
    closesOnTap: false,
  ),
  (
    name:
        'M3ESecondaryAppBar\'s back button, 40dp, to 8dp '
        '(IconButtonDefaults.shapes)',
    show: (tester, {theme, reduce = false}) => tester.pumpWidget(
      _app(
        const SizedBox(),
        appBar: M3ESecondaryAppBar(title: 'Settings', onBack: () {}),
        theme: theme,
        reduceMotion: reduce,
      ),
    ),
    button: find.byType(IconButton),
    height: 40,
    pressedRadius: 8,
    closesOnTap: false,
  ),
];

Finder _material(Finder button) =>
    find.descendant(of: button, matching: find.byType(Material)).first;

/// The button's corner radius as drawn, in logical pixels.
double _radius(WidgetTester tester, Finder button) {
  final material = _material(button);
  final shape = tester.widget<Material>(material).shape!;
  expect(shape, isA<M3ERoundedCornerShape>());
  return (shape as M3ERoundedCornerShape).topStart.toPx(
    tester.getSize(material),
  );
}

void main() {
  for (final c in _cases) {
    group(c.name, () {
      testWidgets('is round at rest, squeezes while pressed and is round '
          'again on release', (tester) async {
        await c.show(tester);
        expect(tester.getSize(_material(c.button)).height, c.height);
        expect(_radius(tester, c.button), c.height / 2);

        final gesture = await tester.startGesture(tester.getCenter(c.button));
        await tester.pump(const Duration(milliseconds: 150));
        await tester.pump(const Duration(milliseconds: 400));
        expect(_radius(tester, c.button), c.pressedRadius);

        // A tap on a dialog's button closes it; one that slides off is no
        // tap, and leaves the button there.
        if (c.closesOnTap) {
          await gesture.cancel();
        } else {
          await gesture.up();
        }
        await tester.pumpAndSettle();
        expect(_radius(tester, c.button), c.height / 2);
      });

      testWidgets('squeezes on the theme\'s default effects spring', (
        tester,
      ) async {
        await c.show(
          tester,
          theme: M3ETheme.light(useDynamicColor: false, motionScheme: measured),
        );
        final gesture = await tester.startGesture(tester.getCenter(c.button));
        // Until the ink well reports the press.
        await tester.pump(const Duration(milliseconds: 150));
        const elapsed = Duration(milliseconds: 60);
        await tester.pump(elapsed);
        final t = springProgress(measured.defaultEffects, elapsed);
        expect(t, inExclusiveRange(0.2, 0.8));
        expect(
          _radius(tester, c.button),
          closeTo(c.height / 2 + (c.pressedRadius - c.height / 2) * t, 0.05),
        );
        await gesture.up();
        await tester.pumpAndSettle();
      });

      testWidgets('switches at once under reduced motion', (tester) async {
        await c.show(tester, reduce: true);
        final gesture = await tester.startGesture(tester.getCenter(c.button));
        await tester.pump(const Duration(milliseconds: 150));
        expect(_radius(tester, c.button), c.pressedRadius);
        await gesture.cancel();
        await tester.pump();
        expect(_radius(tester, c.button), c.height / 2);
        await tester.pumpAndSettle();
      });
    });
  }

  testWidgets('a quick release turns the squeeze back from where it is', (
    tester,
  ) async {
    final c = _cases.first;
    await c.show(tester);
    final gesture = await tester.startGesture(tester.getCenter(c.button));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 20));
    final mid = _radius(tester, c.button);
    expect(mid, inExclusiveRange(c.pressedRadius, c.height / 2));
    await gesture.up();
    await tester.pump();
    // No jump: it heads back from mid.
    expect(_radius(tester, c.button), closeTo(mid, 1));
    await tester.pumpAndSettle();
    expect(_radius(tester, c.button), c.height / 2);
  });

  testWidgets('a button disabled while pressed goes back to round without '
      'an error', (tester) async {
    Widget button({required bool enabled}) => _app(
      M3EConfirmButton(label: 'Save', onPressed: enabled ? () {} : null),
    );
    await tester.pumpWidget(button(enabled: true));
    final finder = find.byType(FilledButton);
    final gesture = await tester.startGesture(tester.getCenter(finder));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    expect(_radius(tester, finder), 12);

    await tester.pumpWidget(button(enabled: false));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_radius(tester, finder), 26);
    await gesture.up();
    await tester.pumpAndSettle();
  });
}
