// showM3EBottomSheet, as the KMP kit's M3EBottomSheet (M3EOverlays.kt):
// Material's modal bottom sheet, fully expanded, on tintedCardColor with 28dp
// top corners, a 36% drag handle, a 36% / 56% scrim, the header and the
// body inset 20dp and clear of the navigation bar and the keyboard, and at
// once under reduced motion.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _light = M3ETheme.light(useDynamicColor: false);
final ThemeData _dark = M3ETheme.dark(useDynamicColor: false);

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

/// The sheet's Material: the one [BottomSheet] draws.
Material _sheet(WidgetTester tester) => tester.widget<Material>(
  find
      .descendant(of: find.byType(BottomSheet), matching: find.byType(Material))
      .first,
);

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

  group('looks', () {
    testWidgets('tintedCardColor with 28dp top corners, flat', (tester) async {
      await tester.pumpWidget(_app());
      await _open(tester);
      final sheet = _sheet(tester);
      expect(sheet.color, _light.colorScheme.tintedCardColor);
      expect(
        sheet.shape,
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      );
      expect(sheet.shadowColor, Colors.transparent);
    });

    for (final (name, theme, alpha) in [
      ('light', _light, 0.36),
      ('dark', _dark, 0.56),
    ]) {
      testWidgets('the scrim: scrim at $alpha ($name)', (tester) async {
        await tester.pumpWidget(_app(theme: theme));
        await _open(tester);
        final barrier = tester.widget<ModalBarrier>(
          find.byType(ModalBarrier).last,
        );
        expect(barrier.color, theme.colorScheme.scrim.withValues(alpha: alpha));
      });
    }

    testWidgets('Material\'s 32 by 4 drag handle in onSurfaceVariant at 36%, '
        'in a 48dp slot', (tester) async {
      await tester.pumpWidget(_app());
      await _open(tester);
      final handle = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration! as BoxDecoration).borderRadius ==
                  BorderRadius.circular(2),
        ),
      );
      expect(tester.getSize(handle), const Size(32, 4));
      expect(
        (tester.widget<Container>(handle).decoration! as BoxDecoration).color,
        _light.colorScheme.onSurfaceVariant.withValues(alpha: 0.36),
      );
      final sheet = _sheetRect(tester);
      expect(tester.getRect(handle).center.dy - sheet.top, 24);
      // The header starts below the handle's 48dp slot.
      expect(tester.getRect(find.text('Sort by')).top - sheet.top, 48);
    });

    testWidgets('the title sectionTitle onSurface, 4dp above the subtitle '
        '(body, onSurfaceVariant), 16dp above the body; inset 20dp at the '
        'sides and below', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          _app(subtitle: 'Newest first', direction: direction),
        );
        await _open(tester);
        final cs = _light.colorScheme;
        final typography = tester.element(find.text('Sort by')).m3eTypography;
        expect(
          tester.widget<Text>(find.text('Sort by')).style,
          typography.sectionTitle.copyWith(color: cs.onSurface),
        );
        expect(
          tester.widget<Text>(find.text('Newest first')).style,
          typography.body.copyWith(color: cs.onSurfaceVariant),
        );
        final sheet = _sheetRect(tester);
        final title = tester.getRect(find.text('Sort by'));
        final subtitle = tester.getRect(find.text('Newest first'));
        final first = tester.getRect(find.byType(M3ESettingRow).first);
        final last = tester.getRect(find.byType(M3ESettingRow).last);
        expect(subtitle.top - title.bottom, 4);
        expect(first.top - subtitle.bottom, 16);
        expect(sheet.bottom - last.bottom, 20);
        expect(first.left - sheet.left, 20);
        expect(sheet.right - first.right, 20);
        // Aligned at the start, as the KMP sheet's Column.
        if (direction == TextDirection.ltr) {
          expect(title.left - sheet.left, 20);
        } else {
          expect(sheet.right - title.right, 20);
        }
        await tester.tapAt(const Offset(400, 20));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('a blank subtitle shows nothing', (tester) async {
      await tester.pumpWidget(_app(subtitle: ' '));
      await _open(tester);
      final title = tester.getRect(find.text('Sort by'));
      final first = tester.getRect(find.byType(M3ESettingRow).first);
      expect(first.top - title.bottom, 16);
    });

    testWidgets('as wide as it may be, however narrow its content', (
      tester,
    ) async {
      for (final width in [400.0, 1600.0]) {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(_app(builder: (_) => const Text('x')));
        await _open(tester);
        expect(_sheetRect(tester).width, width < 640 ? width : 640);
        await tester.pumpWidget(const SizedBox());
      }
      tester.view.reset();
    });

    testWidgets('at most 640dp wide, as Compose\'s sheet', (tester) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app());
      await _open(tester);
      expect(_sheetRect(tester).width, 640);
    });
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
    testWidgets('slides in over Material\'s duration', (tester) async {
      await tester.pumpWidget(_app());
      await tester.tap(find.text('Sort'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final midway = _sheetRect(tester).top;
      await tester.pumpAndSettle();
      expect(_sheetRect(tester).top, lessThan(midway));
    });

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
