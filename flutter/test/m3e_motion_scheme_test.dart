// M3EMotionScheme against the KMP kit's MaterialTheme.motionScheme
// (kmp/m3e-uikit/.../ui/M3EMotionSchemeUiTest.kt): M3ETheme carries the
// scheme it is given, and each of the kit's own components moves with the
// spring of that scheme the KMP component uses. The test scheme's six
// springs are critically damped and of different speeds, so how far a
// component has moved a while after a change shows which one it follows.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'support/springs.dart';

/// How long after a change the tests look.
const Duration _at = Duration(milliseconds: 60);

final ThemeData _measuredTheme = M3ETheme.light(
  useDynamicColor: false,
  motionScheme: measured,
);

Widget _app(Widget child) => MaterialApp(
  theme: _measuredTheme,
  home: Scaffold(body: Center(child: child)),
);

/// Where [mid] is between [from] and [to]: 0 at [from], 1 at [to].
double _progress(double from, double mid, double to) =>
    (mid - from) / (to - from);

/// [spring]'s progress [_at] in, for a match of 0.02 either way.
Matcher _on(SpringDescription spring) =>
    closeTo(springProgress(spring, _at), 0.02);

Material _materialOf(WidgetTester tester, Finder finder) =>
    tester.widget<Material>(
      find.ancestor(of: finder, matching: find.byType(Material)).first,
    );

/// The Oklab blend of [from] and [to] that [spring] has reached [_at] in.
Matcher _blendOn(Color from, Color to, SpringDescription spring) =>
    isSameColorAs(
      M3EColorTween.lerpOklab(from, to, springProgress(spring, _at)),
      threshold: 0.01,
    );

void main() {
  group('M3EMotionScheme', () {
    test('expressive and standard are Material\'s schemes', () {
      expect(
        M3EMotionScheme.expressive.fastSpatial,
        Springs.expressiveFastSpatial,
      );
      expect(
        M3EMotionScheme.expressive.defaultSpatial,
        Springs.expressiveDefaultSpatial,
      );
      expect(
        M3EMotionScheme.expressive.slowSpatial,
        Springs.expressiveSlowSpatial,
      );
      expect(
        M3EMotionScheme.expressive.fastEffects,
        Springs.expressiveFastEffects,
      );
      expect(
        M3EMotionScheme.expressive.defaultEffects,
        Springs.expressiveDefaultEffects,
      );
      expect(
        M3EMotionScheme.expressive.slowEffects,
        Springs.expressiveSlowEffects,
      );
      expect(M3EMotionScheme.standard.fastSpatial, Springs.standardFastSpatial);
      expect(
        M3EMotionScheme.standard.defaultSpatial,
        Springs.standardDefaultSpatial,
      );
      expect(M3EMotionScheme.standard.slowSpatial, Springs.standardSlowSpatial);
      expect(M3EMotionScheme.standard.fastEffects, Springs.standardFastEffects);
      expect(
        M3EMotionScheme.standard.defaultEffects,
        Springs.standardDefaultEffects,
      );
      expect(M3EMotionScheme.standard.slowEffects, Springs.standardSlowEffects);
    });

    test('M3ETheme carries the expressive scheme unless given another', () {
      expect(
        M3ETheme.light(useDynamicColor: false).extension<M3EMotionScheme>(),
        M3EMotionScheme.expressive,
      );
      expect(
        M3ETheme.dark(
          useDynamicColor: false,
          motionScheme: M3EMotionScheme.standard,
        ).extension<M3EMotionScheme>(),
        M3EMotionScheme.standard,
      );
      expect(_measuredTheme.extension<M3EMotionScheme>(), measured);
    });

    testWidgets('of() is the theme\'s, or the expressive scheme without one', (
      tester,
    ) async {
      late M3EMotionScheme kit;
      late M3EMotionScheme plain;
      await tester.pumpWidget(
        MaterialApp(
          theme: _measuredTheme,
          home: Builder(
            builder: (context) {
              kit = M3EMotionScheme.of(context);
              return Theme(
                data: ThemeData(),
                child: Builder(
                  builder: (context) {
                    plain = M3EMotionScheme.of(context);
                    return const SizedBox();
                  },
                ),
              );
            },
          ),
        ),
      );
      expect(kit, measured);
      expect(plain, M3EMotionScheme.expressive);
    });

    test('copyWith replaces only the springs given', () {
      final copy = M3EMotionScheme.expressive.copyWith(
        fastSpatial: Springs.standardFastSpatial,
      );
      expect(copy.fastSpatial, Springs.standardFastSpatial);
      expect(copy.defaultSpatial, Springs.expressiveDefaultSpatial);
      expect(copy.defaultEffects, Springs.expressiveDefaultEffects);
      expect(copy, isNot(M3EMotionScheme.expressive));
      expect(M3EMotionScheme.expressive.copyWith(), M3EMotionScheme.expressive);
    });

    test('a theme change switches schemes halfway, as springs cannot be '
        'blended', () {
      const a = M3EMotionScheme.expressive;
      const b = M3EMotionScheme.standard;
      expect(a.lerp(b, 0.49), a);
      expect(a.lerp(b, 0.5), b);
      expect(a.lerp(null, 0.9), a);
    });
  });

  group('the kit\'s components move with the theme\'s springs, as the KMP '
      'components with MaterialTheme.motionScheme', () {
    testWidgets('a selectable pill changes colour with the default effects '
        'spring', (tester) async {
      Widget pills(String selected) => _app(
        M3ESelectablePillGroup<String>(
          items: const ['a', 'b'],
          selectedValue: selected,
          valueBuilder: (item) => item,
          labelBuilder: (_, item) => 'Pill $item',
          onSelected: (_) {},
        ),
      );
      await tester.pumpWidget(pills('a'));
      final from = _materialOf(tester, find.text('Pill b')).color!;
      await tester.pumpWidget(pills('b'));
      await tester.pump(_at);
      final mid = _materialOf(tester, find.text('Pill b')).color!;
      await tester.pumpAndSettle();
      final to = _materialOf(tester, find.text('Pill b')).color!;
      expect(mid, _blendOn(from, to, measured.defaultEffects));
    });

    testWidgets('a segment morphs its corners with the fast spatial spring '
        'and changes colour with the default effects spring', (tester) async {
      Widget control(int value) => _app(
        SizedBox(
          width: 300,
          child: M3EPillSegmentedControl<int>(
            value: value,
            items: const [
              M3EPillSegmentItem(value: 0, label: 'Day'),
              M3EPillSegmentItem(value: 1, label: 'Week'),
              M3EPillSegmentItem(value: 2, label: 'Month'),
            ],
            onChanged: (_) {},
          ),
        ),
      );
      Material week() => _materialOf(tester, find.text('Week'));
      await tester.pumpWidget(control(0));
      final from = week();
      await tester.pumpWidget(control(1));
      await tester.pump(_at);
      final mid = week();
      await tester.pumpAndSettle();
      final to = week();

      // The corner that changes most: the middle segment rounds all four.
      final start = from.borderRadius!.resolve(TextDirection.ltr).topLeft.x;
      final end = to.borderRadius!.resolve(TextDirection.ltr).topLeft.x;
      expect((end - start).abs(), greaterThan(4));
      expect(
        _progress(
          start,
          mid.borderRadius!.resolve(TextDirection.ltr).topLeft.x,
          end,
        ),
        _on(measured.fastSpatial),
      );
      expect(
        mid.color,
        _blendOn(from.color!, to.color!, measured.defaultEffects),
      );
    });

    testWidgets('an expandable tile opens with the default spatial spring and '
        'fades its options in with the default effects spring', (tester) async {
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 360,
            child: M3EExpandablePillTile<String>(
              icon: Icons.language,
              title: 'Language',
              items: const ['en', 'fr'],
              selectedValue: 'en',
              valueBuilder: (item) => item,
              labelBuilder: (_, item) => 'Pill $item',
              selectedBadgeLabel: 'EN',
              onChanged: (_) {},
            ),
          ),
        ),
      );
      double height() =>
          tester.getSize(find.byType(M3EExpandablePillTile<String>)).height;
      final closed = height();
      await tester.tap(find.text('Language'));
      await tester.pump();
      await tester.pump(_at);
      final mid = height();
      // The options' own fade, the outermost Opacity in the tile.
      final opacity = tester
          .widget<Opacity>(
            find
                .ancestor(
                  of: find.text('Pill en'),
                  matching: find.descendant(
                    of: find.byType(M3EExpandablePillTile<String>),
                    matching: find.byType(Opacity),
                  ),
                )
                .last,
          )
          .opacity;
      await tester.pumpAndSettle();
      final open = height();
      expect(open - closed, greaterThan(20));
      expect(_progress(closed, mid, open), _on(measured.defaultSpatial));
      expect(opacity, _on(measured.defaultEffects));
    });

    testWidgets('the step slider card\'s readout counts with the default '
        'effects spring', (tester) async {
      final shown = <double>[];
      Widget card(double value) => _app(
        M3EStepSliderCard(
          title: 'Days',
          value: value,
          onChanged: (_) {},
          min: 0,
          max: 100,
          valueFormatter: (v) {
            shown.add(v);
            return '$v';
          },
        ),
      );
      await tester.pumpWidget(card(0));
      await tester.pumpWidget(card(100));
      await tester.pump(_at);
      expect(shown.last / 100, _on(measured.defaultEffects));
      await tester.pumpAndSettle();
      expect(shown.last, 100);
    });

    testWidgets('the add button pops back to full size with the fast spatial '
        'spring', (tester) async {
      Widget fab({required bool expanded}) =>
          _app(M3EAddFab(onPressed: () {}, expanded: expanded));
      double scale() => tester
          .widget<ScaleTransition>(
            find.descendant(
              of: find.byType(M3EAddFab),
              matching: find.byType(ScaleTransition),
            ),
          )
          .scale
          .value;
      await tester.pumpWidget(fab(expanded: false));
      await tester.pumpWidget(fab(expanded: true));
      // It pops from 0.93.
      expect(scale(), 0.93);
      await tester.pump(_at);
      expect(_progress(0.93, scale(), 1), _on(measured.fastSpatial));
      await tester.pumpAndSettle();
      expect(scale(), 1);
    });

    testWidgets('a pressed card shrinks with the fast spatial spring', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 240,
            height: 120,
            child: M3EPressableCard(
              onPressed: () {},
              child: const Text('Budget'),
            ),
          ),
        ),
      );
      double scale() => tester
          .widget<ScaleTransition>(
            find.descendant(
              of: find.byType(M3EPressableCard),
              matching: find.byType(ScaleTransition),
            ),
          )
          .scale
          .value;
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(M3EPressableCard)),
      );
      await tester.pump();
      await tester.pump(_at);
      expect(_progress(1, scale(), 0.975), _on(measured.fastSpatial));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('an entrance glides with the default spatial spring and fades '
        'with the default effects spring', (tester) async {
      await tester.pumpWidget(
        _app(const M3EStaggeredEntrance(index: 0, child: Text('Coffee'))),
      );
      await tester.pump(_at);
      final entrance = find.byType(M3EStaggeredEntrance);
      final dy = tester
          .widget<Transform>(
            find
                .descendant(of: entrance, matching: find.byType(Transform))
                .first,
          )
          .transform
          .getTranslation()
          .y;
      final opacity = tester
          .widget<FadeTransition>(
            find
                .descendant(of: entrance, matching: find.byType(FadeTransition))
                .first,
          )
          .opacity
          .value;
      expect(_progress(12, dy, 0), _on(measured.defaultSpatial));
      expect(opacity, _on(measured.defaultEffects));
      await tester.pumpAndSettle();
    });

    testWidgets('a new amount rises with the default spatial spring and fades '
        'in with the default effects spring', (tester) async {
      Widget amount(String value) => _app(
        M3ECurrencyText(
          formatted: value,
          style: const TextStyle(fontSize: 24),
          color: Colors.black,
        ),
      );
      await tester.pumpWidget(amount('12.00'));
      await tester.pumpWidget(amount('15.00'));
      await tester.pump(_at);
      final dy = tester
          .widget<SlideTransition>(
            find
                .ancestor(
                  of: find.text('15.00'),
                  matching: find.byType(SlideTransition),
                )
                .first,
          )
          .position
          .value
          .dy;
      FadeTransition fadeOf(String text) => tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.text(text),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(_progress(0.12, dy, 0), _on(measured.defaultSpatial));
      expect(fadeOf('15.00').opacity.value, _on(measured.defaultEffects));
      expect(1 - fadeOf('12.00').opacity.value, _on(measured.defaultEffects));
      await tester.pumpAndSettle();
    });
  });
}
