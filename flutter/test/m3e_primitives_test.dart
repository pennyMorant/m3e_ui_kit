import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

const _active = Color(0xFF7D5260);
const _track = Color(0xFFE8DEF8);

Widget _app(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    MaterialApp(
      theme: M3ETheme.light(),
      home: Directionality(
        textDirection: direction,
        child: Scaffold(body: child),
      ),
    );

void main() {
  group('M3EGappedLinearProgress', () {
    Widget progress({
      required double value,
      double width = 256,
      TextDirection direction = TextDirection.ltr,
    }) => _app(
      Center(
        child: SizedBox(
          width: width,
          child: M3EGappedLinearProgress(
            value: value,
            activeColor: _active,
            trackColor: _track,
          ),
        ),
      ),
      direction: direction,
    );

    RenderObject painter(WidgetTester tester) => tester.renderObject(
      find.descendant(
        of: find.byType(M3EGappedLinearProgress),
        matching: find.byType(CustomPaint),
      ),
    );

    testWidgets('takes Compose\'s 240dp default width when unbounded', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(const Row(children: [M3EGappedLinearProgress(value: 0.5)])),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(CustomPaint).last).width, 240);
    });

    testWidgets('draws as Compose: round caps past the value, then the gap, '
        'the track and the stop dot', (tester) async {
      await tester.pumpWidget(progress(value: 0.5));
      // 256 wide, 8 high: the active line ends at the value (128), its
      // round cap reaching 4 past it; the track starts 4 + 8 later; the 4dp
      // dot sits 2 from the end.
      expect(
        painter(tester),
        paints
          ..line(
            p1: const Offset(140, 4),
            p2: const Offset(252, 4),
            color: _track,
            strokeWidth: 8,
          )
          ..line(
            p1: const Offset(4, 4),
            p2: const Offset(128, 4),
            color: _active,
            strokeWidth: 8,
          )
          ..circle(x: 252, y: 4, radius: 2, color: _active),
      );
    });

    testWidgets('a small value still shows a dot', (tester) async {
      await tester.pumpWidget(progress(value: 0.01));
      expect(
        painter(tester),
        paints
          ..line(color: _track)
          ..line(
            p1: const Offset(4, 4),
            p2: const Offset(4, 4),
            color: _active,
          ),
      );
    });

    testWidgets('jumps with iOS Reduce Motion on, not only Android\'s '
        'Remove animations', (tester) async {
      Widget build(double value) => MaterialApp(
        theme: M3ETheme.light(),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(reduceMotion: true),
            child: Center(
              child: SizedBox(
                width: 256,
                child: M3EGappedLinearProgress(value: value),
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(build(0));
      await tester.pumpWidget(build(0.5));
      expect(
        m3eReducedMotionOf(tester.element(find.byType(SizedBox).last)),
        isTrue,
      );
      expect(
        painter(tester),
        paints
          ..line()
          ..line(p1: const Offset(4, 4), p2: const Offset(128, 4)),
      );
    });

    testWidgets('mirrors in right-to-left layouts', (tester) async {
      await tester.pumpWidget(
        progress(value: 0.5, direction: TextDirection.rtl),
      );
      expect(
        painter(tester),
        paints
          ..line(p1: const Offset(4, 4), p2: const Offset(116, 4))
          ..line(p1: const Offset(128, 4), p2: const Offset(252, 4))
          ..circle(x: 4, y: 4, radius: 2),
      );
    });
  });

  testWidgets('M3ECurrencyText fades the old value out as Compose\'s '
      'fadeOut(EaseInCubic) does', (tester) async {
    Widget build(String value) => _app(
      M3ECurrencyText(
        formatted: value,
        style: const TextStyle(fontSize: 24),
        color: Colors.black,
      ),
    );
    await tester.pumpWidget(build('12.00'));
    await tester.pumpWidget(build('15.00'));
    // A quarter of the 180ms exit.
    await tester.pump(const Duration(milliseconds: 45));

    final fade = tester.widget<FadeTransition>(
      find
          .ancestor(
            of: find.textContaining('12'),
            matching: find.byType(FadeTransition),
          )
          .first,
    );
    // 1 - easeInCubic(0.25); the mirrored curve gave easeInCubic(0.75) = 0.42.
    expect(
      fade.opacity.value,
      closeTo(1 - M3EEasing.easeInCubic.transform(0.25), 0.01),
    );
    await tester.pumpAndSettle();
  });

  group('M3ECurrencyText', () {
    Widget currency(String value, {bool reduced = false}) => MaterialApp(
      theme: M3ETheme.light(),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                height: 40,
                child: M3ECurrencyText(
                  formatted: value,
                  style: const TextStyle(fontSize: 24),
                  color: Colors.black,
                  alignment: Alignment.centerRight,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    testWidgets('keeps its alignment with reduced motion on', (tester) async {
      await tester.pumpWidget(currency('12.00', reduced: true));
      final box = tester.getRect(find.byType(SizedBox).last);
      final text = tester.getRect(find.byType(RichText).last);
      // Laid out at its own width at the end of the box, not stretched
      // across it with the glyphs at the start.
      expect(text.width, lessThan(box.width));
      expect(text.right, closeTo(box.right, 0.01));
    });

    testWidgets('takes the new value\'s size at once, as KMP\'s snap', (
      tester,
    ) async {
      Widget loose(String value) => _app(
        Center(
          child: M3ECurrencyText(
            formatted: value,
            style: const TextStyle(fontSize: 24),
            color: Colors.black,
            alignment: Alignment.centerRight,
          ),
        ),
      );
      await tester.pumpWidget(loose('123456789.00'));
      await tester.pumpWidget(loose('1.00'));
      await tester.pump(const Duration(milliseconds: 60));

      final stack = tester.getSize(
        find
            .descendant(
              of: find.byType(M3ECurrencyText),
              matching: find.byType(Stack),
            )
            .first,
      );
      final newText = tester.getSize(find.textContaining('1.00').last);
      expect(stack, newText);
      // The old value still shows, fading, at its own size.
      expect(find.textContaining('123456789'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('ellipsizes a value too long for its box', (tester) async {
      for (final value in ['12345678901234567890.00', '1234567890123456789']) {
        await tester.pumpWidget(currency(value, reduced: true));
        final text = tester.widget<Text>(
          find.descendant(
            of: find.byType(M3ECurrencyText),
            matching: find.byType(Text),
          ),
        );
        expect(text.overflow, TextOverflow.ellipsis, reason: value);
      }
    });
  });

  group('M3EExpressiveBadge', () {
    Matrix4 rotation(WidgetTester tester) => tester
        .widget<Transform>(
          find
              .descendant(
                of: find.byType(M3EExpressiveBadge),
                matching: find.byType(Transform),
              )
              .first,
        )
        .transform;

    Widget badge(ShapeBorder shape) => _app(
      Center(
        child: M3EExpressiveBadge(
          size: 64,
          color: Colors.teal,
          shape: shape,
          child: const Icon(Icons.star),
        ),
      ),
    );

    testWidgets('spins when the cookie becomes the clover', (tester) async {
      await tester.pumpWidget(badge(M3EExpressiveShapes.scallopedCookie));
      await tester.pumpAndSettle();
      final settled = rotation(tester);

      await tester.pumpWidget(badge(M3EExpressiveShapes.clover));
      await tester.pump(const Duration(milliseconds: 100));
      expect(rotation(tester), isNot(settled));
      await tester.pumpAndSettle();
    });

    testWidgets('does not spin when rebuilt with an equal shape', (
      tester,
    ) async {
      await tester.pumpWidget(
        badge(MaterialShapeBorder(shape: MaterialShapes.clover4Leaf)),
      );
      await tester.pumpAndSettle();
      final settled = rotation(tester);

      await tester.pumpWidget(
        badge(MaterialShapeBorder(shape: MaterialShapes.clover4Leaf)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(rotation(tester), settled);
    });
  });

  group('M3EPillSegmentedControl', () {
    List<BorderRadius> radii(WidgetTester tester) => tester
        .widgetList<AnimatedContainer>(
          find.descendant(
            of: find.byType(M3EPillSegmentedControl<int>),
            matching: find.byType(AnimatedContainer),
          ),
        )
        .map((c) => (c.decoration! as BoxDecoration).borderRadius!)
        .cast<BorderRadius>()
        .toList();

    Widget control(TextDirection direction, {double height = 40}) => _app(
      M3EPillSegmentedControl<int>(
        value: 1,
        height: height,
        items: const [
          M3EPillSegmentItem(value: 0, label: 'Day'),
          M3EPillSegmentItem(value: 1, label: 'Week'),
          M3EPillSegmentItem(value: 2, label: 'Month'),
        ],
        onChanged: (_) {},
      ),
      direction: direction,
    );

    testWidgets('ends are a pill of half the height, inner corners 6dp', (
      tester,
    ) async {
      await tester.pumpWidget(control(TextDirection.ltr, height: 56));
      final r = radii(tester);
      expect(r[0].topLeft, const Radius.circular(28));
      expect(r[0].topRight, const Radius.circular(6));
      expect(r[1], BorderRadius.circular(28), reason: 'selected');
      expect(r[2].topLeft, const Radius.circular(6));
      expect(r[2].topRight, const Radius.circular(28));
    });

    testWidgets('mirrors the corners in right-to-left layouts', (tester) async {
      await tester.pumpWidget(control(TextDirection.rtl));
      final r = radii(tester);
      // The first segment is rightmost: its pill corners are on the right.
      expect(r[0].topRight, const Radius.circular(20));
      expect(r[0].topLeft, const Radius.circular(6));
      expect(r[2].topLeft, const Radius.circular(20));
    });
  });
}
