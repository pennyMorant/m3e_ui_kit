import 'package:flutter/rendering.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

const _items = [
  M3ENavDestination(
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_filled,
    label: 'Home',
  ),
  M3ENavDestination(
    icon: Icons.explore_outlined,
    selectedIcon: Icons.explore,
    label: 'Explore',
  ),
  M3ENavDestination(
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    label: 'Settings',
  ),
];

Future<void> _pumpBar(
  WidgetTester tester, {
  required int currentIndex,
  required List<int> selections,
  List<int?>? previews,
  TextDirection direction = TextDirection.ltr,
  M3EShellNavBarStyle style = const M3EShellNavBarStyle(),
  bool settle = true,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: M3ETheme.light(),
      home: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: Center(
            child: M3EShellNavBar(
              currentIndex: currentIndex,
              destinations: _items,
              onDestinationSelected: selections.add,
              onPreviewIndexChanged: previews?.add,
              style: style,
            ),
          ),
        ),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

void main() {
  testWidgets('the bar lays out in a row that does not bound its width', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: M3ETheme.light(),
        home: Scaffold(
          body: Row(
            children: [
              IntrinsicHeight(
                child: M3EShellNavBar(
                  currentIndex: 0,
                  destinations: _items,
                  onDestinationSelected: (_) {},
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byTooltip('Home')).width, greaterThan(48));
  });

  for (final direction in TextDirection.values) {
    testWidgets('on a narrow window no frame of a move or a drag runs over, '
        '${direction.name}', (tester) async {
      tester.view.physicalSize = const Size(200, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final selections = <int>[];
      for (final index in [0, 2, 1, 0]) {
        await _pumpBar(
          tester,
          currentIndex: index,
          selections: selections,
          direction: direction,
          settle: false,
        );
        for (var frame = 0; frame < 30; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
          expect(tester.takeException(), isNull);
          expect(
            tester.getSize(find.byType(M3EShellNavBar)).width,
            lessThanOrEqualTo(200),
          );
        }
      }
      final last = tester.getCenter(find.byTooltip('Settings'));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byTooltip('Home')),
      );
      final step = (last - tester.getCenter(find.byTooltip('Home'))) / 10;
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(step);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(selections, [2]);
    });
  }

  for (final reduced in [false, true]) {
    testWidgets('a label too long for the window is cut short, and the other '
        'destinations keep their room${reduced ? ', reduced motion' : ''}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(200, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      if (reduced) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      }
      for (final index in [2, 0, 1]) {
        await _pumpBar(tester, currentIndex: index, selections: []);
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(M3EShellNavBar)).width,
          lessThanOrEqualTo(200),
        );
        for (var other = 0; other < _items.length; other++) {
          if (other == index) continue;
          expect(tester.getSize(find.byTooltip(_items[other].label)).width, 48);
        }
      }
    });
  }

  testWidgets('a cancelled drag snaps back without selecting, as in KMP', (
    tester,
  ) async {
    final selections = <int>[];
    await _pumpBar(tester, currentIndex: 0, selections: selections);

    final rect = tester.getRect(find.byType(M3EShellNavBar));
    final gesture = await tester.startGesture(
      Offset(rect.left + 32, rect.center.dy),
    );
    await gesture.moveTo(Offset(rect.right - 24, rect.center.dy));
    await tester.pump();
    // The system takes the gesture (a dialog opens, say).
    await gesture.cancel();
    await tester.pumpAndSettle();

    expect(selections, isEmpty);
  });

  for (final (direction, dx) in [
    (TextDirection.ltr, -50.0),
    (TextDirection.rtl, 50.0),
  ]) {
    testWidgets('a fast flick toward the first destination selects it '
        '(${direction.name})', (tester) async {
      final selections = <int>[];
      final previews = <int?>[];
      await _pumpBar(
        tester,
        currentIndex: 1,
        selections: selections,
        previews: previews,
        direction: direction,
      );

      // A short, fast flick on the selected pill, past the touch slop, the
      // 8dp travel and 450 px/s, but not past the midpoint to the next
      // destination. The first destination is on the left in LTR and on the
      // right in RTL.
      await tester.flingFrom(
        tester.getCenter(find.text('Explore')),
        Offset(dx, 0),
        1500,
      );
      await tester.pumpAndSettle();

      expect(previews, [null], reason: 'the pill never neared another item');
      expect(selections, [0], reason: 'the flick advanced one');
    });
  }

  testWidgets('an item reads its label once and can be tapped', (tester) async {
    final semantics = tester.ensureSemantics();
    final selections = <int>[];
    await _pumpBar(tester, currentIndex: 0, selections: selections);

    // The selected item shows its label; the tooltip says it too.
    expect(find.bySemanticsLabel('Home'), findsOneWidget);
    final node = tester.getSemantics(find.bySemanticsLabel('Home'));
    expect(node.label, 'Home');
    expect(node.tooltip, isEmpty);
    expect(
      node,
      isSemantics(
        isSelected: true,
        role: SemanticsRole.tab,
        hasTapAction: true,
      ),
    );

    tester.semantics.tap(find.semantics.byLabel('Explore'));
    await tester.pumpAndSettle();
    expect(selections, [1]);
    semantics.dispose();
  });

  for (final direction in TextDirection.values) {
    testWidgets('the label grows from the start side (${direction.name})', (
      tester,
    ) async {
      await _pumpBar(
        tester,
        currentIndex: 0,
        selections: [],
        direction: direction,
      );
      // Explore becomes current: its label expands over snapDuration (220ms).
      await _pumpBar(
        tester,
        currentIndex: 1,
        selections: [],
        direction: direction,
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 60));

      final label = tester.getRect(find.text('Explore'));
      final box = tester.getRect(
        find.ancestor(
          of: find.text('Explore'),
          matching: find.byType(AnimatedSize),
        ),
      );
      // Partway: the box is narrower than the label and its 8dp gap.
      expect(box.width, greaterThan(0));
      expect(box.width, lessThan(label.width + 8 - 1));
      // The label keeps 8dp from the box's start side, by the icon, and is
      // cut off at its end, as the KMP bar's CenterStart.
      if (direction == TextDirection.ltr) {
        expect(label.left - box.left, closeTo(8, 0.5));
      } else {
        expect(box.right - label.right, closeTo(8, 0.5));
      }

      await tester.pumpAndSettle();
      final icon = tester.getRect(find.byIcon(Icons.explore));
      final settled = tester.getRect(find.text('Explore'));
      // Settled, the label sits 8 from the icon, on its end side.
      if (direction == TextDirection.ltr) {
        expect(settled.left - icon.right, closeTo(8, 0.5));
      } else {
        expect(icon.left - settled.right, closeTo(8, 0.5));
      }
    });
  }

  group('haptics, as the KMP bar\'s', () {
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
      M3EHaptics.enabled = true;
      M3EHaptics.resetClock();
      M3EHaptics.resetThrottle();
      messenger.setMockMethodCallHandler(pluginChannel, null);
    });

    // The center of the unselected item showing [icon].
    Offset itemAt(WidgetTester tester, IconData icon) =>
        tester.getCenter(find.byIcon(icon));

    testWidgets('a tap on another destination clicks once', (tester) async {
      final selections = <int>[];
      await _pumpBar(tester, currentIndex: 0, selections: selections);

      await tester.tapAt(itemAt(tester, Icons.explore_outlined));
      await tester.pumpAndSettle();
      expect(selections, [1]);
      expect(haptics, ['perform selection']);

      // The current one does nothing, as KMP's onClick.
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(selections, [1]);
      expect(haptics, ['perform selection']);
    });

    testWidgets('a drag clicks as it starts and as each destination nears', (
      tester,
    ) async {
      final selections = <int>[];
      final previews = <int?>[];
      await _pumpBar(
        tester,
        currentIndex: 0,
        selections: selections,
        previews: previews,
      );

      final home = tester.getCenter(find.text('Home'));
      final gesture = await tester.startGesture(home);
      // Past the touch slop, still over Home.
      await gesture.moveBy(const Offset(24, 0));
      await tester.pump();
      expect(previews, isEmpty);
      expect(haptics, ['perform selection'], reason: 'the drag started');

      await gesture.moveTo(itemAt(tester, Icons.explore_outlined));
      await tester.pump();
      expect(previews, [1]);
      expect(haptics, hasLength(2), reason: 'Explore neared');

      await gesture.moveTo(itemAt(tester, Icons.settings_outlined));
      await tester.pump();
      expect(previews, [1, 2]);
      expect(haptics, hasLength(3), reason: 'Settings neared');

      await gesture.up();
      await tester.pumpAndSettle();
      expect(selections, [2]);
      expect(haptics, everyElement('perform selection'));
      expect(haptics, hasLength(3), reason: 'the release plays none');
    });

    testWidgets('none with the bar\'s enableHaptics off', (tester) async {
      final selections = <int>[];
      final previews = <int?>[];
      await _pumpBar(
        tester,
        currentIndex: 0,
        selections: selections,
        previews: previews,
        style: const M3EShellNavBarStyle(enableHaptics: false),
      );

      await tester.tapAt(itemAt(tester, Icons.explore_outlined));
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Home')),
      );
      await gesture.moveBy(const Offset(24, 0));
      await tester.pump();
      await gesture.moveTo(itemAt(tester, Icons.settings_outlined));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(selections, [1, 2]);
      expect(previews, contains(2), reason: 'the drag did preview');
      expect(haptics, isEmpty);
    });

    List<bool?> feedback(WidgetTester tester) => [
      for (final tooltip in tester.widgetList<Tooltip>(find.byType(Tooltip)))
        tooltip.enableFeedback,
    ];

    testWidgets('the tooltip\'s long-press feedback is on by default', (
      tester,
    ) async {
      await _pumpBar(tester, currentIndex: 0, selections: []);
      expect(feedback(tester), [true, true, true]);
    });

    testWidgets('the tooltip\'s long-press feedback follows M3EHaptics', (
      tester,
    ) async {
      M3EHaptics.enabled = false;
      await _pumpBar(tester, currentIndex: 0, selections: []);
      expect(feedback(tester), [false, false, false]);
    });

    testWidgets('the tooltip\'s long-press feedback follows enableHaptics', (
      tester,
    ) async {
      await _pumpBar(
        tester,
        currentIndex: 0,
        selections: [],
        style: const M3EShellNavBarStyle(enableHaptics: false),
      );
      expect(feedback(tester), [false, false, false]);
    });
  });
}
