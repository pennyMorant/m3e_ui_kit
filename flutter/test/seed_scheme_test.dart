// ignore_for_file: deprecated_member_use

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:m3e_ui_kit/src/color/m3e_seed_scheme.dart';
import 'package:m3e_ui_kit/src/color/mcu/dynamiccolor/dynamic_color.dart';
import 'package:m3e_ui_kit/src/color/mcu/dynamiccolor/material_dynamic_colors.dart';
import 'package:material_ui/material_ui.dart';

import 'seed_scheme_goldens.dart';

/// Each golden role, read from the port's MaterialDynamicColors.
final Map<String, DynamicColor Function(MaterialDynamicColors)> _roles = {
  'primary': (m) => m.primary,
  'onPrimary': (m) => m.onPrimary,
  'primaryContainer': (m) => m.primaryContainer,
  'onPrimaryContainer': (m) => m.onPrimaryContainer,
  'inversePrimary': (m) => m.inversePrimary,
  'primaryFixed': (m) => m.primaryFixed,
  'primaryFixedDim': (m) => m.primaryFixedDim,
  'onPrimaryFixed': (m) => m.onPrimaryFixed,
  'onPrimaryFixedVariant': (m) => m.onPrimaryFixedVariant,
  'secondary': (m) => m.secondary,
  'onSecondary': (m) => m.onSecondary,
  'secondaryContainer': (m) => m.secondaryContainer,
  'onSecondaryContainer': (m) => m.onSecondaryContainer,
  'secondaryFixed': (m) => m.secondaryFixed,
  'secondaryFixedDim': (m) => m.secondaryFixedDim,
  'onSecondaryFixed': (m) => m.onSecondaryFixed,
  'onSecondaryFixedVariant': (m) => m.onSecondaryFixedVariant,
  'tertiary': (m) => m.tertiary,
  'onTertiary': (m) => m.onTertiary,
  'tertiaryContainer': (m) => m.tertiaryContainer,
  'onTertiaryContainer': (m) => m.onTertiaryContainer,
  'tertiaryFixed': (m) => m.tertiaryFixed,
  'tertiaryFixedDim': (m) => m.tertiaryFixedDim,
  'onTertiaryFixed': (m) => m.onTertiaryFixed,
  'onTertiaryFixedVariant': (m) => m.onTertiaryFixedVariant,
  'error': (m) => m.error,
  'onError': (m) => m.onError,
  'errorContainer': (m) => m.errorContainer,
  'onErrorContainer': (m) => m.onErrorContainer,
  'background': (m) => m.background,
  'onBackground': (m) => m.onBackground,
  'surface': (m) => m.surface,
  'onSurface': (m) => m.onSurface,
  'surfaceVariant': (m) => m.surfaceVariant,
  'onSurfaceVariant': (m) => m.onSurfaceVariant,
  'inverseSurface': (m) => m.inverseSurface,
  'inverseOnSurface': (m) => m.inverseOnSurface,
  'outline': (m) => m.outline,
  'outlineVariant': (m) => m.outlineVariant,
  'shadow': (m) => m.shadow,
  'scrim': (m) => m.scrim,
  'surfaceBright': (m) => m.surfaceBright,
  'surfaceContainer': (m) => m.surfaceContainer,
  'surfaceContainerHigh': (m) => m.surfaceContainerHigh,
  'surfaceContainerHighest': (m) => m.surfaceContainerHighest,
  'surfaceContainerLow': (m) => m.surfaceContainerLow,
  'surfaceContainerLowest': (m) => m.surfaceContainerLowest,
  'surfaceDim': (m) => m.surfaceDim,
};

String _hex(int argb) =>
    (argb & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0').toUpperCase();

Map<String, String> _golden(String row) =>
    Map.fromIterables(seedSchemeRoles, row.split(' ')[3].split(','));

void main() {
  test('the port gives the KMP kit\'s colours for every seed, variant and '
      'brightness', () {
    expect(seedSchemeGoldens, hasLength(9 * 9 * 2));
    expect(seedSchemeRoles.toSet(), _roles.keys.toSet());
    final colors = MaterialDynamicColors();
    final mismatches = <String>[];
    for (final row in seedSchemeGoldens) {
      final [seed, variantName, brightness, _] = row.split(' ');
      final variant = DynamicSchemeVariant.values.byName(variantName);
      final scheme = seedDynamicScheme(
        Color(int.parse(seed, radix: 16)),
        brightness == 'dark' ? Brightness.dark : Brightness.light,
        variant,
      );
      _golden(row).forEach((role, expected) {
        final actual = _hex(_roles[role]!(colors).getArgb(scheme));
        if (actual != expected) {
          mismatches.add(
            '$seed $variantName $brightness $role: '
            'kmp $expected, dart $actual',
          );
        }
      });
    }
    expect(
      mismatches.take(25),
      isEmpty,
      reason: '${mismatches.length} colours differ',
    );
  });

  test(
    'seedColorScheme puts each role where Flutter\'s ColorScheme wants it',
    () {
      for (final brightness in Brightness.values) {
        final golden = _golden(
          seedSchemeGoldens.singleWhere(
            (r) => r.startsWith('FF0B6C7E expressive ${brightness.name} '),
          ),
        );
        final cs = seedColorScheme(
          seedColor: M3ETheme.defaultSeedColor,
          brightness: brightness,
        );
        String h(Color c) => _hex(c.toARGB32());
        final actual = <String, Color>{
          'primary': cs.primary,
          'onPrimary': cs.onPrimary,
          'primaryContainer': cs.primaryContainer,
          'onPrimaryContainer': cs.onPrimaryContainer,
          'inversePrimary': cs.inversePrimary,
          'primaryFixed': cs.primaryFixed,
          'primaryFixedDim': cs.primaryFixedDim,
          'onPrimaryFixed': cs.onPrimaryFixed,
          'onPrimaryFixedVariant': cs.onPrimaryFixedVariant,
          'secondary': cs.secondary,
          'onSecondary': cs.onSecondary,
          'secondaryContainer': cs.secondaryContainer,
          'onSecondaryContainer': cs.onSecondaryContainer,
          'secondaryFixed': cs.secondaryFixed,
          'secondaryFixedDim': cs.secondaryFixedDim,
          'onSecondaryFixed': cs.onSecondaryFixed,
          'onSecondaryFixedVariant': cs.onSecondaryFixedVariant,
          'tertiary': cs.tertiary,
          'onTertiary': cs.onTertiary,
          'tertiaryContainer': cs.tertiaryContainer,
          'onTertiaryContainer': cs.onTertiaryContainer,
          'tertiaryFixed': cs.tertiaryFixed,
          'tertiaryFixedDim': cs.tertiaryFixedDim,
          'onTertiaryFixed': cs.onTertiaryFixed,
          'onTertiaryFixedVariant': cs.onTertiaryFixedVariant,
          'error': cs.error,
          'onError': cs.onError,
          'errorContainer': cs.errorContainer,
          'onErrorContainer': cs.onErrorContainer,
          'background': cs.background,
          'onBackground': cs.onBackground,
          'surface': cs.surface,
          'onSurface': cs.onSurface,
          'surfaceVariant': cs.surfaceVariant,
          'onSurfaceVariant': cs.onSurfaceVariant,
          'inverseSurface': cs.inverseSurface,
          'inverseOnSurface': cs.onInverseSurface,
          'outline': cs.outline,
          'outlineVariant': cs.outlineVariant,
          'shadow': cs.shadow,
          'scrim': cs.scrim,
          'surfaceBright': cs.surfaceBright,
          'surfaceContainer': cs.surfaceContainer,
          'surfaceContainerHigh': cs.surfaceContainerHigh,
          'surfaceContainerHighest': cs.surfaceContainerHighest,
          'surfaceContainerLow': cs.surfaceContainerLow,
          'surfaceContainerLowest': cs.surfaceContainerLowest,
          'surfaceDim': cs.surfaceDim,
        };
        expect(actual.keys.toSet(), seedSchemeRoles.toSet());
        actual.forEach((role, color) {
          expect(h(color), golden[role], reason: '${brightness.name} $role');
        });
        expect(h(cs.surfaceTint), golden['primary'], reason: 'surfaceTint');
        expect(cs.brightness, brightness);
      }
    },
  );

  test('the extended colours match the KMP kit\'s', () {
    expect(extendedColorGoldens, hasLength(9 * 2));
    final mismatches = <String>[];
    for (final row in extendedColorGoldens) {
      final [seed, brightnessName, colors] = row.split(' ');
      final cs = seedColorScheme(
        seedColor: Color(int.parse(seed, radix: 16)),
        brightness: brightnessName == 'dark'
            ? Brightness.dark
            : Brightness.light,
      );
      final actual = <String, Color>{
        'scaffoldBg': cs.scaffoldBg,
        'navigationBg': cs.navigationBg,
        'tintedCardColor': cs.tintedCardColor,
        'insetSurfaceColor': cs.insetSurfaceColor,
        'heroSurface': cs.heroSurface,
        'onHeroSurface': cs.onHeroSurface,
        'accentCardSurface': cs.accentCardSurface,
        'onAccentCardSurface': cs.onAccentCardSurface,
        'subtleOutline': cs.subtleOutline,
        'negativeAccent': cs.negativeAccent,
        'onNegativeAccent': cs.onNegativeAccent,
        'negativeWash': cs.negativeWash,
        'negativeTrack': cs.negativeTrack,
      };
      expect(actual.keys, extendedColorRoles);
      final golden = Map.fromIterables(extendedColorRoles, colors.split(','));
      actual.forEach((role, color) {
        final hex = _hex(color.toARGB32());
        if (hex != golden[role]) {
          mismatches.add(
            '$seed $brightnessName $role: '
            'kmp ${golden[role]}, dart $hex',
          );
        }
      });
    }
    expect(mismatches, isEmpty);
  });

  test('M3ETheme without dynamic colour uses the brand seed, Expressive', () {
    for (final brightness in Brightness.values) {
      expect(
        M3ETheme.build(
          brightness: brightness,
          useDynamicColor: false,
        ).colorScheme,
        seedColorScheme(
          seedColor: M3ETheme.defaultSeedColor,
          brightness: brightness,
        ),
      );
    }
  });

  test('a scheme is built once and reused, as the KMP kit remembers it', () {
    const seed = Color(0xFF123456);
    ColorScheme dark() =>
        seedColorScheme(seedColor: seed, brightness: Brightness.dark);
    final first = dark();
    expect(identical(dark(), first), isTrue);
    expect(
      identical(
        M3ETheme.build(
          seedColor: seed,
          brightness: Brightness.dark,
          useDynamicColor: false,
        ).colorScheme,
        first,
      ),
      isTrue,
    );
    expect(
      identical(
        seedColorScheme(seedColor: seed, brightness: Brightness.light),
        first,
      ),
      isFalse,
    );
    // A few are kept: eight others later, it is built again, the same.
    for (var i = 1; i <= 8; i++) {
      seedColorScheme(
        seedColor: Color(0xFF000000 | (i * 0x101010)),
        brightness: Brightness.light,
      );
    }
    final rebuilt = dark();
    expect(identical(rebuilt, first), isFalse);
    expect(rebuilt, first);
  });
}
