import 'dart:ui' show ColorSpace;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'seed_scheme_goldens.dart';

// What M3ETheme.build and seedColorScheme do with what they are given: the
// scheme variant, a seed outside sRGB, a scheme of the app's own, and a
// font family.

const _seed = Color(0xFF4285F4);

String _hex(Color color) =>
    color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();

/// The KMP kit's colours for [_seed] with [variant] in brightness [b].
Map<String, String> _golden(DynamicSchemeVariant variant, Brightness b) =>
    Map.fromIterables(
      seedSchemeRoles,
      seedSchemeGoldens
          .singleWhere(
            (r) => r.startsWith('FF4285F4 ${variant.name} ${b.name} '),
          )
          .split(' ')[3]
          .split(','),
    );

/// A few roles that tell the variants apart, by their golden names.
const _checked = [
  'primary',
  'onPrimaryContainer',
  'secondary',
  'secondaryContainer',
  'tertiary',
  'surface',
  'surfaceContainerHighest',
  'outline',
];

Map<String, String> _roles(ColorScheme cs) => {
  'primary': _hex(cs.primary),
  'onPrimaryContainer': _hex(cs.onPrimaryContainer),
  'secondary': _hex(cs.secondary),
  'secondaryContainer': _hex(cs.secondaryContainer),
  'tertiary': _hex(cs.tertiary),
  'surface': _hex(cs.surface),
  'surfaceContainerHighest': _hex(cs.surfaceContainerHighest),
  'outline': _hex(cs.outline),
};

Map<String, String> _expected(DynamicSchemeVariant variant, Brightness b) {
  final golden = _golden(variant, b);
  return {for (final role in _checked) role: golden[role]!};
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const variants = [
    DynamicSchemeVariant.tonalSpot,
    DynamicSchemeVariant.vibrant,
    DynamicSchemeVariant.fidelity,
    DynamicSchemeVariant.monochrome,
  ];

  group('the scheme variant', () {
    test('seedColorScheme gives the KMP kit\'s colours for it', () {
      for (final variant in variants) {
        for (final brightness in Brightness.values) {
          expect(
            _roles(
              seedColorScheme(
                seedColor: _seed,
                brightness: brightness,
                variant: variant,
              ),
            ),
            _expected(variant, brightness),
            reason: '${variant.name} ${brightness.name}',
          );
        }
      }
    });

    test('M3ETheme.build passes it on', () {
      for (final variant in variants) {
        for (final brightness in Brightness.values) {
          final theme = M3ETheme.build(
            seedColor: _seed,
            brightness: brightness,
            schemeVariant: variant,
            useDynamicColor: false,
          );
          expect(
            _roles(theme.colorScheme),
            _expected(variant, brightness),
            reason: '${variant.name} ${brightness.name}',
          );
        }
      }
      // The light and dark helpers too.
      expect(
        _roles(
          M3ETheme.light(
            seedColor: _seed,
            schemeVariant: DynamicSchemeVariant.tonalSpot,
            useDynamicColor: false,
          ).colorScheme,
        ),
        _expected(DynamicSchemeVariant.tonalSpot, Brightness.light),
      );
      expect(
        _roles(
          M3ETheme.dark(
            seedColor: _seed,
            schemeVariant: DynamicSchemeVariant.tonalSpot,
            useDynamicColor: false,
          ).colorScheme,
        ),
        _expected(DynamicSchemeVariant.tonalSpot, Brightness.dark),
      );
    });

    test('the variants differ, so the checks above can tell them apart', () {
      expect(
        _expected(DynamicSchemeVariant.tonalSpot, Brightness.light),
        isNot(_expected(DynamicSchemeVariant.expressive, Brightness.light)),
      );
    });
  });

  test('a Display P3 seed is converted to sRGB first, as Compose\'s '
      'Color.toArgb() does', () {
    // 0xFF4285F4 in Display P3 (D65, sRGB transfer function), computed from
    // the two colour spaces' primaries.
    final p3 = Color.from(
      alpha: 1,
      red: 0.3253969677762844,
      green: 0.5154002993981348,
      blue: 0.9268645434889317,
      colorSpace: ColorSpace.displayP3,
    );
    // Its components packed as they are would be another colour.
    expect(p3.toARGB32(), 0xFF5383EC);

    for (final brightness in Brightness.values) {
      final fromP3 = seedColorScheme(seedColor: p3, brightness: brightness);
      expect(
        fromP3,
        seedColorScheme(seedColor: _seed, brightness: brightness),
        reason: brightness.name,
      );
      expect(
        _roles(fromP3),
        _expected(DynamicSchemeVariant.expressive, brightness),
      );
      expect(
        fromP3,
        isNot(
          seedColorScheme(
            seedColor: const Color(0xFF5383EC),
            brightness: brightness,
          ),
        ),
      );
    }
    expect(
      M3ETheme.build(seedColor: p3, useDynamicColor: false).colorScheme,
      seedColorScheme(seedColor: _seed, brightness: Brightness.light),
    );
  });

  group('dynamicColorScheme', () {
    const channel = MethodChannel('m3e_ui_kit/dynamic_color');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    tearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
      M3EDynamicColor.reset();
    });

    final own = ColorScheme.fromSeed(seedColor: const Color(0xFF8E24AA));
    final ownDark = ColorScheme.fromSeed(
      seedColor: const Color(0xFF8E24AA),
      brightness: Brightness.dark,
    );

    test('wins over the seed', () {
      final theme = M3ETheme.build(
        seedColor: _seed,
        dynamicColorScheme: own,
        useDynamicColor: false,
      );
      expect(theme.colorScheme, own);
    });

    test('wins over the system\'s dynamic colours', () async {
      // The plugin sends a scheme whose every role is one colour.
      final roles =
          ('primary onPrimary primaryContainer onPrimaryContainer '
                  'inversePrimary primaryFixed primaryFixedDim onPrimaryFixed '
                  'onPrimaryFixedVariant secondary onSecondary '
                  'secondaryContainer onSecondaryContainer secondaryFixed '
                  'secondaryFixedDim onSecondaryFixed onSecondaryFixedVariant '
                  'tertiary onTertiary tertiaryContainer onTertiaryContainer '
                  'tertiaryFixed tertiaryFixedDim onTertiaryFixed '
                  'onTertiaryFixedVariant error onError errorContainer '
                  'onErrorContainer background onBackground surface onSurface '
                  'surfaceVariant onSurfaceVariant surfaceTint inverseSurface '
                  'onInverseSurface outline outlineVariant scrim surfaceBright '
                  'surfaceContainer surfaceContainerHigh '
                  'surfaceContainerHighest surfaceContainerLow '
                  'surfaceContainerLowest surfaceDim')
              .split(' ');
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => {
          'light': {for (final role in roles) role: 0xFF102030},
          'dark': {for (final role in roles) role: 0xFF405060},
        },
      );
      await M3EDynamicColor.load();
      expect(M3EDynamicColor.light, isNotNull, reason: 'dynamic colours load');
      expect(
        M3ETheme.build().colorScheme.primary,
        const Color(0xFF102030),
        reason: 'without a scheme of its own, the theme takes them',
      );

      expect(M3ETheme.build(dynamicColorScheme: own).colorScheme, own);
      expect(M3ETheme.light(dynamicColorScheme: own).colorScheme, own);
      expect(M3ETheme.dark(dynamicColorScheme: ownDark).colorScheme, ownDark);
    });
  });

  group('fontFamily', () {
    const family = 'Roboto Flex';

    test('reaches every style of the text theme', () {
      final text = M3ETheme.build(
        fontFamily: family,
        useDynamicColor: false,
      ).textTheme;
      final styles = <TextStyle?>[
        text.displayLarge,
        text.displayMedium,
        text.displaySmall,
        text.headlineLarge,
        text.headlineMedium,
        text.headlineSmall,
        text.titleLarge,
        text.titleMedium,
        text.titleSmall,
        text.bodyLarge,
        text.bodyMedium,
        text.bodySmall,
        text.labelLarge,
        text.labelMedium,
        text.labelSmall,
      ];
      for (final style in styles) {
        expect(style!.fontFamily, family);
      }
    });

    test('reaches the kit\'s typography roles', () {
      final typography = M3ETheme.build(
        fontFamily: family,
        useDynamicColor: false,
      ).extension<M3ETypography>()!;
      for (final style in [
        typography.pageTitle,
        typography.amountInput,
        typography.sectionTitle,
        typography.listTitle,
        typography.body,
        typography.supporting,
        typography.label,
        typography.chipLabel,
      ]) {
        expect(style.fontFamily, family);
      }
    });

    testWidgets('reaches text as drawn', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: M3ETheme.build(fontFamily: family, useDynamicColor: false),
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  const Text('plain'),
                  Text('role', style: context.m3eTypography.body),
                ],
              ),
            ),
          ),
        ),
      );
      TextStyle drawn(String text) => tester
          .widget<RichText>(
            find.byWidgetPredicate(
              (w) => w is RichText && w.text.toPlainText() == text,
            ),
          )
          .text
          .style!;
      expect(drawn('plain').fontFamily, family);
      expect(drawn('role').fontFamily, family);
    });
  });

  // As in the KMP kit, whose type roles are in Compose's
  // FontFamily.SansSerif unless fontFamily says otherwise, whatever
  // typography Material's components take.
  group('without fontFamily, the kit\'s font', () {
    final theme = M3ETheme.build(useDynamicColor: false);
    final platformFont = theme.textTheme.bodyLarge!.fontFamily;
    final textTheme = Typography.material2021().black.apply(
      fontFamily: 'Inter',
    );

    test('is the platform\'s Material font, a given text theme or not', () {
      expect(platformFont, isNotNull);
      for (final built in [
        theme,
        M3ETheme.build(textTheme: textTheme, useDynamicColor: false),
      ]) {
        final typography = built.extension<M3ETypography>()!;
        for (final style in [
          typography.pageTitle,
          typography.cardTitle,
          typography.body,
          typography.chipLabel,
          typography.actionLabel,
          typography.heroMetric,
        ]) {
          expect(style.fontFamily, platformFont);
        }
      }
    });

    testWidgets('is the font of the kit\'s text and button labels as drawn', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: M3ETheme.build(textTheme: textTheme, useDynamicColor: false),
          home: Scaffold(
            body: Column(
              children: [
                const Text('material'),
                M3EErrorStateCard(
                  title: 'Failed',
                  message: 'Try again',
                  onRetry: () {},
                ),
                M3EEmptyStateCard(
                  title: 'Empty',
                  actionLabel: 'Add',
                  onAction: () {},
                ),
              ],
            ),
          ),
        ),
      );
      TextStyle drawn(String text) => tester
          .widget<RichText>(
            find.byWidgetPredicate(
              (w) => w is RichText && w.text.toPlainText() == text,
            ),
          )
          .text
          .style!;
      expect(drawn('material').fontFamily, 'Inter');
      expect(drawn('Failed').fontFamily, platformFont);
      expect(drawn('Retry').fontFamily, platformFont);
      expect(drawn('Add').fontFamily, platformFont);
    });

    test('is the font of the text the theme gives Material\'s components', () {
      expect(theme.tooltipTheme.textStyle!.fontFamily, platformFont);
      expect(theme.dialogTheme.contentTextStyle!.fontFamily, platformFont);
    });
  });
}
