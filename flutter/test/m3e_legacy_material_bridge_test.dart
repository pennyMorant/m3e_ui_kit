// The old library is what the bridge is for.
// ignore_for_file: deprecated_member_use
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' as legacy;
import 'package:flutter_localizations/flutter_localizations.dart'
    as legacy_l10n;
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/legacy_material.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final scheme = legacy.ColorScheme.fromSeed(
    seedColor: const Color(0xFF6750A4),
    brightness: Brightness.dark,
  );

  Widget app({
    required Widget home,
    Locale locale = const Locale('en'),
    String? fontFamily,
  }) => legacy.MaterialApp(
    theme: legacy.ThemeData(colorScheme: scheme),
    locale: locale,
    supportedLocales: const [Locale('en'), Locale('es'), Locale('zh')],
    localizationsDelegates: legacy_l10n.GlobalMaterialLocalizations.delegates,
    builder: (context, child) =>
        M3ELegacyMaterialBridge(fontFamily: fontFamily, child: child!),
    home: home,
  );

  testWidgets('every colour role of the app reaches the kit', (tester) async {
    late ColorScheme kit;
    await tester.pumpWidget(
      app(
        home: Builder(
          builder: (context) {
            kit = Theme.of(context).colorScheme;
            return const SizedBox();
          },
        ),
      ),
    );
    // Both schemes describe their roles the same way, less the ones at the
    // default scheme's value.
    List<String> roles(Diagnosticable s) => [
      for (final p in s.toDiagnosticsNode().getProperties())
        '${p.name}: ${p.value}',
    ];
    expect(roles(kit), roles(scheme));
    expect(roles(kit).length, greaterThan(40));
  });

  testWidgets('the kit speaks the app\'s language, and so does the app', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      app(
        locale: const Locale('es'),
        home: legacy.Scaffold(
          appBar: const M3ESecondaryAppBar(title: 'Título'),
          body: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(MaterialLocalizations.of(context).backButtonTooltip, 'Atrás');
    expect(legacy.MaterialLocalizations.of(context).backButtonTooltip, 'Atrás');
    expect(find.bySemanticsLabel('Atrás'), findsOneWidget);
  });

  testWidgets('a kit sheet opened from an old page takes the theme', (
    tester,
  ) async {
    late ColorScheme sheet;
    await tester.pumpWidget(
      app(
        home: legacy.Scaffold(
          body: Builder(
            builder: (context) => legacy.TextButton(
              onPressed: () => showM3EBottomSheet<void>(
                context,
                title: 'Sheet',
                builder: (context) {
                  sheet = Theme.of(context).colorScheme;
                  return const Text('Content');
                },
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Content'), findsOneWidget);
    expect(sheet.primary, scheme.primary);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without the bridge the kit misses the app\'s theme', (
    tester,
  ) async {
    late ColorScheme kit;
    await tester.pumpWidget(
      legacy.MaterialApp(
        theme: legacy.ThemeData(colorScheme: scheme),
        home: Builder(
          builder: (context) {
            kit = Theme.of(context).colorScheme;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(kit.primary, isNot(scheme.primary));
  });

  testWidgets('fontFamily is the kit\'s font', (tester) async {
    late M3ETypography type;
    await tester.pumpWidget(
      app(
        fontFamily: 'Inter',
        home: Builder(
          builder: (context) {
            type = context.m3eTypography;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(type.body.fontFamily, 'Inter');
  });
}
