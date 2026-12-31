// M3EInputField and M3EAmountField, as the KMP kit's (M3EFormControls.kt):
// how the field grows, the label as its name, the error and disabled states,
// and the app's value as the source of truth.

import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;
Color get _disabled => _cs.onSurface.withValues(alpha: 0.38);

Widget _app(Widget child, {double textScale = 1}) => MaterialApp(
  theme: _theme,
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  ),
);

Color? _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

Rect _container(WidgetTester tester) =>
    tester.getRect(find.byType(InputDecorator));

InputDecoration _decoration(WidgetTester tester) =>
    tester.widget<InputDecorator>(find.byType(InputDecorator)).decoration;

void main() {
  group('M3EInputField', () {
    Future<void> pump(
      WidgetTester tester, {
      bool enabled = true,
      bool isError = false,
      String value = 'Fuel',
    }) => tester.pumpWidget(
      _app(
        M3EInputField(
          value: value,
          onChanged: (_) {},
          enabled: enabled,
          isError: isError,
          labelText: 'Note',
          hintText: 'What was it for?',
          supportingText: 'Shown in the list',
          suffixIcon: const Icon(Icons.close_rounded),
        ),
      ),
    );

    testWidgets('centres its text in a 56dp field, and at a text size whose '
        'line is taller than 24dp grows with it, 16dp above and below, as '
        'Compose\'s field (MinTextLineHeight)', (tester) async {
      for (final (scale, height, top) in [
        (1.0, 56.0, 18.0),
        (2.0, 72.0, 16.0),
      ]) {
        await tester.pumpWidget(
          _app(
            M3EInputField(value: 'Fuel', onChanged: (_) {}),
            textScale: scale,
          ),
        );
        final field = _container(tester);
        final text = tester.getRect(find.byType(EditableText));
        expect(field.height, height, reason: 'at ${scale}x');
        expect(text.top - field.top, top, reason: 'at ${scale}x');
        expect(field.bottom - text.bottom, top, reason: 'at ${scale}x');
      }
    });

    testWidgets('in error, its label, supporting text, border, cursor and '
        'trailing icon are in error', (tester) async {
      await pump(tester, isError: true);
      expect(_textColor(tester, 'Note'), _cs.error);
      expect(_textColor(tester, 'Shown in the list'), _cs.error);
      final decoration = _decoration(tester);
      expect(decoration.enabledBorder, decoration.errorBorder);
      expect(decoration.focusedBorder, decoration.focusedErrorBorder);
      expect(
        (decoration.errorBorder! as OutlineInputBorder).borderSide,
        BorderSide(color: _cs.error, width: 1),
      );
      expect(
        (decoration.focusedErrorBorder! as OutlineInputBorder).borderSide,
        BorderSide(color: _cs.error, width: 2),
      );
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).cursorColor,
        _cs.error,
      );
      expect(
        IconTheme.of(tester.element(find.byIcon(Icons.close_rounded))).color,
        _cs.error,
      );
    });

    testWidgets('disabled, in error or not, it is in the disabled colour '
        'with no border', (tester) async {
      for (final isError in [false, true]) {
        await pump(tester, enabled: false, isError: isError);
        expect(_textColor(tester, 'Note'), _disabled);
        expect(_textColor(tester, 'Shown in the list'), _disabled);
        expect(
          IconTheme.of(tester.element(find.byIcon(Icons.close_rounded))).color,
          _disabled,
        );
        final decoration = _decoration(tester);
        // Not in Flutter's error state, so the disabled border is drawn.
        expect(decoration.enabled, isFalse);
        expect(decoration.errorText, isNull);
        expect(decoration.error, isNull);
        expect(
          (decoration.disabledBorder! as OutlineInputBorder).borderSide,
          BorderSide.none,
        );
      }
    });

    testWidgets('its label is its name, and in error it says so', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(tester);
      expect(find.bySemanticsLabel('Note'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(EditableText)),
        isSemantics(
          label: 'Note',
          value: 'Fuel',
          isTextField: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      expect(
        tester
            .getSemantics(find.byType(EditableText))
            .getSemanticsData()
            .validationResult,
        SemanticsValidationResult.none,
      );

      // As Compose's defaultErrorSemantics, enabled or not.
      for (final enabled in [true, false]) {
        await pump(tester, isError: true, enabled: enabled);
        final node = tester.getSemantics(find.byType(EditableText));
        expect(
          node,
          isSemantics(
            label: 'Note',
            hint: 'Invalid input',
            hasEnabledState: true,
            isEnabled: enabled,
          ),
        );
        expect(
          node.getSemanticsData().validationResult,
          SemanticsValidationResult.invalid,
        );
      }
      semantics.dispose();
    });

    testWidgets('offers each edit to the app, and shows the value the app '
        'has', (tester) async {
      var value = 'Fuel';
      final edits = <String>[];
      var accept = true;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => M3EInputField(
              value: value,
              onChanged: (text) {
                edits.add(text);
                if (accept) setState(() => value = text.trim());
              },
              labelText: 'Note',
            ),
          ),
        ),
      );
      String shown() => tester
          .widget<EditableText>(find.byType(EditableText))
          .controller
          .text;

      await tester.enterText(find.byType(TextField), 'Gas ');
      await tester.pump();
      await tester.pump();
      expect(edits, ['Gas ']);
      // The app trimmed it.
      expect(shown(), 'Gas');

      accept = false;
      await tester.enterText(find.byType(TextField), 'Rent');
      await tester.pump();
      await tester.pump();
      // The app kept its value.
      expect(shown(), 'Gas');
    });

    testWidgets('grows with its text unless single-line', (tester) async {
      for (final singleLine in [true, false]) {
        await tester.pumpWidget(
          _app(
            M3EInputField(
              value: 'One\nTwo\nThree',
              onChanged: (_) {},
              singleLine: singleLine,
            ),
          ),
        );
        expect(
          tester.widget<EditableText>(find.byType(EditableText)).maxLines,
          singleLine ? 1 : null,
        );
      }
    });

    testWidgets('of more lines, 16dp above and below its text however many '
        'lines it takes, and 56dp while it takes one, as Compose\'s field', (
      tester,
    ) async {
      for (final (value, height, top) in [
        ('One', 56.0, 18.0),
        ('', 56.0, 18.0),
        ('One\nTwo', 72.0, 16.0),
        ('One\nTwo\nThree', 92.0, 16.0),
      ]) {
        await tester.pumpWidget(
          _app(
            M3EInputField(
              value: value,
              onChanged: (_) {},
              hintText: 'Memo',
              singleLine: false,
            ),
          ),
        );
        await tester.pump();
        final field = _container(tester);
        final text = tester.getRect(find.byType(EditableText));
        expect(field.height, height, reason: value);
        expect(text.top - field.top, top, reason: value);
      }
    });
  });

  group('M3EAmountField', () {
    Future<void> pump(
      WidgetTester tester, {
      bool enabled = true,
      bool isError = false,
      double textScale = 1,
    }) => tester.pumpWidget(
      _app(
        M3EAmountField(
          value: '',
          onChanged: (_) {},
          enabled: enabled,
          isError: isError,
          labelText: 'Amount',
          currencySymbol: '€',
        ),
        textScale: textScale,
      ),
    );

    testWidgets('draws its label above an amount field with the decimal '
        'keyboard', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester);
      final typography = tester
          .element(find.byType(M3EAmountField))
          .m3eTypography;
      expect(
        tester.getRect(find.text('Amount')).bottom,
        _container(tester).top - 6,
      );
      expect(_textColor(tester, 'Amount'), _cs.onSurfaceVariant);
      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.style.fontSize, typography.amountInput.fontSize);
      expect(
        editable.keyboardType,
        const TextInputType.numberWithOptions(decimal: true),
      );
      // The locale's zero, as the KMP field's placeholder.
      expect(find.text('0.00'), findsWidgets);
      expect(
        tester.getSemantics(find.byType(EditableText)),
        isSemantics(label: 'Amount\n0.00', isTextField: true),
      );
      // The label drawn above says nothing of its own.
      expect(find.bySemanticsLabel(RegExp('Amount')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('in error, its label, border and cursor are in error; '
        'disabled, it is not', (tester) async {
      await pump(tester, isError: true);
      expect(_textColor(tester, 'Amount'), _cs.error);
      expect(
        _decoration(tester).enabledBorder,
        _decoration(tester).errorBorder,
      );
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).cursorColor,
        _cs.error,
      );

      await pump(tester, isError: true, enabled: false);
      expect(_textColor(tester, 'Amount'), _disabled);
      expect(_decoration(tester).errorText, isNull);
    });
  });
}
