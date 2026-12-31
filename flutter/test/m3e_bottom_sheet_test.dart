// showM3EBottomSheet, as the KMP kit's M3EBottomSheet (M3EOverlays.kt): how it
// closes, its height and width, clear of the navigation bar and the keyboard,
// and at once under reduced motion.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _light = M3ETheme.light(useDynamicColor: false);

/// An app with a button that shows the sheet; [onResult] gets what it
/// returns.
Widget _app({
  ThemeData? theme,
  String title = 'Sort by',
  String? subtitle,
  WidgetBuilder? builder,
  ValueChanged<String?>? onResult,
  MediaQueryData Function(MediaQueryData)? media,
  TextDirection direction = TextDirection.ltr,
}) => MaterialApp(
  theme: theme ?? _light,
  builder: (context, child) => MediaQuery(
    data: (media ?? (m) => m)(MediaQuery.of(context)),
    child: Directionality(textDirection: direction, child: child!),
  ),
  home: Scaffold(
    body: Builder(
      builder: (context) => Center(
        child: TextButton(
          onPressed: () async {
            final result = await showM3EBottomSheet<String>(
              context,
              title: title,
              subtitle: subtitle,
              builder:
                  builder ??
                  (context) => Column(
                    children: [
                      M3ESettingRow(
                        title: 'Date',
                        showChevron: false,
                        onTap: () => Navigator.pop(context, 'date'),
                      ),
                      M3ESettingRow(
                        title: 'Amount',
                        showChevron: false,
                        onTap: () => Navigator.pop(context, 'amount'),
                      ),
                    ],
                  ),
            );
            onResult?.call(result);
          },
          child: const Text('Sort'),
        ),
      ),
    ),
  ),
);

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('Sort'));
  await tester.pumpAndSettle();
}

Rect _sheetRect(WidgetTester tester) => tester.getRect(
  find
      .descendant(of: find.byType(BottomSheet), matching: find.byType(Material))
      .first,
);

void main() {
  testWidgets('pops with the value the body picks', (tester) async {
    final results = <String?>[];
    await tester.pumpWidget(_app(onResult: results.add));
    await _open(tester);
    await tester.tap(find.text('Amount'));
    await tester.pumpAndSettle();
    expect(results, ['amount']);
    expect(find.text('Sort by'), findsNothing);
  });

  testWidgets('a tap on the scrim dismisses it with null, as the KMP '
      'sheet\'s onDismissRequest', (tester) async {
    final results = <String?>[];
    await tester.pumpWidget(_app(onResult: results.add));
    await _open(tester);
    await tester.tapAt(const Offset(400, 20));
    await tester.pumpAndSettle();
    expect(results, [null]);
  });

  testWidgets('a swipe down dismisses it', (tester) async {
    final results = <String?>[];
    await tester.pumpWidget(_app(onResult: results.add));
    await _open(tester);
    await tester.fling(find.text('Sort by'), const Offset(0, 400), 2000);
    await tester.pumpAndSettle();
    expect(results, [null]);
  });

  group('insets', () {
    testWidgets('clear of the navigation bar', (tester) async {
      await tester.pumpWidget(
        _app(
          media: (m) => m.copyWith(
            padding: const EdgeInsets.only(top: 24, bottom: 48),
            viewPadding: const EdgeInsets.only(top: 24, bottom: 48),
          ),
        ),
      );
      await _open(tester);
      final sheet = _sheetRect(tester);
      final last = tester.getRect(find.byType(M3ESettingRow).last);
      expect(sheet.bottom - last.bottom, 20 + 48);
    });

    testWidgets('clear of the keyboard, which covers the navigation bar', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          media: (m) => m.copyWith(
            padding: const EdgeInsets.only(top: 24),
            viewPadding: const EdgeInsets.only(top: 24, bottom: 48),
            viewInsets: const EdgeInsets.only(bottom: 300),
          ),
        ),
      );
      await _open(tester);
      final sheet = _sheetRect(tester);
      final last = tester.getRect(find.byType(M3ESettingRow).last);
      expect(sheet.bottom - last.bottom, 20 + 300);
    });

    testWidgets('fully expanded: as tall as its content, up to the screen '
        'below the status bar, not 9/16 of it', (tester) async {
      await tester.pumpWidget(
        _app(
          media: (m) => m.copyWith(
            padding: const EdgeInsets.only(top: 24),
            viewPadding: const EdgeInsets.only(top: 24),
          ),
          builder: (context) => Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (var i = 0; i < 30; i++)
                  M3ESettingRow(title: 'Row $i', onTap: () {}),
              ],
            ),
          ),
        ),
      );
      await _open(tester);
      final sheet = _sheetRect(tester);
      expect(sheet.top, 24);
      expect(sheet.bottom, 600);
      expect(tester.takeException(), isNull);
    });
  });

  group('motion', () {
    for (final (name, disable, reduce) in [
      ('Remove animations', true, false),
      ('iOS Reduce Motion', false, true),
    ]) {
      testWidgets('opens and closes at once under reduced motion ($name)', (
        tester,
      ) async {
        final results = <String?>[];
        await tester.pumpWidget(
          _app(
            onResult: results.add,
            media: (m) =>
                m.copyWith(disableAnimations: disable, reduceMotion: reduce),
          ),
        );
        await tester.tap(find.text('Sort'));
        await tester.pump();
        await tester.pump();
        final open = _sheetRect(tester).top;
        await tester.pumpAndSettle();
        expect(_sheetRect(tester).top, open);

        await tester.tap(find.text('Date'));
        await tester.pump();
        await tester.pump();
        expect(find.text('Sort by'), findsNothing);
        expect(results, ['date']);
      });
    }
  });

  testWidgets('to assistive tech, Material\'s sheet: a named route with a '
      'dismiss handle', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app());
    await _open(tester);
    expect(find.bySemanticsLabel('Sort by'), findsOneWidget);
    expect(find.bySemanticsLabel('Dismiss'), findsWidgets);
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
