/// @docImport 'm3e_input_field.dart';
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../platform/m3e_number_format.dart';
import '../platform/m3e_strings.dart';
import '../theme/m3e_colors.dart';
import '../theme/m3e_radius.dart';
import '../theme/m3e_typography.dart';

/// Factory helpers for the decoration of the KMP kit's `M3EInputField` and
/// `M3EAmountField`, which are Compose `OutlinedTextField`s: an
/// `insetSurfaceColor` container with an 18dp radius and no visible border
/// until focused, then Compose's 2dp border in `primary`; `error` borders
/// (1dp, 2dp focused) in error, with `supporting` helper and error text 4dp
/// below the field.
///
/// [M3EInputField] and [M3EAmountField] are the KMP fields themselves, with
/// these decorations. For a field of your own, note that the KMP fields also
/// set the input's text style (`body`, or `amountInput` for amounts, in
/// `onSurface`) and draw their label above the field; a decoration can do
/// neither, so give the [TextField] that style yourself. [standard]'s
/// `labelText` is Flutter's own floating label.
///
/// In a disabled field (`TextField.enabled` false), as the KMP fields with
/// `enabled = false`, the container stays and the hint, prefix, icons and
/// helper text are in Compose's disabled colour, `onSurface` at 38%; so is
/// the text, which Flutter's [TextField] colours itself when its style has
/// no colour, as the kit's typography roles have none. Unlike the KMP
/// fields, a disabled field in error keeps its error border and text: a
/// decoration cannot change them by state.
abstract final class M3EInputDecoration {
  /// Compose's OutlinedTextFieldDefaults.FocusedBorderThickness.
  static const double focusedBorderWidth = 2;

  /// Compose's OutlinedTextFieldDefaults.UnfocusedBorderThickness.
  static const double unfocusedBorderWidth = 1;

  /// The KMP kit's `M3EInputField`: a `body` placeholder in
  /// `onSurfaceVariant`, Compose's own placeholder colour
  /// (`OutlinedTextFieldTokens.InputPlaceholderColor`), which keeps 4.5:1 on
  /// the field's `insetSurfaceColor`.
  ///
  /// It pads one line of `body` out to Compose's 56dp field. A field of
  /// more lines keeps that 4dp under its text, where Compose's has 16dp
  /// below any text of two lines or more; [M3EInputField] drops it once its
  /// text takes a second line.
  static InputDecoration standard(
    BuildContext context, {
    String? labelText,
    String? hintText,
    IconData? prefixIcon,
    Color? accentColor,
    String? suffixText,
  }) {
    final cs = Theme.of(context).colorScheme;
    return _outlined(
      context,
      accentColor: accentColor,
      labelText: labelText,
      hintText: hintText,
      hintStyle: _byState(
        context.m3eTypography.body,
        cs.onSurfaceVariant,
        disabled: _disabled(cs),
      ),
      suffixText: suffixText,
      // Compose's OutlinedTextField pads its text 16dp all round
      // (OutlinedTextFieldDefaults.contentPadding()) and centres it in a
      // line at least 24dp high (MinTextLineHeight). Flutter centres the
      // text in an outlined field too, so more padding below makes up a
      // shorter line: 4dp for the KMP field's 20dp `body` line, the same
      // 56dp field (OutlinedTextFieldDefaults.MinHeight); none where the
      // text scale makes the line 24dp or more, as Compose's field then
      // grows with its text. Flutter adds a 4dp input gap on each side of
      // the text in an outlined field.
      contentPadding: EdgeInsetsDirectional.fromSTEB(
        12,
        16,
        12,
        16 + _lineShortfall(context, context.m3eTypography.body),
      ),
      prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
    );
  }

  /// The KMP kit's `M3EAmountField`: a hint in `amountInput`
  /// (`onSurfaceVariant`, Compose's placeholder colour) after an
  /// always-shown [currencySymbol] in `featuredMetric`. A [prefixIcon], if
  /// given, takes the symbol's place.
  ///
  /// The hint is [hintText], or when that is null [defaultAmountHint]: a
  /// zero with two decimals as the app's locale writes numbers ("0.00", or
  /// "0,00" where the decimal separator is a comma).
  static InputDecoration amount(
    BuildContext context, {
    String? labelText,
    String? hintText,
    String currencySymbol = r'$',
    IconData? prefixIcon,
    Color? accentColor,
    String? suffixText,
  }) {
    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    final accent = accentColor ?? cs.primary;
    final disabled = _disabled(cs);
    return _outlined(
      context,
      accentColor: accentColor,
      labelText: labelText,
      // Shows the prefix with the field empty and unfocused too, as Compose
      // does in a field without a label in it (TextFieldImpl affixOpacity).
      floatingLabelBehavior: FloatingLabelBehavior.always,
      hintText: hintText ?? defaultAmountHint(context),
      hintStyle: _byState(
        typography.amountInput,
        cs.onSurfaceVariant,
        disabled: disabled,
      ),
      suffixText: suffixText,
      // 16dp all round, as Compose; the 44dp `amountInput` line needs no
      // minimum.
      contentPadding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12,
        vertical: 16,
      ),
      prefix: prefixIcon == null
          ? Padding(
              // Compose's PrefixSuffixTextPadding (2dp) and the KMP
              // field's own 4dp.
              padding: const EdgeInsetsDirectional.only(end: 6),
              // In the prefix style's colour, which the field resolves for
              // its state: the accent, or disabled.
              child: Builder(
                builder: (context) => Transform.translate(
                  offset: Offset(
                    0,
                    -_prefixRise(context, typography, currencySymbol),
                  ),
                  child: Text(
                    currencySymbol,
                    style: typography.featuredMetric.copyWith(
                      color: DefaultTextStyle.of(context).style.color,
                    ),
                  ),
                ),
              ),
            )
          : null,
      prefixStyle: _byState(const TextStyle(), accent, disabled: disabled),
      prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 28),
      prefixIconColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.disabled) ? disabled : accent,
      ),
    );
  }

  /// The hint [amount] shows by default, the KMP kit's
  /// `M3EAmountFieldDefaults.placeholder()`: a zero with two decimals as the
  /// app's locale writes numbers, so it has the decimal separator the
  /// locale's decimal keyboard offers. "0.00" in English or Japanese, "0,00"
  /// in German or French, in the locale's own digits where it uses them
  /// ("٠٫٠٠" in Egyptian Arabic).
  ///
  /// The locale is the one [Localizations] resolved for the app, as for
  /// Material's own text, or the platform's outside a [WidgetsApp]; a
  /// widget that calls this rebuilds when it changes. Call it for the same
  /// zero in a hint of the app's own.
  static String defaultAmountHint(BuildContext context) =>
      zeroAmountFor(appLocaleOf(context));

  /// How far above Flutter's place the amount's currency symbol sits in
  /// Compose: Compose centres the prefix and the input line each in the
  /// field (TextFieldLayout), Flutter sets the prefix on the input's
  /// baseline. For the `amountInput` line and a `featuredMetric` symbol, at
  /// the app's text scale: about 3dp in Roboto.
  static double _prefixRise(
    BuildContext context,
    M3ETypography typography,
    String symbol,
  ) {
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    TextPainter line(TextStyle style, String text) => TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: direction,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final input = line(typography.amountInput, '0');
    final prefix = line(typography.featuredMetric, symbol);
    final rise =
        input.computeDistanceToActualBaseline(TextBaseline.alphabetic) -
        prefix.computeDistanceToActualBaseline(TextBaseline.alphabetic) -
        (input.height - prefix.height) / 2;
    input.dispose();
    prefix.dispose();
    return rise;
  }

  /// How much shorter than Compose's `MinTextLineHeight` (24dp) a line of
  /// [style] is at the app's text scale; 0 when it is as tall or taller.
  static double _lineShortfall(BuildContext context, TextStyle style) {
    final line = TextPainter(
      text: TextSpan(text: ' ', style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final height = line.height;
    line.dispose();
    return math.max(0, _minTextLineHeight - height);
  }

  /// Compose's `MinTextLineHeight`, the least height of a field's line.
  static const double _minTextLineHeight = 24;

  /// Compose's colour for a disabled field's content: `onSurface` at 38%
  /// (`OutlinedTextFieldTokens.Disabled*Opacity`).
  static Color _disabled(ColorScheme cs) =>
      cs.onSurface.withValues(alpha: 0.38);

  /// [style] in [color], or in [disabled] when the field is disabled.
  static TextStyle _byState(
    TextStyle style,
    Color color, {
    required Color disabled,
  }) => WidgetStateTextStyle.resolveWith(
    (states) => style.copyWith(
      color: states.contains(WidgetState.disabled) ? disabled : color,
    ),
  );

  static InputDecoration _outlined(
    BuildContext context, {
    required Color? accentColor,
    required String? labelText,
    required String? hintText,
    required TextStyle hintStyle,
    required String? suffixText,
    required EdgeInsetsGeometry contentPadding,
    FloatingLabelBehavior? floatingLabelBehavior,
    Widget? prefix,
    TextStyle? prefixStyle,
    Widget? prefixIcon,
    Color? prefixIconColor,
  }) {
    final cs = Theme.of(context).colorScheme;
    final supporting = context.m3eTypography.supporting;
    OutlineInputBorder border(BorderSide side) => OutlineInputBorder(
      borderRadius: M3ERadius.tileBorder,
      borderSide: side,
    );
    // The KMP fields' unfocused border is transparent.
    final hidden = border(BorderSide.none);
    return InputDecoration(
      filled: true,
      fillColor: cs.insetSurfaceColor,
      // An OutlinedTextField's container does not change on hover.
      hoverColor: Colors.transparent,
      labelText: labelText,
      floatingLabelBehavior: floatingLabelBehavior,
      hintText: hintText,
      hintStyle: hintStyle,
      suffixText: suffixText,
      prefix: prefix,
      prefixStyle: prefixStyle,
      prefixIcon: prefixIcon,
      prefixIconColor: prefixIconColor,
      contentPadding: contentPadding,
      helperStyle: _byState(
        supporting,
        cs.onSurfaceVariant,
        disabled: _disabled(cs),
      ),
      errorStyle: supporting.copyWith(color: cs.error),
      supportingTextPadding: const EdgeInsetsDirectional.only(top: 4),
      border: hidden,
      enabledBorder: hidden,
      disabledBorder: hidden,
      focusedBorder: border(
        BorderSide(color: accentColor ?? cs.primary, width: focusedBorderWidth),
      ),
      errorBorder: border(
        BorderSide(color: cs.error, width: unfocusedBorderWidth),
      ),
      focusedErrorBorder: border(
        BorderSide(color: cs.error, width: focusedBorderWidth),
      ),
    );
  }
}
