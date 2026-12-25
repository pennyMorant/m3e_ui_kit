// Parity tests for the ports of Compose's WideNavigationRail,
// ModalWideNavigationRail and WideNavigationRailItem: the sizes and places
// come from the navigation rail tokens and WideNavigationRail.kt's measure
// policy, the colors from their roles, the motion from the expressive
// springs.

import 'dart:async' show unawaited;
import 'dart:ui' show PointerDeviceKind;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _scheme => _theme.colorScheme;

// Short enough for one line in the test font, whose glyphs are squares.
const _labels = ['Home', 'Explore', 'Saved'];
const _icons = [
  Icons.home_outlined,
  Icons.explore_outlined,
  Icons.bookmark_border,
];

/// The app's state around a rail: whether it's expanded, the selected item,
/// and what the rail asked for.
class _Harness {
  bool expanded = false;
  int selected = 0;
  final List<int> taps = [];
  int dismissals = 0;

  /// Whether the app collapses the modal rail when it asks to.
  bool collapseOnDismiss = true;
  StateSetter? _setState;

  void setExpanded(bool value) => _setState!(() => expanded = value);

  void dismiss() {
    dismissals++;
    if (collapseOnDismiss) setExpanded(false);
  }
}

List<Widget> _items(
  _Harness h, {
  List<String> labels = _labels,
  Set<int> disabled = const {},
}) {
  return [
    for (var i = 0; i < labels.length; i++)
      M3EWideNavigationRailItem(
        selected: h.selected == i,
        onTap: () {
          h.taps.add(i);
          h._setState!(() => h.selected = i);
        },
        icon: Icon(_icons[i % _icons.length]),
        label: Text(labels[i]),
        enabled: !disabled.contains(i),
      ),
  ];
}

/// A menu button for the header, padded to the collapsed rail's center as
/// Compose's samples do.
Widget _menuButton(_Harness h) {
  return Padding(
    padding: const EdgeInsetsDirectional.only(start: 24),
    child: IconButton(
      tooltip: 'Menu',
      onPressed: () => h.setExpanded(!h.expanded),
      icon: const Icon(Icons.menu),
    ),
  );
}

Widget _rail(_Harness h, {MainAxisAlignment? arrangement, bool header = true}) {
  return M3EWideNavigationRail(
    expanded: h.expanded,
    header: header ? _menuButton(h) : null,
    arrangement: arrangement ?? M3EWideNavigationRailDefaults.arrangement,
    children: _items(h),
  );
}

Widget _modalRail(
  _Harness h, {
  bool hideOnCollapse = false,
  bool dismissOnBackPress = true,
}) {
  return M3EModalWideNavigationRail(
    expanded: h.expanded,
    onDismissRequest: h.dismiss,
    hideOnCollapse: hideOnCollapse,
    dismissOnBackPress: dismissOnBackPress,
    header: hideOnCollapse ? null : _menuButton(h),
    children: _items(h),
  );
}

/// The page beside the rail.
class _Page extends StatelessWidget {
  const _Page({this.neighbour});

  final CustomPainter? neighbour;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Page'),
        TextButton(onPressed: () {}, child: const Text('Page action')),
        if (neighbour != null)
          CustomPaint(painter: neighbour, size: const Size(100, 100)),
      ],
    );
  }
}

/// Material's English strings in any locale, for the Chinese labels.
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

/// An app whose screen is a [Row] of the rail [build] makes and the page.
Widget _app(
  _Harness h,
  Widget Function() build, {
  TextDirection textDirection = TextDirection.ltr,
  EdgeInsets inset = EdgeInsets.zero,
  bool reducedMotion = false,
  Locale? locale,
  CustomPainter? neighbour,
}) {
  return MaterialApp(
    theme: _theme,
    locale: locale,
    supportedLocales: [locale ?? const Locale('en', 'US')],
    localizationsDelegates: const [
      _AnyLocaleMaterial(),
      _AnyLocaleCupertino(),
      DefaultWidgetsLocalizations.delegate,
    ],
    home: Directionality(
      textDirection: textDirection,
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: inset,
            viewPadding: inset,
            disableAnimations: reducedMotion,
          ),
          child: StatefulBuilder(
            builder: (context, setState) {
              h._setState = setState;
              return Scaffold(
                body: Row(
                  children: [
                    build(),
                    Expanded(child: _Page(neighbour: neighbour)),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}

Finder _item(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byType(M3EWideNavigationRailItem),
);

RenderObject _itemRender(WidgetTester tester, String label) =>
    tester.renderObject(_item(label));

Finder get _railMaterial => find
    .descendant(
      of: find.byType(M3EWideNavigationRail),
      matching: find.byType(Material),
    )
    .first;

Finder get _expandedModalMaterial => find.byWidgetPredicate(
  (widget) => widget is Material && widget.color == _scheme.surfaceContainer,
);

/// Matches a render object that paints a path filled with [rgb] (any
/// non-zero alpha) whose bounds satisfy [bounds].
PaintPattern _paintsPath(Color rgb, bool Function(Rect bounds) bounds) {
  return paints..something((method, arguments) {
    if (method != #drawPath) return false;
    final path = arguments[0] as Path;
    final paint = arguments[1] as Paint;
    return _sameRgb(paint.color, rgb) &&
        paint.color.a > 0 &&
        bounds(path.getBounds());
  });
}

bool _near(double a, double b) => (a - b).abs() < 0.01;

bool _nearRect(Rect a, Rect b) =>
    _near(a.left, b.left) &&
    _near(a.top, b.top) &&
    _near(a.width, b.width) &&
    _near(a.height, b.height);

// Paint stores its color as 32-bit floats, so compare with a tolerance.
bool _sameRgb(Color a, Color b) =>
    (a.r - b.r).abs() < 1e-4 &&
    (a.g - b.g).abs() < 1e-4 &&
    (a.b - b.b).abs() < 1e-4;

Color? _iconColor(WidgetTester tester, IconData icon) =>
    IconTheme.of(tester.element(find.byIcon(icon))).color;

TextStyle _labelStyle(WidgetTester tester, String label) =>
    DefaultTextStyle.of(tester.element(find.text(label))).style;

TextTheme _textTheme(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold))).textTheme;

/// The focused node is inside the expanded modal rail.
bool _focusInModal() {
  final focus = FocusManager.instance.primaryFocus;
  if (focus == null) return false;
  return focus.debugLabel == 'M3EModalWideNavigationRail' ||
      focus.ancestors.any(
        (node) => node.debugLabel == 'M3EModalWideNavigationRail',
      );
}

/// Counts its paints: a stand-in for the page beside the rail.
class _Neighbour extends CustomPainter {
  int paints = 0;

  @override
  void paint(Canvas canvas, Size size) => paints++;

  @override
  bool shouldRepaint(_Neighbour oldDelegate) => false;
}

void main() {
  group('collapsed', () {
    testWidgets('is 96dp wide and as tall as the screen, its header 44dp down '
        'and its items 40dp below the header, 64dp tall and 4dp apart', (
      tester,
    ) async {
      final h = _Harness();
      await tester.pumpWidget(_app(h, () => _rail(h)));

      final screen = tester.getSize(find.byType(Scaffold));
      expect(M3EWideNavigationRailDefaults.collapsedWidth, 96);
      expect(
        tester.getRect(find.byType(M3EWideNavigationRail)),
        Rect.fromLTWH(0, 0, 96, screen.height),
      );
      final header = tester.getRect(find.byType(IconButton));
      // Compose places the header at the start; the sample pads it 24dp.
      expect(header, const Rect.fromLTWH(24, 44, 48, 48));
      var top = header.bottom + 40;
      for (final label in _labels) {
        final item = tester.getRect(_item(label));
        expect(item, Rect.fromLTWH(0, top, 96, 64));
        top = item.bottom + 4;
      }
      // The page beside it has the rest of the width.
      expect(tester.getRect(find.byType(_Page)).left, 96);

      final material = tester.widget<Material>(_railMaterial);
      expect(material.color, _scheme.surface);
      expect(material.shape, const RoundedRectangleBorder());
    });

    testWidgets('lays out an item with the icon on top, with the Compose '
        'paddings, and the 56x32dp indicator 20dp from its start', (
      tester,
    ) async {
      final h = _Harness();
      await tester.pumpWidget(_app(h, () => _rail(h)));

      final item = tester.getRect(_item('Home'));
      final icon = tester.getRect(find.byIcon(Icons.home_outlined));
      final label = tester.getRect(find.text('Home'));
      expect(icon.size, const Size(24, 24));
      // 20dp item padding and 16dp indicator padding at the start.
      expect(icon.left - item.left, 36);
      // The 52dp content is centered in the 64dp item; 4dp indicator padding.
      expect(icon.top - item.top, 6 + 4);
      // labelMedium, 4dp below the indicator, centered.
      expect(label.height, 16);
      expect(label.top - icon.bottom, 4 + 4);
      expect(label.center.dx, closeTo(item.center.dx, 0.01));
      expect(item.bottom - label.bottom, 6);

      expect(
        _itemRender(tester, 'Home'),
        _paintsPath(
          _scheme.secondaryContainer,
          (bounds) => _nearRect(bounds, const Rect.fromLTWH(20, 6, 56, 32)),
        ),
      );
      expect(_itemRender(tester, 'Explore'), isNot(paints..path()));
    });

    testWidgets('pads itself for the top, bottom and start insets, which its '
        'content no longer sees', (tester) async {
      final h = _Harness();
      const inset = EdgeInsets.fromLTRB(24, 30, 10, 16);
      await tester.pumpWidget(_app(h, () => _rail(h), inset: inset));

      final rail = tester.getRect(find.byType(M3EWideNavigationRail));
      expect(rail.width, 24 + 96);
      expect(
        tester.getRect(find.byType(IconButton)).topLeft,
        const Offset(24 + 24, 30 + 44),
      );
      expect(tester.getRect(_item('Home')).left, 24);
      final padding = MediaQuery.paddingOf(tester.element(_item('Home')));
      expect(padding.left, 0);
      expect(padding.top, 0);
      expect(padding.bottom, 0);
      expect(padding.right, 10);
    });

    testWidgets('uses the NavigationRailColorTokens colors in each state', (
      tester,
    ) async {
      final h = _Harness();
      await tester.pumpWidget(
        _app(
          h,
          () => M3EWideNavigationRail(children: _items(h, disabled: {2})),
        ),
      );

      expect(
        _iconColor(tester, Icons.home_outlined),
        _scheme.onSecondaryContainer,
      );
      expect(_labelStyle(tester, 'Home').color, _scheme.secondary);
      expect(
        _iconColor(tester, Icons.explore_outlined),
        _scheme.onSurfaceVariant,
      );
      expect(_labelStyle(tester, 'Explore').color, _scheme.onSurfaceVariant);
      for (final color in [
        _iconColor(tester, Icons.bookmark_border)!,
        _labelStyle(tester, 'Saved').color!,
      ]) {
        expect(_sameRgb(color, _scheme.onSurfaceVariant), isTrue);
        expect(color.a, closeTo(0.38, 0.001));
      }

      final labelMedium = _textTheme(tester).labelMedium!;
      expect(_labelStyle(tester, 'Home').fontSize, labelMedium.fontSize);
      expect(_labelStyle(tester, 'Home').fontWeight, labelMedium.fontWeight);
      expect(
        M3EWideNavigationRailItemDefaults.colors(_scheme),
        M3EShortNavigationBarDefaults.itemColors(_scheme),
      );
    });

    testWidgets('an item without a label has a 56dp circular indicator, '
        'centered', (tester) async {
      await tester.pumpWidget(
        _app(
          _Harness(),
          () => M3EWideNavigationRail(
            children: [
              M3EWideNavigationRailItem(
                selected: true,
                onTap: () {},
                icon: const Icon(Icons.home_outlined, semanticLabel: 'Home'),
                label: null,
              ),
            ],
          ),
        ),
      );
      final itemFinder = find.byType(M3EWideNavigationRailItem);
      final item = tester.getRect(itemFinder);
      expect(item.size, const Size(96, 64));
      expect(tester.getCenter(find.byIcon(Icons.home_outlined)), item.center);
      expect(
        tester.renderObject(itemFinder),
        paints..path(
          color: _scheme.secondaryContainer,
          includes: [const Offset(48, 32), const Offset(48, 4.5)],
          excludes: [const Offset(21, 5), const Offset(48, 3.5)],
        ),
      );
      expect(
        tester.renderObject(itemFinder),
        _paintsPath(
          _scheme.secondaryContainer,
          (bounds) => _nearRect(bounds, const Rect.fromLTWH(20, 4, 56, 56)),
        ),
      );
    });

    testWidgets('arranges the items as asked: centered in the whole rail, at '
        'its end, or spread below the header', (tester) async {
      final h = _Harness();
      var arrangement = MainAxisAlignment.center;
      await tester.pumpWidget(
        _app(h, () => _rail(h, arrangement: arrangement)),
      );
      final height = tester.getSize(find.byType(M3EWideNavigationRail)).height;
      // 3 x 64dp items and 2 x 4dp gaps, centered in the container, header or
      // not, as Compose's Arrangement.Center.
      const content = 3 * 64.0 + 2 * 4;
      expect(tester.getRect(_item('Home')).top, (height - content) / 2);
      expect(tester.getRect(_item('Saved')).bottom, (height + content) / 2);

      h._setState!(() => arrangement = MainAxisAlignment.end);
      await tester.pump();
      expect(tester.getRect(_item('Saved')).bottom, height);
      expect(tester.getRect(_item('Home')).top, height - content);

      h._setState!(() => arrangement = MainAxisAlignment.spaceBetween);
      await tester.pump();
      expect(tester.getRect(_item('Home')).top, 44 + 48 + 40);
      expect(tester.getRect(_item('Saved')).bottom, height);
    });

    testWidgets('is as tall as its content without a height bound', (
      tester,
    ) async {
      final h = _Harness();
      await tester.pumpWidget(
        MaterialApp(
          theme: _theme,
          home: StatefulBuilder(
            builder: (context, setState) {
              h._setState = setState;
              return Scaffold(
                body: SingleChildScrollView(
                  child: M3EWideNavigationRail(children: _items(h)),
                ),
              );
            },
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(M3EWideNavigationRail)),
        const Size(96, 44 + 3 * 64.0 + 2 * 4),
      );
    });
  });

  group('expanded', () {
    testWidgets('is 220dp wide; its items are 56dp tall without gaps, the '
        'label in labelLarge 8dp after the icon, inside the indicator', (
      tester,
    ) async {
      final h = _Harness()..expanded = true;
      await tester.pumpWidget(_app(h, () => _rail(h)));

      expect(M3EWideNavigationRailDefaults.expandedMinWidth, 220);
      expect(tester.getSize(find.byType(M3EWideNavigationRail)).width, 220);
      expect(tester.getRect(find.byType(_Page)).left, 220);
      var top = 44 + 48 + 40.0;
      for (final label in _labels) {
        final item = tester.getRect(_item(label));
        expect(item.top, top);
        expect(item.height, 56);
        expect(item.left, 0);
        top = item.bottom;
      }

      final item = tester.getRect(_item('Home'));
      final icon = tester.getRect(find.byIcon(Icons.home_outlined));
      final label = tester.getRect(find.text('Home'));
      expect(icon.left - item.left, 36);
      expect(label.left - icon.right, 8);
      expect(icon.center.dy, item.center.dy);
      expect(label.center.dy, item.center.dy);
      expect(label.height, 20);
      // 16dp past the label, and 20dp of item padding before the indicator.
      expect(item.right - label.right, 16);
      expect(
        _itemRender(tester, 'Home'),
        _paintsPath(
          _scheme.secondaryContainer,
          (bounds) => _nearRect(
            bounds,
            Rect.fromLTRB(20, 0, label.right - item.left + 16, 56),
          ),
        ),
      );

      final labelLarge = _textTheme(tester).labelLarge!;
      expect(_labelStyle(tester, 'Home').fontSize, labelLarge.fontSize);
      expect(_labelStyle(tester, 'Home').fontWeight, labelLarge.fontWeight);
      // A selected label beside its icon takes the icon's color.
      expect(_labelStyle(tester, 'Home').color, _scheme.onSecondaryContainer);
      expect(_labelStyle(tester, 'Explore').color, _scheme.onSurfaceVariant);
    });

    testWidgets('grows to fit its widest item, up to 360dp', (tester) async {
      final h = _Harness()..expanded = true;
      var labels = ['Home', 'Notifications'];
      await tester.pumpWidget(
        _app(
          h,
          () => M3EWideNavigationRail(
            expanded: h.expanded,
            children: _items(h, labels: labels),
          ),
        ),
      );
      final widest = tester.getSize(_item('Notifications')).width;
      expect(widest + 20, greaterThan(220));
      expect(
        tester.getSize(find.byType(M3EWideNavigationRail)).width,
        closeTo(widest + 20, 0.01),
      );

      h._setState!(
        () => labels = ['Home', 'A destination with a very long name'],
      );
      await tester.pumpAndSettle();
      expect(M3EWideNavigationRailDefaults.expandedMaxWidth, 360);
      expect(tester.getSize(find.byType(M3EWideNavigationRail)).width, 360);
    });

    testWidgets('an item keeps the position it is given', (tester) async {
      final h = _Harness()..expanded = true;
      await tester.pumpWidget(
        _app(
          h,
          () => M3EWideNavigationRail(
            expanded: true,
            children: [
              M3EWideNavigationRailItem(
                selected: false,
                onTap: () {},
                railExpanded: false,
                icon: const Icon(Icons.home_outlined),
                label: const Text('Home'),
              ),
              Builder(
                builder: (context) => Text(
                  'expandedOf: ${M3EWideNavigationRail.expandedOf(context)}',
                ),
              ),
            ],
          ),
        ),
      );
      // Icon on top, as railExpanded: false says, in an expanded rail.
      final icon = tester.getRect(find.byIcon(Icons.home_outlined));
      expect(tester.getRect(find.text('Home')).top, icon.bottom + 8);
      expect(find.text('expandedOf: true'), findsOneWidget);
      expect(
        M3EWideNavigationRail.expandedOf(tester.element(find.byType(_Page))),
        isNull,
      );
    });
  });

  group('motion', () {
    testWidgets('expanding springs the width on the expressive default '
        'spatial spring, which overshoots, and the page follows', (
      tester,
    ) async {
      final h = _Harness();
      await tester.pumpWidget(_app(h, () => _rail(h)));

      h.setExpanded(true);
      await tester.pump(); // Starts the springs.
      await tester.pump(const Duration(milliseconds: 100));
      final mid = tester.getSize(find.byType(M3EWideNavigationRail)).width;
      expect(mid, inExclusiveRange(96, 220));
      expect(tester.getRect(find.byType(_Page)).left, mid);

      // Near the spring's peak (about 269ms): past 220dp. Damping 0.8 peaks
      // at about 1.5% over; the standard spring (0.9) would stay under 0.3%.
      await tester.pump(const Duration(milliseconds: 169));
      expect(
        tester.getSize(find.byType(M3EWideNavigationRail)).width,
        greaterThan(221),
      );

      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(M3EWideNavigationRail)).width, 220);
      expect(tester.getRect(_item('Explore')).height, 56);

      h.setExpanded(false);
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(M3EWideNavigationRail)).width, 96);
      expect(tester.getRect(_item('Explore')).height, 64);
    });

    testWidgets('the label fades out on top, switches to labelLarge halfway '
        'and fades in beside the icon', (tester) async {
      final h = _Harness();
      await tester.pumpWidget(_app(h, () => _rail(h)));
      final labelMedium = _textTheme(tester).labelMedium!;
      final labelLarge = _textTheme(tester).labelLarge!;

      h.setExpanded(true);
      await tester.pump();
      // The default spatial spring is at about 0.28 after 50ms: the label is
      // still below the icon, in labelMedium.
      await tester.pump(const Duration(milliseconds: 50));
      final icon = tester.getRect(find.byIcon(Icons.explore_outlined));
      var label = tester.getRect(find.text('Explore'));
      expect(label.top, greaterThan(icon.bottom));
      expect(_labelStyle(tester, 'Explore').fontSize, labelMedium.fontSize);

      // About 0.66 after 100ms: beside the icon, on its way to its center,
      // in labelLarge.
      await tester.pump(const Duration(milliseconds: 50));
      label = tester.getRect(find.text('Explore'));
      final iconNow = tester.getRect(find.byIcon(Icons.explore_outlined));
      expect(label.top, lessThan(iconNow.bottom));
      expect(_labelStyle(tester, 'Explore').fontSize, labelLarge.fontSize);
      await tester.pumpAndSettle();
    });

    testWidgets('the indicator grows from the start edge and fades in on the '
        'expressive default spatial spring', (tester) async {
      final h = _Harness();
      await tester.pumpWidget(_app(h, () => _rail(h)));

      await tester.tap(find.text('Explore'));
      await tester.pump(); // Starts the spring.
      await tester.pump(const Duration(milliseconds: 32));
      expect(
        _itemRender(tester, 'Explore'),
        _paintsPath(_scheme.secondaryContainer, (bounds) {
          return _near(bounds.left, 20) &&
              bounds.width > 0 &&
              bounds.width < 40 &&
              _near(bounds.height, 32);
        }),
      );
      expect(
        _itemRender(tester, 'Explore'),
        paints..something((method, arguments) {
          if (method != #drawPath) return false;
          final alpha = (arguments[1] as Paint).color.a;
          return alpha > 0 && alpha < 1;
        }),
      );

      // Near the spring's peak: wider than 56dp.
      await tester.pump(const Duration(milliseconds: 237));
      expect(
        _itemRender(tester, 'Explore'),
        _paintsPath(_scheme.secondaryContainer, (b) => b.width > 56.4),
      );

      await tester.pumpAndSettle();
      expect(
        _itemRender(tester, 'Explore'),
        _paintsPath(
          _scheme.secondaryContainer,
          (bounds) => _nearRect(bounds, const Rect.fromLTWH(20, 6, 56, 32)),
        ),
      );
      expect(_itemRender(tester, 'Home'), isNot(paints..path()));
      expect(h.taps, [1]);
    });

    testWidgets('the label color moves in Oklab on the default effects '
        'spring', (tester) async {
      final h = _Harness();
      await tester.pumpWidget(_app(h, () => _rail(h)));

      await tester.tap(find.text('Explore'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      final fraction = SpringSimulation(
        Springs.expressiveDefaultEffects,
        0,
        1,
        0,
      ).x(0.016);
      final expected = M3EColorTween.lerpOklab(
        _scheme.onSurfaceVariant,
        _scheme.secondary,
        fraction,
      );
      final color = _labelStyle(tester, 'Explore').color!;
      expect((color.r - expected.r).abs(), lessThan(1.5 / 255));
      expect((color.g - expected.g).abs(), lessThan(1.5 / 255));
      expect((color.b - expected.b).abs(), lessThan(1.5 / 255));

      await tester.pumpAndSettle();
      expect(_labelStyle(tester, 'Explore').color, _scheme.secondary);
      expect(_labelStyle(tester, 'Home').color, _scheme.onSurfaceVariant);
    });

    testWidgets('jumps to the end under reduced motion', (tester) async {
      final h = _Harness();
      await tester.pumpWidget(_app(h, () => _rail(h), reducedMotion: true));

      h.setExpanded(true);
      await tester.pump();
      expect(tester.getSize(find.byType(M3EWideNavigationRail)).width, 220);
      expect(tester.getRect(_item('Home')).height, 56);
      expect(
        _labelStyle(tester, 'Home').fontSize,
        _textTheme(tester).labelLarge!.fontSize,
      );
      expect(tester.hasRunningAnimations, isFalse);

      // The ripple still runs, as Compose's does; the indicator is in place.
      await tester.tap(find.text('Explore'));
      await tester.pump();
      final label = tester.getRect(find.text('Explore'));
      final item = tester.getRect(_item('Explore'));
      expect(
        _itemRender(tester, 'Explore'),
        _paintsPath(
          _scheme.secondaryContainer,
          (bounds) => _nearRect(
            bounds,
            Rect.fromLTRB(20, 0, label.right - item.left + 16, 56),
          ),
        ),
      );
    });

    testWidgets('disposes its springs when removed mid-animation', (
      tester,
    ) async {
      final h = _Harness();
      await tester.pumpWidget(_app(h, () => _modalRail(h)));
      h.setExpanded(true);
      await tester.tap(find.text('Saved'));
      await tester.pump(const Duration(milliseconds: 50));

      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    });

    testWidgets('an animating item repaints the rail only', (tester) async {
      final h = _Harness();
      final neighbour = _Neighbour();
      await tester.pumpWidget(_app(h, () => _rail(h), neighbour: neighbour));
      await tester.pump();

      await tester.tap(find.text('Explore'));
      final before = neighbour.paints;
      for (var frame = 0; frame < 10; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(tester.hasRunningAnimations, isTrue);
      expect(neighbour.paints - before, 0);
    });
  });

  group('interaction', () {
    testWidgets('the whole item is tappable, and a disabled one is not', (
      tester,
    ) async {
      final h = _Harness();
      await tester.pumpWidget(
        _app(
          h,
          () => M3EWideNavigationRail(children: _items(h, disabled: {2})),
        ),
      );
      final rect = tester.getRect(_item('Explore'));
      // A corner of the item: outside the indicator and the label.
      await tester.tapAt(rect.topLeft + const Offset(3, 3));
      await tester.tap(find.text('Saved'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(h.taps, [1]);
    });

    testWidgets('the hover state layer is drawn in the indicator bounds, in '
        'the content color, with Compose\'s ripple', (tester) async {
      final h = _Harness();
      await tester.pumpWidget(_app(h, () => _rail(h)));
      final item = tester.getRect(_item('Explore'));
      const pill = Rect.fromLTWH(20, 6, 56, 32);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: item.topLeft + const Offset(3, 3));
      await tester.pumpAndSettle();

      expect(
        _itemRender(tester, 'Explore'),
        paints
          ..clipPath(
            pathMatcher: isPathThat(
              includes: [pill.center, pill.centerLeft + const Offset(1, 0)],
              excludes: [pill.topLeft + const Offset(1, 1), const Offset(3, 3)],
            ),
          )
          ..something((method, arguments) {
            if (method != #drawRect) return false;
            final rect = arguments[0] as Rect;
            final color = (arguments[1] as Paint).color;
            return _sameRgb(color, _scheme.onSurface) &&
                (color.a - 0.08).abs() < 0.01 &&
                _nearRect(rect, pill);
          }),
      );
      final inks = tester.widgetList<InkResponse>(
        find.descendant(
          of: find.byType(M3EWideNavigationRailItem),
          matching: find.byWidgetPredicate((w) => w is InkResponse),
        ),
      );
      expect(inks, hasLength(3));
      for (final ink in inks) {
        expect(ink.customBorder, const StadiumBorder());
        expect(ink.splashFactory, InkRipple.splashFactory);
        expect(_sameRgb(ink.splashColor!, _scheme.onSurface), isTrue);
        expect(ink.splashColor!.a, closeTo(0.1, 0.01));
      }
    });

    testWidgets('Tab moves through the header and the items, Enter selects, '
        'and the focus layer is drawn in the indicator', (tester) async {
      final h = _Harness();
      await tester.pumpWidget(_app(h, () => _rail(h)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab); // The menu button.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab); // Home.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab); // Explore.
      await tester.pumpAndSettle();
      expect(
        _itemRender(tester, 'Explore'),
        paints..something((method, arguments) {
          if (method != #drawRect) return false;
          final color = (arguments[1] as Paint).color;
          return _sameRgb(color, _scheme.onSurface) &&
              (color.a - 0.1).abs() < 0.01 &&
              _nearRect(
                arguments[0] as Rect,
                const Rect.fromLTWH(20, 6, 56, 32),
              );
        }),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(h.taps, [1]);
      expect(h.selected, 1);
    });

    testWidgets('mirrors right-to-left: the rail at the right, the icon at '
        'the label\'s right and the indicator growing from the right', (
      tester,
    ) async {
      final h = _Harness()..expanded = true;
      await tester.pumpWidget(
        _app(h, () => _rail(h), textDirection: TextDirection.rtl),
      );
      final screen = tester.getSize(find.byType(Scaffold));
      final rail = tester.getRect(find.byType(M3EWideNavigationRail));
      expect(rail, Rect.fromLTWH(screen.width - 220, 0, 220, screen.height));
      expect(tester.getRect(find.byType(IconButton)).right, screen.width - 24);

      final item = tester.getRect(_item('Home'));
      final icon = tester.getRect(find.byIcon(Icons.home_outlined));
      final label = tester.getRect(find.text('Home'));
      expect(item.right, screen.width);
      expect(item.right - icon.right, 36);
      expect(icon.left - label.right, 8);
      expect(
        _itemRender(tester, 'Home'),
        _paintsPath(
          _scheme.secondaryContainer,
          (bounds) => _nearRect(
            bounds,
            Rect.fromLTRB(label.left - item.left - 16, 0, item.width - 20, 56),
          ),
        ),
      );

      await tester.tap(find.text('Explore'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 32));
      final explore = tester.getRect(_item('Explore'));
      expect(
        _itemRender(tester, 'Explore'),
        _paintsPath(_scheme.secondaryContainer, (bounds) {
          return _near(bounds.right, explore.width - 20) && bounds.width < 40;
        }),
      );
      await tester.pumpAndSettle();
    });
  });

  group('semantics', () {
    testWidgets('items are selectable tabs named by their label, grouped in '
        'the rail', (tester) async {
      final semantics = tester.ensureSemantics();
      final h = _Harness();
      await tester.pumpWidget(
        _app(
          h,
          () => M3EWideNavigationRail(children: _items(h, disabled: {2})),
        ),
      );

      expect(
        tester.getSemantics(_item('Home')),
        isSemantics(
          label: 'Home',
          role: SemanticsRole.tab,
          isSelected: true,
          hasSelectedState: true,
          hasTapAction: true,
          hasFocusAction: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
        ),
      );
      expect(
        tester.getSemantics(_item('Explore')),
        isSemantics(
          label: 'Explore',
          role: SemanticsRole.tab,
          isSelected: false,
          hasSelectedState: true,
          hasTapAction: true,
          hasFocusAction: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
        ),
      );
      expect(
        tester.getSemantics(_item('Saved')),
        isSemantics(
          label: 'Saved',
          role: SemanticsRole.tab,
          isSelected: false,
          hasSelectedState: true,
          isEnabled: false,
          hasEnabledState: true,
        ),
      );
      // Compose's isTraversalGroup: one node holds the rail's items, so they
      // are read together, not interleaved with the page by position.
      final parents = {
        for (final label in _labels) tester.getSemantics(_item(label)).parent,
      };
      expect(parents, hasLength(1));
      expect(
        parents.single!.rect.size,
        tester.getSize(find.byType(M3EWideNavigationRail)),
      );

      tester.semantics.tap(find.semantics.byLabel('Explore'));
      await tester.pumpAndSettle();
      expect(h.taps, [1]);
      expect(
        tester.getSemantics(_item('Explore')),
        isSemantics(label: 'Explore', isSelected: true),
      );
      semantics.dispose();
    });

    for (final expanded in [false, true]) {
      testWidgets('meets the tap target and contrast guidelines '
          '${expanded ? 'expanded' : 'collapsed'}', (tester) async {
        final semantics = tester.ensureSemantics();
        final h = _Harness()..expanded = expanded;
        await tester.pumpWidget(_app(h, () => _rail(h)));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });
    }
  });

  group('modal', () {
    testWidgets('collapsed, it is a collapsed rail in the layout', (
      tester,
    ) async {
      final h = _Harness();
      await tester.pumpWidget(_app(h, () => _modalRail(h)));
      expect(tester.getSize(find.byType(M3EModalWideNavigationRail)).width, 96);
      expect(
        tester.getRect(_item('Home')),
        const Rect.fromLTWH(0, 132, 96, 64),
      );
      expect(tester.getRect(find.byType(_Page)).left, 96);
      expect(find.bySemanticsLabel('Close rail'), findsNothing);
    });

    testWidgets('expanding opens a 220dp rail over a scrim at the screen\'s '
        'start, on the fast spatial spring, and the layout stays', (
      tester,
    ) async {
      final h = _Harness();
      await tester.pumpWidget(_app(h, () => _modalRail(h)));
      final homeState = tester.state(_item('Home'));

      h.setExpanded(true);
      await tester.pump(); // Starts the default effects spring.
      // 16ms in, about 0.14 open: a collapsed modal rail, no scrim yet.
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.getSize(_expandedModalMaterial).width, 96);
      expect(
        tester.renderObject(find.bySemanticsLabel('Close rail')),
        isNot(paints..rect()),
      );
      // 32ms in, past 0.3 open: the rail expands on the fast spatial spring,
      // which peaks about 139ms later at about 9.5% over (the default
      // spatial spring would stay under 222dp).
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 139));
      expect(tester.getSize(_expandedModalMaterial).width, greaterThan(230));

      await tester.pumpAndSettle();
      final screen = tester.getSize(find.byType(Scaffold));
      expect(
        tester.getRect(_expandedModalMaterial),
        Rect.fromLTWH(0, 0, 220, screen.height),
      );
      expect(
        tester.widget<Material>(_expandedModalMaterial).shape,
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      );
      // The collapsed rail keeps its place, so the page doesn't move.
      expect(tester.getSize(find.byType(M3EModalWideNavigationRail)).width, 96);
      expect(tester.getRect(find.byType(_Page)).left, 96);
      // The items moved to the expanded rail, with their state.
      expect(find.byType(M3EWideNavigationRailItem), findsNWidgets(3));
      expect(tester.state(_item('Home')), same(homeState));
      expect(tester.getRect(_item('Home')).height, 56);
      expect(_labelStyle(tester, 'Home').color, _scheme.onSecondaryContainer);
      // The header shows in both rails.
      expect(find.byType(IconButton), findsNWidgets(2));
      // The scrim covers the screen in the scrim role at 32%.
      final scrim = find.bySemanticsLabel('Close rail');
      expect(tester.getRect(scrim), Offset.zero & screen);
      expect(
        tester.renderObject(scrim),
        paints..rect(
          rect: Offset.zero & screen,
          color: _scheme.scrim.withValues(alpha: 0.32),
        ),
      );
    });

    testWidgets('tapping the scrim asks to collapse; the items move back with '
        'their state', (tester) async {
      final h = _Harness();
      await tester.pumpWidget(_app(h, () => _modalRail(h)));
      final homeState = tester.state(_item('Home'));
      h.setExpanded(true);
      await tester.pumpAndSettle();

      await tester.tapAt(const Offset(600, 300));
      expect(h.dismissals, 1);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Close rail'), findsNothing);
      expect(find.byType(M3EWideNavigationRailItem), findsNWidgets(3));
      expect(
        tester.getRect(_item('Home')),
        const Rect.fromLTWH(0, 132, 96, 64),
      );
      expect(tester.state(_item('Home')), same(homeState));
      expect(find.byType(IconButton), findsOneWidget);
    });

    testWidgets('the page under the scrim takes no taps', (tester) async {
      final h = _Harness();
      var pageTaps = 0;
      await tester.pumpWidget(
        _app(
          h,
          () => Expanded(
            child: Row(
              children: [
                _modalRail(h),
                // Beside the expanded rail, under the scrim.
                const SizedBox(width: 200),
                TextButton(
                  onPressed: () => pageTaps++,
                  child: const Text('Under'),
                ),
              ],
            ),
          ),
        ),
      );
      h.setExpanded(true);
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('Under')).left, greaterThan(220));
      await tester.tap(find.text('Under'), warnIfMissed: false);
      expect(pageTaps, 0);
      expect(h.dismissals, 1);
    });

    testWidgets('Escape and the back button ask to collapse, and focus '
        'moves into the rail and back', (tester) async {
      final h = _Harness();
      await tester.pumpWidget(_app(h, () => _modalRail(h)));

      // Focus the menu button with the keyboard and open the rail with it.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      final menuFocus = FocusManager.instance.primaryFocus;
      expect(
        tester.getRect(find.byType(IconButton)).topLeft,
        const Offset(24, 44),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(h.expanded, isTrue);
      expect(_focusInModal(), isTrue);
      // Tab stays in the expanded rail, as in Compose's dialog window.
      for (var i = 0; i < 6; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        expect(_focusInModal(), isTrue);
      }

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(h.dismissals, 1);
      await tester.pumpAndSettle();
      expect(h.expanded, isFalse);
      expect(FocusManager.instance.primaryFocus, same(menuFocus));

      h.setExpanded(true);
      await tester.pumpAndSettle();
      final handled = await tester.binding.handlePopRoute();
      expect(handled, isTrue);
      expect(h.dismissals, 2);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Close rail'), findsNothing);
    });

    testWidgets('the back button does nothing while it is expanded when it '
        'should not dismiss', (tester) async {
      final h = _Harness()..expanded = true;
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: _theme,
          navigatorKey: navigator,
          home: const Text('Home page'),
        ),
      );
      unawaited(
        navigator.currentState!.push(
          MaterialPageRoute<void>(
            builder: (context) => StatefulBuilder(
              builder: (context, setState) {
                h._setState = setState;
                return Scaffold(
                  body: Row(
                    children: [
                      _modalRail(h, dismissOnBackPress: false),
                      const Expanded(child: Text('Rail page')),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Rail page'), findsOneWidget);

      // Compose's dialog takes the back press and does not dismiss: the
      // page under the rail stays.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(h.dismissals, 0);
      expect(find.text('Rail page'), findsOneWidget);
      expect(find.bySemanticsLabel('Close rail'), findsOneWidget);
    });

    testWidgets('built expanded, it takes the focus: Tab stays in it and '
        'Escape asks to collapse', (tester) async {
      final h = _Harness()..expanded = true;
      await tester.pumpWidget(_app(h, () => _modalRail(h)));
      await tester.pumpAndSettle();
      expect(_focusInModal(), isTrue);
      // Not the page's button behind the scrim.
      for (var i = 0; i < 6; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        expect(_focusInModal(), isTrue);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(h.dismissals, 1);
    });

    testWidgets('the expanded rail pads itself by the window\'s insets, which '
        'a Scaffold took from the page, and follows them', (tester) async {
      final ratio = tester.view.devicePixelRatio;
      FakeViewPadding insets({double top = 0, double bottom = 0}) =>
          FakeViewPadding(top: top * ratio, bottom: bottom * ratio);
      tester.view.padding = insets(top: 24, bottom: 16);
      tester.view.viewPadding = insets(top: 24, bottom: 16);
      addTearDown(tester.view.reset);
      final h = _Harness();
      const headerKey = Key('header');
      await tester.pumpWidget(
        MaterialApp(
          theme: _theme,
          home: StatefulBuilder(
            builder: (context, setState) {
              h._setState = setState;
              return Scaffold(
                appBar: AppBar(title: const Text('App')),
                body: Row(
                  children: [
                    M3EModalWideNavigationRail(
                      expanded: h.expanded,
                      onDismissRequest: h.dismiss,
                      header: const SizedBox.square(
                        key: headerKey,
                        dimension: 48,
                      ),
                      children: _items(h),
                    ),
                    const Expanded(child: _Page()),
                  ],
                ),
              );
            },
          ),
        ),
      );
      final screen = tester.getSize(find.byType(Scaffold));
      h.setExpanded(true);
      await tester.pumpAndSettle();
      final header = find.descendant(
        of: _expandedModalMaterial,
        matching: find.byKey(headerKey),
      );
      // Over the whole screen, under the status bar, as Compose's
      // edge-to-edge dialog window.
      expect(tester.getRect(_expandedModalMaterial).top, 0);
      expect(tester.getRect(header).top, 24 + 44);

      // The window's insets change while it is open.
      tester.view.padding = insets(top: 32, bottom: 16);
      tester.view.viewPadding = insets(top: 32, bottom: 16);
      await tester.pump();
      expect(tester.getRect(header).top, 32 + 44);

      // The keyboard: Compose's imePadding.
      tester.view.viewInsets = insets(bottom: 300);
      tester.view.padding = insets(top: 32);
      await tester.pump();
      expect(
        tester.getRect(_expandedModalMaterial).bottom,
        screen.height - 300,
      );
    });

    testWidgets('the expanded rail is a named pane, the scrim a dismiss '
        'action read after it, and the collapsed rail is hidden', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final h = _Harness();
      await tester.pumpWidget(_app(h, () => _modalRail(h)));
      h.setExpanded(true);
      await tester.pumpAndSettle();

      final pane = find.semantics.byLabel('Navigation rail');
      expect(pane, findsOne);
      expect(
        pane.evaluate().single,
        isSemantics(
          label: 'Navigation rail',
          scopesRoute: true,
          namesRoute: true,
        ),
      );
      final scrim = find.semantics.byLabel('Close rail');
      expect(scrim, findsOne);
      expect(scrim.evaluate().single, isSemantics(hasTapAction: true));
      // Only the expanded rail's menu button is in the tree.
      expect(
        find.semantics.byPredicate((node) => node.tooltip == 'Menu'),
        findsOne,
      );
      expect(find.semantics.byLabel('Home'), findsOne);

      tester.semantics.tap(scrim);
      expect(h.dismissals, 1);
      await tester.pumpAndSettle();
      expect(find.semantics.byLabel('Navigation rail'), findsNothing);
      semantics.dispose();
    });

    testWidgets('names the pane and the scrim in Chinese', (tester) async {
      for (final (locale, pane, scrim) in [
        (const Locale('zh', 'CN'), '侧边导航栏', '关闭此栏'),
        (const Locale('zh', 'TW'), '導覽邊欄', '關閉邊欄'),
      ]) {
        final h = _Harness()..expanded = true;
        await tester.pumpWidget(_app(h, () => _modalRail(h), locale: locale));
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel(pane), findsOneWidget);
        expect(find.bySemanticsLabel(scrim), findsOneWidget);
      }
    });

    testWidgets('meets the tap target and contrast guidelines expanded', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final h = _Harness()..expanded = true;
      await tester.pumpWidget(_app(h, () => _modalRail(h)));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });

    testWidgets('jumps open and closed under reduced motion', (tester) async {
      final h = _Harness();
      await tester.pumpWidget(
        _app(h, () => _modalRail(h), reducedMotion: true),
      );
      h.setExpanded(true);
      await tester.pump();
      expect(tester.getSize(_expandedModalMaterial).width, 220);
      expect(
        tester.renderObject(find.bySemanticsLabel('Close rail')),
        paints..rect(color: _scheme.scrim.withValues(alpha: 0.32)),
      );
      h.setExpanded(false);
      await tester.pump();
      expect(find.bySemanticsLabel('Close rail'), findsNothing);
      expect(tester.getRect(_item('Home')).height, 64);
    });
  });

  group('modal, hidden on collapse', () {
    testWidgets('takes no space, and slides in from offscreen on the '
        'default spatial spring', (tester) async {
      final h = _Harness();
      await tester.pumpWidget(
        _app(h, () => _modalRail(h, hideOnCollapse: true)),
      );
      expect(tester.getRect(find.byType(_Page)).left, 0);
      expect(find.byType(M3EWideNavigationRailItem), findsNothing);

      h.setExpanded(true);
      await tester.pump();
      // About 0.28 of the way in after 50ms.
      await tester.pump(const Duration(milliseconds: 50));
      final sliding = tester.getRect(_expandedModalMaterial);
      expect(sliding.width, 220);
      expect(sliding.left, inExclusiveRange(-220 * 0.8, -220 * 0.6));

      await tester.pumpAndSettle();
      expect(tester.getRect(_expandedModalMaterial).left, 0);
      expect(tester.getRect(find.byType(_Page)).left, 0);
      // Its items are always expanded.
      expect(tester.getRect(_item('Home')).height, 56);
    });

    testWidgets('a tap on the scrim slides it out, then asks to collapse', (
      tester,
    ) async {
      final h = _Harness()..expanded = true;
      await tester.pumpWidget(
        _app(h, () => _modalRail(h, hideOnCollapse: true)),
      );
      await tester.pumpAndSettle();

      await tester.tapAt(const Offset(600, 300));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(h.dismissals, 0);
      expect(tester.getRect(_expandedModalMaterial).left, lessThan(-50));
      await tester.pumpAndSettle();
      expect(h.dismissals, 1);
      expect(find.byType(M3EWideNavigationRailItem), findsNothing);
    });

    testWidgets('swipes closed past half its width or with a fling, and '
        'springs back otherwise', (tester) async {
      final h = _Harness()..expanded = true;
      await tester.pumpWidget(
        _app(h, () => _modalRail(h, hideOnCollapse: true)),
      );
      await tester.pumpAndSettle();

      // 50dp slowly: back in place.
      await tester.timedDrag(
        find.text('Explore'),
        const Offset(-50, 0),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      expect(h.dismissals, 0);
      expect(tester.getRect(_expandedModalMaterial).left, 0);

      // 150dp of 220dp slowly: closed.
      await tester.timedDrag(
        find.text('Explore'),
        const Offset(-150, 0),
        const Duration(seconds: 2),
      );
      await tester.pumpAndSettle();
      expect(h.dismissals, 1);
      expect(find.byType(M3EWideNavigationRailItem), findsNothing);

      // A quick 60dp fling: closed.
      h.setExpanded(true);
      await tester.pumpAndSettle();
      await tester.fling(find.text('Explore'), const Offset(-60, 0), 1000);
      await tester.pumpAndSettle();
      expect(h.dismissals, 2);
    });

    testWidgets('slides back in if the app keeps it expanded', (tester) async {
      final h = _Harness()
        ..expanded = true
        ..collapseOnDismiss = false;
      await tester.pumpWidget(
        _app(h, () => _modalRail(h, hideOnCollapse: true)),
      );
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(600, 300));
      await tester.pumpAndSettle();
      expect(h.dismissals, 1);
      expect(tester.getRect(_expandedModalMaterial).left, 0);
    });

    testWidgets('slides from the right edge right-to-left', (tester) async {
      final h = _Harness();
      await tester.pumpWidget(
        _app(
          h,
          () => _modalRail(h, hideOnCollapse: true),
          textDirection: TextDirection.rtl,
        ),
      );
      final screen = tester.getSize(find.byType(Scaffold));
      h.setExpanded(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        tester.getRect(_expandedModalMaterial).left,
        greaterThan(screen.width - 220 * 0.6),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getRect(_expandedModalMaterial),
        Rect.fromLTWH(screen.width - 220, 0, 220, screen.height),
      );

      await tester.timedDrag(
        find.text('Explore'),
        const Offset(150, 0),
        const Duration(seconds: 2),
      );
      await tester.pumpAndSettle();
      expect(h.dismissals, 1);
    });

    testWidgets('its expanded rail is in the semantics tree', (tester) async {
      final semantics = tester.ensureSemantics();
      final h = _Harness()..expanded = true;
      await tester.pumpWidget(
        _app(h, () => _modalRail(h, hideOnCollapse: true)),
      );
      await tester.pumpAndSettle();
      expect(find.semantics.byLabel('Navigation rail'), findsOne);
      expect(find.semantics.byLabel('Explore'), findsOne);
      expect(find.semantics.byLabel('Close rail'), findsOne);
      semantics.dispose();
    });
  });

  test('the defaults are Compose\'s', () {
    expect(
      M3EWideNavigationRailItemDefaults.indicatorCollapsedPadding,
      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
    expect(
      M3EWideNavigationRailItemDefaults.indicatorExpandedPadding,
      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
    expect(
      M3EWideNavigationRailItemDefaults.iconPositionFor(true),
      M3ENavigationItemIconPosition.start,
    );
    expect(
      M3EWideNavigationRailItemDefaults.iconPositionFor(false),
      M3ENavigationItemIconPosition.top,
    );
    expect(
      M3EWideNavigationRailDefaults.contentPadding,
      const EdgeInsets.only(top: 44),
    );
    expect(M3EWideNavigationRailDefaults.arrangement, MainAxisAlignment.start);
    final colors = M3EWideNavigationRailDefaults.colors(_scheme);
    expect(colors.containerColor, _scheme.surface);
    expect(colors.contentColor, _scheme.onSurface);
    expect(colors.modalContainerColor, _scheme.surfaceContainer);
    expect(colors.modalContentColor, _scheme.onSurface);
    expect(colors.modalScrimColor, _scheme.scrim.withValues(alpha: 0.32));
    expect(
      colors.copyWith(containerColor: _scheme.primary).containerColor,
      _scheme.primary,
    );
    expect(colors.copyWith(), colors);
  });
}
