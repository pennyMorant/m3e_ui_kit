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
    testWidgets('a setting row\'s value goes under its title '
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
      final value = tester.getRect(
        find.textContaining('English (United Kingdom)'),
      );
      final title = tester.getRect(find.text('Tag'));
      expect(value.top, greaterThanOrEqualTo(title.bottom));
      if (direction == TextDirection.ltr) {
        expect(value.left, title.left);
      } else {
        expect(value.right, title.right);
      }
    });
  }

  testWidgets(
    'a form card\'s action and an error\'s button go under the text',
    (tester) async {
      await tester.pumpWidget(
        _large(
          Column(
            children: [
              M3EFormCard(
                title: 'Welcome back',
                trailing: TextButton(
                  onPressed: () {},
                  child: const Text('Create'),
                ),
                child: const SizedBox(),
              ),
              M3EInlineErrorCard(message: 'No connection', onRetry: () {}),
              M3EExpandablePillTile<String>(
                icon: Icons.palette_rounded,
                title: 'Theme',
                subtitle: 'Colours',
                items: const ['System'],
                selectedValue: 'System',
                selectedBadgeLabel: 'Auto',
                labelBuilder: (_, item) => item,
                valueBuilder: (item) => item,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      );
      for (final (text, action) in [
        ('Welcome back', 'Create'),
        ('No connection', 'Retry'),
        ('Colours', 'Auto'),
      ]) {
        expect(
          tester.getRect(find.text(action)).top,
          greaterThanOrEqualTo(tester.getRect(find.text(text)).bottom),
        );
      }
    },
  );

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
}
