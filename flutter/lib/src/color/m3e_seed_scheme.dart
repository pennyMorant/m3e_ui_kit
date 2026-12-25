// ignore_for_file: deprecated_member_use

import 'dart:ui' show ColorSpace;

import 'package:material_ui/material_ui.dart';

import 'mcu/dynamiccolor/color_spec.dart';
import 'mcu/dynamiccolor/dynamic_color.dart';
import 'mcu/dynamiccolor/dynamic_scheme.dart';
import 'mcu/dynamiccolor/material_dynamic_colors.dart';
import 'mcu/hct/hct.dart';
import 'mcu/scheme/scheme_content.dart';
import 'mcu/scheme/scheme_expressive.dart';
import 'mcu/scheme/scheme_fidelity.dart';
import 'mcu/scheme/scheme_fruit_salad.dart';
import 'mcu/scheme/scheme_monochrome.dart';
import 'mcu/scheme/scheme_neutral.dart';
import 'mcu/scheme/scheme_rainbow.dart';
import 'mcu/scheme/scheme_tonal_spot.dart';
import 'mcu/scheme/scheme_vibrant.dart';

/// The Material Color Utilities spec revision the kit generates schemes
/// with; the KMP kit's `M3E_SPEC_VERSION`.
const SpecVersion _specVersion = SpecVersion.SPEC_2025;

/// [color] as 8-bit sRGB ARGB, as Compose's `Color.toArgb()` gives it: a
/// colour in another colour space (Display P3, say) is converted first, and
/// components outside sRGB are clamped. [Color.toARGB32] alone packs the
/// components as they are, whatever their colour space. (dart:ui converts
/// to extended sRGB; to plain sRGB it only relabels.)
int _srgbArgb(Color color) {
  if (color.colorSpace == ColorSpace.sRGB) return color.toARGB32();
  final c = color.withValues(colorSpace: ColorSpace.extendedSRGB);
  return Color.from(
    alpha: c.a.clamp(0.0, 1.0),
    red: c.r.clamp(0.0, 1.0),
    green: c.g.clamp(0.0, 1.0),
    blue: c.b.clamp(0.0, 1.0),
  ).toARGB32();
}

/// The Material Color Utilities scheme behind [seedColorScheme]: the KMP
/// kit's `seedDynamicScheme`.
@visibleForTesting
DynamicScheme seedDynamicScheme(
  Color seed,
  Brightness brightness,
  DynamicSchemeVariant variant,
) {
  final source = Hct.fromInt(_srgbArgb(seed));
  final isDark = brightness == Brightness.dark;
  const contrast = 0.0;
  const spec = _specVersion;
  const platform = Platform.PHONE;
  return switch (variant) {
    DynamicSchemeVariant.tonalSpot => SchemeTonalSpot.fromHct(
      source,
      isDark,
      contrast,
      specVersion: spec,
      platform: platform,
    ),
    DynamicSchemeVariant.fidelity => SchemeFidelity.fromHct(
      source,
      isDark,
      contrast,
      specVersion: spec,
      platform: platform,
    ),
    DynamicSchemeVariant.monochrome => SchemeMonochrome.fromHct(
      source,
      isDark,
      contrast,
      specVersion: spec,
      platform: platform,
    ),
    DynamicSchemeVariant.neutral => SchemeNeutral.fromHct(
      source,
      isDark,
      contrast,
      specVersion: spec,
      platform: platform,
    ),
    DynamicSchemeVariant.vibrant => SchemeVibrant.fromHct(
      source,
      isDark,
      contrast,
      specVersion: spec,
      platform: platform,
    ),
    DynamicSchemeVariant.expressive => SchemeExpressive.fromHct(
      source,
      isDark,
      contrast,
      specVersion: spec,
      platform: platform,
    ),
    DynamicSchemeVariant.content => SchemeContent.fromHct(
      source,
      isDark,
      contrast,
      specVersion: spec,
      platform: platform,
    ),
    DynamicSchemeVariant.rainbow => SchemeRainbow.fromHct(
      source,
      isDark,
      contrast,
      specVersion: spec,
      platform: platform,
    ),
    DynamicSchemeVariant.fruitSalad => SchemeFruitSalad.fromHct(
      source,
      isDark,
      contrast,
      specVersion: spec,
      platform: platform,
    ),
  };
}

/// The [ColorScheme] Material Color Utilities generates from [seedColor]
/// with [variant], spec 2025: colour for colour what the KMP kit's
/// `seedColorScheme` gives, because the algorithm is a Dart port of the
/// Google Kotlin code the KMP kit vendors (tested against its output).
///
/// Use it instead of `ColorScheme.fromSeed`, whose bundled algorithm is an
/// older revision (spec 2021) and gives different colours.
ColorScheme seedColorScheme({
  required Color seedColor,
  required Brightness brightness,
  DynamicSchemeVariant variant = DynamicSchemeVariant.expressive,
}) {
  // Building a scheme takes milliseconds, and an app builds its themes on
  // every rebuild of its root: keep the last few, as the KMP kit's M3ETheme
  // `remember`s its scheme.
  final key = (_srgbArgb(seedColor), brightness, variant);
  final cached = _schemeCache.remove(key);
  if (cached != null) return _schemeCache[key] = cached;
  if (_schemeCache.length >= _schemeCacheSize) {
    _schemeCache.remove(_schemeCache.keys.first);
  }
  return _schemeCache[key] = _buildSeedColorScheme(
    seedColor,
    brightness,
    variant,
  );
}

/// The most recently used schemes, least recent first.
final _schemeCache = <(int, Brightness, DynamicSchemeVariant), ColorScheme>{};
const _schemeCacheSize = 8;

ColorScheme _buildSeedColorScheme(
  Color seedColor,
  Brightness brightness,
  DynamicSchemeVariant variant,
) {
  final scheme = seedDynamicScheme(seedColor, brightness, variant);
  final d = MaterialDynamicColors();
  Color role(DynamicColor color) => Color(color.getArgb(scheme));
  return ColorScheme(
    brightness: brightness,
    primary: role(d.primary),
    onPrimary: role(d.onPrimary),
    primaryContainer: role(d.primaryContainer),
    onPrimaryContainer: role(d.onPrimaryContainer),
    inversePrimary: role(d.inversePrimary),
    primaryFixed: role(d.primaryFixed),
    primaryFixedDim: role(d.primaryFixedDim),
    onPrimaryFixed: role(d.onPrimaryFixed),
    onPrimaryFixedVariant: role(d.onPrimaryFixedVariant),
    secondary: role(d.secondary),
    onSecondary: role(d.onSecondary),
    secondaryContainer: role(d.secondaryContainer),
    onSecondaryContainer: role(d.onSecondaryContainer),
    secondaryFixed: role(d.secondaryFixed),
    secondaryFixedDim: role(d.secondaryFixedDim),
    onSecondaryFixed: role(d.onSecondaryFixed),
    onSecondaryFixedVariant: role(d.onSecondaryFixedVariant),
    tertiary: role(d.tertiary),
    onTertiary: role(d.onTertiary),
    tertiaryContainer: role(d.tertiaryContainer),
    onTertiaryContainer: role(d.onTertiaryContainer),
    tertiaryFixed: role(d.tertiaryFixed),
    tertiaryFixedDim: role(d.tertiaryFixedDim),
    onTertiaryFixed: role(d.onTertiaryFixed),
    onTertiaryFixedVariant: role(d.onTertiaryFixedVariant),
    error: role(d.error),
    onError: role(d.onError),
    errorContainer: role(d.errorContainer),
    onErrorContainer: role(d.onErrorContainer),
    surface: role(d.surface),
    onSurface: role(d.onSurface),
    onSurfaceVariant: role(d.onSurfaceVariant),
    surfaceDim: role(d.surfaceDim),
    surfaceBright: role(d.surfaceBright),
    surfaceContainerLowest: role(d.surfaceContainerLowest),
    surfaceContainerLow: role(d.surfaceContainerLow),
    surfaceContainer: role(d.surfaceContainer),
    surfaceContainerHigh: role(d.surfaceContainerHigh),
    surfaceContainerHighest: role(d.surfaceContainerHighest),
    inverseSurface: role(d.inverseSurface),
    onInverseSurface: role(d.inverseOnSurface),
    outline: role(d.outline),
    outlineVariant: role(d.outlineVariant),
    shadow: role(d.shadow),
    scrim: role(d.scrim),
    // As Compose's own schemes do, and the KMP kit: the tint is primary.
    surfaceTint: role(d.primary),
    // Deprecated in Flutter, still in Compose's ColorScheme; set as the KMP
    // kit sets them.
    background: role(d.background),
    onBackground: role(d.onBackground),
    surfaceVariant: role(d.surfaceVariant),
  );
}
