// M3EStatBentoCard against the KMP kit's (M3EMotionAndBento.kt): its trend,
// that it is actionable only with an onClick, the order assistive tech reads
// it in, and the chip's contrast.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);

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

    testWidgets('a trend too long for its place beside the badge goes '
        'under it', (tester) async {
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
      final badge = tester.getRect(find.byType(M3EIconBadge));
      expect(chip.left, badge.left);
      expect(chip.top, badge.bottom + 8);
      expect(chip.right, lessThanOrEqualTo(240 - 16));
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
