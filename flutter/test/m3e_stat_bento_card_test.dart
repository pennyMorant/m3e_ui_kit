// M3EStatBentoCard against the KMP kit's (kmp/m3e-uikit/.../primitives/
// M3EMotionAndBento.kt, theme/M3EMetricTone.kt): the badge in the tone's
// colour, the trend chip (tertiary or negativeAccent on a wash of it), the
// label and value, the card, that it is actionable only with an onClick
// (M3EAccessibilityUiTest.aStatCardIsActionableOnlyWithAnOnClick), and the
// order assistive tech reads it in (M3EStatBentoCardUiTest, and on Android
// M3EStatBentoCardTraversalUiTest). The chip's contrast across the golden
// seeds is M3EThemeTokensTest.trendChipLabelsKeepAaContrast.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;

/// The seeds of the KMP kit's golden schemes (seed_scheme_goldens.dart).
const _goldenSeeds = [
  Color(0xFF0B6C7E),
  Color(0xFFFF0000),
  Color(0xFF4285F4),
  Color(0xFFFBBC05),
  Color(0xFF34A853),
  Color(0xFF9C27B0),
  Color(0xFF6750A4),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
];

Widget _app(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
  TextDirection direction = TextDirection.ltr,
}) => MaterialApp(
  theme: theme ?? _theme,
  themeAnimationDuration: Duration.zero,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: disableAnimations),
    child: Directionality(textDirection: direction, child: child!),
  ),
  home: Scaffold(
    body: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: 240, child: child),
    ),
  ),
);

Widget _card({
  M3EMetricTone tone = M3EMetricTone.primary,
  String? trend = '+12%',
  bool negative = false,
  VoidCallback? onPressed,
}) => M3EStatBentoCard(
  label: 'Spent',
  value: r'$820.50',
  icon: Icons.shopping_cart_rounded,
  tone: tone,
  trendLabel: trend,
  isNegativeTrend: negative,
  onPressed: onPressed,
);

Finder get _chipText => find.text('+12%');

/// The chip: the DecoratedBox around its label.
Finder get _chip =>
    find.ancestor(of: _chipText, matching: find.byType(DecoratedBox)).first;

Color _chipColor(WidgetTester tester) =>
    (tester.widget<DecoratedBox>(_chip).decoration as ShapeDecoration).color!;

/// WCAG 2 contrast ratio between two opaque colours.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// KMP's trendChipContainer: `trend.copy(alpha).compositeOver(card)`, with
/// Compose's 8-bit alpha and 8-bit result.
Color _composeWash(Color trend, Color card, double alpha) {
  final a = (alpha * 255 + 0.5).floor() / 255;
  int channel(double fg, double bg) => ((fg * a + bg * (1 - a)) * 255).round();
  return Color.fromARGB(
    255,
    channel(trend.r, card.r),
    channel(trend.g, card.g),
    channel(trend.b, card.b),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const pluginChannel = MethodChannel('m3e_ui_kit/haptics');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> events;

  setUp(() {
    events = [];
    var now = Duration.zero;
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

  group('M3EStatBentoCard, as the KMP M3EStatBentoCard', () {
    testWidgets('lays out badge and chip, then label 14dp below, then value '
        '4dp below, in 16dp of padding', (tester) async {
      await tester.pumpWidget(_app(_card()));
      final card = tester.getRect(find.byType(M3EStatBentoCard));
      final badge = tester.getRect(find.byType(M3EIconBadge));
      expect(card.width, 240);
      expect(badge, Rect.fromLTWH(16, 16, 38, 38));

      // The chip sits at the end, centred on the badge, 8 by 3 around its
      // label.
      final chip = tester.getRect(_chip);
      final chipText = tester.getRect(_chipText);
      expect(chip.right, card.right - 16);
      expect(chip.center.dy, moreOrLessEquals(badge.center.dy));
      expect(chipText.left - chip.left, 8);
      expect(chipText.top - chip.top, 3);
      expect(chip.right - chipText.right, 8);
      expect(chip.bottom - chipText.bottom, 3);

      final label = tester.getRect(find.text('Spent'));
      expect(label.left, 16);
      expect(label.top, badge.bottom + 14);
      final value = tester.getRect(find.byType(M3ECurrencyText));
      expect(value.left, 16);
      expect(value.top, label.bottom + 4);
      expect(card.bottom, value.bottom + 16);

      // Given more height than it needs, as a cell of a grid, it keeps the
      // same layout from the top, as KMP's Column, and leaves the room under
      // it.
      for (final onPressed in [null, () {}]) {
        await tester.pumpWidget(
          _app(SizedBox(height: 300, child: _card(onPressed: onPressed))),
        );
        final tall = tester.getRect(find.byType(M3EStatBentoCard));
        expect(tall.height, 300);
        expect(tester.getRect(find.byType(M3EIconBadge)), badge);
        expect(tester.getRect(find.text('Spent')), label);
        expect(tester.getRect(find.byType(M3ECurrencyText)), value);
      }
    });

    testWidgets('a tintedCardColor card with the 24dp card corners', (
      tester,
    ) async {
      for (final onPressed in [null, () {}]) {
        await tester.pumpWidget(_app(_card(onPressed: onPressed)));
        final material = tester.widget<Material>(
          find
              .descendant(
                of: find.byType(M3EStatBentoCard),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(material.color, _cs.tintedCardColor);
        expect(
          material.shape,
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        );
        expect(material.clipBehavior, Clip.antiAlias);
      }
    });

    testWidgets('the badge takes the tone\'s colour', (tester) async {
      for (final (tone, color) in [
        (M3EMetricTone.primary, _cs.primary),
        (M3EMetricTone.positive, _cs.tertiary),
        (M3EMetricTone.secondary, _cs.secondary),
        (M3EMetricTone.neutral, _cs.onSurfaceVariant),
      ]) {
        await tester.pumpWidget(_app(_card(tone: tone)));
        final badge = tester.widget<M3EIconBadge>(find.byType(M3EIconBadge));
        expect(badge.icon, Icons.shopping_cart_rounded, reason: '$tone');
        expect(badge.iconColor, color, reason: '$tone');
        // Decorative, as KMP's contentDescription = null.
        expect(badge.semanticLabel, isNull);
        expect(badge.size, 38);
      }
    });

    testWidgets('the label: supportingLabel in onSurfaceVariant; the value: '
        'an M3ECurrencyText in supportingMetric and onSurface', (tester) async {
      await tester.pumpWidget(_app(_card()));
      final context = tester.element(find.byType(M3EStatBentoCard));
      final typography = context.m3eTypography;
      final label = tester.widget<Text>(find.text('Spent'));
      expect(
        label.style,
        typography.supportingLabel.copyWith(color: _cs.onSurfaceVariant),
      );
      final value = tester.widget<M3ECurrencyText>(
        find.byType(M3ECurrencyText),
      );
      expect(value.formatted, r'$820.50');
      expect(value.style, typography.supportingMetric);
      expect(value.color, _cs.onSurface);
      // It dims the cents, as KMP's default.
      expect(value.dimCents, isTrue);
    });

    testWidgets('the trend chip: tertiary on a 12% wash of it over the card, '
        'or negativeAccent when the trend is bad', (tester) async {
      await tester.pumpWidget(_app(_card()));
      final context = tester.element(find.byType(M3EStatBentoCard));
      expect(
        tester.widget<Text>(_chipText).style,
        context.m3eTypography.chipLabel.copyWith(color: _cs.tertiary),
      );
      expect(
        _chipColor(tester),
        _composeWash(_cs.tertiary, _cs.tintedCardColor, 0.12),
      );
      expect(
        (tester.widget<DecoratedBox>(_chip).decoration as ShapeDecoration)
            .shape,
        const StadiumBorder(),
      );

      await tester.pumpWidget(_app(_card(negative: true)));
      expect(tester.widget<Text>(_chipText).style!.color, _cs.negativeAccent);
      expect(
        _chipColor(tester),
        _composeWash(_cs.negativeAccent, _cs.tintedCardColor, 0.12),
      );
    });

    testWidgets('in a dark scheme the wash is 18%', (tester) async {
      final dark = M3ETheme.dark(useDynamicColor: false);
      await tester.pumpWidget(_app(_card(), theme: dark));
      final cs = dark.colorScheme;
      expect(
        _chipColor(tester),
        _composeWash(cs.tertiary, cs.tintedCardColor, 0.18),
      );
    });

    testWidgets('no chip without a trend, or with a blank one', (tester) async {
      for (final trend in [null, '', '   ']) {
        await tester.pumpWidget(_app(_card(trend: trend)));
        expect(
          find.descendant(
            of: find.byType(M3EStatBentoCard),
            matching: find.byType(DecoratedBox),
          ),
          // The badge's own box only.
          findsOneWidget,
          reason: '"$trend"',
        );
      }
    });

    testWidgets('a long trend wraps beside the badge rather than '
        'overflowing', (tester) async {
      await tester.pumpWidget(
        _app(
          const M3EStatBentoCard(
            label: 'Spent',
            value: r'$820',
            icon: Icons.shopping_cart_rounded,
            trendLabel: 'up twelve percent on the month before last',
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final chip = tester.getRect(
        find
            .ancestor(
              of: find.textContaining('twelve'),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(chip.left, greaterThanOrEqualTo(16 + 38));
      expect(chip.right, 240 - 16);
    });

    testWidgets('mirrors in a right-to-left layout', (tester) async {
      await tester.pumpWidget(_app(_card(), direction: TextDirection.rtl));
      final card = tester.getRect(find.byType(M3EStatBentoCard));
      expect(
        tester.getRect(find.byType(M3EIconBadge)),
        Rect.fromLTWH(card.right - 16 - 38, 16, 38, 38),
      );
      expect(tester.getRect(_chip).left, 16);
      expect(tester.getRect(find.text('Spent')).right, card.right - 16);
    });

    testWidgets('is actionable only with an onPressed', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              const M3EStatBentoCard(
                label: 'Income',
                value: r'$1.00',
                icon: Icons.shield_rounded,
              ),
              M3EStatBentoCard(
                label: 'Spent',
                value: r'$2.00',
                icon: Icons.shield_rounded,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      // Without: a surface whose texts are read one by one.
      final income = tester.getSemantics(find.text('Income'));
      expect(income, isSemantics(label: 'Income', hasTapAction: false));
      expect(
        identical(income, tester.getSemantics(find.text(r'$1.00'))),
        isFalse,
      );
      // With: one tappable node, no role, as a Compose clickable.
      expect(
        tester.getSemantics(find.text('Spent')),
        isSemantics(
          label: 'Spent\n\$2.00',
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          isButton: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('assistive tech reads the label, then the value, then the '
        'trend, though the chip is drawn above them', (tester) async {
      final handle = tester.ensureSemantics();
      // Without onPressed: three nodes, visited in that order.
      await tester.pumpWidget(_app(_card()));
      expect(
        [
          for (final node in tester.semantics.simulatedAccessibilityTraversal())
            if (node.label.isNotEmpty) node.label,
        ],
        ['Spent', r'$820.50', '+12%'],
      );
      // With it: one node, its texts in that order.
      await tester.pumpWidget(_app(_card(onPressed: () {})));
      expect(
        tester.getSemantics(find.text('Spent')),
        isSemantics(label: 'Spent\n\$820.50\n+12%', hasTapAction: true),
      );
      // In a row of cards, each card keeps its place.
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              for (final onPressed in [null, () {}, null, () {}])
                M3EStatBentoCard(
                  label: onPressed == null ? 'Plain' : 'Pressable',
                  value: r'$1.00',
                  icon: Icons.shield_rounded,
                  trendLabel: '+1%',
                  onPressed: onPressed,
                ),
            ],
          ),
        ),
      );
      expect(
        [
          for (final node in tester.semantics.simulatedAccessibilityTraversal())
            if (node.label.isNotEmpty) node.label,
        ],
        [
          ...['Plain', r'$1.00', '+1%'],
          'Pressable\n\$1.00\n+1%',
          ...['Plain', r'$1.00', '+1%'],
          'Pressable\n\$1.00\n+1%',
        ],
      );
      handle.dispose();
    });

    testWidgets('with an onPressed it is an M3EPressableCard: it presses in, '
        'and a tap plays a selection haptic first', (tester) async {
      await tester.pumpWidget(_app(_card(onPressed: () => events.add('tap'))));
      expect(find.byType(M3EPressableCard), findsOneWidget);
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(M3EStatBentoCard)),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ScaleTransition>(find.byType(ScaleTransition).first)
            .scale
            .value,
        0.975,
      );
      await gesture.up();
      await tester.pumpAndSettle();
      expect(events, ['perform selection', 'tap']);

      // Without one, nothing happens.
      events.clear();
      await tester.pumpWidget(_app(_card()));
      expect(find.byType(M3EPressableCard), findsNothing);
      await tester.tap(find.byType(M3EStatBentoCard));
      await tester.pumpAndSettle();
      expect(events, isEmpty);
    });

    testWidgets('the chip\'s label keeps 4.5:1 across the golden seeds, '
        'light and dark', (tester) async {
      for (final seed in _goldenSeeds) {
        for (final brightness in Brightness.values) {
          final theme = M3ETheme.build(
            seedColor: seed,
            useDynamicColor: false,
            brightness: brightness,
          );
          final cs = theme.colorScheme;
          for (final negative in [false, true]) {
            await tester.pumpWidget(
              _app(_card(negative: negative), theme: theme),
            );
            final trend = negative ? cs.negativeAccent : cs.tertiary;
            final ratio = _contrast(trend, _chipColor(tester));
            expect(
              ratio,
              greaterThanOrEqualTo(4.5),
              reason:
                  '${seed.toARGB32().toRadixString(16)} ${brightness.name} '
                  'negative=$negative: $ratio',
            );
          }
        }
      }
    });
  });
}
