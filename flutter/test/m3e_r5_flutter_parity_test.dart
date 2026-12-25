import 'package:flutter/rendering.dart' show SemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

// Round 5: reduced motion without AnimatedSize, borders with value equality,
// the date picker's outlined input, localisable labels, the currency text's
// start alignment, the nav bar item's long press for screen readers,
// optional selected icons, and ripples in the item's own colour.

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;

Widget _app(
  Widget home, {
  bool disableAnimations = false,
  bool reduceMotion = false,
  TextDirection direction = TextDirection.ltr,
  Locale? locale,
  List<LocalizationsDelegate<dynamic>>? localizationsDelegates,
}) => MaterialApp(
  theme: _theme,
  locale: locale,
  supportedLocales: [locale ?? const Locale('en', 'US')],
  localizationsDelegates: localizationsDelegates,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      disableAnimations: disableAnimations,
      reduceMotion: reduceMotion,
    ),
    child: Directionality(textDirection: direction, child: child!),
  ),
  home: home,
);

const _destinations = [
  ExpressiveNavBarDestination(
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
    label: 'Home',
  ),
  ExpressiveNavBarDestination(
    icon: Icons.list_outlined,
    selectedIcon: Icons.list,
    label: 'List',
    tooltip: 'Everything in a list',
  ),
];

Widget _bar(
  int index, {
  bool disableAnimations = false,
  bool reduceMotion = false,
  ExpressiveNavBarStyle style = const ExpressiveNavBarStyle(),
}) => _app(
  Scaffold(
    body: Center(
      child: ExpressiveFloatingNavBar(
        currentIndex: index,
        destinations: _destinations,
        onDestinationSelected: (_) {},
        style: style,
      ),
    ),
  ),
  disableAnimations: disableAnimations,
  reduceMotion: reduceMotion,
);

void main() {
  group('reduced motion snaps to the end state, as KMP\'s tween(0)', () {
    for (final (name, disable, reduce) in [
      ('Remove animations', true, false),
      ('iOS Reduce Motion', false, true),
    ]) {
      testWidgets('nav bar: switching destinations ($name)', (tester) async {
        await tester.pumpWidget(
          _bar(0, disableAnimations: disable, reduceMotion: reduce),
        );
        await tester.pump();
        expect(find.text('Home'), findsOneWidget);

        await tester.pumpWidget(
          _bar(1, disableAnimations: disable, reduceMotion: reduce),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        // The new label is there at once, and the old one gone.
        expect(find.text('List'), findsOneWidget);
        expect(find.text('Home'), findsNothing);

        await tester.pumpWidget(
          _bar(0, disableAnimations: disable, reduceMotion: reduce),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('Home'), findsOneWidget);
      });
    }

    testWidgets('expandable pill tile: opening and closing', (tester) async {
      String? chosen;
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: ListView(
              children: [
                M3EExpandablePillTile<String>(
                  icon: Icons.category,
                  title: 'Category',
                  items: const ['Apples', 'Pears'],
                  selectedValue: 'Apples',
                  valueBuilder: (s) => s,
                  labelBuilder: (_, s) => s,
                  selectedBadgeLabel: 'Apples',
                  onChanged: (s) => chosen = s,
                ),
              ],
            ),
          ),
          disableAnimations: true,
        ),
      );
      // The options as a user meets them: on screen and touchable.
      final pears = find.text('Pears').hitTestable();
      expect(pears, findsNothing);

      await tester.tap(find.text('Category'));
      await tester.pump();
      expect(tester.takeException(), isNull);
      // Open at once.
      expect(pears, findsOneWidget);

      await tester.tap(pears);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(chosen, 'Pears');
      // Closed at once.
      expect(pears, findsNothing);
    });
  });

  group('the kit\'s borders compare by value', () {
    test('equal fields, equal borders; another field, another border', () {
      // Built at run time, so not canonicalised constants.
      var sides = 6;
      var radius = 18.0;
      expect(
        M3ESoftPolygonBorder(sides: sides),
        M3ESoftPolygonBorder(sides: sides + 0),
      );
      expect(
        M3ESoftPolygonBorder(sides: sides).hashCode,
        M3ESoftPolygonBorder(sides: sides + 0).hashCode,
      );
      expect(
        M3ESoftPolygonBorder(sides: sides),
        isNot(M3ESoftPolygonBorder(sides: ++sides)),
      );
      expect(
        M3ETicketNotchBorder(cornerRadius: radius),
        M3ETicketNotchBorder(cornerRadius: radius + 0),
      );
      expect(
        M3ETicketNotchBorder(cornerRadius: radius).hashCode,
        M3ETicketNotchBorder(cornerRadius: radius + 0).hashCode,
      );
      expect(
        M3ETicketNotchBorder(cornerRadius: radius),
        isNot(M3ETicketNotchBorder(cornerRadius: ++radius)),
      );
      // ignore: prefer_const_constructors
      final stamp = M3EScallopedStampPillBorder();
      // ignore: prefer_const_constructors
      final otherStamp = M3EScallopedStampPillBorder();
      expect(identical(stamp, otherStamp), isFalse);
      expect(stamp, otherStamp);
      expect(stamp.hashCode, otherStamp.hashCode);
      expect(stamp, isNot(const M3ESoftPolygonBorder()));
    });

    final borders = <String, ShapeBorder Function()>{
      'soft polygon': () => M3ESoftPolygonBorder(sides: 6 + 0),
      // ignore: prefer_const_constructors
      'scalloped stamp': () => M3EScallopedStampPillBorder(),
      'ticket notch': () => M3ETicketNotchBorder(cornerRadius: 18.0 + 0),
    };
    for (final MapEntry(key: name, value: border) in borders.entries) {
      testWidgets('a parent rebuild with an equal $name border does not pop '
          'the badge', (tester) async {
        late StateSetter rebuild;
        await tester.pumpWidget(
          _app(
            Material(
              child: StatefulBuilder(
                builder: (context, setState) {
                  rebuild = setState;
                  return Center(
                    child: M3EExpressiveBadge(
                      size: 48,
                      color: Colors.teal,
                      // A new instance on every build.
                      shape: border(),
                      child: const Icon(Icons.star),
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        Matrix4 transform() => tester
            .widget<Transform>(
              find
                  .descendant(
                    of: find.byType(M3EExpressiveBadge),
                    matching: find.byType(Transform),
                  )
                  .first,
            )
            .transform;
        expect(transform().isIdentity(), isTrue);

        rebuild(() {});
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(transform().isIdentity(), isTrue, reason: 'no pop replayed');
      });
    }
  });

  testWidgets('the date picker\'s text input is outlined, not filled, as '
      'Compose\'s DateInput (an OutlinedTextField)', (tester) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showDatePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
                initialDate: DateTime(2025, 1, 15),
                initialEntryMode: DatePickerEntryMode.input,
              ),
              child: const Text('Pick'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();

    final field = find.descendant(
      of: find.byType(InputDatePickerFormField),
      matching: find.byType(InputDecorator),
    );
    expect(field, findsOneWidget);
    final focused = Focus.of(tester.element(find.byType(EditableText)))
        .hasFocus;

    // OutlinedTextFieldTokens: primary 2dp focused, outline 1dp otherwise;
    // no container colour in either state.
    void expectOutline({required bool isFocused}) {
      expect(
        field,
        paints..path(
          style: PaintingStyle.stroke,
          color: isFocused ? _cs.primary : _cs.outline,
          strokeWidth: isFocused ? 2 : 1,
        ),
      );
      for (final fill in [
        _cs.surfaceContainerHighest,
        _cs.onSurface.withValues(alpha: 0.04),
      ]) {
        expect(field, isNot(paints..rrect(color: fill)));
        expect(field, isNot(paints..path(color: fill)));
      }
    }

    expectOutline(isFocused: focused);
    // And in the other focus state.
    if (focused) {
      FocusManager.instance.primaryFocus!.unfocus();
    } else {
      await tester.tap(find.byType(EditableText));
    }
    await tester.pumpAndSettle();
    expectOutline(isFocused: !focused);

    // The kit's other fields stay Compose's filled TextField.
    expect(_theme.inputDecorationTheme.filled, isTrue);
  });

  group('labels for assistive tech can be localised', () {
    Widget secondaryBar({String? backSemanticLabel}) => Scaffold(
      appBar: M3ESecondaryAppBar(
        title: 'Details',
        backSemanticLabel: backSemanticLabel,
        onBack: () {},
      ),
    );

    testWidgets('the back button is MaterialLocalizations\' back by default', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(secondaryBar()));
      expect(find.bySemanticsLabel('Back'), findsOneWidget);

      await tester.pumpWidget(
        _app(
          secondaryBar(),
          locale: const Locale('de'),
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Zurück'), findsOneWidget);
      expect(find.bySemanticsLabel('Back'), findsNothing);
      handle.dispose();
    });

    testWidgets('the back button takes backSemanticLabel', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(secondaryBar(backSemanticLabel: 'Up to the list')),
      );
      expect(find.bySemanticsLabel('Up to the list'), findsOneWidget);
      expect(find.bySemanticsLabel('Back'), findsNothing);
      handle.dispose();
    });

    Widget fabMenu(bool expanded, {String? open, String? close}) => Scaffold(
      body: Align(
        alignment: AlignmentDirectional.bottomEnd,
        child: open == null || close == null
            ? M3EFloatingFabMenu(
                expanded: expanded,
                onToggle: () {},
                actions: const [],
              )
            : M3EFloatingFabMenu(
                expanded: expanded,
                onToggle: () {},
                actions: const [],
                openSemanticLabel: open,
                closeSemanticLabel: close,
              ),
      ),
    );

    testWidgets('the FAB menu\'s button keeps its English defaults', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(fabMenu(false)));
      expect(find.bySemanticsLabel('Quick actions'), findsOneWidget);
      await tester.pumpWidget(_app(fabMenu(true)));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Close actions'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('the FAB menu\'s button takes open and close labels', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(fabMenu(false, open: 'Aktionen', close: 'Schließen')),
      );
      expect(find.bySemanticsLabel('Aktionen'), findsOneWidget);
      expect(find.bySemanticsLabel('Quick actions'), findsNothing);
      await tester.pumpWidget(
        _app(fabMenu(true, open: 'Aktionen', close: 'Schließen')),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Schließen'), findsOneWidget);
      expect(find.bySemanticsLabel('Close actions'), findsNothing);
      handle.dispose();
    });
  });

  group('M3ECurrencyText sits at the start side, as KMP\'s CenterStart', () {
    for (final reduced in [false, true]) {
      for (final direction in TextDirection.values) {
        testWidgets('${direction.name}${reduced ? ', reduced motion' : ''}', (
          tester,
        ) async {
          const box = Key('box');
          await tester.pumpWidget(
            _app(
              Scaffold(
                body: Center(
                  child: SizedBox(
                    key: box,
                    width: 300,
                    height: 60,
                    child: M3ECurrencyText(
                      formatted: '12.50',
                      style: const TextStyle(fontSize: 20),
                      color: _cs.onSurface,
                    ),
                  ),
                ),
              ),
              direction: direction,
              disableAnimations: reduced,
            ),
          );
          final outer = tester.getRect(find.byKey(box));
          final text = tester.getRect(find.byType(RichText).last);
          expect(text.width, lessThan(outer.width / 2));
          if (direction == TextDirection.ltr) {
            expect(text.left, closeTo(outer.left, 0.5));
          } else {
            expect(text.right, closeTo(outer.right, 0.5));
          }
        });
      }
    }
  });

  group('nav bar item: a screen reader\'s long press shows the tooltip, as '
      'the KMP item\'s onLongClick', () {
    late List<String> platformCalls;

    setUp(() {
      platformCalls = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method.startsWith('HapticFeedback')) {
              platformCalls.add(call.method);
            }
            return null;
          });
    });

    tearDown(() {
      M3EHaptics.enabled = true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    testWidgets('with the long-press haptic a touch plays', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_bar(0));
      await tester.pumpAndSettle();
      final node = tester.getSemantics(find.bySemanticsLabel('List'));
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.longPress),
        isTrue,
      );
      expect(find.text('Everything in a list'), findsNothing);

      tester.semantics.longPress(find.semantics.byLabel('List'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Everything in a list'), findsOneWidget);
      // Feedback.forLongPress on Android, as Tooltip plays on a long press.
      expect(platformCalls, ['HapticFeedback.vibrate']);

      // Again while it shows: nothing more.
      tester.semantics.longPress(find.semantics.byLabel('List'));
      await tester.pump();
      expect(platformCalls, ['HapticFeedback.vibrate']);
      handle.dispose();
    });

    testWidgets('without a haptic when the kit\'s or the bar\'s are off', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _bar(0, style: const ExpressiveNavBarStyle(enableHaptics: false)),
      );
      await tester.pumpAndSettle();
      tester.semantics.longPress(find.semantics.byLabel('Home'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      // The tooltip without one of its own says the label: twice now.
      expect(find.text('Home'), findsNWidgets(2));
      expect(platformCalls, isEmpty);

      M3EHaptics.enabled = false;
      await tester.pumpWidget(_bar(0));
      await tester.pumpAndSettle();
      tester.semantics.longPress(find.semantics.byLabel('List'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Everything in a list'), findsOneWidget);
      expect(platformCalls, isEmpty);
      handle.dispose();
    });

    testWidgets('not offered while the bar is dragged', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_bar(0));
      await tester.pumpAndSettle();
      bool offersLongPress() => tester
          .getSemantics(find.bySemanticsLabel('List'))
          .getSemanticsData()
          .hasAction(SemanticsAction.longPress);
      expect(offersLongPress(), isTrue);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Home')),
      );
      await gesture.moveBy(const Offset(24, 0));
      await tester.pump();
      expect(offersLongPress(), isFalse);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(offersLongPress(), isTrue);
      handle.dispose();
    });
  });

  group('icons as the KMP kit\'s', () {
    test('a destination\'s selected icon is its icon unless given', () {
      const plain = ExpressiveNavBarDestination(
        icon: Icons.home_outlined,
        label: 'Home',
      );
      expect(plain.selectedIcon, Icons.home_outlined);
      const both = ExpressiveNavBarDestination(
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
        label: 'Home',
      );
      expect(both.selectedIcon, Icons.home);
    });

    testWidgets('a bar of destinations without selected icons', (tester) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: Center(
              child: ExpressiveFloatingNavBar(
                currentIndex: 0,
                destinations: const [
                  ExpressiveNavBarDestination(icon: Icons.home, label: 'Home'),
                  ExpressiveNavBarDestination(icon: Icons.list, label: 'List'),
                ],
                onDestinationSelected: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.byIcon(Icons.list), findsOneWidget);
    });

    testWidgets('M3EIconBadge says its semanticLabel, as an image', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          const Scaffold(
            body: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  M3EIconBadge(Icons.star, semanticLabel: 'Favourite'),
                  M3EIconBadge(Icons.bolt),
                ],
              ),
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Favourite')),
        isSemantics(label: 'Favourite', isImage: true),
      );
      // Without one it says nothing, as KMP's null contentDescription.
      final bolt = tester.getSemantics(find.byIcon(Icons.bolt));
      expect(bolt.label, isNot(contains('Favourite')));
      expect(bolt.label, isEmpty);
      handle.dispose();
    });
  });

  testWidgets('segments ripple in their label\'s colour at 10%, as KMP\'s '
      'content colour', (tester) async {
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: Center(
            child: M3EPillSegmentedControl<int>(
              value: 1,
              items: const [
                M3EPillSegmentItem(value: 0, label: 'Day'),
                M3EPillSegmentItem(value: 1, label: 'Week'),
              ],
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    InkWell ink(String label) => tester.widget<InkWell>(
      find.ancestor(of: find.text(label), matching: find.byType(InkWell)),
    );
    // Selected: onPrimary; not: onSurfaceVariant (the segments' labels).
    expect(ink('Week').splashColor, _cs.onPrimary.withValues(alpha: 0.10));
    expect(
      ink('Day').splashColor,
      _cs.onSurfaceVariant.withValues(alpha: 0.10),
    );
    for (final label in ['Day', 'Week']) {
      expect(ink(label).highlightColor, Colors.transparent);
    }
  });
}
