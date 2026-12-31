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
