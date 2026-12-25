import 'package:material_ui/material_ui.dart';

import '../color/mcu/blend/blend.dart';
import '../color/mcu/hct/hct.dart';

/// Pure Material 3 Expressive semantic surface & chrome tokens.
///
/// Relies directly on M3 color roles (including Android 12+ dynamic
/// schemes) with zero manual `alphaBlend`:
/// - Light: canvas (`surface`) > card (`surfaceContainer`)
///   > inset (`surfaceContainerHigh`) > track (`surfaceContainerHighest`)
/// - Dark:  canvas (`surface`) < card (`surfaceContainer`)
///   < inset (`surfaceContainerHigh`) < track (`surfaceContainerHighest`)
extension M3EColorSchemeX on ColorScheme {
  /// Whether this is a light scheme: [brightness] is [Brightness.light].
  bool get isLight => brightness == Brightness.light;

  /// The navigation bars' surface.
  Color get navigationBg => surfaceContainer;

  /// Primary page canvas (`Scaffold.backgroundColor` & flat `AppBar`).
  Color get scaffoldBg => surface;

  /// The kit's own cards' surface (`M3ESegmentedCardList`, the state cards,
  /// `M3EConfirmDialog`). Material's `Card` keeps Compose's default,
  /// `surfaceContainerLow`, as does `M3EFormCard`.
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

  /// Negative accent for non-destructive warning/deficit states (e.g.
  /// negative net balance, exceeded budget): [error] harmonized with
  /// [primary], as Material Components for Android colours a custom colour.
  Color get negativeAccent => _negativeAccentRoles(this).$1;

  /// High-contrast foreground paired with [negativeAccent].
  Color get onNegativeAccent => _negativeAccentRoles(this).$2;

  /// Soft ambient wash tinted with [negativeAccent] for Hero card gradients
  /// and small warning icon containers.
  Color get negativeWash =>
      negativeAccent.withValues(alpha: isLight ? 0.16 : 0.10);

  /// Deficit/outflow progress track color paired with [negativeAccent].
  Color get negativeTrack =>
      negativeAccent.withValues(alpha: isLight ? 0.24 : 0.22);
}

final _negativeAccentCache = Expando<(Color, Color)>();

/// The accent and on-accent colours for deficits, as the KMP kit computes
/// them, the way Material Components for Android colours a custom colour:
/// `MaterialColors.harmonizeWithPrimary` (Material Color Utilities'
/// `Blend.harmonize`: the hue turns toward primary by half the difference, at
/// most 15 degrees) then `MaterialColors.getColorRoles` (the accent roles'
/// tones: 40 and 100 light, 80 and 20 dark).
(Color, Color) _negativeAccentRoles(ColorScheme cs) =>
    _negativeAccentCache[cs] ??= () {
      final harmonized = Blend.harmonize(
        cs.error.toARGB32(),
        cs.primary.toARGB32(),
      );
      Color tone(double tone) =>
          Color((Hct.fromInt(harmonized)..setTone(tone)).toInt());
      return cs.isLight ? (tone(40), tone(100)) : (tone(80), tone(20));
    }();
