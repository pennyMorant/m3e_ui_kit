import 'package:material_ui/material_ui.dart';

/// Pure Material 3 Expressive semantic surface & chrome tokens.
///
/// Relies directly on M3 color roles (including Android 14+ / iOS dynamic
/// schemes) with zero manual `alphaBlend`:
/// - Light: canvas (`surface`) > card (`surfaceContainer`)
///   > inset (`surfaceContainerHigh`) > track (`surfaceContainerHighest`)
/// - Dark:  canvas (`surface`) < card (`surfaceContainer`)
///   < inset (`surfaceContainerHigh`) < track (`surfaceContainerHighest`)
extension M3EColorSchemeX on ColorScheme {
  bool get isLight => brightness == Brightness.light;

  /// Bottom navigation bar & system nav bar surface.
  Color get navigationBg => surfaceContainer;

  /// Primary page canvas (`Scaffold.backgroundColor` & flat `AppBar`).
  Color get scaffoldBg => surface;

  /// Neutral card container surface (`CardTheme.color`).
  Color get tintedCardColor => surfaceContainer;

  /// Recessed sub-surfaces, input fields, and nested tiles inside cards.
  Color get insetSurfaceColor => surfaceContainerHigh;

  /// Large Hero card surface aligned with M3 Expressive guidelines:
  /// - Light: `primaryFixed` with dark `onPrimaryFixed` text.
  /// - Dark: `surfaceContainerHigh` with crisp `onSurface` text.
  Color get heroSurface => isLight ? primaryFixed : surfaceContainerHigh;

  /// High-contrast foreground paired with [heroSurface].
  Color get onHeroSurface => isLight ? onPrimaryFixed : onSurface;

  /// Secondary accent card surface:
  /// - Light: `tertiaryFixed` with dark `onTertiaryFixed` text.
  /// - Dark: `surfaceContainer` accented by `tertiary`.
  Color get accentCardSurface => isLight ? tertiaryFixed : surfaceContainer;

  /// High-contrast foreground paired with [accentCardSurface].
  Color get onAccentCardSurface => isLight ? onTertiaryFixed : onSurface;

  /// Subtle hairline outline for rare bordered elements.
  Color get subtleOutline => isLight
      ? outlineVariant.withValues(alpha: 0.45)
      : outlineVariant.withValues(alpha: 0.25);

  /// Dynamic-harmonized negative accent for non-destructive warning/deficit
  /// states (e.g. negative net balance, exceeded budget).
  Color get negativeAccent => _harmonizeNegativeAccent(this);

  /// High-contrast foreground paired with [negativeAccent].
  Color get onNegativeAccent => onError;

  /// Soft ambient wash tinted with [negativeAccent] for Hero card gradients
  /// and small warning icon containers.
  Color get negativeWash =>
      negativeAccent.withValues(alpha: isLight ? 0.16 : 0.10);

  /// Deficit/outflow progress track color paired with [negativeAccent].
  Color get negativeTrack =>
      negativeAccent.withValues(alpha: isLight ? 0.24 : 0.22);
}

Color _harmonizeNegativeAccent(ColorScheme cs) {
  final errHsl = HSLColor.fromColor(cs.error);
  final priHsl = HSLColor.fromColor(cs.primary);

  final delta = (priHsl.hue - errHsl.hue + 540.0) % 360.0 - 180.0;
  final satWeight = priHsl.saturation < 0.08
      ? 0.0
      : ((priHsl.saturation - 0.08) / 0.42).clamp(0.0, 1.0);
  final maxShift = 20.0 * satWeight;
  final shift = (delta * 0.35).clamp(-maxShift, maxShift);
  final hue = (errHsl.hue + shift + 360.0) % 360.0;

  final saturation = satWeight == 0.0
      ? (errHsl.saturation * 0.62).clamp(0.28, 0.48)
      : (errHsl.saturation * 0.84).clamp(0.38, 0.72);

  final lightness = cs.isLight
      ? (errHsl.lightness * 0.7 + priHsl.lightness * 0.3).clamp(0.32, 0.41)
      : (errHsl.lightness * 0.7 + priHsl.lightness * 0.3).clamp(0.76, 0.84);

  return HSLColor.fromAHSL(1.0, hue, saturation, lightness).toColor();
}
