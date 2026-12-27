// The bridge's whole job is to read the deprecated library's theme, the
// colour roles Material has retired included.
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:material_ui/material_ui.dart';

import 'm3e_theme.dart';

/// Lets an app still on `package:flutter/material.dart` use the kit's
/// widgets, page by page, before it migrates.
///
/// The kit is built on `package:material_ui`, whose [Theme] and
/// [MaterialLocalizations] are other types than the ones such an app's
/// `MaterialApp` provides, so without this the kit's widgets fall back to
/// Material's default theme, and those that need localizations throw. The
/// bridge gives [child] an [M3ETheme] in the app's own colour scheme and
/// brightness, and `material_ui`'s localizations in the app's language. The
/// app's own theme and localizations stay as they are.
///
/// Put it once in the app's `MaterialApp.builder`, above the navigator, so
/// that pages, dialogs and sheets all find it:
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) => M3ELegacyMaterialBridge(child: child!),
///   home: const HomePage(),
/// )
/// ```
///
/// While the app is on the old library, leave `material_ui` out of its
/// pubspec: `flutter gen-l10n` switches the generated
/// `localizationsDelegates` to `material_ui`'s when it is a direct
/// dependency, and the app's own widgets lose their translations.
///
/// An old `InkWell` inside one of the kit's cards draws its ripple on the
/// nearest old `Material`, which is behind the card. Wrap it in an old
/// `Material(type: MaterialType.transparency)` to see it.
///
/// This is the opposite of `material_ui`'s `MaterialUiCompatibilityBridge`,
/// which is for old widgets in an app that has migrated.
class M3ELegacyMaterialBridge extends StatelessWidget {
  /// Gives [child] the kit's theme in the app's colours.
  const M3ELegacyMaterialBridge({
    super.key,
    this.fontFamily,
    required this.child,
  });

  /// The font of the kit's widgets, as [M3ETheme.build]'s; the platform's
  /// Material font when null. Pass the app's own if it sets one.
  final String? fontFamily;

  /// The app below the bridge, usually `MaterialApp.builder`'s child.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = legacy.Theme.of(context).colorScheme;
    return Theme(
      data: M3ETheme.build(
        brightness: scheme.brightness,
        dynamicColorScheme: _fromLegacy(scheme),
        fontFamily: fontFamily,
      ),
      child: Localizations.override(
        context: context,
        delegates: const [GlobalMaterialLocalizations.delegate],
        child: child,
      ),
    );
  }
}

ColorScheme _fromLegacy(legacy.ColorScheme s) => ColorScheme(
  brightness: s.brightness,
  primary: s.primary,
  onPrimary: s.onPrimary,
  primaryContainer: s.primaryContainer,
  onPrimaryContainer: s.onPrimaryContainer,
  primaryFixed: s.primaryFixed,
  primaryFixedDim: s.primaryFixedDim,
  onPrimaryFixed: s.onPrimaryFixed,
  onPrimaryFixedVariant: s.onPrimaryFixedVariant,
  secondary: s.secondary,
  onSecondary: s.onSecondary,
  secondaryContainer: s.secondaryContainer,
  onSecondaryContainer: s.onSecondaryContainer,
  secondaryFixed: s.secondaryFixed,
  secondaryFixedDim: s.secondaryFixedDim,
  onSecondaryFixed: s.onSecondaryFixed,
  onSecondaryFixedVariant: s.onSecondaryFixedVariant,
  tertiary: s.tertiary,
  onTertiary: s.onTertiary,
  tertiaryContainer: s.tertiaryContainer,
  onTertiaryContainer: s.onTertiaryContainer,
  tertiaryFixed: s.tertiaryFixed,
  tertiaryFixedDim: s.tertiaryFixedDim,
  onTertiaryFixed: s.onTertiaryFixed,
  onTertiaryFixedVariant: s.onTertiaryFixedVariant,
  error: s.error,
  onError: s.onError,
  errorContainer: s.errorContainer,
  onErrorContainer: s.onErrorContainer,
  surface: s.surface,
  onSurface: s.onSurface,
  surfaceDim: s.surfaceDim,
  surfaceBright: s.surfaceBright,
  surfaceContainerLowest: s.surfaceContainerLowest,
  surfaceContainerLow: s.surfaceContainerLow,
  surfaceContainer: s.surfaceContainer,
  surfaceContainerHigh: s.surfaceContainerHigh,
  surfaceContainerHighest: s.surfaceContainerHighest,
  onSurfaceVariant: s.onSurfaceVariant,
  surfaceVariant: s.surfaceVariant,
  background: s.background,
  onBackground: s.onBackground,
  outline: s.outline,
  outlineVariant: s.outlineVariant,
  shadow: s.shadow,
  scrim: s.scrim,
  inverseSurface: s.inverseSurface,
  onInverseSurface: s.onInverseSurface,
  inversePrimary: s.inversePrimary,
  surfaceTint: s.surfaceTint,
);
