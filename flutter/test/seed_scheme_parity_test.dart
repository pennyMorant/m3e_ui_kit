// The seed scheme the KMP kit's SeedSchemeParityTest pins; keep the two in
// step. Both kits generate it with Material Color Utilities (MCU).
// ignore_for_file: deprecated_member_use

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

const _light = <String, int>{
  'primary': 0xFF705D00,
  'onPrimary': 0xFFFFFFFF,
  'primaryContainer': 0xFFFDE17B,
  'onPrimaryContainer': 0xFF544600,
  'inversePrimary': 0xFFDFC563,
  'secondary': 0xFF67587A,
  'onSecondary': 0xFFFFFFFF,
  'secondaryContainer': 0xFFEDDCFF,
  'onSecondaryContainer': 0xFF4F4061,
  'tertiary': 0xFF2A657F,
  'onTertiary': 0xFFFFFFFF,
  'tertiaryContainer': 0xFFC1E8FF,
  'onTertiaryContainer': 0xFF044D66,
  'background': 0xFFF4FAFF,
  'onBackground': 0xFF151D21,
  'surface': 0xFFF4FAFF,
  'onSurface': 0xFF151D21,
  'surfaceVariant': 0xFFD7E4EE,
  'onSurfaceVariant': 0xFF3C4950,
  'surfaceTint': 0xFF705D00,
  'inverseSurface': 0xFF2A3136,
  'inverseOnSurface': 0xFFEAF2F7,
  'error': 0xFFBA1A1A,
  'onError': 0xFFFFFFFF,
  'errorContainer': 0xFFFFDAD6,
  'onErrorContainer': 0xFF93000A,
  'outline': 0xFF6C7981,
  'outlineVariant': 0xFFBBC8D2,
  'scrim': 0xFF000000,
  'surfaceBright': 0xFFF4FAFF,
  'surfaceContainer': 0xFFE8EFF5,
  'surfaceContainerHigh': 0xFFE2E9EF,
  'surfaceContainerHighest': 0xFFDCE3E9,
  'surfaceContainerLow': 0xFFEDF5FA,
  'surfaceContainerLowest': 0xFFFFFFFF,
  'surfaceDim': 0xFFD4DBE1,
};

const _dark = <String, int>{
  'primary': 0xFFDFC563,
  'onPrimary': 0xFF3A3000,
  'primaryContainer': 0xFF544600,
  'onPrimaryContainer': 0xFFFDE17B,
  'inversePrimary': 0xFF705D00,
  'secondary': 0xFFD2BFE7,
  'onSecondary': 0xFF382A4A,
  'secondaryContainer': 0xFF4F4061,
  'onSecondaryContainer': 0xFFEDDCFF,
  'tertiary': 0xFF97CEEC,
  'onTertiary': 0xFF003548,
  'tertiaryContainer': 0xFF044D66,
  'onTertiaryContainer': 0xFFC1E8FF,
  'background': 0xFF0D1418,
  'onBackground': 0xFFDCE3E9,
  'surface': 0xFF0D1418,
  'onSurface': 0xFFDCE3E9,
  'surfaceVariant': 0xFF3C4950,
  'onSurfaceVariant': 0xFFBBC8D2,
  'surfaceTint': 0xFFDFC563,
  'inverseSurface': 0xFFDCE3E9,
  'inverseOnSurface': 0xFF2A3136,
  'error': 0xFFFFB4AB,
  'onError': 0xFF690005,
  'errorContainer': 0xFF93000A,
  'onErrorContainer': 0xFFFFDAD6,
  'outline': 0xFF85939B,
  'outlineVariant': 0xFF3C4950,
  'scrim': 0xFF000000,
  'surfaceBright': 0xFF333A3F,
  'surfaceContainer': 0xFF192125,
  'surfaceContainerHigh': 0xFF242B2F,
  'surfaceContainerHighest': 0xFF2E363A,
  'surfaceContainerLow': 0xFF151D21,
  'surfaceContainerLowest': 0xFF080F13,
  'surfaceDim': 0xFF0D1418,
};

Map<String, Color> _roles(ColorScheme s) => {
  'primary': s.primary,
  'onPrimary': s.onPrimary,
  'primaryContainer': s.primaryContainer,
  'onPrimaryContainer': s.onPrimaryContainer,
  'inversePrimary': s.inversePrimary,
  'secondary': s.secondary,
  'onSecondary': s.onSecondary,
  'secondaryContainer': s.secondaryContainer,
  'onSecondaryContainer': s.onSecondaryContainer,
  'tertiary': s.tertiary,
  'onTertiary': s.onTertiary,
  'tertiaryContainer': s.tertiaryContainer,
  'onTertiaryContainer': s.onTertiaryContainer,
  'background': s.background,
  'onBackground': s.onBackground,
  'surface': s.surface,
  'onSurface': s.onSurface,
  'surfaceVariant': s.surfaceVariant,
  'onSurfaceVariant': s.onSurfaceVariant,
  'surfaceTint': s.surfaceTint,
  'inverseSurface': s.inverseSurface,
  'inverseOnSurface': s.onInverseSurface,
  'error': s.error,
  'onError': s.onError,
  'errorContainer': s.errorContainer,
  'onErrorContainer': s.onErrorContainer,
  'outline': s.outline,
  'outlineVariant': s.outlineVariant,
  'scrim': s.scrim,
  'surfaceBright': s.surfaceBright,
  'surfaceContainer': s.surfaceContainer,
  'surfaceContainerHigh': s.surfaceContainerHigh,
  'surfaceContainerHighest': s.surfaceContainerHighest,
  'surfaceContainerLow': s.surfaceContainerLow,
  'surfaceContainerLowest': s.surfaceContainerLowest,
  'surfaceDim': s.surfaceDim,
};

String _hex(int argb) =>
    '0x${argb.toRadixString(16).padLeft(8, '0').toUpperCase()}';

void _expectScheme(Brightness brightness, Map<String, int> expected) {
  final scheme = M3ETheme.build(brightness: brightness).colorScheme;
  final actual = _roles(scheme);
  final mismatches = [
    for (final MapEntry(key: role, value: argb) in expected.entries)
      if (actual[role]!.toARGB32() != argb)
        '$role: expected ${_hex(argb)}, got ${_hex(actual[role]!.toARGB32())}',
  ];
  expect(mismatches, isEmpty);
}

void main() {
  test('light seed scheme matches the KMP kit', () {
    _expectScheme(Brightness.light, _light);
  });

  test('dark seed scheme matches the KMP kit', () {
    _expectScheme(Brightness.dark, _dark);
  });
}
