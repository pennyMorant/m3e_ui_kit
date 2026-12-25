// Every component on a 360 x 800 phone with text at 200%, the largest font
// scale Android offers: nothing may overflow. Labels in English and in
// Chinese, whose glyphs are wider.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'support/component_gallery.dart';

void main() {
  for (final (language, words) in [
    ('English', englishWords),
    ('Chinese', chineseWords),
  ]) {
    group('200% text, $language', () {
      for (final c in componentCases) {
        testWidgets('${c.name} does not overflow', (tester) async {
          tester.view.physicalSize = const Size(360, 800) * 3;
          tester.view.devicePixelRatio = 3;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            componentPage(
              c,
              words,
              theme: M3ETheme.light(useDynamicColor: false),
              textScale: 2,
            ),
          );
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull);
        });
      }
    });
  }
}
