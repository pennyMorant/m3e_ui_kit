// M3ESlider, as Compose's VerticalSlider and CenteredTrack (Slider.kt).

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;

void main() {
  late List<double> changes;
  late List<double> ends;
  setUp(() {
    changes = [];
    ends = [];
  });

  /// In a box of 204, so that the track is 200 long.
  Future<void> show(
    WidgetTester tester, {
    double value = 0.5,
    double min = 0,
    double max = 1,
    int? divisions,
    bool vertical = false,
    bool topToBottom = true,
    bool centered = false,
    double trackSize = 16,
    bool enabled = true,
    bool autofocus = false,
    TextDirection direction = TextDirection.ltr,
  }) {
    var shown = value;
    return tester.pumpWidget(
      MaterialApp(
        theme: _theme,
        home: Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: vertical ? null : 204,
              height: vertical ? 204 : null,
              child: StatefulBuilder(
                builder: (context, setState) {
                  void change(double value) {
                    changes.add(value);
                    setState(() => shown = value);
                  }

                  return vertical
                      ? M3ESlider.vertical(
                          value: shown,
                          min: min,
                          max: max,
                          divisions: divisions,
                          topToBottom: topToBottom,
                          centered: centered,
                          trackSize: trackSize,
                          autofocus: autofocus,
                          onChanged: enabled ? change : null,
                          onChangeEnd: ends.add,
                        )
                      : M3ESlider(
                          value: shown,
                          min: min,
                          max: max,
                          divisions: divisions,
                          centered: centered,
                          trackSize: trackSize,
                          autofocus: autofocus,
                          onChanged: enabled ? change : null,
                          onChangeEnd: ends.add,
                        );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Finder paint() => find.descendant(
    of: find.byType(M3ESlider),
    matching: find.byType(CustomPaint),
  );

  testWidgets('is 48 across, or what a larger track needs', (tester) async {
    await show(tester);
    expect(tester.getSize(find.byType(M3ESlider)), const Size(204, 48));
    await show(tester, vertical: true);
    expect(tester.getSize(find.byType(M3ESlider)), const Size(48, 204));
    await show(tester, trackSize: 96);
    expect(tester.getSize(find.byType(M3ESlider)).height, 108);
  });

  testWidgets('a centred bar runs from the middle to the thumb', (
    tester,
  ) async {
    await show(tester, value: 0.75, centered: true);
    const inside = Radius.circular(2);
    const outside = Radius.circular(8);
    expect(
      tester.renderObject(paint()),
      paints
        // From the start to the middle, less the gap.
        ..rrect(
          rrect: RRect.fromLTRBAndCorners(
            0,
            -8,
            94,
            8,
            topLeft: outside,
            bottomLeft: outside,
            topRight: inside,
            bottomRight: inside,
          ),
          color: _cs.secondaryContainer,
        )
        ..circle(x: 8, y: 0, radius: 2, color: _cs.primary)
        ..rrect(color: _cs.secondaryContainer)
        ..circle(x: 192, y: 0, radius: 2, color: _cs.primary)
        // From the middle to the thumb, less its gap.
        ..rrect(
          rrect: RRect.fromLTRBR(100, -8, 142, 8, inside),
          color: _cs.primary,
        )
        ..rrect(
          rrect: RRect.fromLTRBR(148, -22, 152, 22, inside),
          color: _cs.primary,
        ),
    );
    // In the middle there is no bar: two parts, their dots and the thumb.
    await show(tester, centered: true);
    await tester.pumpWidget(const SizedBox());
    await show(tester, centered: true);
    expect(
      tester.renderObject(paint()),
      paintsExactlyCountTimes(#drawRRect, 3),
    );
  });

  testWidgets('the thumb narrows while it is pressed', (tester) async {
    await show(tester);
    final press = await tester.startGesture(
      tester.getCenter(find.byType(M3ESlider)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      tester.renderObject(paint()),
      paints
        ..rrect()
        ..rrect()
        ..rrect(
          rrect: RRect.fromLTRBR(99, -22, 101, 22, const Radius.circular(1)),
        ),
    );
    await press.up();
    await tester.pump();
  });

  testWidgets('a tap moves it there, once let go', (tester) async {
    await show(tester);
    final press = await tester.startGesture(const Offset(52, 24));
    await tester.pump(const Duration(milliseconds: 200));
    expect(changes, isEmpty);
    await press.up();
    await tester.pump();
    expect(changes, [0.25]);
    expect(ends, [0.25]);
  });

  testWidgets('a vertical one drags down, or up from the bottom', (
    tester,
  ) async {
    await show(tester, vertical: true, value: 0);
    await tester.dragFrom(const Offset(24, 2), const Offset(0, 100));
    await tester.pump();
    expect(changes.last, moreOrLessEquals(0.5, epsilon: 0.11));
    expect(ends, [changes.last]);
    await tester.pumpWidget(const SizedBox());
    changes.clear();
    ends.clear();
    await show(tester, vertical: true, topToBottom: false);
    await tester.tapAt(const Offset(24, 52));
    expect(changes, [0.75]);
  });

  testWidgets('steps, in any range', (tester) async {
    await show(tester, min: -10, max: 10, value: 0, divisions: 4);
    await tester.tapAt(const Offset(160, 24));
    expect(changes, [5]);
  });

  testWidgets('right to left, the start is on the right', (tester) async {
    await show(tester, direction: TextDirection.rtl);
    await tester.tapAt(const Offset(52, 24));
    expect(changes, [0.75]);
  });

  testWidgets('the keyboard moves it', (tester) async {
    await show(tester, divisions: 4, autofocus: true);
    await tester.pump();
    for (final key in [
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.home,
      LogicalKeyboardKey.end,
      LogicalKeyboardKey.pageDown,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
    }
    expect(changes, [0.75, 0.5, 0, 1, 0.75]);
    expect(ends, changes);
  });

  testWidgets('a screen reader moves it by a tenth', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester);
    final node = tester.getSemantics(find.byType(M3ESlider));
    expect(node.value, '50%');
    expect(node.increasedValue, '60%');
    expect(node.decreasedValue, '40%');
    tester.semantics.increase(find.semantics.byValue('50%'));
    await tester.pump();
    expect(changes, [0.6]);
    handle.dispose();
  });

  testWidgets('disabled, it doesn\'t move', (tester) async {
    await show(tester, enabled: false);
    await tester.tapAt(const Offset(52, 24));
    await tester.dragFrom(const Offset(100, 24), const Offset(80, 0));
    expect(changes, isEmpty);
    expect(ends, isEmpty);
  });

  testWidgets('disabled in a drag, its handle is whole again after', (
    tester,
  ) async {
    Finder painted() => find.descendant(
      of: find.byType(M3ESlider),
      matching: find.byType(CustomPaint),
    );
    PaintPattern handle(double width) => paints
      ..something(
        (method, arguments) =>
            method == #drawRRect &&
            (arguments[0] as RRect).height == 44 &&
            (arguments[0] as RRect).width == width,
      );
    await show(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(M3ESlider)),
    );
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();
    expect(painted(), handle(2));
    await show(tester, enabled: false);
    await gesture.up();
    await show(tester);
    expect(painted(), handle(4));
  });
}
