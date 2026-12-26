// Behaviour the components' docs promise: haptics they play (or not), how
// they lay out at the edges of their constraints, and how they animate.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'support/springs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const pluginChannel = MethodChannel('m3e_ui_kit/haptics');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> haptics;

  setUp(() {
    haptics = [];
    var now = Duration.zero;
    // Each haptic a second after the last, so the throttle drops none.
    M3EHaptics.clock = () => now += const Duration(seconds: 1);
    M3EHaptics.resetThrottle();
    messenger.setMockMethodCallHandler(pluginChannel, (call) async {
      haptics.add('${call.method} ${call.arguments}');
      return true;
    });
  });

  tearDown(() {
    M3EHaptics.resetClock();
    M3EHaptics.resetThrottle();
    messenger.setMockMethodCallHandler(pluginChannel, null);
  });

  Widget app(Widget child) => MaterialApp(
    theme: M3ETheme.light(useDynamicColor: false),
    home: Scaffold(body: child),
  );

  Future<void> show(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(app(child));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'M3EInlineErrorCard\'s retry plays a light haptic, as the page\'s',
    (tester) async {
      var retries = 0;
      await show(
        tester,
        M3EInlineErrorCard(
          message: 'Failed',
          retryLabel: 'Retry',
          onRetry: () => retries++,
        ),
      );
      await tester.tap(find.text('Retry'));
      expect(retries, 1);
      expect(haptics, ['perform light']);
    },
  );

  group('enableHaptics', () {
    Widget tile({required bool enableHaptics}) => M3EExpandablePillTile<String>(
      icon: Icons.payments_rounded,
      title: 'Currency',
      items: const ['USD', 'EUR'],
      selectedValue: 'USD',
      valueBuilder: (item) => item,
      labelBuilder: (context, item) => item,
      selectedBadgeLabel: 'USD',
      onChanged: (_) {},
      enableHaptics: enableHaptics,
    );

    testWidgets('off, M3EExpandablePillTile plays none, its options neither', (
      tester,
    ) async {
      await show(tester, tile(enableHaptics: false));
      await tester.tap(find.text('Currency'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('EUR'));
      await tester.pumpAndSettle();
      expect(haptics, isEmpty);
    });

    testWidgets('on, the header and an option each play a selection', (
      tester,
    ) async {
      await show(tester, tile(enableHaptics: true));
      await tester.tap(find.text('Currency'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('EUR'));
      await tester.pumpAndSettle();
      expect(haptics, ['perform selection', 'perform selection']);
    });

    testWidgets('off, M3ESelectablePillGroup plays none', (tester) async {
      String? picked;
      await show(
        tester,
        M3ESelectablePillGroup<String>(
          items: const ['A', 'B'],
          selectedValue: 'A',
          valueBuilder: (item) => item,
          labelBuilder: (context, item) => item,
          onSelected: (item) => picked = item,
          enableHaptics: false,
        ),
      );
      await tester.tap(find.text('B'));
      expect(picked, 'B');
      expect(haptics, isEmpty);
    });
  });

  group('M3EFormCard', () {
    testWidgets('puts trailing at the header\'s end without a title', (
      tester,
    ) async {
      await show(
        tester,
        const M3EFormCard(
          trailing: Icon(Icons.edit_rounded),
          child: SizedBox(height: 40),
        ),
      );
      final card = tester.getRect(find.byType(M3EFormCard));
      final icon = tester.getRect(find.byIcon(Icons.edit_rounded));
      // 16 of padding from the card's end.
      expect(icon.right, moreOrLessEquals(card.right - 16));
    });
  });

  group('M3EDashedVerticalLine', () {
    testWidgets('fills a bounded height', (tester) async {
      await show(
        tester,
        const Center(
          child: SizedBox(
            height: 120,
            child: M3EDashedVerticalLine(color: Colors.black),
          ),
        ),
      );
      final size = tester.getSize(find.byType(M3EDashedVerticalLine));
      expect(size, const Size(1.2, 120));
    });

    testWidgets('is 0 high, and throws nothing, in an unbounded height', (
      tester,
    ) async {
      await show(
        tester,
        const Column(children: [M3EDashedVerticalLine(color: Colors.black)]),
      );
      expect(tester.takeException(), isNull);
      final size = tester.getSize(find.byType(M3EDashedVerticalLine));
      expect(size.height, 0);
    });

    testWidgets('repaints for a new stroke width at the same size', (
      tester,
    ) async {
      Future<CustomPainter> painterFor(double strokeWidth) async {
        await show(
          tester,
          Center(
            child: SizedBox(
              width: 8,
              height: 80,
              child: M3EDashedVerticalLine(
                color: Colors.black,
                strokeWidth: strokeWidth,
              ),
            ),
          ),
        );
        return tester
            .widget<CustomPaint>(
              find.descendant(
                of: find.byType(M3EDashedVerticalLine),
                matching: find.byType(CustomPaint),
              ),
            )
            .painter!;
      }

      final thin = await painterFor(1.2);
      final thick = await painterFor(3);
      expect(thick.shouldRepaint(thin), isTrue);
    });
  });

  group('M3EWaveFillClipper', () {
    const size = Size(200, 40);
    const mid = 20.0;

    test('fills from the left by default', () {
      final path = const M3EWaveFillClipper(progress: 0.3).getClip(size);
      expect(path.contains(const Offset(10, mid)), isTrue);
      expect(path.contains(const Offset(190, mid)), isFalse);
    });

    test('fills from the right for right-to-left', () {
      final path = const M3EWaveFillClipper(
        progress: 0.3,
        textDirection: TextDirection.rtl,
      ).getClip(size);
      expect(path.contains(const Offset(190, mid)), isTrue);
      expect(path.contains(const Offset(10, mid)), isFalse);
    });

    test('reclips when the direction changes', () {
      const ltr = M3EWaveFillClipper(progress: 0.3);
      const rtl = M3EWaveFillClipper(
        progress: 0.3,
        textDirection: TextDirection.rtl,
      );
      expect(rtl.shouldReclip(ltr), isTrue);
      expect(ltr.shouldReclip(ltr), isFalse);
    });
  });

  group('M3EAddFab', () {
    testWidgets('blends its colours in Oklab as it expands', (tester) async {
      Widget fab({required bool expanded}) =>
          M3EAddFab(onPressed: () {}, expanded: expanded, tooltip: 'Add');
      await show(tester, Center(child: fab(expanded: true)));
      // Partway back, on the theme's default effects spring.
      await tester.pumpWidget(app(Center(child: fab(expanded: false))));
      const elapsed = Duration(milliseconds: 40);
      await tester.pump(elapsed);

      final cs = Theme.of(tester.element(find.byType(M3EAddFab))).colorScheme;
      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(M3EAddFab),
          matching: find.byType(Material),
        ),
      );
      // Collapsing: from primary back to primaryContainer.
      final t = springProgress(expressive.defaultEffects, elapsed);
      expect(t, inExclusiveRange(0.2, 0.8));
      final oklab = M3EColorTween.lerpOklab(cs.primary, cs.primaryContainer, t);
      final srgb = Color.lerp(cs.primary, cs.primaryContainer, t)!;
      expect(
        oklab.toARGB32(),
        isNot(srgb.toARGB32()),
        reason: 'the test tells the two apart',
      );
      expect(material.color!.toARGB32(), oklab.toARGB32());
    });
  });

  group('M3EShellNavBarStyle.dragScale', () {
    testWidgets('is the held indicator\'s scale, 1.02 by default', (
      tester,
    ) async {
      expect(const M3EShellNavBarStyle().dragScale, 1.02);

      await show(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: M3EShellNavBar(
            currentIndex: 0,
            onDestinationSelected: (_) {},
            style: const M3EShellNavBarStyle(dragScale: 1.2),
            destinations: const [
              M3ENavDestination(icon: Icons.home, label: 'Home'),
              M3ENavDestination(icon: Icons.settings, label: 'More'),
            ],
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Home')),
      );
      // Past the touch slop: the drag starts.
      await gesture.moveBy(const Offset(24, 0));
      await tester.pump();
      // Held still sideways: no stretch, only the scale.
      await gesture.moveBy(const Offset(0, 1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final scales = tester
          .widgetList<Transform>(
            find.descendant(
              of: find.byType(M3EShellNavBar),
              matching: find.byType(Transform),
            ),
          )
          .map((t) => (t.transform.storage[0], t.transform.storage[5]));
      expect(scales, contains((1.2, 1.2)));

      await gesture.up();
      await tester.pumpAndSettle();
    });
  });
}
