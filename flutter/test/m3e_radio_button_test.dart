// M3ERadioButton, as Compose's RadioButton (RadioButton.kt).

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;

void main() {
  Future<List<int?>> show(
    WidgetTester tester, {
    int group = 1,
    bool enabled = true,
    Color? selectedColor,
  }) async {
    final changes = <int?>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme,
        home: Center(
          child: RadioGroup<int>(
            groupValue: group,
            onChanged: changes.add,
            child: Material(
              child: M3ERadioButton<int>(
                value: 1,
                enabled: enabled,
                selectedColor: selectedColor,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return changes;
  }

  Finder paint() => find.descendant(
    of: find.byType(M3ERadioButton<int>),
    matching: find.byType(CustomPaint),
  );

  testWidgets('a ring of 20 with a dot of 10, in 48', (tester) async {
    await show(tester);
    expect(
      tester.getSize(find.byType(M3ERadioButton<int>)),
      const Size.square(48),
    );
    expect(
      tester.renderObject(paint().last),
      paints
        ..circle(color: Colors.transparent)
        // A 2dp stroke about a radius of 9: 8 to 10.
        ..circle(radius: 9, strokeWidth: 2, color: _cs.primary)
        ..circle(radius: 5, color: _cs.primary),
    );
  });

  testWidgets('the ring and the dot share a colour of one\'s own', (
    tester,
  ) async {
    const green = Color(0xFF00AA00);
    await show(tester, selectedColor: green);
    expect(
      tester.renderObject(paint().last),
      paints
        ..circle(color: Colors.transparent)
        ..circle(color: green)
        ..circle(color: green),
    );
  });

  testWidgets('not selected, onSurfaceVariant; a press selects', (
    tester,
  ) async {
    final changes = await show(tester, group: 2);
    expect(
      tester.renderObject(paint().last),
      paints
        ..circle(color: Colors.transparent)
        ..circle(radius: 9, color: _cs.onSurfaceVariant),
    );
    await tester.tap(find.byType(M3ERadioButton<int>));
    expect(changes, [1]);
  });

  testWidgets('disabled, onSurface at 0.38 and no press', (tester) async {
    final changes = await show(tester, group: 2, enabled: false);
    expect(
      tester.renderObject(paint().last),
      paints
        ..circle(color: Colors.transparent)
        ..circle(color: _cs.onSurface.withValues(alpha: 0.38)),
    );
    await tester.tap(find.byType(M3ERadioButton<int>), warnIfMissed: false);
    expect(changes, isEmpty);
  });
}
