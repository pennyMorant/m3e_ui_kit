import 'package:flutter/rendering.dart' show RenderParagraph, SemanticsRole;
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

    Widget sized(String value, {required double width, double scale = 1}) =>
        MaterialApp(
          theme: M3ETheme.light(),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: width,
                  child: M3ECurrencyText(
                    formatted: value,
                    style: const TextStyle(fontSize: 32),
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
        );

    // At a large text scale an amount wider than its space is drawn smaller,
    // whole: an ellipsized one ("1,23…") would read as a different number.
    // The KMP kit does the same with TextAutoSize.
    testWidgets('scales a value too wide for its space down, whole', (
      tester,
    ) async {
      await tester.pumpWidget(sized('1,234,567.00', width: 120, scale: 2));
      final paragraph = tester.renderObject<RenderParagraph>(
        find.byType(RichText).last,
      );
      expect(paragraph.didExceedMaxLines, isFalse);
      // Laid out whole, wider than the space, and drawn scaled into it:
      // the rect on screen includes the scale.
      expect(paragraph.size.width, greaterThan(120));
      expect(
        tester.getRect(find.byType(RichText).last).width,
        lessThanOrEqualTo(120),
      );
    });

    testWidgets('keeps the style\'s size for a value that fits', (
      tester,
    ) async {
      await tester.pumpWidget(sized('9.00', width: 300));
      expect(
        tester.getSize(find.byType(FittedBox).last),
        tester.getSize(find.byType(RichText).last),
      );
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

    testWidgets('dims the cents unless dimCents is off, as KMP', (
      tester,
    ) async {
      // The colour each run of text is drawn in, inherited where a span
      // sets none.
      List<Color?> runs() {
        final colors = <Color?>[];
        void walk(InlineSpan span, Color? inherited) {
          if (span is! TextSpan) return;
          final color = span.style?.color ?? inherited;
          if (span.text != null) colors.add(color);
          for (final child in span.children ?? const <InlineSpan>[]) {
            walk(child, color);
          }
        }

        walk(
          tester.renderObject<RenderParagraph>(find.byType(RichText)).text,
          null,
        );
        return colors;
      }

      Widget value({required bool dimCents}) => _app(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: M3ECurrencyText(
            formatted: r'$4,820.50',
            style: const TextStyle(fontSize: 24),
            color: Colors.black,
            dimCents: dimCents,
          ),
        ),
      );
      await tester.pumpWidget(value(dimCents: true));
      expect(runs(), [Colors.black, Colors.black.withValues(alpha: 0.69)]);
      await tester.pumpWidget(value(dimCents: false));
      expect(runs(), [Colors.black]);
    });
  });

  group('M3EPageSkeleton', () {
    Widget skeleton({bool reduced = false}) => MaterialApp(
      theme: M3ETheme.light(),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
          child: const Scaffold(body: M3EPageSkeleton()),
        ),
      ),
    );

    testWidgets('holds still at 0.85 with reduced motion, asking for no '
        'frames', (tester) async {
      // Pulsing first, then the user turns animations off.
      await tester.pumpWidget(skeleton());
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpWidget(skeleton(reduced: true));
      final opacity = tester.widget<Opacity>(
        find
            .descendant(
              of: find.byType(M3EPageSkeleton),
              matching: find.byType(Opacity),
            )
            .first,
      );
      expect(opacity.opacity, 0.85);
      // Settles: no ticker left running.
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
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

  test(
    'M3EShape.segmentedListRadius gives M3ESegmentedCardList\'s corners',
    () {
      // The list's own corners round (its default outerCornerRadius, 28),
      // square where two items meet.
      expect(const M3ESegmentedCardList(children: []).outerCornerRadius, 28);
      const round = Radius.circular(28);
      expect(M3EShape.segmentedListRadius(0, 1), const BorderRadius.all(round));
      expect(
        M3EShape.segmentedListRadius(0, 2),
        const BorderRadius.vertical(top: round),
      );
      expect(
        M3EShape.segmentedListRadius(1, 2),
        const BorderRadius.vertical(bottom: round),
      );
      expect(
        M3EShape.segmentedListRadius(0, 3),
        const BorderRadius.vertical(top: round),
      );
      expect(M3EShape.segmentedListRadius(1, 3), BorderRadius.zero);
      expect(
        M3EShape.segmentedListRadius(2, 3),
        const BorderRadius.vertical(bottom: round),
      );
    },
  );

  test('M3EColorTween interpolates in Oklab, as Compose animates colors', () {
    final tween = M3EColorTween(
      begin: const Color(0xFF000000),
      end: const Color(0xFFFFFFFF),
    );
    // Oklab lightness 0.5 is sRGB 0x63; an sRGB lerp would give 0x80.
    expect(tween.lerp(0.5), const Color(0xFF636363));
    expect(tween.lerp(0), const Color(0xFF000000));
    expect(tween.lerp(1), const Color(0xFFFFFFFF));
  });

  group('M3EPillSegmentedControl', () {
    // Each segment's Material, the one just above its ink well.
    List<BorderRadius> radii(WidgetTester tester) => [
      for (final ink in tester.widgetList<InkWell>(
        find.descendant(
          of: find.byType(M3EPillSegmentedControl<int>),
          matching: find.byType(InkWell),
        ),
      ))
        tester
                .widget<Material>(
                  find
                      .ancestor(
                        of: find.byWidget(ink),
                        matching: find.byType(Material),
                      )
                      .first,
                )
                .borderRadius!
            as BorderRadius,
    ];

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

    testWidgets('is a tab bar of tabs, the current one selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final scrollable in [false, true]) {
        await tester.pumpWidget(
          _app(
            M3EPillSegmentedControl<int>(
              value: 1,
              scrollable: scrollable,
              items: const [
                M3EPillSegmentItem(value: 0, label: 'Day'),
                M3EPillSegmentItem(value: 1, label: 'Week'),
              ],
              onChanged: (_) {},
            ),
          ),
        );
        expect(
          tester.getSemantics(find.text('Day')),
          isSemantics(
            label: 'Day',
            role: SemanticsRole.tab,
            isSelected: false,
            hasSelectedState: true,
            hasTapAction: true,
          ),
        );
        expect(
          tester.getSemantics(find.text('Week')),
          isSemantics(
            label: 'Week',
            role: SemanticsRole.tab,
            isSelected: true,
            hasSelectedState: true,
            hasTapAction: true,
          ),
        );
        expect(
          tester.getSemantics(find.text('Day')).parent!.getSemanticsData().role,
          SemanticsRole.tabBar,
          reason: 'scrollable: $scrollable',
        );
      }
      handle.dispose();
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
