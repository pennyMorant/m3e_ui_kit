import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'support/springs.dart';

// The kit's own selection controls and state cards against the KMP kit's
// (kmp/m3e-uikit/.../components/M3EControlsAndStates.kt,
// M3EPillSegmentedControl.kt, M3ESegmentedCardList.kt).

final _theme = M3ETheme.light();
final _cs = _theme.colorScheme;

/// One theme per platform: a theme's platform is the one it was built on,
/// and a new theme instance on each pump would animate the theme.
final _themes = <TargetPlatform, ThemeData>{};

Widget _app(Widget child, {bool reduceMotion = false, ThemeData? theme}) =>
    MaterialApp(
      theme:
          theme ?? _themes.putIfAbsent(defaultTargetPlatform, M3ETheme.light),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: reduceMotion),
          child: Scaffold(body: child),
        ),
      ),
    );

/// The Material nearest above [finder]: a pill's, a segment's or an item's.
Material _materialOf(WidgetTester tester, Finder finder) =>
    tester.widget<Material>(
      find.ancestor(of: finder, matching: find.byType(Material)).first,
    );

Rect _materialRectOf(WidgetTester tester, Finder finder) => tester.getRect(
  find.ancestor(of: finder, matching: find.byType(Material)).first,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const pluginChannel = MethodChannel('m3e_ui_kit/haptics');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> haptics;

  setUp(() {
    haptics = [];
    var now = Duration.zero;
    // Each haptic a second after the last, so the throttle drops none.
    M3EHaptics.clock = () => now += const Duration(seconds: 1);
    M3EHaptics.resetThrottle();
    messenger.setMockMethodCallHandler(pluginChannel, (call) async {
      haptics.add('${call.method} ${call.arguments}');
      return true;
    });
  });

  tearDown(() {
    M3EHaptics.resetClock();
    M3EHaptics.resetThrottle();
    messenger.setMockMethodCallHandler(pluginChannel, null);
  });

  group('M3ESelectablePillGroup, as the KMP M3ESelectablePillGroup', () {
    Widget pills(
      String selected, {
      ValueChanged<String>? onSelected,
      bool reduceMotion = false,
    }) => _app(
      M3ESelectablePillGroup<String>(
        items: const ['a', 'b', 'c'],
        selectedValue: selected,
        valueBuilder: (item) => item,
        labelBuilder: (_, item) => 'Pill $item',
        onSelected: onSelected ?? (_) {},
      ),
      reduceMotion: reduceMotion,
    );

    Color labelColor(WidgetTester tester, String label) =>
        tester.widget<Text>(find.text(label)).style!.color!;

    testWidgets('secondaryContainer when selected, insetSurface otherwise', (
      tester,
    ) async {
      await tester.pumpWidget(pills('b'));
      expect(
        _materialOf(tester, find.text('Pill b')).color,
        _cs.secondaryContainer,
      );
      expect(labelColor(tester, 'Pill b'), _cs.onSecondaryContainer);
      expect(
        _materialOf(tester, find.text('Pill a')).color,
        _cs.insetSurfaceColor,
      );
      expect(labelColor(tester, 'Pill a'), _cs.onSurfaceVariant);
    });

    testWidgets('full pills in chipLabel, padded 14 by 8, 8dp apart', (
      tester,
    ) async {
      await tester.pumpWidget(pills('b'));
      final chipLabel = tester
          .element(find.text('Pill a'))
          .m3eTypography
          .chipLabel;
      for (final label in ['Pill a', 'Pill b']) {
        expect(
          _materialOf(tester, find.text(label)).shape,
          isA<StadiumBorder>(),
        );
        final style = tester.widget<Text>(find.text(label)).style!;
        expect(style.fontSize, chipLabel.fontSize);
        expect(style.fontWeight, chipLabel.fontWeight);
        expect(style.height, chipLabel.height);
        final pill = _materialRectOf(tester, find.text(label));
        final text = tester.getRect(find.text(label));
        expect(text.left - pill.left, 14);
        expect(pill.right - text.right, 14);
        expect(text.top - pill.top, 8);
        expect(pill.bottom - text.bottom, 8);
      }
      final a = _materialRectOf(tester, find.text('Pill a'));
      final b = _materialRectOf(tester, find.text('Pill b'));
      expect(b.left - a.right, 8);
    });

    testWidgets('runs are 8dp apart, the row as wide as its parent', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          Center(
            child: SizedBox(
              width: 120,
              child: Center(
                child: M3ESelectablePillGroup<String>(
                  items: const ['one', 'two'],
                  selectedValue: 'one',
                  valueBuilder: (item) => item,
                  labelBuilder: (_, item) => 'Pill $item',
                  onSelected: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      final one = _materialRectOf(tester, find.text('Pill one'));
      final two = _materialRectOf(tester, find.text('Pill two'));
      // Each pill keeps a 48dp touch target, so the drawn pills are its
      // margins further apart.
      expect(
        two.top - one.bottom,
        8 + (48 - one.height),
        reason: 'one pill to a run',
      );
      // FlowRow(Modifier.fillMaxWidth()): pills start at the parent's start
      // even when the parent would center a narrower row.
      final row = tester.getRect(find.byType(M3ESelectablePillGroup<String>));
      expect(row.width, 120);
      expect(one.left, row.left);
    });

    testWidgets('colors animate on the default effects spring, in Oklab', (
      tester,
    ) async {
      await tester.pumpWidget(pills('a'));
      await tester.pumpWidget(pills('b'));
      const elapsed = Duration(milliseconds: 80);
      await tester.pump(elapsed);
      final t = springProgress(expressive.defaultEffects, elapsed);
      expect(t, inExclusiveRange(0.2, 0.95));
      expect(
        _materialOf(tester, find.text('Pill a')).color,
        M3EColorTween.lerpOklab(
          _cs.secondaryContainer,
          _cs.insetSurfaceColor,
          t,
        ),
      );
      expect(
        labelColor(tester, 'Pill b'),
        M3EColorTween.lerpOklab(
          _cs.onSurfaceVariant,
          _cs.onSecondaryContainer,
          t,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _materialOf(tester, find.text('Pill a')).color,
        _cs.insetSurfaceColor,
      );
      expect(labelColor(tester, 'Pill b'), _cs.onSecondaryContainer);
    });

    testWidgets('colors change at once under reduced motion', (tester) async {
      await tester.pumpWidget(pills('a', reduceMotion: true));
      await tester.pumpWidget(pills('b', reduceMotion: true));
      expect(
        _materialOf(tester, find.text('Pill b')).color,
        _cs.secondaryContainer,
      );
      expect(labelColor(tester, 'Pill a'), _cs.onSurfaceVariant);
    });

    testWidgets('re-tapping the selected pill does nothing', (tester) async {
      final selections = <String>[];
      await tester.pumpWidget(pills('b', onSelected: selections.add));
      await tester.tap(find.text('Pill b'));
      await tester.pump();
      expect(selections, isEmpty);
      expect(haptics, isEmpty);

      await tester.tap(find.text('Pill c'));
      await tester.pump();
      expect(selections, ['c']);
      expect(haptics, ['perform selection']);
    });

    testWidgets('neither scales on press nor pops when selected', (
      tester,
    ) async {
      await tester.pumpWidget(pills('a'));
      final rest = _materialRectOf(tester, find.text('Pill b'));
      final press = await tester.startGesture(
        tester.getCenter(find.text('Pill b')),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(_materialRectOf(tester, find.text('Pill b')), rest);
      await press.up();

      await tester.pumpWidget(pills('b'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        expect(_materialRectOf(tester, find.text('Pill b')), rest);
        expect(
          _materialOf(tester, find.text('Pill b')).shape,
          isA<StadiumBorder>(),
        );
      }
    });

    testWidgets('is a radio button that says whether it is checked', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(pills('b'));
      expect(
        tester.getSemantics(find.text('Pill b')),
        isSemantics(
          label: 'Pill b',
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.text('Pill a')),
        isSemantics(
          label: 'Pill a',
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: false,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('M3EExpandablePillTile still closes on its current option', (
      tester,
    ) async {
      final changes = <String>[];
      await tester.pumpWidget(
        _app(
          M3EExpandablePillTile<String>(
            icon: Icons.language,
            title: 'Language',
            items: const ['en', 'fr'],
            selectedValue: 'en',
            valueBuilder: (item) => item,
            labelBuilder: (_, item) => 'Pill $item',
            selectedBadgeLabel: 'EN',
            onChanged: changes.add,
          ),
        ),
      );
      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      expect(find.text('Pill en'), findsOneWidget);
      haptics.clear();

      await tester.tap(find.text('Pill en'));
      await tester.pumpAndSettle();
      // Closed: the options are no longer built.
      expect(find.text('Pill en'), findsNothing);
      expect(changes, isEmpty);
      expect(haptics, isEmpty);
    });
  });

  group('M3EPillSegmentedControl, as the KMP kit', () {
    Widget control({
      int value = 1,
      ValueChanged<int>? onChanged,
      bool equalWidth = true,
      bool scrollable = false,
    }) => _app(
      Align(
        alignment: Alignment.topLeft,
        child: M3EPillSegmentedControl<int>(
          value: value,
          equalWidth: equalWidth,
          scrollable: scrollable,
          items: const [
            M3EPillSegmentItem(value: 0, label: 'Day'),
            M3EPillSegmentItem(value: 1, label: 'Week'),
            M3EPillSegmentItem(value: 2, label: 'Month'),
          ],
          onChanged: onChanged ?? (_) {},
        ),
      ),
    );

    testWidgets('re-tapping the selected segment calls nothing', (
      tester,
    ) async {
      final changes = <int>[];
      await tester.pumpWidget(control(onChanged: changes.add));
      await tester.tap(find.text('Week'));
      await tester.pump();
      expect(changes, isEmpty);
      expect(haptics, isEmpty);

      await tester.tap(find.text('Month'));
      await tester.pump();
      expect(changes, [2]);
      expect(haptics, ['perform selection']);
    });

    testWidgets('segments have 12dp of horizontal padding', (tester) async {
      await tester.pumpWidget(control(equalWidth: false));
      for (final label in ['Day', 'Week', 'Month']) {
        final segment = _materialRectOf(tester, find.text(label));
        final text = tester.getRect(find.text(label));
        expect(text.left - segment.left, 12, reason: label);
        expect(segment.right - text.right, 12, reason: label);
      }
    });

    List<ScrollPhysics> physicsChain(WidgetTester tester) {
      final chain = <ScrollPhysics>[];
      ScrollPhysics? physics = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .physics;
      while (physics != null) {
        chain.add(physics);
        physics = physics.parent;
      }
      return chain;
    }

    testWidgets('scrolls with Android physics on Android: no forced bounce', (
      tester,
    ) async {
      await tester.pumpWidget(control(scrollable: true));
      final chain = physicsChain(tester);
      expect(chain.whereType<ClampingScrollPhysics>(), isNotEmpty);
      expect(chain.whereType<BouncingScrollPhysics>(), isEmpty);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('scrolls with iOS physics on iOS', (tester) async {
      await tester.pumpWidget(control(scrollable: true));
      expect(
        physicsChain(tester).whereType<BouncingScrollPhysics>(),
        isNotEmpty,
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });

  group('M3ESegmentedCardList, as the KMP kit', () {
    testWidgets('28dp outer corners, square inner ones, 3dp gaps', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          // The items' color is the kit's tintedCardColor, not the card
          // theme's, as in the KMP kit.
          theme: _theme.copyWith(
            cardTheme: const CardThemeData(color: Color(0xFFFF00FF)),
          ),
          const M3ESegmentedCardList(
            children: [Text('One'), SizedBox.shrink(), Text('Two'), Text('3')],
          ),
        ),
      );
      final list = tester.getRect(find.byType(M3ESegmentedCardList));
      final clip = find.descendant(
        of: find.byType(M3ESegmentedCardList),
        matching: find.byType(ClipRRect),
      );
      expect(
        tester.widget<ClipRRect>(clip).borderRadius,
        BorderRadius.circular(28),
      );
      expect(tester.getRect(clip), list);

      final rects = <Rect>[];
      for (final label in ['One', 'Two', '3']) {
        final item = _materialOf(tester, find.text(label));
        expect(item.color, _cs.tintedCardColor, reason: label);
        expect(item.borderRadius, isNull, reason: label);
        expect(item.shape, isNull, reason: label);
        expect(item.type, MaterialType.canvas, reason: label);
        final rect = _materialRectOf(tester, find.text(label));
        expect(rect.width, list.width, reason: '$label fills the width');
        rects.add(rect);
      }
      expect(rects[0].top, list.top);
      expect(rects[1].top - rects[0].bottom, 3);
      expect(rects[2].top - rects[1].bottom, 3);
      expect(rects[2].bottom, list.bottom);
    });
  });

  group('state cards, as the KMP kit', () {
    /// Checks the card both kits share: the card, a 52dp circle of [circle]
    /// with a 24dp [icon] of [iconColor], then the texts and the button
    /// 24, 14, 6 and 16dp apart.
    void expectStateCard(
      WidgetTester tester, {
      required IconData icon,
      required Color circle,
      required Color iconColor,
      required String title,
      required String body,
      required String button,
    }) {
      final typography = tester.element(find.text(title)).m3eTypography;
      final card = find
          .ancestor(of: find.byIcon(icon), matching: find.byType(Material))
          .first;
      final cardMaterial = tester.widget<Material>(card);
      expect(cardMaterial.color, _cs.tintedCardColor);
      expect(
        cardMaterial.shape,
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      );
      final cardRect = tester.getRect(card);

      final badge = find
          .ancestor(of: find.byIcon(icon), matching: find.byType(Container))
          .first;
      final decoration =
          tester.widget<Container>(badge).decoration! as BoxDecoration;
      expect(decoration.shape, BoxShape.circle);
      expect(decoration.color, circle);
      final badgeRect = tester.getRect(badge);
      expect(badgeRect.size, const Size(52, 52));
      final iconWidget = tester.widget<Icon>(find.byIcon(icon));
      expect(iconWidget.size, 24);
      expect(iconWidget.color, iconColor);

      final titleStyle = tester.widget<Text>(find.text(title)).style!;
      expect(titleStyle.fontSize, typography.cardTitle.fontSize);
      expect(titleStyle.fontWeight, typography.cardTitle.fontWeight);
      expect(titleStyle.color, _cs.onSurface);
      final bodyStyle = tester.widget<Text>(find.text(body)).style!;
      expect(bodyStyle.fontSize, typography.body.fontSize);
      expect(bodyStyle.fontWeight, typography.body.fontWeight);
      expect(bodyStyle.color, _cs.onSurfaceVariant);

      final buttonFinder = find.ancestor(
        of: find.text(button),
        matching: find.byType(FilledButton),
      );
      final style = tester.widget<FilledButton>(buttonFinder).style!;
      expect(style.shape?.resolve({}), M3ERoundedCornerShape.full);
      expect(style.textStyle?.resolve({}), typography.actionLabel);
      // FilledTonalButton's colors, as Compose's.
      expect(
        _materialOf(tester, find.text(button)).color,
        _cs.secondaryContainer,
      );

      final titleRect = tester.getRect(find.text(title));
      final bodyRect = tester.getRect(find.text(body));
      final buttonRect = tester.getRect(buttonFinder);
      expect(badgeRect.top - cardRect.top, 24);
      expect(titleRect.top - badgeRect.bottom, 14);
      expect(bodyRect.top - titleRect.bottom, 6);
      expect(buttonRect.top - bodyRect.bottom, 16);
      expect(cardRect.bottom - buttonRect.bottom, 24);
      expect(badgeRect.center.dx, cardRect.center.dx);
    }

    testWidgets('M3EEmptyStateCard: circle, gaps, colors, a light haptic', (
      tester,
    ) async {
      var actions = 0;
      await tester.pumpWidget(
        _app(
          ListView(
            children: [
              M3EEmptyStateCard(
                title: 'No records',
                subtitle: 'Add one to start.',
                actionLabel: 'Add',
                onAction: () => actions++,
              ),
            ],
          ),
        ),
      );
      expectStateCard(
        tester,
        icon: Icons.inbox_rounded,
        circle: _cs.secondaryContainer,
        iconColor: _cs.onSecondaryContainer,
        title: 'No records',
        body: 'Add one to start.',
        button: 'Add',
      );
      expect(find.byType(M3EScallopedBadge), findsNothing);
      await tester.tap(find.text('Add'));
      await tester.pump();
      expect(actions, 1);
      expect(haptics, ['perform light']);
    });

    testWidgets('M3EErrorStateCard is the KMP M3EErrorStateCard', (
      tester,
    ) async {
      var retries = 0;
      await tester.pumpWidget(
        _app(
          M3EErrorStateCard(
            title: 'Sync interrupted',
            message: 'Could not load.',
            retryLabel: 'Retry',
            onRetry: () => retries++,
          ),
        ),
      );
      expectStateCard(
        tester,
        icon: Icons.error_outline_rounded,
        circle: _cs.errorContainer,
        iconColor: _cs.onErrorContainer,
        title: 'Sync interrupted',
        body: 'Could not load.',
        button: 'Retry',
      );
      expect(find.byType(M3EScallopedBadge), findsNothing);
      expect(find.byIcon(Icons.refresh_rounded), findsNothing);
      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(retries, 1);
      expect(haptics, ['perform light']);
    });
  });
}
