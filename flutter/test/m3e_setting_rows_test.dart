// M3ESettingRow and M3EToggleRow, as the KMP kit's (M3EFormControls.kt) and
// its tests (M3EAccessibilityUiTest.aToggleRowIsOneSwitchWithItsTitle): one
// tap target each, a selection haptic, the switch role and state on the
// whole toggle row, and the KMP rows' geometry and colours.

import 'dart:ui' show SemanticsFlag;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;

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

    testWidgets('texts: listTitle onSurface, supporting onSurfaceVariant, '
        'the trailing text supportingLabel primary', (tester) async {
      await tester.pumpWidget(
        row(subtitle: 'For new entries', trailingText: 'USD'),
      );
      final typography = tester.element(find.text('Currency')).m3eTypography;
      expect(
        tester.widget<Text>(find.text('Currency')).style,
        typography.listTitle.copyWith(color: _cs.onSurface),
      );
      expect(
        tester.widget<Text>(find.text('For new entries')).style,
        typography.supporting.copyWith(color: _cs.onSurfaceVariant),
      );
      expect(
        tester.widget<Text>(find.text('USD')).style,
        typography.supportingLabel.copyWith(color: _cs.primary),
      );
    });

    testWidgets('a blank subtitle or trailing text shows nothing', (
      tester,
    ) async {
      await tester.pumpWidget(row(subtitle: '  ', trailingText: ''));
      expect(find.byType(Text), findsOneWidget);
      expect(tester.getSize(find.byType(M3ESettingRow)).height, 48);
    });

    testWidgets('start to end: the badge, 14dp, the texts; the trailing '
        'text 6dp before a 20dp onSurfaceVariant chevron 16dp from the end, '
        'mirrored right to left', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          row(
            icon: Icons.payments_rounded,
            trailingText: 'USD',
            direction: direction,
          ),
        );
        final ltr = direction == TextDirection.ltr;
        final badge = tester.getRect(find.byType(M3EIconBadge));
        final title = tester.getRect(find.text('Currency'));
        final value = tester.getRect(find.text('USD'));
        final chevron = tester.getRect(
          find.byIcon(Icons.chevron_right_rounded),
        );
        expect(badge.size, const Size(38, 38));
        expect(chevron.size, const Size(20, 20));
        if (ltr) {
          expect(badge.left, 16);
          expect(title.left - badge.right, 14);
          expect(chevron.left - value.right, 6);
          expect(800 - chevron.right, 16);
        } else {
          expect(800 - badge.right, 16);
          expect(badge.left - title.right, 14);
          expect(value.left - chevron.right, 6);
          expect(chevron.left, 16);
        }
        // Compose's AutoMirrored arrow points to the end side.
        expect(Icons.chevron_right_rounded.matchTextDirection, isTrue);
        final chevronIcon = tester.widget<Icon>(
          find.byIcon(Icons.chevron_right_rounded),
        );
        expect(chevronIcon.color, _cs.onSurfaceVariant);
      }
    });

    testWidgets('no chevron when showChevron is false', (tester) async {
      await tester.pumpWidget(row(showChevron: false));
      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
    });

    testWidgets('the badge is primary by default, or iconColor', (
      tester,
    ) async {
      await tester.pumpWidget(row(icon: Icons.payments_rounded));
      M3EIconBadge badge() => tester.widget(find.byType(M3EIconBadge));
      expect(badge().iconColor, _cs.primary);
      await tester.pumpWidget(
        row(icon: Icons.payments_rounded, iconColor: _cs.tertiary),
      );
      expect(badge().iconColor, _cs.tertiary);
    });

    testWidgets('its ripple is onSurface at 10%, as Compose\'s clickable in '
        'a card', (tester) async {
      await tester.pumpWidget(row());
      final ink = tester.widget<InkWell>(find.byType(InkWell));
      expect(ink.splashColor, _cs.onSurface.withValues(alpha: 0.10));
      expect(ink.highlightColor, Colors.transparent);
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

    testWidgets('a selection haptic, through the plugin', (tester) async {
      await tester.pumpWidget(_toggleApp());
      await tester.tap(find.text('Haptics'));
      await tester.pumpAndSettle();
      expect(haptics, ['perform selection']);
    });

    testWidgets('Material\'s Switch, 52 by 48dp, 12dp after the texts and '
        '16dp from the end; the row padded 16 by 12, 72dp high', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          _app(
            M3EToggleRow(
              title: 'Haptics',
              subtitle: 'On taps',
              icon: Icons.vibration_rounded,
              value: true,
              onChanged: (_) {},
            ),
            direction: direction,
          ),
        );
        final row = tester.getRect(find.byType(M3EToggleRow));
        final toggle = tester.getRect(find.byType(Switch));
        final badge = tester.getRect(find.byType(M3EIconBadge));
        final title = tester.getRect(find.text('Haptics'));
        final subtitle = tester.getRect(find.text('On taps'));
        expect(row.size, const Size(800, 72));
        expect(toggle.size, const Size(52, 48));
        expect(toggle.center.dy, row.center.dy);
        expect(subtitle.top - title.bottom, 2);
        if (direction == TextDirection.ltr) {
          expect(badge.left, 16);
          expect(title.left - badge.right, 14);
          expect(row.right - toggle.right, 16);
          expect(toggle.left - title.right, greaterThanOrEqualTo(12));
        } else {
          expect(row.right - badge.right, 16);
          expect(badge.left - title.right, 14);
          expect(toggle.left - row.left, 16);
          expect(title.left - toggle.right, greaterThanOrEqualTo(12));
        }
      }
    });

    testWidgets('the switch keeps its enabled colours and shows a 14dp check '
        'while on, none while off', (tester) async {
      Widget toggle(bool value) =>
          _app(M3EToggleRow(title: 'Haptics', value: value, onChanged: (_) {}));
      await tester.pumpWidget(toggle(true));
      final on = tester.widget<Switch>(find.byType(Switch));
      expect(on.onChanged, isNotNull, reason: 'not drawn disabled');
      expect(on.value, isTrue);
      final check = on.thumbIcon!.resolve({WidgetState.selected});
      expect(check?.icon, Icons.check_rounded);
      expect(check?.size, 14);
      expect(on.thumbIcon!.resolve(<WidgetState>{}), isNull);

      await tester.pumpWidget(toggle(false));
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    });

    testWidgets('texts as the setting row\'s; the badge primary by default', (
      tester,
    ) async {
      await tester.pumpWidget(
        _toggleApp(subtitle: 'On taps', icon: Icons.vibration_rounded),
      );
      final typography = tester.element(find.text('Haptics')).m3eTypography;
      expect(
        tester.widget<Text>(find.text('Haptics')).style,
        typography.listTitle.copyWith(color: _cs.onSurface),
      );
      expect(
        tester.widget<Text>(find.text('On taps')).style,
        typography.supporting.copyWith(color: _cs.onSurfaceVariant),
      );
      expect(
        tester.widget<M3EIconBadge>(find.byType(M3EIconBadge)).iconColor,
        _cs.primary,
      );
      final ink = tester.widget<InkWell>(find.byType(InkWell));
      expect(ink.splashColor, _cs.onSurface.withValues(alpha: 0.10));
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
