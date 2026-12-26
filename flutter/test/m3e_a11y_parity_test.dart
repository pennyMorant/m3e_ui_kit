// Round 4 accessibility: what the kit's components say to assistive tech,
// their touch targets and the contrast of the faint colours they draw, as
// the KMP kit (Flutter follows KMP Android) and Compose's own components do.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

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

/// The kit's theme from each golden seed, light and dark, with the default
/// (expressive) variant.
final List<(String, ThemeData)> _goldenThemes = [
  for (final seed in _goldenSeeds)
    for (final brightness in Brightness.values)
      (
        '${seed.toARGB32().toRadixString(16)} ${brightness.name}',
        M3ETheme.build(
          seedColor: seed,
          useDynamicColor: false,
          brightness: brightness,
        ),
      ),
];

final ThemeData _theme = M3ETheme.build(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;

/// WCAG 2 contrast ratio between two opaque colours.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// [color] as drawn over the opaque [background].
Color _over(Color color, Color background) =>
    Color.alphaBlend(color, background);

Widget _app(
  Widget child, {
  ThemeData? theme,
  MediaQueryData Function(MediaQueryData)? media,
}) => MaterialApp(
  theme: theme ?? _theme,
  // Each pump shows its own theme at once, not animated from the last.
  themeAnimationDuration: Duration.zero,
  home: Builder(
    builder: (context) => MediaQuery(
      data: (media ?? (m) => m)(MediaQuery.of(context)),
      child: Scaffold(body: child),
    ),
  ),
);

TextStyle _paragraphStyle(WidgetTester tester, Finder text) =>
    tester.renderObject<RenderParagraph>(text).text.style!;

/// The drawn rect of the nearest [Material] above [finder].
Rect _materialRect(WidgetTester tester, Finder finder) => tester.getRect(
  find.ancestor(of: finder, matching: find.byType(Material)).first,
);

void main() {
  group('confirm button while loading', () {
    Future<void> pump(
      WidgetTester tester, {
      String? loadingLabel,
      bool reduceMotion = false,
    }) => tester.pumpWidget(
      _app(
        Center(
          child: SizedBox(
            width: 300,
            child: M3EConfirmButton(
              label: 'Save',
              state: M3EConfirmButtonState.loading,
              loadingLabel: loadingLabel,
              onPressed: () {},
            ),
          ),
        ),
        media: (m) => m.copyWith(disableAnimations: reduceMotion),
      ),
    );

    for (final reduceMotion in [false, true]) {
      testWidgets('keeps the action\'s name and says it is in progress and '
          'disabled, as the KMP button, and nothing else (reduced motion: '
          '$reduceMotion)', (tester) async {
        final handle = tester.ensureSemantics();
        await pump(tester, reduceMotion: reduceMotion);
        final node = tester.getSemantics(find.byType(FilledButton));
        expect(
          node,
          isSemantics(
            label: 'Save',
            value: 'In progress',
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
        // The spinner's loading-spinner role (or its 72% progress bar under
        // reduced motion) does not stand in for the button.
        expect(node.getSemanticsData().role, SemanticsRole.none);
        handle.dispose();
      });
    }

    testWidgets('with a loadingLabel, that is its name', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, loadingLabel: 'Saving');
      expect(
        tester.getSemantics(find.byType(FilledButton)),
        isSemantics(
          label: 'Saving',
          value: 'In progress',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });
  });

  group('confirm dialog at 200% text with a long message', () {
    final message = List.filled(40, 'This cannot be undone.').join(' ');

    Future<Future<bool>> open(WidgetTester tester) async {
      // A 411 x 891dp phone, a Pixel's.
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);
      late Future<bool> result;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => result = showM3EConfirmDialog(
                context,
                title: 'Delete account?',
                message: message,
                cancelLabel: 'Cancel',
                confirmLabel: 'Delete account',
                isDestructive: true,
                icon: Icons.delete_outline,
              ),
              child: const Text('open'),
            ),
          ),
          media: (m) => m.copyWith(textScaler: const TextScaler.linear(2)),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return result;
    }

    Finder button(String label) => find.widgetWithText(FilledButton, label);

    testWidgets('fits the screen: the message scrolls; title and buttons stay '
        'on screen, the pills grow to fit their labels', (tester) async {
      await open(tester);
      expect(tester.takeException(), isNull);

      const screen = Rect.fromLTWH(0, 0, 1080 / 2.625, 2340 / 2.625);
      final card = tester.getRect(find.byType(Dialog));
      expect(card.top, greaterThanOrEqualTo(screen.top));
      expect(card.bottom, lessThanOrEqualTo(screen.bottom));
      final title = tester.getRect(find.text('Delete account?'));
      expect(screen.contains(title.topLeft), isTrue);
      expect(screen.contains(title.bottomRight), isTrue);

      final scroll = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.byType(Scrollable),
        ),
      );
      expect(scroll.position.maxScrollExtent, greaterThan(0));

      for (final label in ['Cancel', 'Delete account']) {
        final pill = _materialRect(tester, find.text(label));
        final text = tester.getRect(find.text(label));
        expect(pill.height, greaterThanOrEqualTo(46));
        expect(pill.top, lessThanOrEqualTo(text.top), reason: label);
        expect(pill.bottom, greaterThanOrEqualTo(text.bottom), reason: label);
        expect(card.contains(pill.bottomRight - const Offset(1, 1)), isTrue);
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(label),
        );
        expect(paragraph.didExceedMaxLines, isFalse);
      }
      // At 200%, "Delete account" wraps: the confirm pill is taller than 46.
      expect(
        _materialRect(tester, find.text('Delete account')).height,
        greaterThan(46),
      );
    });

    for (final (label, expected) in [
      ('Cancel', false),
      ('Delete account', true),
    ]) {
      testWidgets('"$label" can be tapped and closes it with $expected', (
        tester,
      ) async {
        final result = await open(tester);
        await tester.tap(button(label));
        await tester.pumpAndSettle();
        // Closed by the tap (a tap that missed would leave it open).
        expect(find.byType(Dialog), findsNothing);
        expect(await result, expected);
      });
    }
  });

  group('selectable pills: a radio group', () {
    Widget pills(
      String selected, {
      ThemeData? theme,
      Widget Function(Widget)? wrap,
    }) {
      final group = M3ESelectablePillGroup<String>(
        items: const ['a', 'b', 'c'],
        selectedValue: selected,
        valueBuilder: (item) => item,
        labelBuilder: (_, item) => 'Pill $item',
        onSelected: (_) {},
      );
      return _app((wrap ?? (w) => w)(group), theme: theme);
    }

    testWidgets('each pill is a radio button, checked when selected, in a '
        'radio group (Android)', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(pills('b'));
      for (final (label, checked) in [('Pill a', false), ('Pill b', true)]) {
        final node = tester.getSemantics(find.text(label));
        expect(
          node,
          isSemantics(
            label: label,
            isInMutuallyExclusiveGroup: true,
            hasCheckedState: true,
            isChecked: checked,
            hasSelectedState: false,
            isButton: false,
            hasTapAction: true,
            hasEnabledState: true,
            isEnabled: true,
          ),
        );
        expect(node.parent!.getSemanticsData().role, SemanticsRole.radioGroup);
      }
      handle.dispose();
    });

    testWidgets('on iOS, also selected, with Radio\'s "not selected" hint', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(pills('b'));
      for (final (label, checked) in [('Pill a', false), ('Pill b', true)]) {
        expect(
          tester.getSemantics(find.text(label)),
          isSemantics(
            label: label,
            hint: checked ? '' : 'Not selected',
            isInMutuallyExclusiveGroup: true,
            hasCheckedState: true,
            isChecked: checked,
            hasSelectedState: true,
            isSelected: checked,
          ),
        );
      }
      handle.dispose();
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('press ripple: the label\'s colour at 10%', (tester) async {
      InkWell ink(String label) => tester.widget<InkWell>(
        find.ancestor(of: find.text(label), matching: find.byType(InkWell)),
      );
      // The KMP pill's content colour is its label's, selected or not.
      await tester.pumpWidget(pills('b'));
      await tester.pumpAndSettle();
      expect(
        ink('Pill a').splashColor,
        _cs.onSurfaceVariant.withValues(alpha: 0.10),
      );
      expect(
        ink('Pill b').splashColor,
        _cs.onSecondaryContainer.withValues(alpha: 0.10),
      );
      expect(ink('Pill a').highlightColor, Colors.transparent);

      // The surrounding content colour plays no part.
      const content = Color(0xFF123456);
      await tester.pumpWidget(
        pills(
          'b',
          wrap: (group) => DefaultTextStyle(
            style: const TextStyle(color: content),
            child: group,
          ),
        ),
      );
      expect(
        ink('Pill a').splashColor,
        _cs.onSurfaceVariant.withValues(alpha: 0.10),
      );
    });

    testWidgets('48dp touch targets around the drawn pills', (tester) async {
      final handle = tester.ensureSemantics();
      final selections = <String>[];
      await tester.pumpWidget(
        _app(
          M3ESelectablePillGroup<String>(
            items: const ['a', 'b'],
            selectedValue: 'a',
            valueBuilder: (item) => item,
            labelBuilder: (_, item) => 'Pill $item',
            onSelected: selections.add,
          ),
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

      final drawn = _materialRect(tester, find.text('Pill b'));
      expect(drawn.height, lessThan(48));
      final target = tester.getSemantics(find.text('Pill b')).rect;
      expect(target.height, 48);
      expect(target.width, drawn.width);

      // Just above the drawn pill, inside its touch target.
      await tester.tapAt(drawn.topCenter - const Offset(0, 3));
      expect(selections, ['b']);
      handle.dispose();
    });

    testWidgets('none under MaterialTapTargetSize.shrinkWrap', (tester) async {
      await tester.pumpWidget(
        pills(
          'a',
          theme: _theme.copyWith(
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          wrap: (group) => SizedBox(width: 100, child: group),
        ),
      );
      final a = _materialRect(tester, find.text('Pill a'));
      final b = _materialRect(tester, find.text('Pill b'));
      expect(b.top - a.bottom, 8, reason: 'one pill to a run');
    });
  });

  group('floating nav bar', () {
    const destinations = [
      M3ENavDestination(
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_filled,
        label: 'Home',
      ),
      M3ENavDestination(
        icon: Icons.explore_outlined,
        selectedIcon: Icons.explore,
        label: 'Explore',
        tooltip: 'Browse',
      ),
    ];

    testWidgets('items are tabs with their selected state, in a tab bar; '
        'each keeps its label and tooltip', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          Align(
            alignment: Alignment.bottomCenter,
            child: M3EShellNavBar(
              currentIndex: 0,
              destinations: destinations,
              onDestinationSelected: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final home = tester.getSemantics(find.bySemanticsLabel('Home'));
      expect(
        home,
        isSemantics(
          label: 'Home',
          role: SemanticsRole.tab,
          hasSelectedState: true,
          isSelected: true,
          isButton: false,
          hasTapAction: true,
        ),
      );
      final explore = tester.getSemantics(find.bySemanticsLabel('Explore'));
      expect(
        explore,
        isSemantics(
          label: 'Explore',
          tooltip: 'Browse',
          role: SemanticsRole.tab,
          hasSelectedState: true,
          isSelected: false,
          isButton: false,
          hasTapAction: true,
        ),
      );
      final bar = home.parent!;
      expect(bar.getSemanticsData().role, SemanticsRole.tabBar);
      expect(identical(explore.parent, bar), isTrue);
      expect(bar.childrenCount, 2);

      // The long-press tooltip is still there.
      await tester.longPress(find.byIcon(Icons.explore_outlined));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Browse'), findsOneWidget);
      handle.dispose();
    });
  });

  group('add FAB', () {
    testWidgets('is a button named by its tooltip', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          Center(
            child: M3EAddFab(onPressed: () {}, tooltip: 'Add'),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(M3EAddFab)),
        isSemantics(
          tooltip: 'Add',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );

      await tester.pumpWidget(
        _app(const Center(child: M3EAddFab(onPressed: null, tooltip: 'Add'))),
      );
      expect(
        tester.getSemantics(find.byType(M3EAddFab)),
        isSemantics(
          tooltip: 'Add',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('press ripple: its content colour at 10%', (tester) async {
      await tester.pumpWidget(_app(Center(child: M3EAddFab(onPressed: () {}))));
      final ink = tester.widget<InkWell>(
        find.descendant(
          of: find.byType(M3EAddFab),
          matching: find.byType(InkWell),
        ),
      );
      expect(ink.splashColor, _cs.onPrimaryContainer.withValues(alpha: 0.10));
    });
  });

  testWidgets('M3EExpandablePillTile says whether it is expanded', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        M3EExpandablePillTile<String>(
          icon: Icons.language,
          title: 'Language',
          items: const ['en', 'fr'],
          selectedValue: 'en',
          valueBuilder: (item) => item,
          labelBuilder: (_, item) => item,
          selectedBadgeLabel: 'English',
          onChanged: (_) {},
        ),
      ),
    );
    SemanticsNode header() => tester.getSemantics(find.text('Language'));
    expect(
      header(),
      isSemantics(
        hasExpandedState: true,
        isExpanded: false,
        hasTapAction: true,
      ),
    );

    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    expect(
      header(),
      isSemantics(hasExpandedState: true, isExpanded: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('M3EShortNavigationBar: iOS Reduce Motion moves the indicator '
      'at once too', (tester) async {
    var index = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme,
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(reduceMotion: true),
            child: Scaffold(
              bottomNavigationBar: StatefulBuilder(
                builder: (context, setState) => M3EShortNavigationBar(
                  children: [
                    for (final (i, label) in ['Home', 'Explore'].indexed)
                      M3EShortNavigationBarItem(
                        selected: i == index,
                        onTap: () => setState(() => index = i),
                        icon: const Icon(Icons.circle),
                        label: Text(label),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Explore'));
    await tester.pump();
    // The new item's indicator is whole on the first frame: 56x32, opaque.
    expect(
      tester.renderObject(find.byType(M3EShortNavigationBarItem).at(1)),
      paints..something((method, arguments) {
        if (method != #drawPath) return false;
        final bounds = (arguments[0] as Path).getBounds();
        final paint = arguments[1] as Paint;
        return (bounds.width - 56).abs() < 0.01 &&
            (bounds.height - 32).abs() < 0.01 &&
            paint.color.a == 1;
      }),
    );
  });

  group('segmented control', () {
    Widget control({ThemeData? theme, ValueChanged<int>? onChanged}) => _app(
      Center(
        child: M3EPillSegmentedControl<int>(
          value: 0,
          items: const [
            M3EPillSegmentItem(value: 0, label: 'Day'),
            M3EPillSegmentItem(value: 1, label: 'Week'),
          ],
          onChanged: onChanged ?? (_) {},
        ),
      ),
      theme: theme,
    );

    testWidgets('40dp segments in 48dp touch targets', (tester) async {
      final handle = tester.ensureSemantics();
      final changes = <int>[];
      await tester.pumpWidget(control(onChanged: changes.add));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

      expect(
        tester.getSize(find.byType(M3EPillSegmentedControl<int>)).height,
        48,
      );
      final week = _materialRect(tester, find.text('Week'));
      expect(week.height, 40);
      final target = tester.getSemantics(find.text('Week')).rect;
      expect(target.height, 48);
      expect(target.width, week.width);
      final tabBar = tester.getRect(find.byType(M3EPillSegmentedControl<int>));
      expect(week.top - tabBar.top, 4);

      // Just below the drawn segment, inside its touch target.
      await tester.tapAt(week.bottomCenter + const Offset(0, 3));
      expect(changes, [1]);
      handle.dispose();
    });

    testWidgets('none under MaterialTapTargetSize.shrinkWrap', (tester) async {
      await tester.pumpWidget(
        control(
          theme: _theme.copyWith(
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(M3EPillSegmentedControl<int>)).height,
        40,
      );
    });
  });

  testWidgets('the secondary bar\'s back button keeps a 48dp touch target', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final backs = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme,
        home: Scaffold(
          appBar: M3ESecondaryAppBar(
            title: 'Detail',
            onBack: () => backs.add('back'),
          ),
        ),
      ),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    final target = tester.getSemantics(find.bySemanticsLabel('Back')).rect;
    expect(target.size, const Size(48, 48));
    final circle = _materialRect(tester, find.byIcon(Icons.arrow_back_rounded));
    expect(circle, const Rect.fromLTWH(16, 12, 40, 40));

    // Just outside the drawn circle, inside the touch target.
    await tester.tapAt(circle.centerLeft - const Offset(3, 0));
    expect(backs, ['back']);
    handle.dispose();
  });

  group('contrast across the golden seeds, light and dark', () {
    testWidgets('input hints: Compose\'s onSurfaceVariant on the field', (
      tester,
    ) async {
      for (final (name, theme) in _goldenThemes) {
        late InputDecoration standard, amount;
        await tester.pumpWidget(
          _app(
            Builder(
              builder: (context) {
                standard = M3EInputDecoration.standard(context, hintText: 'x');
                amount = M3EInputDecoration.amount(context);
                return const SizedBox();
              },
            ),
            theme: theme,
          ),
        );
        final field = standard.fillColor!;
        // The hints of an enabled field (a disabled one's need no contrast).
        Color hint(InputDecoration decoration) => WidgetStateProperty.resolveAs(
          decoration.hintStyle!,
          const <WidgetState>{},
        ).color!;
        // body (14sp) is small text: 4.5:1; amountInput (36sp) large: 3:1.
        expect(
          _contrast(_over(hint(standard), field), field),
          greaterThanOrEqualTo(4.5),
          reason: name,
        );
        expect(
          _contrast(_over(hint(amount), amount.fillColor!), field),
          greaterThanOrEqualTo(3),
          reason: name,
        );
      }
    });

    testWidgets('currency cents: the lowest alpha that passes on the card '
        '(4.5:1) and the hero card (3:1)', (tester) async {
      Future<Color> centsColor(Color color, ThemeData theme) async {
        await tester.pumpWidget(
          _app(
            M3ECurrencyText(
              formatted: r'$4,820.50',
              style: const TextStyle(fontSize: 24),
              color: color,
            ),
            theme: theme,
            media: (m) => m.copyWith(disableAnimations: true),
          ),
        );
        final paragraph = tester.renderObject<RenderParagraph>(
          find.byType(RichText),
        );
        TextSpan? cents;
        paragraph.text.visitChildren((span) {
          if (span is TextSpan && span.text == '.50') cents = span;
          return cents == null;
        });
        return cents!.style!.color!;
      }

      late final double alpha;
      var first = true;
      var lowerFails = false;
      for (final (name, theme) in _goldenThemes) {
        final cs = theme.colorScheme;
        final card = await centsColor(cs.onSurface, theme);
        final hero = await centsColor(cs.onHeroSurface, theme);
        if (first) alpha = card.a;
        first = false;
        expect(card.a, alpha, reason: 'one alpha for every use');
        expect(hero.a, alpha);
        final onCard = _contrast(
          _over(card, cs.tintedCardColor),
          cs.tintedCardColor,
        );
        final onHero = _contrast(_over(hero, cs.heroSurface), cs.heroSurface);
        expect(onCard, greaterThanOrEqualTo(4.5), reason: name);
        expect(onHero, greaterThanOrEqualTo(3), reason: name);
        // Still dimmer than the whole number.
        expect(alpha, lessThan(1));
        // 0.01 lower would fail somewhere, so it is the lowest that passes.
        final lower = cs.onSurface.withValues(alpha: alpha - 0.01);
        final lowerHero = cs.onHeroSurface.withValues(alpha: alpha - 0.01);
        lowerFails |=
            _contrast(_over(lower, cs.tintedCardColor), cs.tintedCardColor) <
                4.5 ||
            _contrast(_over(lowerHero, cs.heroSurface), cs.heroSurface) < 3;
      }
      expect(lowerFails, isTrue);
    });

    testWidgets('M3EInlineErrorCard\'s Retry: the error card\'s tonal pill, '
        'at least 4.5:1', (tester) async {
      for (final (name, theme) in _goldenThemes) {
        await tester.pumpWidget(
          _app(
            M3EInlineErrorCard(
              message: 'Could not load',
              retryLabel: 'Retry',
              onRetry: () {},
            ),
            theme: theme,
          ),
        );
        // A button's Material animates its text style from the last theme.
        await tester.pumpAndSettle();
        final cs = theme.colorScheme;
        final pill = tester.widget<Material>(
          find
              .ancestor(of: find.text('Retry'), matching: find.byType(Material))
              .first,
        );
        expect(pill.color, cs.secondaryContainer, reason: name);
        expect(pill.shape, M3ERoundedCornerShape.full);
        final label = _paragraphStyle(tester, find.text('Retry')).color!;
        expect(label, cs.onSecondaryContainer);
        expect(
          _contrast(_over(label, pill.color!), pill.color!),
          greaterThanOrEqualTo(4.5),
          reason: name,
        );
      }
    });
  });
}
