// M3EInputField and M3EAmountField, as the KMP kit's (M3EFormControls.kt):
// the label 6dp above the field and its name, the supporting text 4dp under
// it, the error state, disabled over error as in Compose's
// OutlinedTextField, the app's value as the source of truth, and the
// amount's currency symbol centred on the input line as Compose centres
// its prefix.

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

    testWidgets('draws its label 6dp above the field and the supporting text '
        '4dp under it', (tester) async {
      await pump(tester);
      final typography = tester
          .element(find.byType(M3EInputField))
          .m3eTypography;
      final field = _container(tester);
      expect(tester.getRect(find.text('Note')).bottom, field.top - 6);
      expect(
        tester.getRect(find.text('Shown in the list')).top,
        field.bottom + 4,
      );
      // OutlinedTextFieldDefaults.MinHeight.
      expect(field.height, 56);
      final label = tester.widget<Text>(find.text('Note')).style!;
      expect(label.fontSize, typography.supportingLabel.fontSize);
      expect(label.fontWeight, typography.supportingLabel.fontWeight);
      expect(label.color, _cs.onSurfaceVariant);
      final supporting = tester
          .widget<Text>(find.text('Shown in the list'))
          .style!;
      expect(supporting.fontSize, typography.supporting.fontSize);
      expect(supporting.color, _cs.onSurfaceVariant);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).style.fontSize,
        typography.body.fontSize,
      );
    });

    testWidgets('a blank label or supporting text is not drawn', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          M3EInputField(
            value: '',
            onChanged: (_) {},
            labelText: ' ',
            supportingText: '',
          ),
        ),
      );
      expect(tester.getRect(find.byType(M3EInputField)), _container(tester));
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

    testWidgets('of more lines, grows in the frame its text wraps to a '
        'second line, as it is typed', (tester) async {
      var value = 'Fuel';
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => M3EInputField(
              value: value,
              onChanged: (text) => setState(() => value = text),
              singleLine: false,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(_container(tester).height, 56);
      // 60 of the test font's 14dp squares do not fit on one line of the
      // 768dp field.
      await tester.enterText(find.byType(TextField), 'x' * 60);
      await tester.pump();
      expect(_container(tester).height, 72);
      await tester.enterText(find.byType(TextField), 'x' * 10);
      await tester.pump();
      expect(_container(tester).height, 56);
    });

    testWidgets('of more lines and empty, makes room for its hint as for its '
        'text', (tester) async {
      await tester.pumpWidget(
        _app(
          M3EInputField(
            value: '',
            onChanged: (_) {},
            hintText: 'x' * 60,
            singleLine: false,
          ),
        ),
      );
      await tester.pump();
      final field = _container(tester);
      final hint = tester.getRect(find.text('x' * 60));
      expect(field.height, 72);
      expect(hint.top - field.top, 16);
    });

    testWidgets('of more lines, lays out at its intrinsic width, as in a '
        'dialog', (tester) async {
      await tester.pumpWidget(
        _app(
          Center(
            child: IntrinsicWidth(
              child: M3EInputField(
                value: 'One\nTwo',
                onChanged: (_) {},
                singleLine: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(_container(tester).height, 72);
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

    testWidgets('centres its currency symbol on the input line, as Compose '
        'centres a prefix', (tester) async {
      for (final scale in [1.0, 2.0]) {
        await pump(tester, textScale: scale);
        await tester.enterText(find.byType(TextField), '12');
        await tester.pump();
        expect(
          tester.getCenter(find.text('€')).dy,
          moreOrLessEquals(
            tester.getCenter(find.byType(EditableText)).dy,
            epsilon: 0.01,
          ),
          reason: 'at ${scale}x',
        );
      }
    });
  });

  test('the type scale centres its glyphs in the line height, as Compose\'s '
      'LineHeightStyle.Center', () {
    final theme = M3ETextTheme.build();
    final styles = [
      theme.displayLarge,
      theme.displayMedium,
      theme.displaySmall,
      theme.headlineLarge,
      theme.headlineMedium,
      theme.headlineSmall,
      theme.titleLarge,
      theme.titleMedium,
      theme.titleSmall,
      theme.bodyLarge,
      theme.bodyMedium,
      theme.bodySmall,
      theme.labelLarge,
      theme.labelMedium,
      theme.labelSmall,
    ];
    for (final style in styles) {
      expect(style!.leadingDistribution, TextLeadingDistribution.even);
    }
    final roles = M3ETypography.from(theme);
    for (final role in [
      roles.pageTitle,
      roles.body,
      roles.actionLabel,
      roles.amountInput,
      roles.featuredMetric,
    ]) {
      expect(role.leadingDistribution, TextLeadingDistribution.even);
    }
  });
}
