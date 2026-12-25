// Parity tests for the port of Compose's DragHandle.kt: the sizes, colors
// and shapes of DragHandleTokens at rest, pressed and dragged, the touch
// target, the state layers, the drag and the semantics.

import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _scheme => _theme.colorScheme;

Widget _app(
  Widget handle, {
  ThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) => MaterialApp(
  theme: theme ?? _theme,
  home: Directionality(
    textDirection: textDirection,
    child: Scaffold(body: Center(child: handle)),
  ),
);

Finder get _handle => find.byType(M3EVerticalDragHandle);

/// The painted handle, inside its touch target.
Finder get _paint =>
    find.descendant(of: _handle, matching: find.byType(CustomPaint)).last;

/// The color the handle's state layers are drawn in: Compose's
/// `LocalContentColor`.
Color _contentColor(WidgetTester tester) =>
    IconTheme.of(tester.element(_handle)).color!;

/// Whether a color is [expected] to 8-bit precision: a painted color loses
/// the rest.
Matcher _sameColor(Color expected) => predicate<Color>(
  (actual) => actual.toARGB32() == expected.toARGB32(),
  'is ${expected.toARGB32().toRadixString(16)}',
);

/// The colors of the paths the handle draws, in order.
List<Color> _fills(WidgetTester tester) {
  final colors = <Color>[];
  expect(
    tester.renderObject(_paint),
    paints..everything((method, arguments) {
      if (method == #drawPath) colors.add((arguments[1] as Paint).color);
      return true;
    }),
  );
  return colors;
}

void main() {
  group('defaults', () {
    test('match DragHandleTokens', () {
      expect(
        M3EVerticalDragHandleDefaults.sizes(),
        const M3EDragHandleSizes(
          size: Size(4, 48),
          pressedSize: Size(12, 52),
          draggedSize: Size(12, 52),
        ),
      );
      expect(
        M3EVerticalDragHandleDefaults.colors(_scheme),
        M3EDragHandleColors(
          color: _scheme.outline,
          pressedColor: _scheme.onSurface,
          draggedColor: _scheme.onSurface,
        ),
      );
      const medium = RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      );
      expect(
        M3EVerticalDragHandleDefaults.shapes(),
        const M3EDragHandleShapes(
          shape: StadiumBorder(),
          pressedShape: medium,
          draggedShape: medium,
        ),
      );
    });

    test('a value given replaces only its default', () {
      final colors = M3EVerticalDragHandleDefaults.colors(
        _scheme,
        draggedColor: const Color(0xFF123456),
      );
      expect(colors.color, _scheme.outline);
      expect(colors.draggedColor, const Color(0xFF123456));
      expect(
        M3EVerticalDragHandleDefaults.sizes(size: const Size(6, 40)).size,
        const Size(6, 40),
      );
      expect(
        M3EVerticalDragHandleDefaults.sizes().copyWith(
          draggedSize: const Size(16, 56),
        ),
        const M3EDragHandleSizes(
          size: Size(4, 48),
          pressedSize: Size(12, 52),
          draggedSize: Size(16, 56),
        ),
      );
      expect(
        M3EVerticalDragHandleDefaults.shapes(shape: const CircleBorder()).shape,
        const CircleBorder(),
      );
    });
  });

  group('at rest', () {
    testWidgets('a 4 by 48 outline pill, centred in a 48 touch target', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const M3EVerticalDragHandle()));

      final target = tester.getRect(_handle);
      final handle = tester.getRect(_paint);
      expect(target.size, const Size(48, 48));
      expect(handle.size, const Size(4, 48));
      expect(handle.center, target.center);
      expect(
        tester.renderObject(_paint),
        paints..path(
          color: _scheme.outline,
          includes: const [Offset(2, 24), Offset(0.5, 24), Offset(2, 0.5)],
          excludes: const [Offset(0.2, 0.2), Offset(3.8, 47.8)],
        ),
      );
      expect(_fills(tester), hasLength(1));
    });

    testWidgets('a shrink-wrapped theme reserves no touch target', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const M3EVerticalDragHandle(),
          theme: _theme.copyWith(
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      );
      expect(tester.getSize(_handle), const Size(4, 48));
    });

    testWidgets('stretched between two panes, the handle keeps its own size, '
        'centred in a 48 touch target as tall as the panes', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: _theme,
          home: const Scaffold(
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: SizedBox()),
                M3EVerticalDragHandle(),
                Expanded(child: SizedBox()),
              ],
            ),
          ),
        ),
      );
      final target = tester.getRect(_handle);
      // The handle takes the height it is given, as upstream's Box does.
      expect(target.size, const Size(48, 600));
      expect(tester.getSize(_paint), const Size(4, 48));
      expect(tester.getCenter(_paint), target.center);

      final gesture = await tester.startGesture(target.center);
      await tester.pump();
      expect(tester.getSize(_paint), const Size(12, 52));
      expect(tester.getCenter(_paint), target.center);
      expect(tester.getSize(_handle), const Size(48, 600));
      await gesture.up();
      await tester.pump();
      expect(tester.getSize(_paint), const Size(4, 48));
    });

    testWidgets('in a slot narrower than its touch target, the handle keeps '
        'its own size, centred in the slot', (tester) async {
      await tester.pumpWidget(
        _app(const SizedBox(width: 24, child: M3EVerticalDragHandle())),
      );
      final target = tester.getRect(_handle);
      expect(target.size, const Size(24, 48));
      expect(tester.getSize(_paint), const Size(4, 48));
      expect(tester.getCenter(_paint), target.center);

      final gesture = await tester.startGesture(target.center);
      await tester.pump();
      expect(tester.getSize(_paint), const Size(12, 52));
      expect(tester.getSize(_handle), const Size(24, 52));
      expect(tester.getCenter(_paint), tester.getCenter(_handle));
      await gesture.up();
      await tester.pump();
      expect(tester.getSize(_paint), const Size(4, 48));
    });

    testWidgets('mirrors nothing right-to-left: the handle is symmetric', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(const M3EVerticalDragHandle(), textDirection: TextDirection.rtl),
      );
      expect(tester.getRect(_paint).center, tester.getRect(_handle).center);
      expect(tester.getSize(_paint), const Size(4, 48));
    });
  });

  group('pressed', () {
    testWidgets('widens to 12 by 52 in onSurface at once, and back on '
        'release', (tester) async {
      await tester.pumpWidget(_app(const M3EVerticalDragHandle()));
      final center = tester.getCenter(_handle);

      final gesture = await tester.startGesture(center);
      await tester.pump();
      expect(tester.getSize(_paint), const Size(12, 52));
      // The target grows with the taller handle.
      expect(tester.getSize(_handle), const Size(48, 52));
      expect(tester.getCenter(_paint), center);
      expect(
        tester.renderObject(_paint),
        paints..path(color: _scheme.onSurface),
      );
      // Upstream switches the size without animating it.
      expect(tester.binding.hasScheduledFrame, isFalse);

      await gesture.up();
      await tester.pump();
      expect(tester.getSize(_paint), const Size(4, 48));
      expect(tester.renderObject(_paint), paints..path(color: _scheme.outline));
    });

    testWidgets('the 12 corners clamp to a pill at 12 wide; on a wider '
        'handle they show', (tester) async {
      await tester.pumpWidget(
        _app(
          M3EVerticalDragHandle(
            sizes: M3EVerticalDragHandleDefaults.sizes(
              size: const Size(40, 48),
              pressedSize: const Size(40, 52),
            ),
          ),
        ),
      );
      // A pill of radius 20 leaves (2, 6) out; 12 corners take it in.
      expect(
        tester.renderObject(_paint),
        paints..path(excludes: const [Offset(2, 6)]),
      );
      final gesture = await tester.startGesture(tester.getCenter(_handle));
      await tester.pump();
      expect(
        tester.renderObject(_paint),
        paints..path(
          includes: const [Offset(2, 6)],
          excludes: const [Offset(0.5, 0.5)],
        ),
      );
      await gesture.up();
    });

    testWidgets('a pointer leaving the target ends the press', (tester) async {
      await tester.pumpWidget(_app(const M3EVerticalDragHandle()));
      final gesture = await tester.startGesture(tester.getCenter(_handle));
      await tester.pump();
      expect(tester.getSize(_paint), const Size(12, 52));

      await gesture.moveBy(const Offset(0, 60));
      await tester.pump();
      expect(tester.getSize(_paint), const Size(4, 48));
      await gesture.up();
    });
  });

  group('dragged', () {
    testWidgets('a sideways drag reports its moves and keeps the handle '
        'wide, under a 16% state layer of the content color', (tester) async {
      final events = <String>[];
      var moved = 0.0;
      await tester.pumpWidget(
        _app(
          M3EVerticalDragHandle(
            onDragStart: (_) => events.add('start'),
            onDragUpdate: (details) => moved += details.delta.dx,
            onDragEnd: (_) => events.add('end'),
          ),
        ),
      );

      final gesture = await tester.startGesture(tester.getCenter(_handle));
      await gesture.moveBy(const Offset(kDragSlopDefault, 0));
      await gesture.moveBy(const Offset(30, 0));
      await tester.pump();
      expect(events, ['start']);
      expect(moved, 30);
      expect(tester.getSize(_paint), const Size(12, 52));
      final fills = _fills(tester);
      expect(fills, hasLength(2));
      expect(fills[0], _sameColor(_scheme.onSurface));
      final content = _contentColor(tester);
      expect(fills[1], _sameColor(content.withValues(alpha: content.a * 0.16)));

      // Past the touch target, the drag still holds the handle wide.
      await gesture.moveBy(const Offset(100, 0));
      await tester.pump();
      expect(tester.getSize(_paint), const Size(12, 52));

      await gesture.up();
      await tester.pump();
      expect(events, ['start', 'end']);
      expect(tester.getSize(_paint), const Size(4, 48));
      expect(_fills(tester), hasLength(1));
    });

    testWidgets('custom dragged values win', (tester) async {
      await tester.pumpWidget(
        _app(
          M3EVerticalDragHandle(
            sizes: M3EVerticalDragHandleDefaults.sizes(
              draggedSize: const Size(16, 56),
            ),
            colors: M3EVerticalDragHandleDefaults.colors(
              _scheme,
              draggedColor: _scheme.primary,
            ),
            onDragUpdate: (_) {},
          ),
        ),
      );
      final gesture = await tester.startGesture(tester.getCenter(_handle));
      await tester.pump();
      expect(tester.getSize(_paint), const Size(12, 52));
      await gesture.moveBy(const Offset(kDragSlopDefault + 10, 0));
      await tester.pump();
      expect(tester.getSize(_paint), const Size(16, 56));
      expect(_fills(tester).first, _sameColor(_scheme.primary));
      await gesture.up();
    });
  });

  testWidgets('hovered: an 8% state layer, the size unchanged', (tester) async {
    await tester.pumpWidget(_app(const M3EVerticalDragHandle()));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(_handle));
    await tester.pump();

    expect(tester.getSize(_paint), const Size(4, 48));
    final fills = _fills(tester);
    expect(fills, hasLength(2));
    expect(fills[0], _sameColor(_scheme.outline));
    final content = _contentColor(tester);
    expect(fills[1], _sameColor(content.withValues(alpha: content.a * 0.08)));

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(_fills(tester), hasLength(1));
  });

  group('semantics', () {
    testWidgets('none of its own by default, as upstream', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(const M3EVerticalDragHandle()));
      expect(
        find.descendant(of: _handle, matching: find.byType(Semantics)),
        findsNothing,
      );
      handle.dispose();
    });

    testWidgets('a label, and a button when it can be tapped', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await tester.pumpWidget(
        _app(const M3EVerticalDragHandle(semanticLabel: 'Resize panes')),
      );
      var node = tester.getSemantics(_handle);
      expect(node.label, 'Resize panes');
      expect(node.flagsCollection.isButton, isFalse);
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);

      await tester.pumpWidget(
        _app(
          M3EVerticalDragHandle(
            semanticLabel: 'Resize panes',
            onPressed: () => taps++,
          ),
        ),
      );
      node = tester.getSemantics(_handle);
      expect(node.flagsCollection.isButton, isTrue);
      tester.semantics.tap(find.semantics.byLabel('Resize panes'));
      expect(taps, 1);
      await tester.tap(_handle);
      expect(taps, 2);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  });
}
