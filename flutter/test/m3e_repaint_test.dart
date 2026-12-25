// A component that animates on every frame repaints only itself: the rest of
// the page, painted in the same layer unless something stops it, stays as it
// was. Compose gets this from its draw-phase invalidation; in Flutter it
// takes a RepaintBoundary.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

/// Counts its paints: a stand-in for the page around a component.
class _Neighbour extends CustomPainter {
  int paints = 0;

  @override
  void paint(Canvas canvas, Size size) => paints++;

  @override
  bool shouldRepaint(_Neighbour oldDelegate) => false;
}

const _destinations = [
  M3ENavDestination(icon: Icons.home_outlined, label: 'Home'),
  M3ENavDestination(icon: Icons.bar_chart, label: 'Stats'),
  M3ENavDestination(icon: Icons.settings_outlined, label: 'Settings'),
];

void main() {
  late _Neighbour neighbour;

  Future<void> pumpPage(
    WidgetTester tester, {
    Widget? body,
    Widget? bottom,
  }) async {
    neighbour = _Neighbour();
    await tester.pumpWidget(
      MaterialApp(
        theme: M3ETheme.light(useDynamicColor: false),
        home: Scaffold(
          body: Column(
            children: [
              CustomPaint(painter: neighbour, size: const Size(100, 100)),
              ?body,
            ],
          ),
          bottomNavigationBar: bottom,
        ),
      ),
    );
    await tester.pump();
  }

  /// The neighbour's paints over ten frames.
  Future<int> paintsOverTenFrames(
    WidgetTester tester, {
    Future<void> Function(int frame)? eachFrame,
  }) async {
    final before = neighbour.paints;
    for (var frame = 0; frame < 10; frame++) {
      await eachFrame?.call(frame);
      await tester.pump(const Duration(milliseconds: 16));
    }
    return neighbour.paints - before;
  }

  testWidgets('the confirm button\'s spinner', (tester) async {
    await pumpPage(
      tester,
      body: M3EConfirmButton(
        onPressed: () {},
        label: 'Save',
        state: M3EConfirmButtonState.loading,
      ),
    );
    expect(await paintsOverTenFrames(tester), 0);
  });

  testWidgets('the page skeleton\'s pulse', (tester) async {
    await pumpPage(
      tester,
      body: const Expanded(child: M3EPageSkeleton(scrollable: false)),
    );
    expect(await paintsOverTenFrames(tester), 0);
  });

  testWidgets('the shell nav bar under a drag', (tester) async {
    await pumpPage(
      tester,
      bottom: M3EShellNavBar(
        currentIndex: 0,
        destinations: _destinations,
        onDestinationSelected: (_) {},
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.home_outlined)),
    );
    final paints = await paintsOverTenFrames(
      tester,
      eachFrame: (_) => gesture.moveBy(const Offset(8, 0)),
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(paints, 0);
  });

  // Not covered: a move to another destination. The selected label grows
  // and the old one shrinks, so the bar's own width animates, which the
  // Scaffold has to lay out; and a tab switch changes the page anyway.
}
