// M3EPressableCard against the KMP kit's (M3EMotionAndBento.kt): it scales
// to 0.975 while pressed, plays a selection haptic before onClick, does not
// scale under reduced motion, and is one clickable node without a role.

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'support/springs.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;

Widget _app(
  Widget child, {
  bool disableAnimations = false,
  bool reduceMotion = false,
  TextDirection direction = TextDirection.ltr,
}) => MaterialApp(
  theme: _theme,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      disableAnimations: disableAnimations,
      reduceMotion: reduceMotion,
    ),
    child: Directionality(textDirection: direction, child: child!),
  ),
  home: Scaffold(
    body: Center(child: SizedBox(width: 240, height: 120, child: child)),
  ),
);

Widget _card({
  VoidCallback? onPressed,
  Color? color,
  ShapeBorder? shape,
  Widget? child,
}) => M3EPressableCard(
  onPressed: onPressed ?? () {},
  color: color,
  shape: shape,
  child:
      child ??
      const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text('Budget'), Text(r'$180 left'), Icon(Icons.wallet)],
        ),
      ),
);

double _scale(WidgetTester tester) => tester
    .widget<ScaleTransition>(
      find.descendant(
        of: find.byType(M3EPressableCard),
        matching: find.byType(ScaleTransition),
      ),
    )
    .scale
    .value;

Material _material(WidgetTester tester) => tester.widget<Material>(
  find.descendant(
    of: find.byType(M3EPressableCard),
    matching: find.byType(Material),
  ),
);

/// The press spring, the theme's fast spatial one, as Compose runs it from
/// rest.
SpringSimulation _spring(double from, double to) =>
    SpringSimulation(expressive.fastSpatial, from, to, 0);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const pluginChannel = MethodChannel('m3e_ui_kit/haptics');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> events;

  setUp(() {
    events = [];
    var now = Duration.zero;
    // Each haptic a second after the last, so the throttle drops none.
    M3EHaptics.clock = () => now += const Duration(seconds: 1);
    M3EHaptics.resetThrottle();
    messenger.setMockMethodCallHandler(pluginChannel, (call) async {
      events.add('${call.method} ${call.arguments}');
      return true;
    });
  });

  tearDown(() {
    M3EHaptics.resetClock();
    M3EHaptics.resetThrottle();
    messenger.setMockMethodCallHandler(pluginChannel, null);
  });

  group('M3EPressableCard, as the KMP M3EPressableCard', () {
    testWidgets('tintedCardColor in the 24dp card shape, clipping its '
        'content', (tester) async {
      await tester.pumpWidget(_app(_card()));
      final material = _material(tester);
      expect(material.color, _cs.tintedCardColor);
      expect(
        material.shape,
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      );
      expect(material.clipBehavior, Clip.antiAlias);
      expect(material.elevation, 0);

      const shape = StadiumBorder();
      await tester.pumpWidget(
        _app(_card(color: _cs.primaryContainer, shape: shape)),
      );
      expect(_material(tester).color, _cs.primaryContainer);
      expect(_material(tester).shape, shape);
    });

    testWidgets('fills the size it is given and wraps its content otherwise', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_card()));
      expect(
        tester.getSize(find.byType(M3EPressableCard)),
        const Size(240, 120),
      );
      await tester.pumpWidget(
        _app(Align(child: _card(child: const SizedBox(width: 50, height: 30)))),
      );
      expect(tester.getSize(find.byType(M3EPressableCard)), const Size(50, 30));
    });

    testWidgets('scales to 0.975 while pressed and springs back, on the '
        'theme\'s fast spatial spring', (tester) async {
      await tester.pumpWidget(_app(_card()));
      expect(_scale(tester), 1);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(M3EPressableCard)),
      );
      await tester.pump();
      final press = _spring(1, 0.975);
      await tester.pump(const Duration(milliseconds: 32));
      expect(_scale(tester), moreOrLessEquals(press.x(0.032), epsilon: 1e-9));
      await tester.pump(const Duration(milliseconds: 32));
      expect(_scale(tester), moreOrLessEquals(press.x(0.064), epsilon: 1e-9));
      await tester.pumpAndSettle();
      expect(_scale(tester), 0.975);
      // The card shrinks about its centre.
      final rect = tester.getRect(find.byType(Material).last);
      expect(rect.center, tester.getCenter(find.byType(M3EPressableCard)));
      expect(rect.width, moreOrLessEquals(240 * 0.975, epsilon: 1e-9));

      await gesture.up();
      await tester.pump();
      final release = _spring(0.975, 1);
      await tester.pump(const Duration(milliseconds: 32));
      expect(_scale(tester), moreOrLessEquals(release.x(0.032), epsilon: 1e-9));
      await tester.pumpAndSettle();
      expect(_scale(tester), 1);
    });

    testWidgets('a tap plays a selection haptic, then calls onPressed', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_card(onPressed: () => events.add('tap'))));
      await tester.tap(find.byType(M3EPressableCard));
      await tester.pumpAndSettle();
      expect(events, ['perform selection', 'tap']);
    });

    testWidgets('without its haptic a tap only calls onPressed', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          M3EPressableCard(
            onPressed: () => events.add('tap'),
            enableHaptics: false,
            child: const Text('Budget'),
          ),
        ),
      );
      await tester.tap(find.byType(M3EPressableCard));
      await tester.pumpAndSettle();
      expect(events, ['tap']);
    });

    testWidgets('its padding is part of the card, follows the layout '
        'direction and takes taps', (tester) async {
      for (final direction in TextDirection.values) {
        events.clear();
        await tester.pumpWidget(
          _app(
            Align(
              child: M3EPressableCard(
                onPressed: () => events.add('tap'),
                padding: const EdgeInsetsDirectional.fromSTEB(10, 20, 30, 40),
                child: const SizedBox(
                  key: Key('content'),
                  width: 50,
                  height: 30,
                ),
              ),
            ),
            direction: direction,
          ),
        );
        final card = tester.getRect(find.byType(M3EPressableCard));
        final content = tester.getRect(find.byKey(const Key('content')));
        expect(card.size, const Size(90, 90));
        expect(
          content.topLeft - card.topLeft,
          Offset(direction == TextDirection.ltr ? 10 : 30, 20),
        );
        await tester.tapAt(card.bottomCenter - const Offset(0, 8));
        await tester.pumpAndSettle();
        expect(events, ['perform selection', 'tap']);
      }
    });

    testWidgets('a touch outside the rounded corner misses the card, as '
        'Compose\'s clip', (tester) async {
      await tester.pumpWidget(_app(_card(onPressed: () => events.add('tap'))));
      final rect = tester.getRect(find.byType(M3EPressableCard));
      await tester.tapAt(rect.topLeft + const Offset(1, 1));
      await tester.pumpAndSettle();
      expect(events, isEmpty);
      await tester.tapAt(rect.topLeft + const Offset(24, 24));
      await tester.pumpAndSettle();
      expect(events, ['perform selection', 'tap']);
    });

    for (final (name, disable, reduce) in [
      ('Remove animations', true, false),
      ('iOS Reduce Motion', false, true),
    ]) {
      testWidgets('does not scale under reduced motion ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(
            _card(onPressed: () => events.add('tap')),
            disableAnimations: disable,
            reduceMotion: reduce,
          ),
        );
        final gesture = await tester.startGesture(
          tester.getCenter(find.byType(M3EPressableCard)),
        );
        await tester.pump();
        expect(_scale(tester), 1);
        await tester.pump(const Duration(milliseconds: 100));
        expect(_scale(tester), 1);
        await gesture.up();
        await tester.pump();
        expect(_scale(tester), 1);
        // It still works.
        expect(events, ['perform selection', 'tap']);
      });
    }

    testWidgets('is one tappable node that reads its content, with no role, '
        'as a Compose clickable', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(_card()));
      final node = tester.getSemantics(find.text('Budget'));
      expect(
        node,
        isSemantics(
          label: 'Budget\n\$180 left',
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          isButton: false,
        ),
      );
      expect(
        identical(node, tester.getSemantics(find.text(r'$180 left'))),
        isTrue,
      );
      handle.dispose();
    });
  });
}
