// M3EButtonGroup, as Compose's ButtonGroup: taps, toggles, the overflow menu,
// the connected group, semantics, and items that change while pressed.

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;

/// Material's English strings in any locale, so the kit's own labels are
/// what a Chinese app shows.
class _AnyLocaleMaterial extends LocalizationsDelegate<MaterialLocalizations> {
  const _AnyLocaleMaterial();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(const DefaultMaterialLocalizations());

  @override
  bool shouldReload(_AnyLocaleMaterial old) => false;
}

class _AnyLocaleCupertino
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _AnyLocaleCupertino();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      SynchronousFuture(const DefaultCupertinoLocalizations());

  @override
  bool shouldReload(_AnyLocaleCupertino old) => false;
}

Widget _app(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  bool reduceMotion = false,
  ThemeData? theme,
  Locale? locale,
}) {
  return MaterialApp(
    theme: theme ?? _theme,
    locale: locale,
    supportedLocales: [locale ?? const Locale('en', 'US')],
    localizationsDelegates: locale == null
        ? null
        : const [_AnyLocaleMaterial(), _AnyLocaleCupertino()],
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: Directionality(
          textDirection: direction,
          child: Scaffold(body: Center(child: child)),
        ),
      ),
    ),
  );
}

List<M3EButtonGroupItem> _clickables(
  List<String> labels, {
  void Function(String label)? onPressed,
}) => [
  for (final label in labels)
    M3EButtonGroupItem.clickable(
      onPressed: () => onPressed?.call(label),
      label: label,
    ),
];

Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(FilledButton));

Rect _rect(WidgetTester tester, String label) =>
    tester.getRect(_button(label).first);

/// The connected button group of Compose's
/// SingleSelectConnectedButtonGroupSample, with this kit's names.
class _Connected extends StatefulWidget {
  const _Connected({this.onSelected});

  final ValueChanged<int>? onSelected;

  @override
  State<_Connected> createState() => _ConnectedState();
}

class _ConnectedState extends State<_Connected> {
  static const _options = ['Day', 'Week', 'Month'];
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: M3EButtonGroupDefaults.connectedSpaceBetween,
      children: [
        for (var i = 0; i < _options.length; i++)
          Expanded(
            child: M3EToggleButton(
              value: _selected == i,
              onChanged: (_) {
                setState(() => _selected = i);
                widget.onSelected?.call(i);
              },
              shapes: i == 0
                  ? M3EButtonGroupDefaults.connectedLeadingButtonShapes()
                  : i == _options.length - 1
                  ? M3EButtonGroupDefaults.connectedTrailingButtonShapes()
                  : M3EButtonGroupDefaults.connectedMiddleButtonShapes(),
              inMutuallyExclusiveGroup: true,
              child: Text(_options[i]),
            ),
          ),
      ],
    );
  }
}

void main() {
  group('a button group of ordinary buttons', () {
    testWidgets('a tap calls the item', (tester) async {
      final pressed = <String>[];
      await tester.pumpWidget(
        _app(
          M3EButtonGroup(
            items: _clickables(['Copy', 'Paste'], onPressed: pressed.add),
          ),
        ),
      );
      await tester.tap(find.text('Paste'));
      await tester.tap(find.text('Copy'));
      expect(pressed, ['Paste', 'Copy']);
    });

    testWidgets('a toggleable item is a toggle button', (tester) async {
      final values = <bool>[];
      await tester.pumpWidget(
        _app(
          M3EButtonGroup(
            items: [
              M3EButtonGroupItem.toggleable(
                value: false,
                onChanged: values.add,
                label: 'Bold',
              ),
            ],
          ),
        ),
      );
      final toggle = tester.widget<M3EToggleButton>(
        find.byType(M3EToggleButton),
      );
      expect(
        toggle.contentPadding,
        const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 8),
      );
      await tester.tap(find.text('Bold'));
      expect(values, [true]);
    });
  });

  group('press animation', () {});

  group('overflow', () {
    Widget overflowing({
      void Function(String label)? onPressed,
      ValueChanged<bool>? onChanged,
      TextDirection direction = TextDirection.ltr,
    }) => _app(
      SizedBox(
        width: 300,
        child: M3EButtonGroup(
          items: [
            ..._clickables(['One', 'Two', 'Three'], onPressed: onPressed),
            M3EButtonGroupItem.toggleable(
              value: false,
              onChanged: onChanged,
              label: 'Four',
              icon: const Icon(Icons.star),
            ),
          ],
        ),
      ),
      direction: direction,
    );

    testWidgets('items that do not fit go into a menu', (tester) async {
      final pressed = <String>[];
      final changed = <bool>[];
      await tester.pumpWidget(
        overflowing(onPressed: pressed.add, onChanged: changed.add),
      );
      await tester.pump();
      expect(find.text('One').hitTestable(), findsOneWidget);
      expect(find.text('Two').hitTestable(), findsOneWidget);
      expect(find.text('Three').hitTestable(), findsNothing);
      expect(find.text('Four').hitTestable(), findsNothing);
      final indicator = find.byIcon(Icons.more_vert);
      expect(indicator.hitTestable(), findsOneWidget);
      // After the last item that fits, 12 on.
      expect(
        tester.getRect(find.byType(IconButton)).left -
            _rect(tester, 'Two').right,
        12,
      );

      await tester.tap(indicator);
      await tester.pumpAndSettle();
      final three = find.widgetWithText(MenuItemButton, 'Three');
      final four = find.widgetWithText(MenuItemButton, 'Four');
      expect(three, findsOneWidget);
      expect(four, findsOneWidget);
      expect(find.widgetWithText(MenuItemButton, 'One'), findsNothing);
      expect(
        find.descendant(of: four, matching: find.byIcon(Icons.star)),
        findsOneWidget,
      );
      await tester.tap(three);
      await tester.pumpAndSettle();
      expect(pressed, ['Three']);
      expect(three, findsNothing);

      await tester.tap(indicator);
      await tester.pumpAndSettle();
      await tester.tap(four);
      await tester.pumpAndSettle();
      expect(changed, [true]);
      expect(four, findsNothing);

      // The indicator closes the menu it opened.
      await tester.tap(indicator);
      await tester.pumpAndSettle();
      expect(three, findsOneWidget);
      await tester.tap(indicator);
      await tester.pumpAndSettle();
      expect(three, findsNothing);
    });

    testWidgets('the hidden items are out of focus and semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(overflowing());
      await tester.pump();
      expect(find.semantics.byLabel('Three'), findsNothing);
      expect(find.semantics.byLabel('One'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(IconButton)),
        isSemantics(
          tooltip: 'More options',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      final threeFocus = Focus.of(tester.element(find.text('Three')));
      expect(threeFocus.canRequestFocus, isFalse);
      handle.dispose();
    });

    testWidgets('"More options" in Chinese', (tester) async {
      for (final (locale, label) in [
        (const Locale('zh'), '更多选项'),
        (
          const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
          '更多選項',
        ),
      ]) {
        await tester.pumpWidget(
          _app(
            SizedBox(
              width: 200,
              child: M3EButtonGroup(
                items: _clickables(['One', 'Two', 'Three']),
              ),
            ),
            locale: locale,
          ),
        );
        await tester.pump();
        expect(
          tester.widget<IconButton>(find.byType(IconButton)).tooltip,
          label,
        );
      }
    });
  });

  group('connected button group', () {
    testWidgets('one selected at a time, colors by role', (tester) async {
      final selected = <int>[];
      await tester.pumpWidget(
        _app(SizedBox(width: 312, child: _Connected(onSelected: selected.add))),
      );
      Color container(String label) => tester
          .widget<Material>(
            find.descendant(
              of: find.ancestor(
                of: find.text(label),
                matching: find.byType(M3EToggleButton),
              ),
              matching: find.byType(Material),
            ),
          )
          .color!;
      expect(container('Day'), _cs.primary);
      expect(container('Week'), _cs.surfaceContainer);
      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(selected, [1]);
      expect(container('Day'), _cs.surfaceContainer);
      expect(container('Week'), _cs.primary);
    });

    testWidgets('radio buttons to accessibility services', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(const SizedBox(width: 312, child: _Connected())),
      );
      expect(
        tester.getSemantics(
          find.ancestor(
            of: find.text('Week'),
            matching: find.byType(M3EToggleButton),
          ),
        ),
        isSemantics(
          label: 'Week',
          hasCheckedState: true,
          isChecked: false,
          isInMutuallyExclusiveGroup: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });
  });

  group('found in review', () {
    // Bug 1a. Compose: each item remembers its own MutableInteractionSource
    // (ButtonGroup.kt:1086/1158), which leaves with the item.
    testWidgets('removing a pressed item uses no disposed states controller', (
      tester,
    ) async {
      await tester.pumpWidget(
        _plainApp(M3EButtonGroup(items: _labelled(['Copy', 'Paste', 'Cut']))),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Cut')),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpWidget(
        _plainApp(M3EButtonGroup(items: _labelled(['Copy', 'Paste']))),
      );
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    // Bug 1b. Same root: the per-index controller is shared by the outgoing
    // and the incoming button.
    testWidgets('an item that changes kind while pressed does not throw', (
      tester,
    ) async {
      var toggle = false;
      late StateSetter setOuter;
      await tester.pumpWidget(
        _plainApp(
          StatefulBuilder(
            builder: (context, setState) {
              setOuter = setState;
              return M3EButtonGroup(
                items: [
                  if (toggle)
                    M3EButtonGroupItem.toggleable(
                      value: false,
                      onChanged: (_) {},
                      label: 'Copy',
                    )
                  else
                    M3EButtonGroupItem.clickable(
                      onPressed: () {},
                      label: 'Copy',
                    ),
                  ..._labelled(['Paste', 'Cut']),
                ],
              );
            },
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Copy')),
      );
      await tester.pump(const Duration(milliseconds: 50));
      setOuter(() => toggle = true);
      await tester.pump();
      expect(tester.takeException(), isNull);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    // Bug 3. Compose's Row (Button.kt Row / ToggleButton.kt:201-217) overflows
    // silently inside the clipped Surface; the port's Rows report an overflow.
    testWidgets('a squeezed icon item does not overflow its row', (
      tester,
    ) async {
      await tester.pumpWidget(
        _plainApp(
          M3EButtonGroup(
            items: [
              M3EButtonGroupItem.clickable(
                onPressed: () {},
                label: 'A much wider button',
              ),
              M3EButtonGroupItem.clickable(
                onPressed: () {},
                label: 'A',
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('A much wider button')),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });
}

/// A centred child, no other frame.
Widget _plainApp(Widget child) => MaterialApp(
  theme: _theme,
  home: Scaffold(body: Center(child: child)),
);

List<M3EButtonGroupItem> _labelled(List<String> labels) => [
  for (final label in labels)
    M3EButtonGroupItem.clickable(onPressed: () {}, label: label),
];
