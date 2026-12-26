// Long texts at 200% on a 360dp phone, where the components' short examples
// in m3e_large_text_test.dart fit: each component keeps every part it shows
// readable, as the KMP kit's (kmp/m3e-uikit/.../ui/M3ELongTextUiTest.kt).

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

Widget _large(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    MaterialApp(
      theme: M3ETheme.light(useDynamicColor: false),
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 800),
          textScaler: TextScaler.linear(2),
        ),
        child: Directionality(
          textDirection: direction,
          child: Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(width: 360, child: child),
            ),
          ),
        ),
      ),
    );

int _lines(WidgetTester tester, Finder text) => tester
    .renderObject<RenderParagraph>(text)
    .getBoxesForSelection(
      TextSelection(
        baseOffset: 0,
        extentOffset: tester
            .renderObject<RenderParagraph>(text)
            .text
            .toPlainText()
            .length,
      ),
    )
    .map((box) => box.top)
    .toSet()
    .length;

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a setting row\'s long value leaves the title half the row '
        '(${direction.name})', (tester) async {
      await tester.pumpWidget(
        _large(
          M3ESettingRow(
            title: 'Tag',
            onTap: () {},
            trailingText: 'English (United Kingdom)',
          ),
          direction: direction,
        ),
      );
      expect(tester.takeException(), isNull);
      final value = tester.getRect(find.text('English (United Kingdom)'));
      final title = tester.getRect(find.text('Tag'));
      // The row's 16dp sides and the chevron's 26dp leave 302dp; the value
      // takes at most half of it less the 8dp between.
      expect(value.width, lessThanOrEqualTo((360 - 32 - 26 - 8) / 2 + 0.01));
      // The test font's glyphs are squares as wide as the text is high: at
      // 200% the 3-letter title fits its half, the value wraps in its own.
      expect(_lines(tester, find.text('Tag')), 1);
      expect(
        _lines(tester, find.text('English (United Kingdom)')),
        greaterThan(1),
      );
      if (direction == TextDirection.ltr) {
        expect(title.right, lessThanOrEqualTo(value.left - 8 + 0.01));
      } else {
        expect(value.right, lessThanOrEqualTo(title.left - 8 + 0.01));
      }
    });
  }

  testWidgets('a short value leaves the title the rest of the row', (
    tester,
  ) async {
    await tester.pumpWidget(
      _large(M3ESettingRow(title: 'Period', onTap: () {}, trailingText: 'M')),
    );
    final value = tester.getRect(find.text('M'));
    // The title's box reaches the value, less the 8dp between.
    final title = tester.getRect(
      find.ancestor(of: find.text('Period'), matching: find.byType(Column)),
    );
    expect(title.right, closeTo(value.left - 8, 0.01));
  });

  testWidgets('a setting row in a dialog measures without error', (
    tester,
  ) async {
    // An AlertDialog sizes its content to its intrinsic width.
    await tester.pumpWidget(
      _large(
        AlertDialog(
          content: M3ESettingRow(
            title: 'Language',
            onTap: () {},
            trailingText: 'English',
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('the readout keeps the amount beside a long label', (
    tester,
  ) async {
    const label = 'Tuesday the fourteenth of September';
    await tester.pumpWidget(
      _large(
        M3ECapsuleBarChart(
          data: const [
            M3EBarDatum(label: label, value: 1, formattedValue: r'$1,234'),
          ],
          selectedIndex: 0,
          onSelected: (_) {},
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final amount = find.text(r'$1,234');
    final card = tester.getRect(find.byType(M3ECapsuleBarChart));
    expect(tester.getRect(amount).right, lessThanOrEqualTo(card.right));
    expect(tester.getSize(amount).width, greaterThan(0));
    // The readout's label, above the bar's.
    expect(_lines(tester, find.text(label).first), greaterThan(1));
  });

  for (final (name, bar) in <(String, PreferredSizeWidget)>[
    ('shell', const M3EShellAppBar(title: 'Entries')),
    ('secondary', const M3ESecondaryAppBar(title: 'Entries')),
  ]) {
    testWidgets('the $name app bar\'s title scales as the page\'s text, as '
        'Compose\'s TopAppBar, not capped as AppBar\'s', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: M3ETheme.light(useDynamicColor: false),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(2),
            ),
            child: Scaffold(appBar: bar, body: const SizedBox()),
          ),
        ),
      );
      final title = tester.renderObject<RenderParagraph>(find.text('Entries'));
      expect(title.textScaler, const TextScaler.linear(2));
      expect(tester.takeException(), isNull);
    });
  }
}
