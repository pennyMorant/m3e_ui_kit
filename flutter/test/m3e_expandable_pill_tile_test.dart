// M3EExpandablePillTile's header against the KMP kit's, which is Compose's
// clickable ListItem (material3 1.5.0): its padding and spacing, its height
// and vertical alignment, the shape it morphs to on the expressive fast
// spatial spring as it is hovered, focused and pressed, its ripple and its
// semantics.

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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

  group('header height and alignment, as ListItem', () {
    testWidgets('one line: 10 above and below the 38dp badge', (tester) async {
      await tester.pumpWidget(_app());
      final header = _rectOf(tester, _header);
      // Taller than the one-line 56: the badge with the padding around it.
      expect(header.height, 10 + 38 + 10);
      expect(_badge(tester).top, header.top + 10);
      // Each slot centred on its own.
      expect(_title(tester).center.dy, header.center.dy);
      expect(_chevron(tester).center.dy, header.center.dy);
    });

    testWidgets('two lines: 72, the title over the subtitle, centred', (
      tester,
    ) async {
      await tester.pumpWidget(_app(subtitle: 'English'));
      final header = _rectOf(tester, _header);
      expect(header.height, 72);
      final title = _title(tester);
      final subtitle = _rectOf(tester, find.text('English'));
      // Stacked, with no gap, and centred together.
      expect(subtitle.top, title.bottom);
      expect(title.top - header.top, header.bottom - subtitle.bottom);
      expect(_badge(tester).center.dy, header.center.dy);
      expect(_chevron(tester).center.dy, header.center.dy);
    });

    testWidgets('a blank subtitle is none: one line, as the KMP kit', (
      tester,
    ) async {
      await tester.pumpWidget(_app(subtitle: '  '));
      expect(_rectOf(tester, _header).height, 10 + 38 + 10);
    });

    testWidgets('a tall item aligns its content to the top', (tester) async {
      // At 200% the title and subtitle stand 72 high, past the 60dp
      // breakpoint ((88 + 72) / 2 less the padding).
      await tester.pumpWidget(_app(subtitle: 'English', textScale: 2));
      final header = _rectOf(tester, _header);
      final title = _title(tester);
      expect(title.height + _rectOf(tester, find.text('English')).height, 72);
      expect(header.height, 10 + 72 + 10);
      expect(_badge(tester).top, header.top + 10);
      expect(title.top, header.top + 10);
      expect(_pill(tester).top, header.top + 10);
    });
  });

  group('header shape, as ListItemDefaults.shapes()', () {
    testWidgets('extra small (4) at rest', (tester) async {
      await tester.pumpWidget(_app());
      expect(_corner(tester), 4);
    });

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

    testWidgets('medium (12) under a mouse', (tester) async {
      await tester.pumpWidget(_app());
      final away = Offset(400, _rectOf(tester, _header).bottom + 200);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: away);
      addTearDown(mouse.removePointer);
      await tester.pump();
      expect(_corner(tester), 4);

      await mouse.moveTo(tester.getCenter(_header));
      await tester.pumpAndSettle();
      expect(_corner(tester), 12);

      await mouse.moveTo(away);
      await tester.pumpAndSettle();
      expect(_corner(tester), 4);
    });

    testWidgets('large (16) while focused from the keyboard', (tester) async {
      await tester.pumpWidget(_app());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_corner(tester), 16);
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

  testWidgets('opens on the default spatial spring to the last pixel, '
      'as Compose\'s expandVertically', (tester) async {
    await tester.pumpWidget(_app(subtitle: 'Shown in the app'));
    await tester.tap(_header);
    final heights = <double>[];
    while (tester.binding.hasScheduledFrame) {
      await tester.pump(const Duration(milliseconds: 16));
      heights.add(tester.getSize(_tile).height);
    }
    final open = heights.last;
    // It passes the open height, as the expressive spring does, and comes
    // back.
    expect(heights.reduce(math.max), greaterThan(open + 0.5));
    // Compose springs the clip in pixels, to within 0.01px: no last jump
    // to the open height that shows (a share of the height to within 0.01
    // ended 1% short, 0.7dp here).
    final settled = heights.lastIndexWhere((h) => h != open) + 1;
    expect(settled, greaterThan(0));
    expect((open - heights[settled - 1]).abs(), lessThan(0.05));
  });

  testWidgets('header ripple: Compose\'s, in the content color', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    final ink = tester.widget<InkWell>(_header);
    final onSurface = _theme.colorScheme.onSurface;
    // RippleDefaults.RippleAlpha, with no separate pressed highlight.
    expect(ink.splashFactory, InkRipple.splashFactory);
    expect(ink.splashColor, onSurface.withValues(alpha: 0.1));
    expect(ink.focusColor, onSurface.withValues(alpha: 0.1));
    expect(ink.hoverColor, onSurface.withValues(alpha: 0.08));
    expect(ink.highlightColor, Colors.transparent);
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
