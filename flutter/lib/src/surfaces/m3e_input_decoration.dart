import 'package:material_ui/material_ui.dart';

import '../theme/m3e_colors.dart';
import '../theme/m3e_radius.dart';
import '../theme/m3e_typography.dart';

/// Factory helpers for consistent M3 Expressive input decorations.
abstract final class M3EInputDecoration {
  /// Standard 18dp filled inset field with semantic focus border.
  static InputDecoration standard(
    BuildContext context, {
    String? labelText,
    String? hintText,
    IconData? prefixIcon,
    Color? accentColor,
    String? suffixText,
  }) {
    final cs = Theme.of(context).colorScheme;
    final accent = accentColor ?? cs.primary;
    final border = OutlineInputBorder(
      borderRadius: M3ERadius.tileBorder,
      borderSide: BorderSide.none,
    );
    return InputDecoration(
      filled: true,
      fillColor: cs.insetSurfaceColor,
      labelText: labelText,
      hintText: hintText,
      suffixText: suffixText,
      prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: M3ERadius.tileBorder,
        borderSide: BorderSide(color: accent, width: 1.5),
      ),
    );
  }

  /// Large-numeral amount input decoration with always-visible prefix icon
  /// and matched `amountInput` placeholder style.
  static InputDecoration amount(
    BuildContext context, {
    String? labelText,
    String hintText = '0.00',
    IconData prefixIcon = Icons.attach_money_rounded,
    Color? accentColor,
    String? suffixText,
  }) {
    final cs = Theme.of(context).colorScheme;
    final accent = accentColor ?? cs.primary;
    final border = OutlineInputBorder(
      borderRadius: M3ERadius.tileBorder,
      borderSide: BorderSide.none,
    );
    return InputDecoration(
      filled: true,
      fillColor: cs.insetSurfaceColor,
      labelText: labelText,
      floatingLabelBehavior: labelText == null
          ? FloatingLabelBehavior.never
          : FloatingLabelBehavior.always,
      hintText: hintText,
      hintStyle: context.m3eTypography.amountInput.copyWith(
        color: cs.onSurfaceVariant.withValues(alpha: 0.45),
      ),
      suffixText: suffixText,
      prefixIcon: Icon(prefixIcon, color: accent, size: 28),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: M3ERadius.tileBorder,
        borderSide: BorderSide(color: accent, width: 1.5),
      ),
    );
  }
}
