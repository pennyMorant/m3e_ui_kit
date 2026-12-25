// M3EAppLoadingScreen, as the KMP kit's M3EAppLoadingScreen
// (M3ELoadingPrimitives.kt): the icon in a pulsing 68dp primaryContainer
// square over Material's loading indicator, still under reduced motion,
// and still with an empty space for the indicator in a hidden tab.
//
// Material's loading indicator turns for ever, so these tests pump fixed
// durations instead of settling.

import 'package:flutter/rendering.dart' show SemanticsRole;
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;

Widget _app(
  Widget child, {
  bool disableAnimations = false,
  bool reduceMotion = false,
}) => MaterialApp(
  theme: _theme,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      disableAnimations: disableAnimations,
      reduceMotion: reduceMotion,
    ),
    child: child!,
  ),
  home: child,
);

/// The square: the 68dp box with the icon.
Finder get _badge => find.ancestor(
  of: find.byIcon(Icons.shield_rounded),
  matching: find.byWidgetPredicate(
    (w) => w is Container && w.decoration is BoxDecoration,
  ),
);

/// The screen's own widgets of [type] above the square, not the route's.
Finder _aboveBadge(Type type) => find.ancestor(
  of: _badge,
  matching: find.descendant(
    of: find.byType(M3EAppLoadingScreen),
    matching: find.byType(type),
  ),
);

/// The square's opacity now: a [FadeTransition]'s or an [Opacity]'s.
double _badgeOpacity(WidgetTester tester) {
  final fade = _aboveBadge(FadeTransition);
  if (fade.evaluate().isNotEmpty) {
    return tester.widget<FadeTransition>(fade).opacity.value;
  }
  return tester.widget<Opacity>(_aboveBadge(Opacity)).opacity;
}

void main() {
  testWidgets('fills its space with surface; the square, 68dp '
      'primaryContainer with 24dp corners and a 32dp onPrimaryContainer icon, '
      '16dp above a 48dp primary loading indicator, in the middle', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const M3EAppLoadingScreen()));
    await tester.pump(const Duration(milliseconds: 100));
    final screen = tester.getRect(find.byType(M3EAppLoadingScreen));
    expect(screen, const Rect.fromLTWH(0, 0, 800, 600));
    final surface = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(M3EAppLoadingScreen),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(surface.color, _cs.surface);

    final square = tester.getRect(_badge);
    final indicator = tester.getRect(find.byType(LoadingIndicator));
    expect(square.size, const Size(68, 68));
    expect(indicator.size, const Size(48, 48));
    expect(indicator.top - square.bottom, 16);
    expect(square.center.dx, 400);
    expect(indicator.center.dx, 400);
    // The column is centred: as much space above it as below.
    expect(square.top, 600 - indicator.bottom);

    final decoration =
        tester.widget<Container>(_badge).decoration! as BoxDecoration;
    expect(decoration.color, _cs.primaryContainer);
    expect(
      decoration.borderRadius,
      const BorderRadius.all(Radius.circular(24)),
    );
    final icon = tester.widget<Icon>(find.byIcon(Icons.shield_rounded));
    expect(icon.size, 32);
    expect(icon.color, _cs.onPrimaryContainer);
    expect(
      tester.widget<LoadingIndicator>(find.byType(LoadingIndicator)).color,
      _cs.primary,
    );
  });

  testWidgets('shows the app\'s own icon', (tester) async {
    await tester.pumpWidget(
      _app(const M3EAppLoadingScreen(icon: Icons.wallet_rounded)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byIcon(Icons.wallet_rounded), findsOneWidget);
    expect(find.byIcon(Icons.shield_rounded), findsNothing);
  });

  testWidgets('the square pulses from 55% to 100% and back, 1.2s each way, '
      'on FastOutSlowIn', (tester) async {
    await tester.pumpWidget(_app(const M3EAppLoadingScreen()));
    expect(_badgeOpacity(tester), closeTo(0.55, 1e-9));
    await tester.pump(const Duration(milliseconds: 600));
    final half = Curves.fastOutSlowIn.transform(0.5);
    expect(_badgeOpacity(tester), closeTo(0.55 + 0.45 * half, 1e-3));
    await tester.pump(const Duration(milliseconds: 600));
    expect(_badgeOpacity(tester), closeTo(1.0, 1e-3));
    await tester.pump(const Duration(milliseconds: 1200));
    expect(_badgeOpacity(tester), closeTo(0.55, 1e-3));
  });

  for (final (name, disable, reduce) in [
    ('Remove animations', true, false),
    ('iOS Reduce Motion', false, true),
  ]) {
    testWidgets('the square holds still at 85% under reduced motion ($name); '
        'the loading indicator stays, as Material\'s', (tester) async {
      await tester.pumpWidget(
        _app(
          const M3EAppLoadingScreen(),
          disableAnimations: disable,
          reduceMotion: reduce,
        ),
      );
      expect(_badgeOpacity(tester), 0.85);
      await tester.pump(const Duration(milliseconds: 700));
      expect(_badgeOpacity(tester), 0.85);
      expect(find.byType(LoadingIndicator), findsOneWidget);
    });
  }

  testWidgets('in a tab that is not showing, the square holds still and a '
      '48dp space takes the indicator\'s place; showing again, it pulses '
      'from 55%', (tester) async {
    Widget screen({required bool active}) =>
        _app(TickerMode(enabled: active, child: const M3EAppLoadingScreen()));
    await tester.pumpWidget(screen(active: false));
    expect(_badgeOpacity(tester), 0.85);
    expect(find.byType(LoadingIndicator), findsNothing);
    final square = tester.getRect(_badge);
    // The space where the indicator would be keeps the square in place.
    expect(square.top, (600 - 68 - 16 - 48) / 2);
    expect(tester.hasRunningAnimations, isFalse);

    await tester.pumpWidget(screen(active: true));
    expect(_badgeOpacity(tester), closeTo(0.55, 1e-9));
    expect(find.byType(LoadingIndicator), findsOneWidget);
    expect(tester.getRect(_badge), square);
    await tester.pump(const Duration(milliseconds: 600));
    expect(_badgeOpacity(tester), greaterThan(0.55));
  });

  testWidgets('in M3ESpringSlideTabStack, a hidden tab\'s screen holds '
      'still', (tester) async {
    Widget stack(int index) => _app(
      Scaffold(
        body: M3ESpringSlideTabStack(
          currentIndex: index,
          children: const [M3EAppLoadingScreen(), Text('Other')],
        ),
      ),
    );
    await tester.pumpWidget(stack(0));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(stack(1));
    await tester.pump(const Duration(seconds: 1));
    final hidden = find.byType(M3EAppLoadingScreen, skipOffstage: false);
    expect(hidden, findsOneWidget);
    expect(
      find.descendant(
        of: hidden,
        matching: find.byType(LoadingIndicator, skipOffstage: false),
      ),
      findsNothing,
    );
  });

  testWidgets('says nothing but the indicator\'s spinner role: the icon is '
      'decorative', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(const M3EAppLoadingScreen()));
    await tester.pump(const Duration(milliseconds: 100));
    final spinner = tester.getSemantics(find.byType(LoadingIndicator));
    expect(spinner.getSemanticsData().role, SemanticsRole.loadingSpinner);
    expect(spinner.label, isEmpty);
    handle.dispose();
  });
}
