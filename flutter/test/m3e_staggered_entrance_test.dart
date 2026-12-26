// M3EStaggeredEntrance against the KMP kit's (kmp/m3e-uikit/.../primitives/
// M3EMotionAndBento.kt): invisible for min(index, 8) x 30ms, then a fade in
// on the theme's default effects spring and a 12dp glide up on its default
// spatial spring; once; at once under reduced motion. Its content stays laid out, tappable and
// readable while invisible, as under KMP's graphicsLayer.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'support/springs.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);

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
  home: Scaffold(body: child),
);

Widget _entry(
  int index, {
  Duration? delayPerItem,
  String text = 'Coffee',
  VoidCallback? onTap,
}) => delayPerItem == null
    ? M3EStaggeredEntrance(
        index: index,
        child: GestureDetector(onTap: onTap, child: Text(text)),
      )
    : M3EStaggeredEntrance(
        index: index,
        delayPerItem: delayPerItem,
        child: GestureDetector(onTap: onTap, child: Text(text)),
      );

/// The entrance around [text].
Finder _entrance(String text) => find.ancestor(
  of: find.text(text),
  matching: find.byType(M3EStaggeredEntrance),
);

double _opacity(WidgetTester tester, [String text = 'Coffee']) => tester
    .widget<FadeTransition>(
      find
          .descendant(
            of: _entrance(text),
            matching: find.byType(FadeTransition),
          )
          .first,
    )
    .opacity
    .value;

/// How far from its place the content is drawn.
Offset _offset(WidgetTester tester, [String text = 'Coffee']) {
  final transform = tester.widget<Transform>(
    find
        .descendant(of: _entrance(text), matching: find.byType(Transform))
        .first,
  );
  final translation = transform.transform.getTranslation();
  return Offset(translation.x, translation.y);
}

void main() {
  group('M3EStaggeredEntrance, as the KMP M3EStaggeredEntrance', () {
    testWidgets('the first item fades in on the theme\'s default effects '
        'spring and glides 12dp up on its default spatial spring', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_entry(0)));
      expect(_opacity(tester), 0);
      expect(_offset(tester), const Offset(0, 12));

      var elapsed = 0;
      var overshot = false;
      for (var ms = 20; ms <= 320; ms += 20) {
        await tester.pump(Duration(milliseconds: ms - elapsed));
        elapsed = ms;
        final at = Duration(milliseconds: ms);
        // Within Compose's 0.01 threshold of the end, a spring may have
        // snapped there.
        Matcher near(double value, double end, double threshold) =>
            (value - end).abs() < threshold
            ? anyOf(moreOrLessEquals(value, epsilon: 1e-6), end)
            : moreOrLessEquals(value, epsilon: 1e-6);
        final fade = springProgress(expressive.defaultEffects, at);
        expect(_opacity(tester), near(fade, 1, 0.01), reason: 'at ${ms}ms');
        final glide = springProgress(expressive.defaultSpatial, at);
        overshot |= glide > 1;
        expect(
          _offset(tester).dy,
          near(12 * (1 - glide), 0, 0.12),
          reason: 'offset at ${ms}ms',
        );
      }
      // The glide overshoots its place a little, as the spring does.
      expect(overshot, isTrue);
      await tester.pumpAndSettle();
      expect(_opacity(tester), 1);
      expect(_offset(tester), Offset.zero);
    });

    testWidgets('an item waits its index times 30ms first', (tester) async {
      await tester.pumpWidget(_app(_entry(3)));
      await tester.pump(const Duration(milliseconds: 89));
      expect(_opacity(tester), 0);
      expect(_offset(tester), const Offset(0, 12));
      // The wait ends at 90ms; the fade starts with the next frame.
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 30));
      expect(
        _opacity(tester),
        moreOrLessEquals(
          springProgress(
            expressive.defaultEffects,
            const Duration(milliseconds: 30),
          ),
          epsilon: 1e-6,
        ),
      );
      await tester.pumpAndSettle();
      expect(_opacity(tester), 1);
      expect(_offset(tester), Offset.zero);
    });

    testWidgets('an index past 8 waits as long as 8', (tester) async {
      await tester.pumpWidget(_app(_entry(20)));
      await tester.pump(const Duration(milliseconds: 239));
      expect(_opacity(tester), 0);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 50));
      expect(_opacity(tester), greaterThan(0));
      await tester.pumpAndSettle();
    });

    testWidgets('its own delay per item', (tester) async {
      await tester.pumpWidget(
        _app(_entry(2, delayPerItem: const Duration(milliseconds: 100))),
      );
      await tester.pump(const Duration(milliseconds: 199));
      expect(_opacity(tester), 0);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 50));
      expect(_opacity(tester), greaterThan(0));
      await tester.pumpAndSettle();
    });

    testWidgets('plays once: a rebuild, or a new index, does not replay it', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_entry(1)));
      await tester.pumpAndSettle();
      expect(_opacity(tester), 1);
      await tester.pumpWidget(_app(_entry(1)));
      await tester.pumpWidget(_app(_entry(4)));
      expect(_opacity(tester), 1);
      expect(_offset(tester), Offset.zero);
      await tester.pumpAndSettle();
      expect(_opacity(tester), 1);
    });

    for (final (name, disable, reduce) in [
      ('Remove animations', true, false),
      ('iOS Reduce Motion', false, true),
    ]) {
      testWidgets('shows at once under reduced motion ($name)', (tester) async {
        await tester.pumpWidget(
          _app(_entry(5), disableAnimations: disable, reduceMotion: reduce),
        );
        expect(_opacity(tester), 1);
        expect(_offset(tester), Offset.zero);
        expect(tester.binding.transientCallbackCount, 0);
      });
    }

    testWidgets('an entrance under way ends at once when reduced motion '
        'turns on', (tester) async {
      await tester.pumpWidget(_app(_entry(0)));
      await tester.pump(const Duration(milliseconds: 60));
      expect(_opacity(tester), inExclusiveRange(0, 1));
      await tester.pumpWidget(_app(_entry(0), disableAnimations: true));
      expect(_opacity(tester), 1);
      expect(_offset(tester), Offset.zero);

      // And one still waiting does not start late.
      await tester.pumpWidget(_app(const SizedBox()));
      await tester.pumpWidget(_app(_entry(4, text: 'Bus')));
      expect(_opacity(tester, 'Bus'), 0);
      await tester.pumpWidget(
        _app(_entry(4, text: 'Bus'), disableAnimations: true),
      );
      expect(_opacity(tester, 'Bus'), 1);
      await tester.pumpAndSettle();
    });

    testWidgets('glides straight up in a right-to-left layout too', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_entry(0), direction: TextDirection.rtl));
      expect(_offset(tester), const Offset(0, 12));
      await tester.pump(const Duration(milliseconds: 130));
      expect(_offset(tester).dx, 0);
      await tester.pumpAndSettle();
    });

    testWidgets('while invisible it keeps its place, takes taps and is read '
        'by screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      final taps = <String>[];
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _entry(0, text: 'Coffee'),
              _entry(8, text: 'Lunch', onTap: () => taps.add('lunch')),
            ],
          ),
        ),
      );
      expect(_opacity(tester, 'Lunch'), 0);
      expect(
        tester.getTopLeft(find.text('Lunch')).dy,
        tester.getBottomLeft(find.text('Coffee')).dy,
      );
      expect(tester.getSemantics(find.text('Lunch')).label, 'Lunch');
      // A touch counts where it is both laid out and drawn (12dp lower), as
      // with KMP's graphicsLayer, whose layout bounds are checked first.
      final drawn = tester.getRect(find.text('Lunch'));
      await tester.tapAt(Offset(drawn.center.dx, drawn.bottom - 12 - 2));
      expect(taps, ['lunch']);
      await tester.pumpAndSettle();
      handle.dispose();
    });

    testWidgets('a list of them comes in one after another', (tester) async {
      const entries = ['Coffee', 'Bus', 'Lunch'];
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              for (final (index, entry) in entries.indexed)
                _entry(index, text: entry),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 45));
      // Each starts with the first frame after its wait.
      await tester.pump(const Duration(milliseconds: 16));
      expect(_opacity(tester, 'Coffee'), greaterThan(_opacity(tester, 'Bus')));
      expect(_opacity(tester, 'Bus'), greaterThan(0));
      expect(_opacity(tester, 'Lunch'), 0);
      await tester.pumpAndSettle();
      for (final entry in entries) {
        expect(_opacity(tester, entry), 1);
      }
    });

    testWidgets('does not leave its wait running when removed', (tester) async {
      await tester.pumpWidget(_app(_entry(8)));
      await tester.pumpWidget(_app(const SizedBox()));
      // A pending timer would fail the test here.
    });
  });
}
