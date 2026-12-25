// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';

const _channel = MethodChannel('m3e_ui_kit/dynamic_color');

const _roles = [
  'primary',
  'onPrimary',
  'primaryContainer',
  'onPrimaryContainer',
  'inversePrimary',
  'primaryFixed',
  'primaryFixedDim',
  'onPrimaryFixed',
  'onPrimaryFixedVariant',
  'secondary',
  'onSecondary',
  'secondaryContainer',
  'onSecondaryContainer',
  'secondaryFixed',
  'secondaryFixedDim',
  'onSecondaryFixed',
  'onSecondaryFixedVariant',
  'tertiary',
  'onTertiary',
  'tertiaryContainer',
  'onTertiaryContainer',
  'tertiaryFixed',
  'tertiaryFixedDim',
  'onTertiaryFixed',
  'onTertiaryFixedVariant',
  'error',
  'onError',
  'errorContainer',
  'onErrorContainer',
  'background',
  'onBackground',
  'surface',
  'onSurface',
  'surfaceVariant',
  'onSurfaceVariant',
  'surfaceTint',
  'inverseSurface',
  'onInverseSurface',
  'outline',
  'outlineVariant',
  'scrim',
  'surfaceBright',
  'surfaceContainer',
  'surfaceContainerHigh',
  'surfaceContainerHighest',
  'surfaceContainerLow',
  'surfaceContainerLowest',
  'surfaceDim',
];

/// A fake scheme: every role gets its own opaque colour, as the plugin sends
/// them (non-negative ARGB ints).
Map<String, int> _fakeRoles(int base) => {
  for (var i = 0; i < _roles.length; i++) _roles[i]: 0xFF000000 | (base + i),
};

void _mockChannel(Object? Function(MethodCall call) handler) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, (call) async => handler(call));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
    M3EDynamicColor.reset();
  });

  test('every role the plugin sends lands on its ColorScheme role', () async {
    final light = _fakeRoles(0x100000);
    final dark = _fakeRoles(0x200000);
    _mockChannel((call) {
      expect(call.method, 'getDynamicColorSchemes');
      return {'light': light, 'dark': dark};
    });
    await M3EDynamicColor.load();

    final s = M3EDynamicColor.light!;
    expect(s.brightness, Brightness.light);
    expect(M3EDynamicColor.dark!.brightness, Brightness.dark);
    final read = <String, Color>{
      'primary': s.primary,
      'onPrimary': s.onPrimary,
      'primaryContainer': s.primaryContainer,
      'onPrimaryContainer': s.onPrimaryContainer,
      'inversePrimary': s.inversePrimary,
      'primaryFixed': s.primaryFixed,
      'primaryFixedDim': s.primaryFixedDim,
      'onPrimaryFixed': s.onPrimaryFixed,
      'onPrimaryFixedVariant': s.onPrimaryFixedVariant,
      'secondary': s.secondary,
      'onSecondary': s.onSecondary,
      'secondaryContainer': s.secondaryContainer,
      'onSecondaryContainer': s.onSecondaryContainer,
      'secondaryFixed': s.secondaryFixed,
      'secondaryFixedDim': s.secondaryFixedDim,
      'onSecondaryFixed': s.onSecondaryFixed,
      'onSecondaryFixedVariant': s.onSecondaryFixedVariant,
      'tertiary': s.tertiary,
      'onTertiary': s.onTertiary,
      'tertiaryContainer': s.tertiaryContainer,
      'onTertiaryContainer': s.onTertiaryContainer,
      'tertiaryFixed': s.tertiaryFixed,
      'tertiaryFixedDim': s.tertiaryFixedDim,
      'onTertiaryFixed': s.onTertiaryFixed,
      'onTertiaryFixedVariant': s.onTertiaryFixedVariant,
      'error': s.error,
      'onError': s.onError,
      'errorContainer': s.errorContainer,
      'onErrorContainer': s.onErrorContainer,
      'background': s.background,
      'onBackground': s.onBackground,
      'surface': s.surface,
      'onSurface': s.onSurface,
      'surfaceVariant': s.surfaceVariant,
      'onSurfaceVariant': s.onSurfaceVariant,
      'surfaceTint': s.surfaceTint,
      'inverseSurface': s.inverseSurface,
      'onInverseSurface': s.onInverseSurface,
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
    expect(read.keys.toSet(), _roles.toSet());
    for (final role in _roles) {
      expect(read[role]!.toARGB32(), light[role], reason: role);
    }
  });

  test('M3ETheme uses loaded dynamic colours unless told not to', () async {
    _mockChannel(
      (_) => {'light': _fakeRoles(0x100000), 'dark': _fakeRoles(0x200000)},
    );
    await M3EDynamicColor.load();

    expect(M3ETheme.light().colorScheme.primary.toARGB32(), 0xFF100000);
    expect(M3ETheme.dark().colorScheme.primary.toARGB32(), 0xFF200000);
    final seeded = seedColorScheme(
      seedColor: M3ETheme.defaultSeedColor,
      brightness: Brightness.light,
    );
    expect(
      M3ETheme.light(useDynamicColor: false).colorScheme.primary,
      seeded.primary,
    );
  });

  test('no dynamic colour below Android 12: the seed scheme is used', () async {
    _mockChannel((_) => null);
    await M3EDynamicColor.load();
    expect(M3EDynamicColor.light, isNull);
    expect(M3EDynamicColor.dark, isNull);
    expect(
      M3ETheme.light().colorScheme.primary,
      seedColorScheme(
        seedColor: M3ETheme.defaultSeedColor,
        brightness: Brightness.light,
      ).primary,
    );
  });

  test('the roles here are the ones the Android plugin sends', () {
    // The plugin's light and dark maps, read from its source, so a role
    // renamed on either side fails a test.
    final source = File(
      'android/src/main/kotlin/com/m3e/uikit/flutter/DynamicColorSchemes.kt',
    ).readAsStringSync();
    final split = source.indexOf('private fun darkColorScheme(');
    expect(split, greaterThan(0));
    Set<String> keys(String text) => {
      for (final m in RegExp(r'"(\w+)" to \w+').allMatches(text)) m[1]!,
    };
    expect(keys(source.substring(0, split)), _roles.toSet());
    expect(keys(source.substring(split)), _roles.toSet());
  });

  test(
    'a role the plugin does not send: the seed colours, not a crash',
    () async {
      final light = _fakeRoles(0x100)..remove('surfaceDim');
      _mockChannel((_) => {'light': light, 'dark': _fakeRoles(0x200)});
      final errors = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = errors.add;
      addTearDown(() => FlutterError.onError = previous);
      await M3EDynamicColor.load();
      expect(M3EDynamicColor.light, isNull);
      expect(M3EDynamicColor.dark, isNull);
      expect(errors.single.exception, isA<FormatException>());
    },
  );

  test(
    'no plugin (iOS, web, desktop): load completes with no schemes',
    () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, null);
      await M3EDynamicColor.load();
      expect(M3EDynamicColor.light, isNull);
    },
  );
}
