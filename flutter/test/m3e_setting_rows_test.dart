// M3ESettingRow and M3EToggleRow, as the KMP kit's (M3EFormControls.kt): one
// tap target each, a selection haptic, and the switch role and state on the
// whole toggle row.

import 'dart:ui' show SemanticsFlag;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
Widget _app(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    MaterialApp(
      theme: _theme,
      home: Directionality(
        textDirection: direction,
        child: Scaffold(body: Column(children: [child])),
      ),
    );

/// A toggle row whose app keeps its state, counting the changes.
Widget _toggleApp({
  bool initial = true,
  String? subtitle,
  IconData? icon,
  List<bool>? changes,
}) {
  var value = initial;
  return _app(
    StatefulBuilder(
      builder: (context, setState) => M3EToggleRow(
        title: 'Haptics',
        subtitle: subtitle,
        icon: icon,
        value: value,
        onChanged: (next) {
          changes?.add(next);
          setState(() => value = next);
        },
      ),
    ),
  );
}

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

  group('M3ESettingRow, as the KMP M3ESettingRow', () {
    Widget row({
      VoidCallback? onTap,
      String? subtitle,
      IconData? icon,
      Color? iconColor,
      String? trailingText,
      bool showChevron = true,
      TextDirection direction = TextDirection.ltr,
    }) => _app(
      M3ESettingRow(
        title: 'Currency',
        onTap: onTap ?? () {},
        subtitle: subtitle,
        icon: icon,
        iconColor: iconColor,
        trailingText: trailingText,
        showChevron: showChevron,
      ),
      direction: direction,
    );

    testWidgets('a tap anywhere on it plays a selection haptic, then calls '
        'onTap', (tester) async {
      final order = <String>[];
      messenger.setMockMethodCallHandler(pluginChannel, (call) async {
        order.add('haptic');
        return true;
      });
      await tester.pumpWidget(row(onTap: () => order.add('tap')));
      final rect = tester.getRect(find.byType(M3ESettingRow));
      // Its padding is part of the target, as Compose's clickable before
      // padding.
      await tester.tapAt(rect.topLeft + const Offset(4, 4));
      await tester.pump();
      expect(order, ['haptic', 'tap']);
    });

    testWidgets('is as wide as it may be, padded 16 by 14: 48dp with a '
        'title, 66dp with a subtitle', (tester) async {
      await tester.pumpWidget(row());
      expect(tester.getSize(find.byType(M3ESettingRow)), const Size(800, 48));
      final title = tester.getRect(find.text('Currency'));
      expect(title.left, 16);
      expect(title.top, 14);

      await tester.pumpWidget(row(subtitle: 'For new entries'));
      expect(tester.getSize(find.byType(M3ESettingRow)).height, 66);
      final subtitle = tester.getRect(find.text('For new entries'));
      expect(subtitle.top - tester.getRect(find.text('Currency')).bottom, 2);
    });

    testWidgets('one node that says its texts and can be tapped, not a '
        'button, as Compose\'s clickable without a role', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        row(
          icon: Icons.payments_rounded,
          subtitle: 'For new entries',
          trailingText: 'USD',
        ),
      );
      expect(
        tester.getSemantics(find.text('Currency')),
        isSemantics(
          label: 'Currency\nFor new entries\nUSD',
          hasTapAction: true,
          isButton: false,
          isFocusable: true,
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });

  group('M3EToggleRow, as the KMP M3EToggleRow', () {
    testWidgets('is one switch with its title, toggled by a tap', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_toggleApp());
      expect(
        tester.getSemantics(find.text('Haptics')),
        isSemantics(
          label: 'Haptics',
          hasToggledState: true,
          isToggled: true,
          hasTapAction: true,
          isFocusable: true,
        ),
      );
      // One toggleable node: the Switch says nothing of its own.
      final toggleables = find.semantics.byFlag(SemanticsFlag.hasToggledState);
      expect(toggleables, findsOne);

      await tester.tap(find.text('Haptics'));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Haptics')),
        isSemantics(label: 'Haptics', hasToggledState: true, isToggled: false),
      );
      handle.dispose();
    });

    testWidgets('a tap anywhere on it, the switch too, plays a selection '
        'haptic, then gives the new state', (tester) async {
      final changes = <bool>[];
      final order = <String>[];
      messenger.setMockMethodCallHandler(pluginChannel, (call) async {
        order.add('haptic');
        return true;
      });
      await tester.pumpWidget(_toggleApp(changes: changes));
      // On the switch: the row takes the tap, as the switch takes none.
      await tester.tapAt(tester.getCenter(find.byType(Switch)));
      await tester.pumpAndSettle();
      expect(changes, [false]);
      await tester.tapAt(
        tester.getRect(find.byType(M3EToggleRow)).topLeft + const Offset(4, 4),
      );
      await tester.pumpAndSettle();
      expect(changes, [false, true]);
      expect(order, ['haptic', 'haptic']);
    });

    testWidgets('its subtitle joins the name; it meets the tap target and '
        'label guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_toggleApp(subtitle: 'On taps'));
      expect(
        tester.getSemantics(find.text('Haptics')),
        isSemantics(label: 'Haptics\nOn taps', hasToggledState: true),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('in a segmented card list, each row fills its item', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          M3ESegmentedCardList(
            children: [
              M3ESettingRow(title: 'Currency', onTap: () {}),
              M3EToggleRow(title: 'Haptics', value: true, onChanged: (_) {}),
            ],
          ),
        ),
      );
      expect(tester.getSize(find.byType(M3ESettingRow)).width, 800);
      expect(tester.getSize(find.byType(M3EToggleRow)).width, 800);
      expect(tester.takeException(), isNull);
    });
  });
}
