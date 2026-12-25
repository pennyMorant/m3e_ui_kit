import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final theme = M3ETheme.build(useDynamicColor: false);

  test('ripples as Compose does, not with InkSparkle', () {
    expect(theme.splashFactory, InkRipple.splashFactory);
  });

  test('draws the 2024 slider, as Compose 1.5 does', () {
    // ignore: deprecated_member_use
    expect(theme.sliderTheme.year2023, isFalse);
  });

  test('each emphasized style is its baseline, as in the KMP kit', () {
    final t = theme.textTheme;
    final pairs = <(TextStyle?, TextStyle?)>[
      (t.displayLarge, t.displayLargeEmphasized),
      (t.headlineSmall, t.headlineSmallEmphasized),
      (t.titleMedium, t.titleMediumEmphasized),
      (t.bodyLarge, t.bodyLargeEmphasized),
      (t.labelSmall, t.labelSmallEmphasized),
    ];
    for (final (baseline, emphasized) in pairs) {
      expect(emphasized, baseline);
    }
  });

  testWidgets('app bars are Compose\'s 64dp TopAppBar height', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          appBar: const M3EShellAppBar(title: 'Ledger'),
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(
                    appBar: M3ESecondaryAppBar(title: 'Detail'),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(AppBar)).height, 64);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(AppBar).last).height, 64);

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(appBar: AppBar(title: const Text('Plain'))),
      ),
    );
    expect(tester.getSize(find.byType(AppBar)).height, 64);
  });
}
