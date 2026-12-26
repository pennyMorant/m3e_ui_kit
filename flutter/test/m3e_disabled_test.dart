// The form components disabled, as the KMP kit's with `enabled = false`
// (M3EDisabledUiTest.kt): they take no input and play no haptic, assistive
// tech hears that they are disabled, and they are drawn in Compose's
// disabled colour, onSurface at 38% (ListTokens.ItemDisabled*,
// OutlinedTextFieldTokens.Disabled*).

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

/// The colours of every [Text] showing [text]: an amount field's hint is
/// built while it has text too.
Set<Color?> _textColors(WidgetTester tester, String text) => {
  for (final element in find.text(text).evaluate())
    (element.widget as Text).style?.color,
};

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

  group('M3ESettingRow with a null onTap, as the KMP row disabled', () {
    Widget row({VoidCallback? onTap}) => _app(
      M3ESettingRow(
        title: 'Currency',
        onTap: onTap,
        subtitle: 'Shown on every amount',
        icon: Icons.payments_rounded,
        trailingText: 'CNY',
      ),
    );

    testWidgets('takes no tap or focus, plays no haptic, and says it is '
        'disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(row());
      await tester.tap(find.text('Currency'));
      await tester.pump();
      expect(haptics, isEmpty);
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

    testWidgets('every part, the badge too, is in the disabled list item '
        'colour', (tester) async {
      await tester.pumpWidget(row());
      for (final text in ['Currency', 'Shown on every amount', 'CNY']) {
        expect(_textColor(tester, text), _disabled, reason: text);
      }
      expect(_iconColor(tester, Icons.chevron_right_rounded), _disabled);
      final badge = tester.widget<M3EIconBadge>(find.byType(M3EIconBadge));
      expect(badge.iconColor, _disabled);
    });

    testWidgets('enabled, it keeps its colours and says nothing of its '
        'state', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(row(onTap: () {}));
      expect(_textColor(tester, 'Currency'), _cs.onSurface);
      expect(_textColor(tester, 'Shown on every amount'), _cs.onSurfaceVariant);
      expect(_textColor(tester, 'CNY'), _cs.primary);
      expect(
        _iconColor(tester, Icons.chevron_right_rounded),
        _cs.onSurfaceVariant,
      );
      final node = tester.getSemantics(find.text('Currency'));
      expect(node.flagsCollection.isEnabled, Tristate.none);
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

    testWidgets('its icons, text and hint are in the disabled colour; the '
        'capsule stays', (tester) async {
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              M3ESearchBar(query: 'rent', onChanged: (_) {}, enabled: false),
              const SizedBox(height: 8),
              M3ESearchBar(
                query: '',
                onChanged: (_) {},
                hintText: 'Find',
                enabled: false,
              ),
            ],
          ),
        ),
      );
      for (final icon in find.byIcon(Icons.search_rounded).evaluate()) {
        expect((icon.widget as Icon).color, _disabled);
      }
      expect(_iconColor(tester, Icons.close_rounded), _disabled);
      final text = tester.widget<EditableText>(find.byType(EditableText).first);
      expect(text.style.color, _disabled);
      expect(_textColor(tester, 'Find'), _disabled);
      final capsule = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(M3ESearchBar).first,
              matching: find.byType(Material),
            )
            .first,
      );
      expect(capsule.color, _cs.insetSurfaceColor);
    });

    testWidgets('enabled by default, in its own colours', (tester) async {
      await tester.pumpWidget(
        _app(M3ESearchBar(query: 'rent', onChanged: (_) {})),
      );
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
      expect(_iconColor(tester, Icons.search_rounded), _cs.onSurfaceVariant);
      expect(_iconColor(tester, Icons.close_rounded), _cs.onSurfaceVariant);
      final text = tester.widget<EditableText>(find.byType(EditableText));
      expect(text.style.color, _cs.onSurface);
    });
  });

  group('M3EInputDecoration in a disabled TextField, as the KMP fields '
      'disabled', () {
    Future<void> pumpFields(WidgetTester tester, {required bool enabled}) =>
        tester.pumpWidget(
          _app(
            Builder(
              builder: (context) => Column(
                children: [
                  TextField(
                    enabled: enabled,
                    style: context.m3eTypography.body,
                    decoration: M3EInputDecoration.standard(
                      context,
                      labelText: 'Note',
                      hintText: 'What was it for?',
                      prefixIcon: Icons.edit_note_rounded,
                    ).copyWith(helperText: 'Shown in the list'),
                  ),
                  TextField(
                    enabled: enabled,
                    controller: TextEditingController(text: '12'),
                    style: context.m3eTypography.amountInput,
                    decoration: M3EInputDecoration.amount(
                      context,
                      labelText: 'Amount',
                      currencySymbol: '€',
                    ),
                  ),
                  TextField(
                    enabled: enabled,
                    decoration: M3EInputDecoration.amount(
                      context,
                      prefixIcon: Icons.payments_rounded,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

    testWidgets('the hint, helper text, currency symbol, icons and text are '
        'in the disabled colour', (tester) async {
      await pumpFields(tester, enabled: false);
      expect(_textColor(tester, 'What was it for?'), _disabled);
      expect(_textColors(tester, '0.00'), {_disabled});
      expect(_textColor(tester, 'Shown in the list'), _disabled);
      expect(_textColor(tester, '€'), _disabled);
      IconThemeData iconTheme(IconData icon) =>
          IconTheme.of(tester.element(find.byIcon(icon)));
      // The standard field's icon in Flutter's own disabled colour (alpha
      // 97/255), the amount's in the kit's.
      expect(
        iconTheme(Icons.edit_note_rounded).color,
        isSameColorAs(_disabled),
      );
      expect(iconTheme(Icons.payments_rounded).color, _disabled);
      // The kit's typography has no colour, so the text field colours its
      // text, as Compose's: disabled, onSurface at 38% (Flutter's own,
      // whose alpha is 97/255).
      final amount = tester.widget<EditableText>(
        find.byType(EditableText).at(1),
      );
      expect(amount.style.color, isSameColorAs(_disabled));
    });

    testWidgets('the container stays, with no border', (tester) async {
      await pumpFields(tester, enabled: false);
      final decorator = tester.widget<InputDecorator>(
        find.byType(InputDecorator).first,
      );
      expect(decorator.decoration.fillColor, _cs.insetSurfaceColor);
      expect(
        decorator.decoration.disabledBorder,
        OutlineInputBorder(
          borderRadius: M3ERadius.tileBorder,
          borderSide: BorderSide.none,
        ),
      );
    });

    testWidgets('enabled, the hint, helper text, symbol, icons and text keep '
        'their colours', (tester) async {
      await pumpFields(tester, enabled: true);
      expect(_textColor(tester, 'What was it for?'), _cs.onSurfaceVariant);
      expect(_textColors(tester, '0.00'), {_cs.onSurfaceVariant});
      expect(_textColor(tester, 'Shown in the list'), _cs.onSurfaceVariant);
      expect(_textColor(tester, '€'), _cs.primary);
      IconThemeData iconTheme(IconData icon) =>
          IconTheme.of(tester.element(find.byIcon(icon)));
      expect(iconTheme(Icons.edit_note_rounded).color, _cs.onSurfaceVariant);
      expect(iconTheme(Icons.payments_rounded).color, _cs.primary);
      final amount = tester.widget<EditableText>(
        find.byType(EditableText).at(1),
      );
      expect(amount.style.color, _cs.onSurface);
    });
  });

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

    testWidgets('its outline is a disabled chip\'s', (tester) async {
      await tester.pumpWidget(
        _app(
          const M3ESelectablePillChip<int>(
            item: 1,
            selected: false,
            label: 'Off',
            style: M3ESelectablePillStyle.filledSelectedOutlineRest,
            onSelected: null,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final shape = pillMaterial(tester, 'Off').shape! as StadiumBorder;
      expect(shape.side.color, _cs.onSurface.withValues(alpha: 0.12));
    });
  });

  group('M3EAddFab with a null onPressed, as the KMP FAB disabled', () {
    testWidgets('is Material\'s disabled FAB: onSurface at 12% with an '
        'onSurface 38% icon', (tester) async {
      for (final expanded in [false, true]) {
        await tester.pumpWidget(
          _app(M3EAddFab(onPressed: null, expanded: expanded)),
        );
        await tester.pumpAndSettle();
        final fab = tester.widget<Material>(
          find
              .descendant(
                of: find.byType(M3EAddFab),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(fab.color, _cs.onSurface.withValues(alpha: 0.12));
        expect(_iconColor(tester, Icons.add_rounded), _disabled);
        expect(find.byType(Opacity), findsNothing);
      }
    });
  });
}
