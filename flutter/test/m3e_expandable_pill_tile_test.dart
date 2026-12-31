// M3EExpandablePillTile's header: a button of its own that says whether the
// tile is open.

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);

Widget _app({
  String? subtitle,
  TextDirection direction = TextDirection.ltr,
  bool disableAnimations = false,
  double textScale = 1,
  ThemeData? theme,
}) {
  return MaterialApp(
    theme: theme ?? _theme,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: disableAnimations,
          textScaler: TextScaler.linear(textScale),
        ),
        child: Directionality(
          textDirection: direction,
          child: Scaffold(
            body: Column(
              children: [
                M3EExpandablePillTile<String>(
                  icon: Icons.language,
                  title: 'Language',
                  subtitle: subtitle,
                  items: const ['en', 'fr'],
                  selectedValue: 'en',
                  valueBuilder: (item) => item,
                  labelBuilder: (_, item) => item,
                  selectedBadgeLabel: 'EN',
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('header semantics: the button ListTile made, expandable', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(subtitle: 'English'));
    expect(
      tester.getSemantics(find.text('Language')),
      matchesSemantics(
        label: 'Language\nEnglish\nEN',
        textDirection: TextDirection.ltr,
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasSelectedState: true,
        hasExpandedState: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('the header is a node of its own: the options open beside it, '
      'not in it, as the KMP tile\'s', (tester) async {
    final handle = tester.ensureSemantics();
    // In a list, as on a settings page: each item is a node.
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme,
        home: Scaffold(
          body: ListView(
            children: [
              M3EExpandablePillTile<String>(
                icon: Icons.language,
                title: 'Language',
                items: const ['en', 'fr'],
                selectedValue: 'en',
                valueBuilder: (item) => item,
                labelBuilder: (_, item) => item,
                selectedBadgeLabel: 'EN',
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    final header = tester.getSemantics(find.text('Language'));
    expect(header.label, 'Language\nEN');
    expect(header.childrenCount, 0);
    final option = tester.getSemantics(find.text('fr'));
    var inHeader = false;
    for (SemanticsNode? n = option; n != null; n = n.parent) {
      if (n == header) inHeader = true;
    }
    expect(inHeader, isFalse);
    handle.dispose();
  });
}
