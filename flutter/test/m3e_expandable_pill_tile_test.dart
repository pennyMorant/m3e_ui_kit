// M3EExpandablePillTile's header against the KMP kit's: its chevron, the
// shape it takes while pressed, its opening and its semantics.

import 'dart:math' as math;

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

Finder get _tile => find.byType(M3EExpandablePillTile<String>);

/// The header: the tile's first ink well (its options' pills come after).
Finder get _header =>
    find.descendant(of: _tile, matching: find.byType(InkWell)).first;

Rect _rectOf(WidgetTester tester, Finder finder) => tester.getRect(finder);

Rect _badge(WidgetTester tester) => _rectOf(tester, find.byType(M3EIconBadge));

Rect _title(WidgetTester tester) => _rectOf(tester, find.text('Language'));

Rect _chevron(WidgetTester tester) =>
    _rectOf(tester, find.byIcon(Icons.expand_more_rounded));

/// The selection badge: the pill around its label.
Rect _pill(WidgetTester tester) => _rectOf(
  tester,
  find.ancestor(of: find.text('EN'), matching: find.byType(Container)).first,
);

/// How wide the title may grow.
double _titleMaxWidth(WidgetTester tester) => tester
    .renderObject<RenderParagraph>(find.text('Language'))
    .constraints
    .maxWidth;

/// The top-left corner radius of the shape the header clips its ripple to.
double _corner(WidgetTester tester) {
  final border = tester.widget<InkWell>(_header).customBorder;
  expect(border, isA<M3ERoundedCornerShape>());
  final rect = Offset.zero & tester.getSize(_header);
  return (border! as M3ERoundedCornerShape).resolveRadii(rect).topLeft.x;
}

void main() {
  group('header padding and spacing, as ListItemDefaults.ContentPadding', () {
    // Compose's ListItem does not read Flutter's ListTileTheme: the header
    // keeps its padding under the kit's theme and under Flutter's own list
    // tile padding (24 at the end).
    for (final (name, theme) in [
      ('the kit theme', _theme),
      (
        'Flutter\'s list tile padding',
        _theme.copyWith(listTileTheme: const ListTileThemeData()),
      ),
    ]) {
      testWidgets('left to right, under $name', (tester) async {
        await tester.pumpWidget(_app(theme: theme));
        final header = _rectOf(tester, _header);
        final badge = _badge(tester);
        expect(badge.left, header.left + 16);
        // InteractiveListInternalSpacing between the badge and the title.
        expect(_title(tester).left, header.left + 16 + badge.width + 12);
        expect(_chevron(tester).right, header.right - 16);
        // And between the title and the selection badge.
        expect(
          _titleMaxWidth(tester),
          _pill(tester).left - 12 - _title(tester).left,
        );
      });

      testWidgets('right to left, under $name', (tester) async {
        await tester.pumpWidget(
          _app(theme: theme, direction: TextDirection.rtl),
        );
        final header = _rectOf(tester, _header);
        final badge = _badge(tester);
        expect(badge.right, header.right - 16);
        expect(_title(tester).right, header.right - 16 - badge.width - 12);
        expect(_chevron(tester).left, header.left + 16);
        expect(
          _titleMaxWidth(tester),
          _title(tester).right - 12 - _pill(tester).right,
        );
      });
    }
  });

  group('header shape, as ListItemDefaults.shapes()', () {
    testWidgets('large (16) while pressed, on the expressive fast spatial '
        'spring; back to 4 on release', (tester) async {
      await tester.pumpWidget(_app());
      final gesture = await tester.startGesture(tester.getCenter(_header));
      await tester.pump();
      final seen = <double>[];
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 8));
        seen.add(_corner(tester));
      }
      // A spring, not a jump, that passes 16 and comes back: the
      // expressive spring's overshoot (damping 0.6; the standard one's 0.9
      // would barely pass it).
      expect(seen.first, inExclusiveRange(4, 16));
      expect(seen.reduce(math.max), greaterThan(16.5));
      await tester.pumpAndSettle();
      expect(_corner(tester), 16);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(_corner(tester), 4);
    });

    testWidgets('reduced motion jumps to each shape', (tester) async {
      await tester.pumpWidget(_app(disableAnimations: true));
      final gesture = await tester.startGesture(tester.getCenter(_header));
      await tester.pump();
      expect(_corner(tester), 16);
      await gesture.up();
      await tester.pump();
      expect(_corner(tester), 4);
    });
  });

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
