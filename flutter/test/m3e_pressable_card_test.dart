// M3EPressableCard against the KMP kit's (kmp/m3e-uikit/.../primitives/
// M3EMotionAndBento.kt): a Surface in the card shape and tintedCardColor
// that scales to 0.975 while pressed on the theme's fast spatial spring,
// with no ripple,
// a selection haptic before onClick, no scale under reduced motion, and one
// clickable node without a role.

import 'dart:math' as math;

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

    testWidgets('gives its content the Surface\'s content color and '
        'Compose\'s bodyLarge', (tester) async {
      await tester.pumpWidget(_app(_card()));
      final context = tester.element(find.text('Budget'));
      final text = DefaultTextStyle.of(context);
      expect(text.style.color, _cs.onSurface);
      final bodyLarge = Theme.of(context).textTheme.bodyLarge!;
      expect(text.style.fontSize, bodyLarge.fontSize);
      expect(text.style.height, bodyLarge.height);
      expect(
        IconTheme.of(tester.element(find.byIcon(Icons.wallet))).color,
        _cs.onSurface,
      );

      // contentColorFor(primaryContainer) is onPrimaryContainer.
      await tester.pumpWidget(_app(_card(color: _cs.primaryContainer)));
      await tester.pumpAndSettle();
      expect(
        DefaultTextStyle.of(tester.element(find.text('Budget'))).style.color,
        _cs.onPrimaryContainer,
      );
      expect(
        IconTheme.of(tester.element(find.byIcon(Icons.wallet))).color,
        _cs.onPrimaryContainer,
      );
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

    testWidgets('springs back from where it is when released mid-press', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_card()));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(M3EPressableCard)),
      );
      await tester.pump();
      // Far enough in that the scale is more than Compose's 0.01 threshold
      // from 1, so the release has a way to go.
      await tester.pump(const Duration(milliseconds: 60));
      final mid = _scale(tester);
      expect(mid, inExclusiveRange(0.975, 0.99));
      await gesture.up();
      await tester.pump();
      // No jump: it carries on from mid with its velocity.
      expect(_scale(tester), moreOrLessEquals(mid, epsilon: 0.002));
      await tester.pumpAndSettle();
      expect(_scale(tester), 1);
    });

    testWidgets('has no ripple, nor a press overlay', (tester) async {
      // Its hover and focus layers: m3e_state_layer_test.dart.
      await tester.pumpWidget(_app(_card()));
      final inkWell = tester.widget<InkWell>(
        find.descendant(
          of: find.byType(M3EPressableCard),
          matching: find.byType(InkWell),
        ),
      );
      expect(inkWell.splashFactory, NoSplash.splashFactory);
      expect(inkWell.highlightColor, Colors.transparent);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(M3EPressableCard)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      final inkFeatures = tester.allRenderObjects.firstWhere(
        (object) => object.runtimeType.toString() == '_RenderInkFeatures',
      );
      // No splash, and the only highlight InkWell draws is transparent.
      expect(inkFeatures, paintsExactlyCountTimes(#drawCircle, 0));
      expect(
        inkFeatures,
        paints..everything((method, arguments) {
          for (final argument in arguments) {
            if (argument is Paint &&
                argument.color.a > 0 &&
                method != #drawPath) {
              throw 'painted $method in ${argument.color}';
            }
          }
          return true;
        }),
      );
      await gesture.up();
      await tester.pumpAndSettle();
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

    testWidgets('springs back when reduced motion turns on mid-press', (
      tester,
    ) async {
      Widget page(bool reduce) => _app(_card(), disableAnimations: reduce);
      await tester.pumpWidget(page(false));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(M3EPressableCard)),
      );
      await tester.pumpAndSettle();
      expect(_scale(tester), 0.975);
      await tester.pumpWidget(page(true));
      await tester.pumpAndSettle();
      expect(_scale(tester), 1);
      await gesture.up();
    });

    testWidgets('presses about its centre in a right-to-left layout too', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_card(), direction: TextDirection.rtl));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(M3EPressableCard)),
      );
      await tester.pumpAndSettle();
      final rect = tester.getRect(find.byType(Material).last);
      expect(rect.center, tester.getCenter(find.byType(M3EPressableCard)));
      await gesture.up();
      await tester.pumpAndSettle();
    });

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

    testWidgets('its press spring ends near when Compose\'s does, within '
        'its 0.01 threshold, and snaps to 0.975', (tester) async {
      final spring = expressive.fastSpatial;
      // Compose's envelope estimate for the 0.025 the press moves.
      final ends = composeSpringDuration(
        dampingRatio:
            spring.damping / (2 * math.sqrt(spring.stiffness * spring.mass)),
        stiffness: spring.stiffness,
        displacement: 0.025,
      );
      await tester.pumpWidget(_app(_card()));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(M3EPressableCard)),
      );
      await tester.pump();
      // Step until it snaps: just before, it is within the threshold.
      var elapsed = Duration.zero;
      var before = _scale(tester);
      while (_scale(tester) != 0.975 && elapsed < ends * 2) {
        before = _scale(tester);
        await tester.pump(const Duration(milliseconds: 4));
        elapsed += const Duration(milliseconds: 4);
      }
      expect(_scale(tester), 0.975);
      expect((before - 0.975).abs(), lessThan(0.01));
      expect(
        elapsed,
        lessThanOrEqualTo(ends + const Duration(milliseconds: 8)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(_scale(tester), 0.975);
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });
}
