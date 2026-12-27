import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<List<Object?>> open(
    WidgetTester tester,
    List<int> items, {
    int? selected,
  }) async {
    final results = <Object?>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: M3ETheme.light(useDynamicColor: false),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => results.add(
              await showM3EOptionSheet<int>(
                context,
                title: 'Year',
                items: items,
                selectedValue: selected,
                labelBuilder: (year) => 'Y$year',
                supportingBuilder: (year) => year == 1 ? 'First' : ' ',
                iconBuilder: (year) => year == 1 ? Icons.star : null,
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    return results;
  }

  testWidgets('completes with the choice, with a haptic', (tester) async {
    final haptics = <Object?>[];
    M3EHaptics.resetThrottle();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('m3e_ui_kit/haptics'),
      (call) async {
        haptics.add(call.arguments);
        return true;
      },
    );
    final results = await open(tester, [1, 2, 3], selected: 2);
    expect(find.text('First'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    await tester.tap(find.text('Y3'));
    await tester.pumpAndSettle();
    expect(results, [3]);
    expect(haptics, hasLength(1));
    expect(find.text('Year'), findsNothing);
  });

  testWidgets('completes with the selected item tapped again', (tester) async {
    final results = await open(tester, [1, 2], selected: 2);
    await tester.tap(find.text('Y2'));
    await tester.pumpAndSettle();
    expect(results, [2]);
  });

  testWidgets('completes with null when dismissed', (tester) async {
    final results = await open(tester, [1, 2]);
    expect(find.byIcon(Icons.check_rounded), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(results, [null]);
  });

  testWidgets('a long list scrolls, and opens at the selected item', (
    tester,
  ) async {
    await open(tester, [for (var i = 0; i < 60; i++) i], selected: 50);
    expect(tester.takeException(), isNull);
    final screen = Offset.zero & const Size(800, 600);
    expect(screen.contains(tester.getCenter(find.text('Y50'))), isTrue);
    expect(find.text('Year').hitTestable(), findsOneWidget);
  });
}
