// M3EInputField and M3EAmountField, as the KMP kit's (M3EFormControls.kt):
// the label as its name, the error state, how the field grows, and the app's
// value as the source of truth.

import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;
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

    testWidgets('takes the focus the app gives it', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        _app(
          M3EInputField(
            value: '',
            onChanged: (_) {},
            labelText: 'Note',
            focusNode: focus,
          ),
        ),
      );
      expect(tester.testTextInput.isVisible, isFalse);
      focus.requestFocus();
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);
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
  });
}
