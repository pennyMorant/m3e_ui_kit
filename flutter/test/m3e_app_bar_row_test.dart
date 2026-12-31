// M3EAppBarRow and its overflow menu, as Compose's AppBarRow: what does not
// fit moves into the menu, where it works and is read as in the bar.

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/rendering.dart';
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
  });
}
