import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderEditable;
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_strings.dart';
import '../primitives/m3e_hoisted_text.dart';
import '../theme/m3e_typography.dart';
import 'm3e_input_decoration.dart';

/// The KMP kit's `M3EInputField`: a recessed field (`insetSurfaceColor`,
/// 18dp corners) with no border until focused, then Compose's 2dp border in
/// `primary`, as wide as it may be, with [labelText] above it and
/// [supportingText] under it.
///
/// [value] is the source of truth, as the KMP field's: each edit goes to
/// [onChanged], and once the app has rebuilt, the field shows the value it
/// then has, so an app may reject or trim an edit.
///
/// The label is in `supportingLabel`, 6dp above the field, and is the
/// field's name for assistive tech; the supporting text is in `supporting`,
/// 4dp under it. Both are `onSurfaceVariant`, or `error` when [isError].
/// The text is in `body`; [hintText] shows while the field is empty, in
/// `onSurfaceVariant`, Compose's placeholder colour.
///
/// In error the field has a 1dp `error` border (2dp focused) and an `error`
/// cursor, a [suffixIcon] is `error`, and assistive tech hears "Invalid
/// input" (输入无效, 輸入內容無效) after the field, as TalkBack hears
/// Compose's words for a field in error.
///
/// With [enabled] false, as the KMP field's `enabled = false`, the field
/// cannot be focused or edited, and assistive tech hears that it is
/// disabled. It keeps its container and draws its text, label, hint,
/// supporting text and icons in Compose's disabled colour, `onSurface` at
/// 38%, in error or not, with no border, as Compose's `OutlinedTextField`
/// does.
///
/// For a field of your own ([TextFormField], or other options of
/// [TextField]), give it [M3EInputDecoration.standard], whose label is
/// Flutter's floating label.
class M3EInputField extends StatefulWidget {
  /// Creates a text field that shows [value].
  const M3EInputField({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.labelText,
    this.hintText,
    this.supportingText,
    this.isError = false,
    this.singleLine = true,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.obscureText = false,
    this.autofillHints,
    this.focusNode,
    this.autofocus = false,
    this.prefixIcon,
    this.suffixIcon,
  }) : assert(!obscureText || singleLine, 'A hidden text is on one line');

  /// The text the field shows.
  final String value;

  /// Called with the field's new text on each edit: the KMP field's
  /// `onValueChange`.
  ///
  /// The field does not keep an edit itself: rebuild it with the new
  /// [value].
  final ValueChanged<String> onChanged;

  /// Whether the field can be focused and edited: the KMP field's
  /// `enabled`. Defaults to true.
  final bool enabled;

  /// The label above the field and the field's name, or `null` (or blank)
  /// for none: the KMP field's `label`.
  final String? labelText;

  /// The hint shown while the field is empty, or `null` for none: the KMP
  /// field's `placeholder`.
  final String? hintText;

  /// A line under the field, or `null` (or blank) for none.
  final String? supportingText;

  /// Whether the value is in error: the field's border and cursor, the
  /// label and the supporting text turn `error`.
  final bool isError;

  /// Whether the field keeps its text on one line. Otherwise it grows with
  /// its text, as the KMP field with `singleLine = false`.
  final bool singleLine;

  /// The software keyboard for the field, or `null` for the platform's
  /// text keyboard (one with a new line key, if not [singleLine]).
  final TextInputType? keyboardType;

  /// The keyboard's action key, or `null` for the platform's default.
  final TextInputAction? textInputAction;

  /// Called with the field's text when the keyboard's action key is
  /// pressed, as [TextField.onSubmitted]: the KMP field's
  /// `keyboardActions`.
  final ValueChanged<String>? onSubmitted;

  /// Whether the field hides its text, for a password: the KMP field's
  /// `PasswordVisualTransformation`. The keyboard then neither corrects nor
  /// suggests words. Only for a [singleLine] field.
  final bool obscureText;

  /// What the field is for, such as [AutofillHints.password], so that a
  /// password manager can fill it, or `null` for no word of it: the KMP
  /// field's `contentType`.
  final Iterable<String>? autofillHints;

  /// The field's focus, to move the keyboard to it, such as to the first
  /// field in error: the KMP field's `Modifier.focusRequester`.
  final FocusNode? focusNode;

  /// Whether the field takes the focus as it first shows. Defaults to
  /// false.
  final bool autofocus;

  /// A widget at the start of the field, or `null` for none, as
  /// [InputDecoration.prefixIcon]: the KMP field's `leadingIcon`. An [Icon]
  /// is `onSurfaceVariant`.
  final Widget? prefixIcon;

  /// A widget at the end of the field, or `null` for none, as
  /// [InputDecoration.suffixIcon]: the KMP field's `trailingIcon`. An [Icon]
  /// is `onSurfaceVariant`, or `error` when [isError].
  final Widget? suffixIcon;

  @override
  State<M3EInputField> createState() => _M3EInputFieldState();
}

class _M3EInputFieldState extends State<M3EInputField>
    with M3EHoistedTextState<M3EInputField> {
  @override
  String get fieldValue => widget.value;

  @override
  void onFieldEdit(String text) => widget.onChanged(text);

  /// The width of the field's editable text at its last layout, for a
  /// field of more than one line: its text's lines are this wide, less the
  /// room [RenderEditable] keeps for the cursor (1dp gap, 2dp cursor).
  double? _editableWidth;
  static const double _caretMargin = 3;

  /// Compose's `MinTextLineHeight`: an `OutlinedTextField` keeps 16dp
  /// above and below its text, centred in a line at least this high, which
  /// one line of `body` is not.
  static const double _minTextLineHeight = 24;

  double _textHeight(BuildContext context, String text, TextStyle style) {
    final width = _editableWidth;
    // Before the first layout, a line for each line of the text.
    final painter =
        TextPainter(
          // As TextField styles its text: the theme's bodyLarge, then
          // [style].
          text: TextSpan(
            text: text.isEmpty ? ' ' : text,
            style: (Theme.of(context).textTheme.bodyLarge ?? const TextStyle())
                .merge(style),
          ),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(
          maxWidth: width == null
              ? double.infinity
              : math.max(0, width - _caretMargin),
        );
    final height = painter.height;
    painter.dispose();
    return height;
  }

  void _measure(Duration _) {
    if (!mounted) return;
    RenderEditable? editable;
    void visit(RenderObject child) {
      if (editable != null) return;
      if (child is RenderEditable) {
        editable = child;
      } else {
        child.visitChildren(visit);
      }
    }

    final box = context.findRenderObject();
    if (box != null) visit(box);
    final found = editable;
    if (found == null || !found.hasSize) return;
    final width = found.size.width;
    if (width != _editableWidth) setState(() => _editableWidth = width);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final w = widget;
    final style = context.m3eTypography.body;
    final decoration = M3EInputDecoration.standard(
      context,
      hintText: w.hintText,
    );
    TextField field(InputDecoration decoration) => TextField(
      controller: controller,
      focusNode: w.focusNode,
      autofocus: w.autofocus,
      enabled: w.enabled,
      maxLines: w.singleLine ? 1 : null,
      keyboardType: w.keyboardType,
      textInputAction: w.textInputAction,
      onSubmitted: w.onSubmitted,
      obscureText: w.obscureText,
      autocorrect: !w.obscureText,
      enableSuggestions: !w.obscureText,
      autofillHints: w.autofillHints,
      style: style,
      cursorColor: w.isError ? cs.error : null,
      decoration: _withError(decoration, w.isError).copyWith(
        prefixIcon: w.prefixIcon,
        suffixIcon: w.suffixIcon,
        // OutlinedTextFieldDefaults.colors(): the trailing icon turns
        // `error` in error; the leading one does not.
        suffixIconColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? cs.onSurface.withValues(alpha: 0.38)
              : w.isError
              ? cs.error
              : cs.onSurfaceVariant,
        ),
      ),
    );
    return _FieldFrame(
      labelText: w.labelText,
      supportingText: w.supportingText,
      enabled: w.enabled,
      isError: w.isError,
      field: w.singleLine
          ? field(decoration)
          // As Compose's field, 16dp above and below the text however many
          // lines it takes, with the standard decoration's 56dp while it
          // takes one: the padding below follows the text as it is typed.
          : ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                WidgetsBinding.instance.addPostFrameCallback(_measure);
                // An empty field shows its hint, which Compose's field
                // makes room for as for its text.
                final shown = controller.text.isEmpty
                    ? w.hintText ?? ''
                    : controller.text;
                final text = _textHeight(context, shown, style);
                return field(
                  decoration.copyWith(
                    contentPadding: EdgeInsetsDirectional.fromSTEB(
                      12,
                      16,
                      12,
                      16 + math.max(0, _minTextLineHeight - text),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

/// The KMP kit's `M3EAmountField`: [M3EInputField]'s field for an amount,
/// typed in `amountInput` (36sp bold, tabular figures) after
/// [currencySymbol] in `featuredMetric` and `primary`, with [labelText]
/// above it and the decimal keyboard.
///
/// [hintText] shows while the field is empty; `null`, the default, is a zero
/// with two decimals as the app's locale writes numbers
/// ([M3EInputDecoration.defaultAmountHint]): "0.00", or "0,00" where the
/// decimal separator is a comma, the one the decimal keyboard then offers.
///
/// It does not check or format what is typed: the app does that in
/// [onChanged], and the field shows the [value] the app then has.
///
/// In error its border and cursor, and the label, turn `error`, and
/// assistive tech hears "Invalid input" after the field. Disabled, it keeps
/// its container and draws its amount, label, hint and currency symbol in
/// Compose's disabled colour, `onSurface` at 38%, in error or not, as
/// [M3EInputField] does.
///
/// For a field of your own, give it [M3EInputDecoration.amount].
class M3EAmountField extends StatefulWidget {
  /// Creates an amount field that shows [value].
  const M3EAmountField({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.labelText,
    this.currencySymbol = r'$',
    this.isError = false,
    this.hintText,
    this.onSubmitted,
    this.focusNode,
    this.autofocus = false,
  });

  /// The text the field shows.
  final String value;

  /// Called with the field's new text on each edit: the KMP field's
  /// `onValueChange`.
  ///
  /// The field does not keep an edit itself: rebuild it with the new
  /// [value].
  final ValueChanged<String> onChanged;

  /// Whether the field can be focused and edited: the KMP field's
  /// `enabled`. Defaults to true.
  final bool enabled;

  /// The label above the field and the field's name, or `null` (or blank)
  /// for none: the KMP field's `label`.
  final String? labelText;

  /// The prefix before the amount, in `primary` and `featuredMetric`.
  final String currencySymbol;

  /// Whether the amount is in error: the field's border and cursor, and the
  /// label, turn `error`.
  final bool isError;

  /// The hint shown while the field is empty: the KMP field's
  /// `placeholder`. `null`, the default, is
  /// [M3EInputDecoration.defaultAmountHint].
  final String? hintText;

  /// Called with the field's text when the keyboard's action key is
  /// pressed: the KMP field's `keyboardActions`.
  final ValueChanged<String>? onSubmitted;

  /// The field's focus, to move the keyboard to it, such as to the first
  /// field in error: the KMP field's `Modifier.focusRequester`.
  final FocusNode? focusNode;

  /// Whether the field takes the focus as it first shows. Defaults to
  /// false.
  final bool autofocus;

  @override
  State<M3EAmountField> createState() => _M3EAmountFieldState();
}

class _M3EAmountFieldState extends State<M3EAmountField>
    with M3EHoistedTextState<M3EAmountField> {
  @override
  String get fieldValue => widget.value;

  @override
  void onFieldEdit(String text) => widget.onChanged(text);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final w = widget;
    final decoration = M3EInputDecoration.amount(
      context,
      hintText: w.hintText,
      currencySymbol: w.currencySymbol,
    );
    return _FieldFrame(
      labelText: w.labelText,
      supportingText: null,
      enabled: w.enabled,
      isError: w.isError,
      field: TextField(
        controller: controller,
        focusNode: w.focusNode,
        autofocus: w.autofocus,
        enabled: w.enabled,
        maxLines: 1,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onSubmitted: w.onSubmitted,
        style: context.m3eTypography.amountInput,
        cursorColor: w.isError ? cs.error : null,
        decoration: _withError(decoration, w.isError),
      ),
    );
  }
}

/// [decoration] with its error borders as its enabled and focused ones,
/// when [isError]. The field is not in Flutter's error state (it has no
/// error text), so a disabled field keeps its hidden disabled border, as a
/// disabled `OutlinedTextField` in error has no error border.
InputDecoration _withError(InputDecoration decoration, bool isError) => isError
    ? decoration.copyWith(
        enabledBorder: decoration.errorBorder,
        focusedBorder: decoration.focusedErrorBorder,
      )
    : decoration;

/// A KMP field's column: [labelText] 6dp above [field], [supportingText] 4dp
/// under it, both in `onSurfaceVariant`, `error` when [isError], or the
/// disabled colour unless [enabled]. The label names the field for
/// assistive tech, which also hears "Invalid input" when [isError].
class _FieldFrame extends StatelessWidget {
  const _FieldFrame({
    required this.labelText,
    required this.supportingText,
    required this.enabled,
    required this.isError,
    required this.field,
  });

  final String? labelText;
  final String? supportingText;
  final bool enabled;
  final bool isError;
  final Widget field;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    final label = labelText;
    final hasLabel = label != null && label.trim().isNotEmpty;
    final supporting = supportingText;
    final hasSupporting = supporting != null && supporting.trim().isNotEmpty;
    // The KMP fields' fieldAccentColor.
    final accent = !enabled
        ? cs.onSurface.withValues(alpha: 0.38)
        : isError
        ? cs.error
        : cs.onSurfaceVariant;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasLabel) ...[
          // The field says it, as its name.
          ExcludeSemantics(
            child: Text(
              label,
              style: typography.supportingLabel.copyWith(color: accent),
            ),
          ),
          const SizedBox(height: 6),
        ],
        // As the KMP field: the label is its name (as Compose's search bar
        // names its field), and in error it says Compose's words for it
        // (OutlinedTextField's defaultErrorSemantics), enabled or not.
        Semantics(
          label: hasLabel ? label : null,
          hint: isError ? M3EString.invalidInput.of(context) : null,
          validationResult: isError
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          child: field,
        ),
        if (hasSupporting) ...[
          const SizedBox(height: 4),
          Text(
            supporting,
            style: typography.supporting.copyWith(color: accent),
          ),
        ],
      ],
    );
  }
}
