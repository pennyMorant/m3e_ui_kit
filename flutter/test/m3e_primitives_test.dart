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
  });

  group('M3ECurrencyText', () {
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

    // A figure has no letter that says its direction: its sign would go to
    // its other end.
    testWidgets('right to left, a sign stays before its digits', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                M3EStatBentoCard(
                  label: 'Spent',
                  value: r'-$12.50',
                  icon: Icons.star,
                  trendLabel: '+4%',
                ),
                M3ESettingRow(title: 'Limit', trailingText: '-7', onTap: null),
              ],
            ),
          ),
        ),
      );
      for (final figure in [r'-$12.50', '+4%', '-7']) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.textContaining(figure, findRichText: true).last,
        );
        final start = paragraph.text.toPlainText().indexOf(figure);
        double left(int at) => paragraph
            .getBoxesForSelection(
              TextSelection(baseOffset: at, extentOffset: at + 1),
            )
            .single
            .left;
        expect(left(start), lessThan(left(start + figure.length - 1)));
      }
    });
  });

  group('M3EPageSkeleton', () {});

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
  });
}
