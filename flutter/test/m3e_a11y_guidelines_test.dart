// Every component against Flutter's accessibility guidelines, the checks
// TalkBack and VoiceOver users depend on: tap targets of 48dp (Android) and
// 44pt (iOS), a label on every tap target, and text contrast of WCAG AA.
// In light and dark.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'support/component_gallery.dart';

void main() {
  for (final (scheme, theme) in [
    ('light', M3ETheme.light(useDynamicColor: false)),
    ('dark', M3ETheme.dark(useDynamicColor: false)),
  ]) {
    group('accessibility guidelines, $scheme', () {
      for (final c in componentCases) {
        testWidgets(c.name, (tester) async {
          tester.view.physicalSize = const Size(360, 800) * 3;
          tester.view.devicePixelRatio = 3;
          addTearDown(tester.view.reset);
          final handle = tester.ensureSemantics();

          await tester.pumpWidget(componentPage(c, englishWords, theme: theme));
          // Not pumpAndSettle: the skeleton pulses for as long as it shows.
          await tester.pump(const Duration(seconds: 1));

          if (!c.tilesTapTargets) {
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          }
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        });
      }
    });
  }
}
