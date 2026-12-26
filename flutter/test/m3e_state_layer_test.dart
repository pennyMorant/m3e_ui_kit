// The kit's own tappable components against Compose's ripple, which the KMP
// kit's take (kmp/m3e-uikit/.../ui/M3EStateLayerUiTest.kt): while a mouse
// hovers one, or it has keyboard focus, it shows a state layer in its
// content color, 8% hovered and 10% focused (StateTokens), never Flutter's
// own 4% and 12% of black. The pressable card, whose press is its scale,
// shows them too.

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

/// A component, where its ink well is, and the color its state layer takes.
typedef _Case = ({
  String name,
  Widget child,
  Finder ink,
  Color Function(WidgetTester tester) content,
});

Color _textColor(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!.color!;

Color _onSurface(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold))).colorScheme.onSurface;

Finder _inkOf(Type type) =>
    find.descendant(of: find.byType(type), matching: find.byType(InkWell));

Finder _inkAround(String text) =>
    find.ancestor(of: find.text(text), matching: find.byType(InkWell)).first;

final List<_Case> _cases = [
  (
    name: 'setting row',
    child: M3ESettingRow(title: 'Setting', onTap: () {}),
    ink: _inkOf(M3ESettingRow),
    content: _onSurface,
  ),
  (
    name: 'toggle row',
    child: M3EToggleRow(title: 'Toggle', value: false, onChanged: (_) {}),
    ink: _inkOf(M3EToggleRow),
    content: _onSurface,
  ),
  (
    name: 'add FAB',
    child: Center(child: M3EAddFab(onPressed: () {})),
    ink: _inkOf(M3EAddFab),
    content: (tester) => tester
        .widget<Icon>(
          find.descendant(
            of: find.byType(M3EAddFab),
            matching: find.byType(Icon),
          ),
        )
        .color!,
  ),
  (
    name: 'selectable pill',
    child: M3ESelectablePillGroup<String>(
      items: const ['a', 'b'],
      selectedValue: 'a',
      valueBuilder: (item) => item,
      labelBuilder: (_, item) => 'Pill $item',
      onSelected: (_) {},
    ),
    ink: _inkAround('Pill b'),
    content: (tester) => _textColor(tester, 'Pill b'),
  ),
  (
    name: 'pill segment',
    child: M3EPillSegmentedControl<int>(
      value: 0,
      items: const [
        M3EPillSegmentItem(value: 0, label: 'Day'),
        M3EPillSegmentItem(value: 1, label: 'Week'),
      ],
      onChanged: (_) {},
    ),
    ink: _inkAround('Week'),
    content: (tester) => _textColor(tester, 'Week'),
  ),
  (
    name: 'search bar clear button',
    child: M3ESearchBar(query: 'rent', onChanged: (_) {}),
    ink: _inkOf(M3ESearchBar),
    content: _onSurface,
  ),
  (
    name: 'pressable card',
    child: SizedBox(
      height: 96,
      child: M3EPressableCard(onPressed: () {}, child: const Text('Card')),
    ),
    ink: _inkOf(M3EPressableCard),
    content: (tester) => _textColor(tester, 'Card'),
  ),
];

Widget _app(Widget child) => MaterialApp(
  theme: M3ETheme.light(useDynamicColor: false),
  home: Scaffold(
    body: Center(child: SizedBox(width: 320, child: child)),
  ),
);

/// Whether an ink layer draws [color] at [opacity], as an ink highlight
/// does: its alpha stored in 8 bits.
Matcher _drawsLayer(Color color, double opacity) =>
    (paints..something((method, arguments) {
          for (final argument in arguments) {
            if (argument is! Paint) continue;
            final c = argument.color;
            if ((c.r - color.r).abs() < 1e-3 &&
                (c.g - color.g).abs() < 1e-3 &&
                (c.b - color.b).abs() < 1e-3 &&
                (c.a - opacity).abs() < 1.5 / 255) {
              return true;
            }
          }
          return false;
        }))
        as Matcher;

RenderObject _inkLayer(WidgetTester tester, Finder ink) =>
    Material.of(tester.element(ink)) as RenderObject;

Future<void> _focus(WidgetTester tester, Finder ink) async {
  final target = tester.widget<InkWell>(ink);
  for (var i = 0; i < 8; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused?.findAncestorWidgetOfExactType<InkWell>() == target) return;
  }
  fail('Tab never reached the ink well');
}

void main() {
  for (final c in _cases) {
    group(c.name, () {
      testWidgets('shows nothing at rest', (tester) async {
        await tester.pumpWidget(_app(c.child));
        final content = c.content(tester);
        final layer = _inkLayer(tester, c.ink);
        expect(layer, isNot(_drawsLayer(content, 0.08)));
        expect(layer, isNot(_drawsLayer(content, 0.1)));
      });

      testWidgets('shows 8% of its content color while hovered', (
        tester,
      ) async {
        await tester.pumpWidget(_app(c.child));
        final content = c.content(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(c.ink));
        await tester.pumpAndSettle();

        final layer = _inkLayer(tester, c.ink);
        expect(layer, _drawsLayer(content, m3eHoverOpacity));
        expect(layer, isNot(_drawsLayer(Colors.black, 0.04)));
      });

      testWidgets('shows 10% of its content color while focused', (
        tester,
      ) async {
        await tester.pumpWidget(_app(c.child));
        final content = c.content(tester);
        await _focus(tester, c.ink);

        final layer = _inkLayer(tester, c.ink);
        expect(layer, _drawsLayer(content, m3eFocusOpacity));
        expect(layer, isNot(_drawsLayer(Colors.black, 0.12)));
      });
    });
  }

  testWidgets('a press still draws its ripple in the content color', (
    tester,
  ) async {
    // The state layers take nothing from the press: an ink well's
    // overlayColor would also take over its splash color.
    await tester.pumpWidget(_app(M3ESettingRow(title: 'Row', onTap: () {})));
    final ink = _inkOf(M3ESettingRow);
    final content = _onSurface(tester);
    final finger = await tester.startGesture(tester.getCenter(ink));
    // The press registers after kPressTimeout; its ripple fades in after.
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 150));

    expect(
      _inkLayer(tester, ink),
      paints..something((method, arguments) {
        if (method != #drawCircle) return false;
        final paint = arguments.whereType<Paint>().single;
        return (paint.color.r - content.r).abs() < 1e-3 &&
            (paint.color.a - 0.1).abs() < 1.5 / 255;
      }),
    );
    await finger.up();
    await tester.pumpAndSettle();
  });
}

/// Compose's StateTokens, as the kit's components take them.
const double m3eHoverOpacity = 0.08;
const double m3eFocusOpacity = 0.1;
