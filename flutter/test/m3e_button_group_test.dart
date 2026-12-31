// M3EButtonGroup against Compose's ButtonGroup.kt (material3 1.5.0): the
// measure policy (spacing, weights, overflow into a menu), the press
// animation in which the pressed item grows and its neighbours shrink, the
// overflow menu, RTL, semantics and the accessibility guidelines; and the
// connected button group built from ButtonGroupDefaults' shapes, as
// Compose's single-select sample builds it.

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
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

Finder get _group => find.byType(M3EButtonGroup);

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
    testWidgets('buttons as wide as their labels, 12 apart, 48 high', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(M3EButtonGroup(items: _clickables(['Copy', 'Paste', 'Cut']))),
      );
      final copy = _rect(tester, 'Copy');
      final paste = _rect(tester, 'Paste');
      final cut = _rect(tester, 'Cut');
      // ButtonDefaults.ContentPadding: 24 each side.
      expect(
        copy.width,
        moreOrLessEquals(tester.getSize(find.text('Copy')).width + 48),
      );
      expect(paste.left - copy.right, 12);
      expect(cut.left - paste.right, 12);
      expect(tester.getSize(_group).height, 48);
      expect(tester.getSize(_group).width, cut.right - copy.left);
    });

    testWidgets('a button is Compose\'s Button: primary, stadium, 40 high', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          M3EButtonGroup(
            items: [
              M3EButtonGroupItem.clickable(onPressed: () {}, label: 'On'),
              const M3EButtonGroupItem.clickable(onPressed: null, label: 'Off'),
            ],
          ),
        ),
      );
      Material material(String label) => tester.widget<Material>(
        find.descendant(of: _button(label), matching: find.byType(Material)),
      );
      expect(material('On').color, _cs.primary);
      expect(material('On').shape, isA<StadiumBorder>());
      expect(
        tester.renderObject<RenderParagraph>(find.text('On')).text.style!.color,
        _cs.onPrimary,
      );
      expect(material('Off').color, _cs.onSurface.withValues(alpha: 0.1));
      expect(
        tester
            .renderObject<RenderParagraph>(find.text('Off'))
            .text
            .style!
            .color,
        _cs.onSurfaceVariant.withValues(alpha: 0.38),
      );
      expect(
        tester
            .getSize(
              find.descendant(
                of: _button('On'),
                matching: find.byType(Material),
              ),
            )
            .height,
        40,
      );
      // At least ButtonDefaults.MinWidth by MinHeight.
      expect(
        tester
            .widget<FilledButton>(_button('On'))
            .style!
            .minimumSize!
            .resolve(const {}),
        const Size(58, 40),
      );
    });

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

    testWidgets('mirrors in RTL', (tester) async {
      await tester.pumpWidget(
        _app(
          M3EButtonGroup(items: _clickables(['Copy', 'Paste'])),
          direction: TextDirection.rtl,
        ),
      );
      final group = tester.getRect(_group);
      expect(_rect(tester, 'Copy').right, group.right);
      expect(_rect(tester, 'Copy').left - _rect(tester, 'Paste').right, 12);
    });

    testWidgets('weighted items share the free width', (tester) async {
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 300,
            child: M3EButtonGroup(
              items: [
                M3EButtonGroupItem.clickable(
                  onPressed: () {},
                  label: 'A',
                  weight: 1,
                ),
                M3EButtonGroupItem.clickable(
                  onPressed: () {},
                  label: 'B',
                  weight: 2,
                ),
              ],
            ),
          ),
        ),
      );
      expect(_rect(tester, 'A').width, moreOrLessEquals(96));
      expect(_rect(tester, 'B').width, moreOrLessEquals(192));
      expect(_rect(tester, 'B').right - _rect(tester, 'A').left, 300);
    });
  });

  group('press animation', () {
    Future<(Rect, Rect, Rect)> rects(WidgetTester tester) async =>
        (_rect(tester, 'Copy'), _rect(tester, 'Paste'), _rect(tester, 'Cut'));

    testWidgets('the first item grows 15% into the next', (tester) async {
      await tester.pumpWidget(
        _app(M3EButtonGroup(items: _clickables(['Copy', 'Paste', 'Cut']))),
      );
      final (copy, paste, cut) = await rects(tester);
      final gesture = await tester.startGesture(copy.center);
      await tester.pumpAndSettle();
      final (copy2, paste2, cut2) = await rects(tester);
      final growth = copy.width * 0.15;
      expect(copy2.width, moreOrLessEquals(copy.width + growth));
      expect(paste2.width, moreOrLessEquals(paste.width - growth));
      // The rest stays where it was, and so does the group's width.
      expect(paste2.right, moreOrLessEquals(paste.right));
      expect(cut2, cut);
      await gesture.up();
      await tester.pumpAndSettle();
      expect((await rects(tester)).$1, copy);
      expect((await rects(tester)).$2, paste);
    });

    testWidgets('reduced motion jumps', (tester) async {
      await tester.pumpWidget(
        _app(
          M3EButtonGroup(items: _clickables(['Copy', 'Paste', 'Cut'])),
          reduceMotion: true,
        ),
      );
      final copy = _rect(tester, 'Copy');
      final gesture = await tester.startGesture(copy.center);
      await tester.pump();
      expect(_rect(tester, 'Copy').width, moreOrLessEquals(copy.width * 1.15));
      await gesture.up();
      await tester.pump();
      expect(_rect(tester, 'Copy'), copy);
    });

    testWidgets('a toggleable item grows too', (tester) async {
      await tester.pumpWidget(
        _app(
          M3EButtonGroup(
            items: [
              M3EButtonGroupItem.toggleable(
                value: false,
                onChanged: (_) {},
                label: 'Bold',
              ),
              M3EButtonGroupItem.toggleable(
                value: false,
                onChanged: (_) {},
                label: 'Italic',
              ),
            ],
          ),
        ),
      );
      final bold = tester.getRect(find.byType(M3EToggleButton).first);
      final gesture = await tester.startGesture(bold.center);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byType(M3EToggleButton).first).width,
        moreOrLessEquals(bold.width * 1.15),
      );
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a custom item grows with its states controller', (
      tester,
    ) async {
      final states = WidgetStatesController();
      addTearDown(states.dispose);
      Widget build({required bool animate}) => _app(
        M3EButtonGroup(
          items: [
            M3EButtonGroupItem.custom(
              buttonGroupContent: OutlinedButton(
                onPressed: () {},
                statesController: states,
                child: const Text('Custom'),
              ),
              menuContent: (context, menuState) => const SizedBox(),
              statesController: animate ? states : null,
            ),
            ..._clickables(['Copy']),
          ],
        ),
      );
      Rect custom() => tester.getRect(find.byType(OutlinedButton));

      await tester.pumpWidget(build(animate: true));
      final rest = custom();
      var gesture = await tester.startGesture(rest.center);
      await tester.pumpAndSettle();
      expect(custom().width, moreOrLessEquals(rest.width * 1.15));
      await gesture.up();
      await tester.pumpAndSettle();

      // Without it, it neither grows nor gives way.
      await tester.pumpWidget(build(animate: false));
      gesture = await tester.startGesture(rest.center);
      await tester.pumpAndSettle();
      expect(custom(), rest);
      await gesture.up();
      final copy = _rect(tester, 'Copy');
      gesture = await tester.startGesture(copy.center);
      await tester.pumpAndSettle();
      expect(custom(), rest);
      expect(_rect(tester, 'Copy'), copy);
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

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

    testWidgets('a wider group takes the items back', (tester) async {
      await tester.pumpWidget(overflowing());
      await tester.pump();
      expect(find.byIcon(Icons.more_vert).hitTestable(), findsOneWidget);
      await tester.pumpWidget(
        _app(
          M3EButtonGroup(
            items: [
              ..._clickables(['One', 'Two', 'Three']),
              M3EButtonGroupItem.toggleable(
                value: false,
                onChanged: (_) {},
                label: 'Four',
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Three').hitTestable(), findsOneWidget);
      expect(find.byIcon(Icons.more_vert).hitTestable(), findsNothing);
    });

    testWidgets('a custom item shows its menu content', (tester) async {
      var tapped = 0;
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 200,
            child: M3EButtonGroup(
              items: [
                ..._clickables(['One']),
                M3EButtonGroupItem.custom(
                  buttonGroupContent: const SizedBox(width: 300, height: 40),
                  menuContent: (context, menuState) => MenuItemButton(
                    onPressed: () {
                      tapped++;
                      menuState.dismiss();
                    },
                    child: const Text('Custom'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Custom'));
      await tester.pumpAndSettle();
      expect(tapped, 1);
      expect(find.text('Custom'), findsNothing);
    });

    testWidgets('a custom overflow indicator', (tester) async {
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 200,
            child: M3EButtonGroup(
              overflowIndicator: (context, menuState) => TextButton(
                onPressed: menuState.show,
                child: const Text('More'),
              ),
              items: _clickables(['One', 'Two', 'Three']),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(MenuItemButton, 'Three'), findsOneWidget);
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

    test('ButtonGroupMenuState shows and dismisses', () {
      final state = M3EButtonGroupMenuState(initialIsShowing: true);
      var notified = 0;
      state.addListener(() => notified++);
      expect(state.isShowing, isTrue);
      state.dismiss();
      state.dismiss();
      expect(state.isShowing, isFalse);
      state.show();
      expect(state.isShowing, isTrue);
      expect(notified, 2);
      state.dispose();
    });
  });

  group('connected button group', () {
    BorderRadius radii(WidgetTester tester, String label) {
      final material = find.descendant(
        of: find.ancestor(
          of: find.text(label),
          matching: find.byType(M3EToggleButton),
        ),
        matching: find.byType(Material),
      );
      final shape =
          tester.widget<Material>(material).shape! as M3ERoundedCornerShape;
      return shape.resolveRadii(
        Offset.zero & tester.getSize(material),
        Directionality.of(tester.element(material)),
      );
    }

    testWidgets('buttons 2 apart, round outside, 8dp inside', (tester) async {
      await tester.pumpWidget(
        _app(const SizedBox(width: 312, child: _Connected())),
      );
      await tester.pumpAndSettle();
      Rect rect(String label) => tester.getRect(
        find
            .ancestor(of: find.text(label), matching: find.byType(Material))
            .first,
      );
      expect(rect('Week').left - rect('Day').right, 2);
      expect(rect('Month').left - rect('Week').right, 2);
      expect(rect('Day').width, rect('Week').width);
      expect(rect('Day').height, 40);

      // Day is checked: fully round.
      expect(radii(tester, 'Day').topRight.x, 20);
      expect(radii(tester, 'Week').topLeft.x, 8);
      expect(radii(tester, 'Week').topRight.x, 8);
      expect(radii(tester, 'Month').topLeft.x, 8);
      expect(radii(tester, 'Month').topRight.x, 20);
      expect(radii(tester, 'Month').bottomRight.x, 20);
    });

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

    testWidgets('the outer corners follow the reading direction', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const SizedBox(width: 312, child: _Connected()),
          direction: TextDirection.rtl,
        ),
      );
      await tester.pumpAndSettle();
      // Day, the leading button, is on the right; Month on the left.
      expect(
        tester.getCenter(find.text('Day')).dx,
        greaterThan(tester.getCenter(find.text('Month')).dx),
      );
      expect(radii(tester, 'Month').topLeft.x, 20);
      expect(radii(tester, 'Month').topRight.x, 8);
    });
  });

  group('accessibility guidelines', () {
    for (final (name, theme) in [
      ('light', M3ETheme.light(useDynamicColor: false)),
      ('dark', M3ETheme.dark(useDynamicColor: false)),
    ]) {
      testWidgets('a button group and a connected one, $name', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                M3EButtonGroup(
                  items: [
                    ..._clickables(['Copy', 'Paste']),
                    M3EButtonGroupItem.toggleable(
                      value: true,
                      onChanged: (_) {},
                      label: 'Bold',
                    ),
                  ],
                ),
                SizedBox(
                  width: 200,
                  child: M3EButtonGroup(
                    items: _clickables(['One', 'Two', 'Three']),
                  ),
                ),
                const SizedBox(width: 312, child: _Connected()),
              ],
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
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
