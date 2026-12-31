import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

// The kit's own selection controls and state cards against the KMP kit's
// (kmp/m3e-uikit/.../components/M3EControlsAndStates.kt,
// M3EPillSegmentedControl.kt, M3ESegmentedCardList.kt).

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
  });

  group('state cards, as the KMP kit', () {});
}
