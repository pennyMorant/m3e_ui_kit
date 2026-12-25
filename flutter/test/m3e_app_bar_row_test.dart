// Parity of M3EAppBarRow, M3EAppBarColumn and M3EAppBarOverflowIndicator
// with Compose's AppBarRow, AppBarColumn and AppBarOverflowIndicator
// (material3 1.5.0, AppBarRow.kt, AppBarColumn.kt and AppBarDsl.kt): the
// OverflowMeasurePolicy that keeps the indicator's room and moves what does
// not fit into its menu, the clickable and toggleable items in the bar and
// in the menu, and the indicator's "More options" label.

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _scheme => _theme.colorScheme;

const _icons = [
  Icons.edit,
  Icons.share,
  Icons.star,
  Icons.delete,
  Icons.archive,
  Icons.print,
];

const _labels = ['Edit', 'Share', 'Star', 'Delete', 'Archive', 'Print'];

/// [count] clickable items that record their presses in [pressed].
List<M3EAppBarItem> _items(int count, {List<String>? pressed}) => [
  for (var i = 0; i < count; i++)
    M3EAppBarItem.clickable(
      onPressed: () => pressed?.add(_labels[i]),
      icon: Icon(_icons[i]),
      label: _labels[i],
    ),
];

/// [child] at the top start of an app, in a box of [width] by [height].
Widget _app(
  Widget child, {
  double? width,
  double? height,
  TextDirection textDirection = TextDirection.ltr,
  Locale? locale,
}) {
  return MaterialApp(
    theme: _theme,
    locale: locale,
    localizationsDelegates: const [_AnyLocaleMaterial(), _AnyLocaleCupertino()],
    supportedLocales: const [
      Locale('en'),
      Locale('zh'),
      Locale('zh', 'TW'),
      Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    ],
    home: Directionality(
      textDirection: textDirection,
      child: Scaffold(
        body: Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(width: width, height: height, child: child),
        ),
      ),
    ),
  );
}

/// Material's and Cupertino's English strings in any locale: the default
/// delegates load only for English, and the kit's label is what these tests
/// look at.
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

/// Pumps [widget], and the frame after, in which the row takes the number
/// of items its layout found room for.
Future<void> _pump(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(widget);
  await tester.pump();
}

/// The icon buttons that show (are placed, and so hit-testable).
Finder _shown(IconData icon) =>
    find.widgetWithIcon(IconButton, icon).hitTestable();

Finder get _indicator => _shown(Icons.more_vert);

Rect _rect(WidgetTester tester, IconData icon) =>
    tester.getRect(find.widgetWithIcon(IconButton, icon));

void main() {
  group('M3EAppBarRow', () {
    testWidgets('places all its items from the start when they fit, without '
        'the indicator', (tester) async {
      await _pump(tester, _app(M3EAppBarRow(items: _items(5)), width: 400));
      for (var i = 0; i < 5; i++) {
        expect(_shown(_icons[i]), findsOneWidget);
        expect(_rect(tester, _icons[i]), Rect.fromLTWH(48.0 * i, 0, 48, 48));
      }
      expect(_indicator, findsNothing);
      expect(tester.getSize(find.byType(M3EAppBarRow)), const Size(400, 48));
    });

    testWidgets(
      'keeps the indicator\'s room and moves the rest into its menu',
      (tester) async {
        await _pump(tester, _app(M3EAppBarRow(items: _items(6)), width: 200));
        // 200 - 48 for the indicator leaves room for three.
        for (var i = 0; i < 3; i++) {
          expect(_shown(_icons[i]), findsOneWidget);
        }
        for (var i = 3; i < 6; i++) {
          expect(_shown(_icons[i]), findsNothing);
        }
        expect(_indicator, findsOneWidget);
        expect(
          _rect(tester, Icons.more_vert),
          const Rect.fromLTWH(144, 0, 48, 48),
        );
      },
    );

    testWidgets('the last item may take the indicator\'s room', (tester) async {
      await _pump(tester, _app(M3EAppBarRow(items: _items(4)), width: 192));
      for (var i = 0; i < 4; i++) {
        expect(_shown(_icons[i]), findsOneWidget);
      }
      expect(_indicator, findsNothing);

      // One more, and the last two go.
      await _pump(tester, _app(M3EAppBarRow(items: _items(5)), width: 192));
      expect(_shown(_icons[2]), findsOneWidget);
      expect(_shown(_icons[3]), findsNothing);
      expect(_indicator, findsOneWidget);
    });

    testWidgets('shows at most maxItemCount, the indicator included', (
      tester,
    ) async {
      await _pump(
        tester,
        _app(M3EAppBarRow(items: _items(5), maxItemCount: 3), width: 400),
      );
      expect(_shown(_icons[0]), findsOneWidget);
      expect(_shown(_icons[1]), findsOneWidget);
      expect(_shown(_icons[2]), findsNothing);
      expect(_indicator, findsOneWidget);
      expect(_rect(tester, Icons.more_vert).left, 96);

      // With no more items than that, all show.
      await _pump(
        tester,
        _app(M3EAppBarRow(items: _items(3), maxItemCount: 3), width: 400),
      );
      for (var i = 0; i < 3; i++) {
        expect(_shown(_icons[i]), findsOneWidget);
      }
      expect(_indicator, findsNothing);
    });

    testWidgets('the indicator opens a menu of the items that do not fit; '
        'choosing one calls it and closes the menu', (tester) async {
      final pressed = <String>[];
      await _pump(
        tester,
        _app(M3EAppBarRow(items: _items(6, pressed: pressed)), width: 200),
      );
      expect(find.widgetWithText(MenuItemButton, 'Delete'), findsNothing);
      await tester.tap(_indicator);
      await tester.pumpAndSettle();
      for (final label in ['Delete', 'Archive', 'Print']) {
        expect(find.widgetWithText(MenuItemButton, label), findsOneWidget);
      }
      for (final label in ['Edit', 'Share', 'Star']) {
        expect(find.widgetWithText(MenuItemButton, label), findsNothing);
      }
      await tester.tap(find.widgetWithText(MenuItemButton, 'Archive'));
      await tester.pumpAndSettle();
      expect(pressed, ['Archive']);
      expect(find.widgetWithText(MenuItemButton, 'Delete'), findsNothing);

      // In the bar, an item calls its action too.
      await tester.tap(_shown(Icons.share));
      expect(pressed, ['Archive', 'Share']);
    });

    testWidgets('the indicator closes the menu it opened', (tester) async {
      await _pump(tester, _app(M3EAppBarRow(items: _items(6)), width: 200));
      await tester.tap(_indicator);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(MenuItemButton, 'Print'), findsOneWidget);
      await tester.tap(_indicator);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(MenuItemButton, 'Print'), findsNothing);
    });

    testWidgets('a toggleable item is a checkbox, primary when on, and '
        'toggles from the menu too', (tester) async {
      final changes = <bool>[];
      var starred = false;
      Widget build() => _app(
        StatefulBuilder(
          builder: (context, setState) => M3EAppBarRow(
            items: [
              M3EAppBarItem.toggleable(
                selected: starred,
                onChanged: (value) {
                  changes.add(value);
                  setState(() => starred = value);
                },
                icon: const Icon(Icons.star),
                label: 'Star',
              ),
            ],
          ),
        ),
      );
      final semantics = tester.ensureSemantics();
      await _pump(tester, build());
      Color iconColor() => tester
          .renderObject<RenderParagraph>(
            find.descendant(
              of: find.byIcon(Icons.star),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!
          .color!;

      expect(
        tester.getSemantics(find.widgetWithIcon(IconButton, Icons.star)),
        isSemantics(
          tooltip: 'Star',
          hasCheckedState: true,
          isChecked: false,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(iconColor(), _scheme.onSurfaceVariant);

      await tester.tap(find.byIcon(Icons.star));
      await tester.pumpAndSettle();
      expect(changes, [true]);
      expect(
        tester.getSemantics(find.widgetWithIcon(IconButton, Icons.star)),
        isSemantics(isChecked: true),
      );
      expect(iconColor(), _scheme.primary);
      semantics.dispose();
    });

    testWidgets('a toggleable item in the menu toggles and closes it', (
      tester,
    ) async {
      final changes = <bool>[];
      await _pump(
        tester,
        _app(
          M3EAppBarRow(
            maxItemCount: 1,
            items: [
              ..._items(1),
              M3EAppBarItem.toggleable(
                selected: true,
                onChanged: changes.add,
                icon: const Icon(Icons.star),
                label: 'Starred',
              ),
            ],
          ),
        ),
      );
      await tester.tap(_indicator);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, 'Starred'));
      await tester.pumpAndSettle();
      expect(changes, [false]);
      expect(find.widgetWithText(MenuItemButton, 'Starred'), findsNothing);
    });

    testWidgets('a disabled item does nothing, in the bar or the menu', (
      tester,
    ) async {
      final pressed = <String>[];
      await _pump(
        tester,
        _app(
          M3EAppBarRow(
            maxItemCount: 2,
            items: [
              for (var i = 0; i < 3; i++)
                M3EAppBarItem.clickable(
                  onPressed: () => pressed.add(_labels[i]),
                  icon: Icon(_icons[i]),
                  label: _labels[i],
                  enabled: false,
                ),
            ],
          ),
        ),
      );
      expect(
        tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.edit)),
        isA<IconButton>().having((b) => b.onPressed, 'onPressed', isNull),
      );
      await tester.tap(_indicator);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<MenuItemButton>(find.widgetWithText(MenuItemButton, 'Star'))
            .onPressed,
        isNull,
      );
      expect(pressed, isEmpty);
    });

    testWidgets('a custom item shows its own content in the bar and the menu', (
      tester,
    ) async {
      M3EAppBarMenuState? given;
      await _pump(
        tester,
        _app(
          M3EAppBarRow(
            maxItemCount: 1,
            items: [
              ..._items(1),
              M3EAppBarItem.custom(
                appBarContent: const SizedBox(
                  width: 60,
                  height: 40,
                  child: Text('Custom'),
                ),
                menuContent: (context, menuState) {
                  given = menuState;
                  return MenuItemButton(
                    onPressed: menuState.dismiss,
                    child: const Text('Custom in menu'),
                  );
                },
              ),
            ],
          ),
        ),
      );
      expect(find.text('Custom').hitTestable(), findsNothing);
      await tester.tap(_indicator);
      await tester.pumpAndSettle();
      expect(given?.isShowing, isTrue);
      await tester.tap(find.text('Custom in menu'));
      await tester.pumpAndSettle();
      expect(given?.isShowing, isFalse);
      expect(find.text('Custom in menu'), findsNothing);

      // With room, it shows in the bar.
      await _pump(
        tester,
        _app(
          M3EAppBarRow(
            items: [
              M3EAppBarItem.custom(
                appBarContent: const SizedBox(
                  width: 60,
                  height: 40,
                  child: Text('Custom'),
                ),
                menuContent: (context, menuState) => const SizedBox(),
              ),
            ],
          ),
        ),
      );
      expect(find.text('Custom').hitTestable(), findsOneWidget);
      expect(tester.getSize(find.byType(M3EAppBarRow)), const Size(60, 40));
    });

    testWidgets('a custom indicator gets the menu state', (tester) async {
      await _pump(
        tester,
        _app(
          M3EAppBarRow(
            items: _items(6),
            overflowIndicator: (context, menuState) => TextButton(
              onPressed: menuState.show,
              child: const Text('More'),
            ),
          ),
          width: 200,
        ),
      );
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(MenuItemButton, 'Print'), findsOneWidget);
    });

    testWidgets('mirrors right to left', (tester) async {
      await _pump(
        tester,
        _app(
          M3EAppBarRow(items: _items(6)),
          width: 200,
          textDirection: TextDirection.rtl,
        ),
      );
      expect(
        _rect(tester, Icons.edit),
        const Rect.fromLTWH(800 - 48, 0, 48, 48),
      );
      expect(_rect(tester, Icons.share).right, 800 - 48);
      expect(_rect(tester, Icons.more_vert).left, 800 - 192);
    });

    testWidgets('takes focus only on what shows', (tester) async {
      await _pump(tester, _app(M3EAppBarRow(items: _items(6)), width: 200));
      final order = <IconData?>[];
      for (var i = 0; i < 5; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final context = FocusManager.instance.primaryFocus?.context;
        final button = context?.findAncestorWidgetOfExactType<IconButton>();
        order.add((button?.icon as Icon?)?.icon);
      }
      // Edit, Share, Star, the indicator, and round again.
      expect(order, [
        Icons.edit,
        Icons.share,
        Icons.star,
        Icons.more_vert,
        Icons.edit,
      ]);
    });

    testWidgets('names the indicator "More options", in the app\'s language', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, _app(M3EAppBarRow(items: _items(6)), width: 200));
      expect(
        tester.getSemantics(find.widgetWithIcon(IconButton, Icons.more_vert)),
        isSemantics(tooltip: 'More options', isButton: true),
      );
      expect(find.byTooltip('More options'), findsOneWidget);

      await _pump(
        tester,
        _app(
          M3EAppBarRow(items: _items(6)),
          width: 200,
          locale: const Locale('zh'),
        ),
      );
      expect(find.byTooltip('更多选项'), findsOneWidget);

      await _pump(
        tester,
        _app(
          M3EAppBarRow(items: _items(6)),
          width: 200,
          locale: const Locale('zh', 'TW'),
        ),
      );
      expect(find.byTooltip('更多選項'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('reads only what shows', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, _app(M3EAppBarRow(items: _items(6)), width: 200));
      expect(find.bySemanticsLabel('Edit'), findsNothing);
      for (final label in ['Edit', 'Share', 'Star', 'More options']) {
        expect(find.byTooltip(label), findsOneWidget);
        expect(
          tester.getSemantics(find.byTooltip(label)),
          isSemantics(tooltip: label),
        );
      }
      final root = tester
          .binding
          .renderViews
          .first
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!;
      final tooltips = <String>[];
      void visit(SemanticsNode node) {
        if (node.tooltip.isNotEmpty) tooltips.add(node.tooltip);
        node.visitChildren((child) {
          visit(child);
          return true;
        });
      }

      visit(root);
      expect(tooltips, ['Edit', 'Share', 'Star', 'More options']);
      semantics.dispose();
    });

    testWidgets('meets the tap target, label and contrast guidelines', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, _app(M3EAppBarRow(items: _items(6)), width: 200));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  });

  testWidgets('among a top app bar\'s actions, it takes their color and '
      'sits 4dp from the end', (tester) async {
    await _pump(
      tester,
      MaterialApp(
        theme: _theme,
        home: Scaffold(
          appBar: M3ETopAppBar(
            title: const Text('Note'),
            actions: [M3EAppBarRow(maxItemCount: 3, items: _items(4))],
          ),
        ),
      ),
    );
    expect(_shown(Icons.edit), findsOneWidget);
    expect(_shown(Icons.share), findsOneWidget);
    expect(_shown(Icons.star), findsNothing);
    expect(_rect(tester, Icons.more_vert).right, 800 - 4);
    expect(_rect(tester, Icons.edit).left, 800 - 4 - 3 * 48);
    Color iconColor(IconData icon) => tester
        .renderObject<RenderParagraph>(
          find.descendant(
            of: find.byIcon(icon),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style!
        .color!;
    expect(iconColor(Icons.edit), _scheme.onSurfaceVariant);
    expect(iconColor(Icons.more_vert), _scheme.onSurfaceVariant);
  });

  group('M3EAppBarColumn', () {
    testWidgets('stacks its items from the top and overflows by height', (
      tester,
    ) async {
      await _pump(tester, _app(M3EAppBarColumn(items: _items(6)), height: 200));
      for (var i = 0; i < 3; i++) {
        expect(_rect(tester, _icons[i]), Rect.fromLTWH(0, 48.0 * i, 48, 48));
      }
      expect(_shown(_icons[3]), findsNothing);
      expect(
        _rect(tester, Icons.more_vert),
        const Rect.fromLTWH(0, 144, 48, 48),
      );
      // The box makes it 200dp tall.
      expect(tester.getSize(find.byType(M3EAppBarColumn)), const Size(48, 200));

      await tester.tap(_indicator);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(MenuItemButton, 'Print'), findsOneWidget);
    });

    testWidgets('starts its items at the start edge, right to left too', (
      tester,
    ) async {
      await _pump(
        tester,
        _app(
          M3EAppBarColumn(
            items: [
              ..._items(1),
              M3EAppBarItem.custom(
                appBarContent: const SizedBox(width: 80, height: 40),
                menuContent: (context, menuState) => const SizedBox(),
              ),
            ],
          ),
          height: 400,
          textDirection: TextDirection.rtl,
        ),
      );
      final column = tester.getRect(find.byType(M3EAppBarColumn));
      expect(column.size, const Size(80, 400));
      expect(_rect(tester, Icons.edit).right, column.right);
    });
  });

  test('the menu state shows and dismisses, and says so', () {
    final state = M3EAppBarMenuState();
    var notified = 0;
    state.addListener(() => notified++);
    expect(state.isShowing, isFalse);
    state.show();
    expect(state.isShowing, isTrue);
    state.show();
    state.dismiss();
    expect(state.isShowing, isFalse);
    expect(notified, 2);
    state.dispose();
  });
}
