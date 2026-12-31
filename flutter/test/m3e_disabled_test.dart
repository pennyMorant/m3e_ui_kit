// The form components disabled, as the KMP kit's (M3EDisabledUiTest.kt): they
// take no input and play no haptic, and assistive tech hears that they are
// disabled.

import 'dart:ui' show SemanticsFlag, Tristate;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;
Color get _disabled => _cs.onSurface.withValues(alpha: 0.38);

Widget _app(Widget child) => MaterialApp(
  theme: _theme,
  home: Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [child]),
    ),
  ),
);

Color? _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

Color? _iconColor(WidgetTester tester, IconData icon) =>
    tester.widget<Icon>(find.byIcon(icon)).color;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const pluginChannel = MethodChannel('m3e_ui_kit/haptics');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> haptics;

  setUp(() {
    haptics = [];
    var now = Duration.zero;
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

  group('M3ESettingRow, disabled as the KMP row', () {
    Widget row({VoidCallback? onTap, bool enabled = false}) => _app(
      M3ESettingRow(
        title: 'Currency',
        onTap: onTap,
        enabled: enabled,
        subtitle: 'Shown on every amount',
        icon: Icons.payments_rounded,
        trailingText: 'CNY',
      ),
    );

    testWidgets('takes no tap or focus, plays no haptic, and says it is '
        'disabled', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await tester.pumpWidget(row(onTap: () => taps++));
      await tester.tap(find.text('Currency'));
      await tester.pump();
      expect(taps, 0);
      expect(haptics, isEmpty);
      expect(_textColor(tester, 'Currency'), _disabled);
      expect(
        tester.getSemantics(find.text('Currency')),
        isSemantics(
          label: 'Currency\nShown on every amount\nCNY',
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
          isFocusable: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('without an onTap it only shows something, not disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(row(enabled: true));
      expect(_textColor(tester, 'Currency'), isNot(_disabled));
      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
      expect(
        tester.getSemantics(find.text('Currency')),
        isSemantics(
          label: 'Currency\nShown on every amount\nCNY',
          hasEnabledState: false,
          hasTapAction: false,
          isFocusable: false,
        ),
      );
      handle.dispose();
    });
  });

  group('M3EToggleRow with a null onChanged, as the KMP row disabled', () {
    testWidgets('says its state and that it is disabled, takes no tap and '
        'plays no haptic; its texts, badge and switch are drawn disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          const M3EToggleRow(
            title: 'Sync',
            subtitle: 'Keep records on every device',
            icon: Icons.sync_rounded,
            value: true,
            onChanged: null,
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Sync')),
        isSemantics(
          label: 'Sync\nKeep records on every device',
          hasToggledState: true,
          isToggled: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
          isFocusable: false,
        ),
      );
      // Still one toggleable node: the Switch says nothing of its own.
      expect(find.semantics.byFlag(SemanticsFlag.hasToggledState), findsOne);
      await tester.tap(find.text('Sync'));
      await tester.pump();
      expect(haptics, isEmpty);
      expect(_textColor(tester, 'Sync'), _disabled);
      expect(_textColor(tester, 'Keep records on every device'), _disabled);
      final badge = tester.widget<M3EIconBadge>(find.byType(M3EIconBadge));
      expect(badge.iconColor, _disabled);
      // Material's disabled switch, as Compose's Switch(enabled = false).
      expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNull);
      handle.dispose();
    });
  });

  group('M3ESearchBar with enabled false, as the KMP bar disabled', () {
    testWidgets('the field and the clear button are disabled and say so; '
        'the clear button takes no tap', (tester) async {
      final handle = tester.ensureSemantics();
      final asked = <String>[];
      await tester.pumpWidget(
        _app(
          M3ESearchBar(
            query: 'rent',
            onChanged: asked.add,
            hintText: 'Find',
            clearSemanticLabel: 'Clear',
            enabled: false,
          ),
        ),
      );
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
      final field = find.semantics.byLabel('Find');
      expect(field, findsOne);
      expect(
        field.evaluate().single.flagsCollection.isEnabled,
        Tristate.isFalse,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Clear')),
        isSemantics(
          label: 'Clear',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(asked, isEmpty);
      expect(haptics, isEmpty);
      handle.dispose();
    });
  });

  group(
    'M3EInputDecoration in a disabled TextField, as the KMP fields '
    'disabled',
    () {},
  );

  group('M3ESelectablePillChip with a null onSelected, as the KMP pill '
      'disabled', () {
    Material pillMaterial(WidgetTester tester, String label) =>
        tester.widget<Material>(
          find
              .ancestor(of: find.text(label), matching: find.byType(Material))
              .first,
        );

    testWidgets('keeps its fill, as Compose\'s SegmentedButton, with its '
        'label in the disabled colour', (tester) async {
      await tester.pumpWidget(
        _app(
          const Row(
            children: [
              M3ESelectablePillChip<int>(
                item: 1,
                selected: true,
                label: 'On',
                icon: Icons.check_rounded,
                onSelected: null,
              ),
              M3ESelectablePillChip<int>(
                item: 2,
                selected: false,
                label: 'Off',
                onSelected: null,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(pillMaterial(tester, 'On').color, _cs.secondaryContainer);
      expect(pillMaterial(tester, 'Off').color, _cs.insetSurfaceColor);
      expect(_textColor(tester, 'On'), _disabled);
      expect(_textColor(tester, 'Off'), _disabled);
      expect(_iconColor(tester, Icons.check_rounded), _disabled);
      // Drawn whole, not faded.
      expect(find.byType(Opacity), findsNothing);
    });
  });
}
