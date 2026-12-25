import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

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
    testWidgets('takes Compose\'s 240dp default width when unbounded', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(const Row(children: [M3EGappedLinearProgress(value: 0.5)])),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(LinearProgressIndicator)).width, 240);
    });

    testWidgets('has round ends and a stop dot in the active colour', (
      tester,
    ) async {
      const active = Color(0xFF7D5260);
      await tester.pumpWidget(
        _app(
          const M3EGappedLinearProgress(
            value: 0.5,
            height: 8,
            activeColor: active,
          ),
        ),
      );
      final indicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(indicator.borderRadius, BorderRadius.circular(4));
      expect(indicator.stopIndicatorColor, active);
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
