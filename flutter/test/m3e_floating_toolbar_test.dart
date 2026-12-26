// Parity tests for the port of Compose's FloatingToolbar.kt: sizes and
// placement from FloatingToolbarTokens, colors by role, the expand and
// collapse springs, the floating action button layout, the exit-always
// scroll behavior, semantics and keyboard focus.

import 'dart:math' as math;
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

const _screen = Size(800, 600);

/// An app showing [toolbar] over [body], [M3EFloatingToolbarDefaults
/// .screenOffset] from the screen's edge at [alignment].
Widget _app(
  Widget toolbar, {
  Widget? body,
  AlignmentGeometry alignment = Alignment.bottomCenter,
  TextDirection textDirection = TextDirection.ltr,
  bool accessibleNavigation = false,
  bool disableAnimations = false,
  Locale? locale,
}) {
  return MaterialApp(
    theme: _theme,
    locale: locale,
    supportedLocales: [?locale, const Locale('en', 'US')],
    localizationsDelegates: const [_AnyLocaleMaterial(), _AnyLocaleCupertino()],
    home: Directionality(
      textDirection: textDirection,
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            accessibleNavigation: accessibleNavigation,
            disableAnimations: disableAnimations,
          ),
          child: Scaffold(
            body: Stack(
              children: [
                ?body,
                Align(
                  alignment: alignment,
                  child: Padding(
                    padding: const EdgeInsets.all(
                      M3EFloatingToolbarDefaults.screenOffset,
                    ),
                    child: toolbar,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Material's and Cupertino's English strings in any locale, so a Chinese
/// app runs.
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

IconButton _button(IconData icon, String label, [VoidCallback? onPressed]) =>
    IconButton(onPressed: onPressed ?? () {}, icon: Icon(icon), tooltip: label);

/// A toolbar that rebuilds when [expanded] changes.
Widget _listening(
  ValueListenable<bool> expanded,
  Widget Function(bool expanded) build,
) => ValueListenableBuilder<bool>(
  valueListenable: expanded,
  builder: (context, value, _) => build(value),
);

Widget _horizontal(
  bool expanded, {
  M3EFloatingToolbarColors? colors,
  M3EFloatingToolbarScrollBehavior? scrollBehavior,
  double expandedShadowElevation = 0,
  double collapsedShadowElevation = 0,
  bool leading = true,
  bool trailing = true,
}) => M3EHorizontalFloatingToolbar(
  expanded: expanded,
  colors: colors,
  scrollBehavior: scrollBehavior,
  expandedShadowElevation: expandedShadowElevation,
  collapsedShadowElevation: collapsedShadowElevation,
  leadingChildren: leading ? [_button(Icons.undo, 'Undo')] : null,
  trailingChildren: trailing ? [_button(Icons.redo, 'Redo')] : null,
  children: [_button(Icons.edit, 'Edit'), _button(Icons.share, 'Share')],
);

Widget _withFab(
  bool expanded, {
  Axis axis = Axis.horizontal,
  bool fabAtStart = false,
  bool vibrant = false,
  VoidCallback? onFab,
  M3EFloatingToolbarScrollBehavior? scrollBehavior,
}) {
  final colors = vibrant
      ? M3EFloatingToolbarDefaults.vibrantFloatingToolbarColors(_scheme)
      : null;
  final fab = vibrant
      ? M3EFloatingToolbarFab.vibrant(
          onPressed: onFab ?? () {},
          semanticLabel: 'Add',
          child: const Icon(Icons.add),
        )
      : M3EFloatingToolbarFab.standard(
          onPressed: onFab ?? () {},
          semanticLabel: 'Add',
          child: const Icon(Icons.add),
        );
  final children = [_button(Icons.edit, 'Edit'), _button(Icons.share, 'Share')];
  return axis == Axis.horizontal
      ? M3EHorizontalFloatingToolbar.withFab(
          expanded: expanded,
          floatingActionButton: fab,
          colors: colors,
          scrollBehavior: scrollBehavior,
          floatingActionButtonPosition: fabAtStart
              ? M3EFloatingToolbarHorizontalFabPosition.start
              : M3EFloatingToolbarHorizontalFabPosition.end,
          children: children,
        )
      : M3EVerticalFloatingToolbar.withFab(
          expanded: expanded,
          floatingActionButton: fab,
          colors: colors,
          scrollBehavior: scrollBehavior,
          floatingActionButtonPosition: fabAtStart
              ? M3EFloatingToolbarVerticalFabPosition.top
              : M3EFloatingToolbarVerticalFabPosition.bottom,
          children: children,
        );
}

Finder _byTypeName(String name) =>
    find.byWidgetPredicate((widget) => widget.runtimeType.toString() == name);

Finder get _toolbar => find.byWidgetPredicate(
  (widget) =>
      widget is M3EHorizontalFloatingToolbar ||
      widget is M3EVerticalFloatingToolbar,
);

/// The button (its 48dp box) showing [icon].
Finder _iconButton(IconData icon) =>
    find.ancestor(of: find.byIcon(icon), matching: find.byType(IconButton));

/// The part of the toolbar that the exit-always behavior moves.
Finder get _moving =>
    find.descendant(of: _toolbar, matching: find.byType(RepaintBoundary)).first;

/// The expand box around the leading or trailing group showing [icon].
Finder _expandBox(IconData icon) => find.ancestor(
  of: find.byIcon(icon),
  matching: _byTypeName('_ExpandShrink'),
);

/// The container of a toolbar without a floating action button.
PhysicalShape _container(WidgetTester tester) => tester.widget<PhysicalShape>(
  find.descendant(of: _toolbar, matching: find.byType(PhysicalShape)).first,
);

/// The toolbar box (inside its padding) of a toolbar with a floating action
/// button.
Finder get _fabToolbarBox => find
    .ancestor(
      of: find.byType(SingleChildScrollView),
      matching: find.byType(Padding),
    )
    .first;

/// The semantics node named [name], by label or (for a tooltip) tooltip.
SemanticsFinder _named(String name) => find.semantics.byPredicate((node) {
  if (node.isMergedIntoParent) return false;
  final data = node.getSemanticsData();
  return data.label == name || data.tooltip == name;
});

SemanticsData _data(String name) =>
    _named(name).evaluate().single.getSemanticsData();

Color _iconColor(WidgetTester tester, IconData icon) => tester
    .widget<RichText>(
      find.descendant(of: find.byIcon(icon), matching: find.byType(RichText)),
    )
    .text
    .style!
    .color!;

/// The expressive fast-spatial spring's peak, from 0 to 1.
double _fastSpatialPeak() {
  final spring = SpringSimulation(Springs.expressiveFastSpatial, 0, 1, 0);
  var peak = 0.0;
  for (var t = 0.0; t < 1; t += 0.001) {
    peak = math.max(peak, spring.x(t));
  }
  return peak;
}

/// Pumps frames until the animations end, recording [measure] each frame.
Future<List<double>> _record(
  WidgetTester tester,
  double Function() measure,
) async {
  final values = <double>[];
  for (var frame = 0; frame < 120; frame++) {
    await tester.pump(const Duration(milliseconds: 8));
    values.add(measure());
    if (!tester.binding.hasScheduledFrame) break;
  }
  return values;
}

void main() {
  group('defaults', () {
    test('match FloatingToolbarTokens and FloatingToolbarDefaults', () {
      expect(M3EFloatingToolbarDefaults.containerSize, 64);
      expect(M3EFloatingToolbarDefaults.screenOffset, 16);
      expect(M3EFloatingToolbarDefaults.containerExpandedElevation, 0);
      expect(M3EFloatingToolbarDefaults.containerCollapsedElevation, 0);
      expect(M3EFloatingToolbarDefaults.containerExpandedElevationWithFab, 1);
      expect(M3EFloatingToolbarDefaults.containerCollapsedElevationWithFab, 0);
      expect(M3EFloatingToolbarDefaults.containerShape, const StadiumBorder());
      expect(
        M3EFloatingToolbarDefaults.contentPadding,
        const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 8),
      );
      expect(M3EFloatingToolbarDefaults.scrollDistanceThreshold, 40);
    });

    testWidgets('animationSpec is the theme\'s fast spatial spring', (
      tester,
    ) async {
      late SpringDescription byDefault;
      late SpringDescription standard;
      await tester.pumpWidget(
        MaterialApp(
          theme: _theme,
          home: Builder(
            builder: (context) {
              byDefault = M3EFloatingToolbarDefaults.animationSpec(context);
              return Theme(
                data: M3ETheme.light(
                  useDynamicColor: false,
                  motionScheme: M3EMotionScheme.standard,
                ),
                child: Builder(
                  builder: (context) {
                    standard = M3EFloatingToolbarDefaults.animationSpec(
                      context,
                    );
                    return const SizedBox();
                  },
                ),
              );
            },
          ),
        ),
      );
      expect(byDefault, Springs.expressiveFastSpatial);
      expect(standard, Springs.standardFastSpatial);
    });

    test('standard and vibrant colors take their roles', () {
      expect(
        M3EFloatingToolbarDefaults.standardFloatingToolbarColors(_scheme),
        M3EFloatingToolbarColors(
          toolbarContainerColor: _scheme.surfaceContainer,
          toolbarContentColor: _scheme.onSurface,
          fabContainerColor: _scheme.primaryContainer,
          fabContentColor: _scheme.onPrimaryContainer,
        ),
      );
      expect(
        M3EFloatingToolbarDefaults.vibrantFloatingToolbarColors(_scheme),
        M3EFloatingToolbarColors(
          toolbarContainerColor: _scheme.primaryContainer,
          toolbarContentColor: _scheme.onPrimaryContainer,
          fabContainerColor: _scheme.tertiaryContainer,
          fabContentColor: _scheme.onTertiaryContainer,
        ),
      );
      final custom = M3EFloatingToolbarDefaults.standardFloatingToolbarColors(
        _scheme,
        fabContainerColor: const Color(0xFF123456),
      );
      expect(custom.fabContainerColor, const Color(0xFF123456));
      expect(custom.toolbarContainerColor, _scheme.surfaceContainer);
      expect(
        custom.copyWith(toolbarContentColor: const Color(0xFF654321)),
        isNot(custom),
      );
    });
  });

  group('horizontal toolbar', () {
    testWidgets('is 64 high with 8 around its content, fully rounded, in '
        'the standard colors, the extra groups hidden while collapsed', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_horizontal(false)));

      final toolbar = tester.getRect(_toolbar);
      final edit = tester.getRect(_iconButton(Icons.edit));
      final share = tester.getRect(_iconButton(Icons.share));
      expect(toolbar.height, 64);
      expect(toolbar.width, 8 + edit.width + share.width + 8);
      expect(edit.topLeft, toolbar.topLeft + const Offset(8, 8));
      expect(share.left, edit.right);
      // Centred at the bottom, 16 above the screen's edge.
      expect(toolbar.bottom, _screen.height - 16);
      expect(toolbar.center.dx, _screen.width / 2);

      final container = _container(tester);
      expect(container.color, _scheme.surfaceContainer);
      expect(container.elevation, 0);
      expect(
        (container.clipper as ShapeBorderClipper).shape,
        const StadiumBorder(),
      );
      expect(_iconColor(tester, Icons.edit), _scheme.onSurface);

      expect(find.byIcon(Icons.undo), findsNothing);
      expect(find.byIcon(Icons.redo), findsNothing);
    });

    testWidgets('expanded, the leading group sits before the content and '
        'the trailing one after it', (tester) async {
      await tester.pumpWidget(_app(_horizontal(true)));

      final toolbar = tester.getRect(_toolbar);
      final undo = tester.getRect(_iconButton(Icons.undo));
      final edit = tester.getRect(_iconButton(Icons.edit));
      final redo = tester.getRect(_iconButton(Icons.redo));
      expect(toolbar.width, 8 + 4 * 48 + 8);
      expect(undo.left, toolbar.left + 8);
      expect(edit.left, undo.right);
      expect(redo.right, toolbar.right - 8);
      expect(_iconColor(tester, Icons.undo), _scheme.onSurface);
    });

    testWidgets('expanding springs the groups open on the expressive '
        'fast-spatial spring: leading from its start, trailing from its end', (
      tester,
    ) async {
      final expanded = ValueNotifier(false);
      addTearDown(expanded.dispose);
      await tester.pumpWidget(_app(_listening(expanded, _horizontal)));

      expanded.value = true;
      await tester.pump();
      final widths = <double>[];
      var sawLeadingPinnedLeft = false;
      var sawTrailingPinnedRight = false;
      for (var frame = 0; frame < 120; frame++) {
        await tester.pump(const Duration(milliseconds: 8));
        final box = tester.getRect(_expandBox(Icons.undo));
        final undo = tester.getRect(_iconButton(Icons.undo));
        final redoBox = tester.getRect(_expandBox(Icons.redo));
        final redo = tester.getRect(_iconButton(Icons.redo));
        widths.add(box.width);
        if (box.width > 1 && box.width < 47) {
          expect(undo.left, closeTo(box.left, 1e-6));
          expect(redo.right, closeTo(redoBox.right, 1e-6));
          sawLeadingPinnedLeft = true;
          sawTrailingPinnedRight = true;
        }
        if (!tester.binding.hasScheduledFrame) break;
      }
      expect(sawLeadingPinnedLeft, isTrue);
      expect(sawTrailingPinnedRight, isTrue);
      // The spring overshoots by its damping ratio's peak, then settles.
      expect(widths.reduce(math.max), closeTo(48 * _fastSpatialPeak(), 0.5));
      expect(widths.last, 48);
      expect(tester.getSize(_toolbar).width, 8 + 4 * 48 + 8);
    });

    testWidgets('collapsing shrinks the groups towards the content, then '
        'removes them', (tester) async {
      final expanded = ValueNotifier(true);
      addTearDown(expanded.dispose);
      await tester.pumpWidget(_app(_listening(expanded, _horizontal)));

      expanded.value = false;
      await tester.pump();
      var sawMidway = false;
      for (var frame = 0; frame < 120; frame++) {
        await tester.pump(const Duration(milliseconds: 8));
        if (find.byIcon(Icons.undo).evaluate().isEmpty) break;
        final box = tester.getRect(_expandBox(Icons.undo));
        if (box.width > 1 && box.width < 47) {
          // Leading shrinks towards its end, trailing towards its start.
          expect(
            tester.getRect(_iconButton(Icons.undo)).right,
            closeTo(box.right, 1e-6),
          );
          expect(
            tester.getRect(_iconButton(Icons.redo)).left,
            closeTo(tester.getRect(_expandBox(Icons.redo)).left, 1e-6),
          );
          sawMidway = true;
        }
      }
      expect(sawMidway, isTrue);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.undo), findsNothing);
      expect(find.byIcon(Icons.redo), findsNothing);
      expect(tester.getSize(_toolbar).width, 8 + 2 * 48 + 8);
    });

    testWidgets('right-to-left mirrors the row; the groups still reveal '
        'from their left, as Compose aligns them left-to-right', (
      tester,
    ) async {
      final expanded = ValueNotifier(false);
      addTearDown(expanded.dispose);
      await tester.pumpWidget(
        _app(
          _listening(expanded, _horizontal),
          textDirection: TextDirection.rtl,
        ),
      );

      expanded.value = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 24));
      final box = tester.getRect(_expandBox(Icons.undo));
      expect(box.width, inExclusiveRange(1, 47));
      expect(
        tester.getRect(_iconButton(Icons.undo)).left,
        closeTo(box.left, 1e-6),
      );

      await tester.pumpAndSettle();
      final undo = tester.getRect(_iconButton(Icons.undo));
      final edit = tester.getRect(_iconButton(Icons.edit));
      final redo = tester.getRect(_iconButton(Icons.redo));
      expect(undo.left, greaterThan(edit.left));
      expect(redo.right, lessThan(edit.left));
    });

    testWidgets('reduced motion jumps to the end state', (tester) async {
      final expanded = ValueNotifier(false);
      addTearDown(expanded.dispose);
      await tester.pumpWidget(
        _app(_listening(expanded, _horizontal), disableAnimations: true),
      );

      expanded.value = true;
      await tester.pump();
      expect(tester.getSize(_toolbar).width, 8 + 4 * 48 + 8);
      expect(tester.binding.hasScheduledFrame, isFalse);

      expanded.value = false;
      await tester.pump();
      expect(find.byIcon(Icons.undo), findsNothing);
      expect(tester.getSize(_toolbar).width, 8 + 2 * 48 + 8);
    });

    testWidgets('the shadow springs between the collapsed and expanded '
        'elevations', (tester) async {
      final expanded = ValueNotifier(false);
      addTearDown(expanded.dispose);
      await tester.pumpWidget(
        _app(
          _listening(
            expanded,
            (value) => _horizontal(value, expandedShadowElevation: 6),
          ),
        ),
      );
      expect(_container(tester).elevation, 0);

      expanded.value = true;
      await tester.pump();
      final elevations = await _record(
        tester,
        () => _container(tester).elevation,
      );
      expect(elevations.reduce(math.max), greaterThan(6));
      expect(elevations.last, 6);
    });

    testWidgets('vibrant colors: a primaryContainer toolbar with '
        'onPrimaryContainer content', (tester) async {
      await tester.pumpWidget(
        _app(
          _horizontal(
            true,
            colors: M3EFloatingToolbarDefaults.vibrantFloatingToolbarColors(
              _scheme,
            ),
          ),
        ),
      );
      expect(_container(tester).color, _scheme.primaryContainer);
      expect(_iconColor(tester, Icons.edit), _scheme.onPrimaryContainer);
      expect(_iconColor(tester, Icons.undo), _scheme.onPrimaryContainer);
    });

    testWidgets('meets the tap target, label and contrast guidelines', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(_horizontal(true)));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });

  group('vertical toolbar', () {
    testWidgets('is 64 wide; the leading group sits above and reveals from '
        'its bottom, the trailing one below from its top', (tester) async {
      final expanded = ValueNotifier(false);
      addTearDown(expanded.dispose);
      await tester.pumpWidget(
        _app(
          _listening(
            expanded,
            (value) => M3EVerticalFloatingToolbar(
              expanded: value,
              leadingChildren: [_button(Icons.undo, 'Undo')],
              trailingChildren: [_button(Icons.redo, 'Redo')],
              children: [_button(Icons.edit, 'Edit')],
            ),
          ),
          alignment: AlignmentDirectional.centerEnd,
        ),
      );
      var toolbar = tester.getRect(_toolbar);
      expect(toolbar.width, 64);
      expect(toolbar.height, 8 + 48 + 8);
      expect(toolbar.right, _screen.width - 16);

      expanded.value = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 24));
      final leadingBox = tester.getRect(_expandBox(Icons.undo));
      final trailingBox = tester.getRect(_expandBox(Icons.redo));
      expect(leadingBox.height, inExclusiveRange(1, 47));
      expect(
        tester.getRect(_iconButton(Icons.undo)).bottom,
        closeTo(leadingBox.bottom, 1e-6),
      );
      expect(
        tester.getRect(_iconButton(Icons.redo)).top,
        closeTo(trailingBox.top, 1e-6),
      );

      await tester.pumpAndSettle();
      toolbar = tester.getRect(_toolbar);
      expect(toolbar.height, 8 + 3 * 48 + 8);
      expect(
        tester.getRect(_iconButton(Icons.undo)).bottom,
        tester.getRect(_iconButton(Icons.edit)).top,
      );
      expect(
        tester.getRect(_iconButton(Icons.redo)).top,
        tester.getRect(_iconButton(Icons.edit)).bottom,
      );
    });
  });

  group('toolbar with a floating action button', () {
    testWidgets('collapsed: only the 80 button, at the end; the layout keeps '
        'the expanded size', (tester) async {
      await tester.pumpWidget(_app(_withFab(false)));

      final layout = tester.getRect(_toolbar);
      final fab = tester.getRect(find.byType(M3EFloatingToolbarFab));
      // 8 + two 48dp buttons + 8, the 8 gap, and the expanded 56dp button.
      expect(layout.size, const Size(112 + 8 + 56, 80));
      expect(fab.size, const Size(80, 80));
      expect(fab.right, layout.right);
      expect(fab.top, layout.top);
      expect(tester.getSize(_fabToolbarBox).width, 0);
      expect(layout.bottom, _screen.height - 16);
    });

    testWidgets('expanded: the toolbar beside a 56 button, 8 apart, both '
        'centred across', (tester) async {
      await tester.pumpWidget(_app(_withFab(true)));

      final layout = tester.getRect(_toolbar);
      final fab = tester.getRect(find.byType(M3EFloatingToolbarFab));
      final toolbar = tester.getRect(_fabToolbarBox);
      expect(fab.size, const Size(56, 56));
      expect(fab.right, layout.right);
      expect(fab.center.dy, layout.center.dy);
      expect(toolbar.size, const Size(112, 64));
      expect(toolbar.left, layout.left);
      expect(fab.left - toolbar.right, 8);
      expect(toolbar.center.dy, layout.center.dy);
      expect(
        tester.getRect(_iconButton(Icons.edit)).topLeft,
        toolbar.topLeft + const Offset(8, 8),
      );
    });

    testWidgets('the button shrinks on the fast-spatial spring, past 56, '
        'as the toolbar grows from its end', (tester) async {
      final expanded = ValueNotifier(false);
      addTearDown(expanded.dispose);
      await tester.pumpWidget(_app(_listening(expanded, _withFab)));
      final layout = tester.getRect(_toolbar);

      expanded.value = true;
      await tester.pump();
      final sizes = <double>[];
      for (var frame = 0; frame < 120; frame++) {
        await tester.pump(const Duration(milliseconds: 8));
        final fab = tester.getSize(find.byType(M3EFloatingToolbarFab)).width;
        final toolbar = tester.getRect(_fabToolbarBox);
        sizes.add(fab);
        // The progress sets both: the button 80 to 56, the toolbar's width
        // up to its full 112, its end pinned 8 + 56 from the layout's end.
        final progress = (80 - fab) / 24;
        expect(toolbar.width, closeTo(math.min(112, 112 * progress), 0.5));
        expect(toolbar.right, closeTo(layout.right - 56 - 8, 1e-9));
        if (!tester.binding.hasScheduledFrame) break;
      }
      final peak = _fastSpatialPeak();
      expect(sizes.reduce(math.min), closeTo(80 - 24 * peak, 0.5));
      expect(sizes.last, 56);
    });

    testWidgets('at the start, and mirrored right-to-left', (tester) async {
      await tester.pumpWidget(_app(_withFab(true, fabAtStart: true)));
      var layout = tester.getRect(_toolbar);
      var fab = tester.getRect(find.byType(M3EFloatingToolbarFab));
      var toolbar = tester.getRect(_fabToolbarBox);
      expect(fab.left, layout.left);
      expect(toolbar.left - fab.right, 8);
      expect(toolbar.right, layout.right);

      await tester.pumpWidget(
        _app(_withFab(true), textDirection: TextDirection.rtl),
      );
      layout = tester.getRect(_toolbar);
      fab = tester.getRect(find.byType(M3EFloatingToolbarFab));
      toolbar = tester.getRect(_fabToolbarBox);
      expect(fab.left, layout.left);
      expect(toolbar.right, layout.right);
      expect(toolbar.left - fab.right, 8);
    });

    testWidgets('vertical: 80 wide, the button below by default and above '
        'when asked', (tester) async {
      await tester.pumpWidget(
        _app(
          _withFab(true, axis: Axis.vertical),
          alignment: AlignmentDirectional.centerEnd,
        ),
      );
      var layout = tester.getRect(_toolbar);
      var fab = tester.getRect(find.byType(M3EFloatingToolbarFab));
      var toolbar = tester.getRect(_fabToolbarBox);
      expect(layout.size, const Size(80, 112 + 8 + 56));
      expect(fab.size, const Size(56, 56));
      expect(fab.bottom, layout.bottom);
      expect(fab.center.dx, layout.center.dx);
      expect(toolbar.size, const Size(64, 112));
      expect(toolbar.top, layout.top);
      expect(fab.top - toolbar.bottom, 8);

      await tester.pumpWidget(
        _app(
          _withFab(false, axis: Axis.vertical, fabAtStart: true),
          alignment: AlignmentDirectional.centerEnd,
        ),
      );
      await tester.pumpAndSettle();
      layout = tester.getRect(_toolbar);
      fab = tester.getRect(find.byType(M3EFloatingToolbarFab));
      toolbar = tester.getRect(_fabToolbarBox);
      expect(fab.size, const Size(80, 80));
      expect(fab.top, layout.top);
      expect(toolbar.height, 0);
    });

    testWidgets('the toolbar is filled with its container color, clipped '
        'to its shape, and its shadow follows the progress to Level1', (
      tester,
    ) async {
      final expanded = ValueNotifier(false);
      addTearDown(expanded.dispose);
      await tester.pumpWidget(_app(_listening(expanded, _withFab)));
      final layout = find.descendant(
        of: _toolbar,
        matching: _byTypeName('_ToolbarWithFabLayout'),
      );
      expect(tester.renderObject(layout), isNot(paints..shadow()));

      expanded.value = true;
      await tester.pumpAndSettle();
      final toolbar = tester.getRect(_fabToolbarBox);
      final origin = tester.getTopLeft(layout);
      expect(
        tester.renderObject(layout),
        paints
          ..shadow(elevation: 1)
          ..path(
            color: _scheme.surfaceContainer,
            includes: [toolbar.center - origin],
            excludes: [toolbar.topLeft - origin + const Offset(1, 1)],
          ),
      );
    });

    testWidgets('the buttons: standard primaryContainer and vibrant '
        'tertiaryContainer, 16 corners, a Level2 shadow rising to Level3 on '
        'hover', (tester) async {
      await tester.pumpWidget(_app(_withFab(true)));
      Material fabMaterial() => tester.widget<Material>(
        find
            .descendant(
              of: find.byType(M3EFloatingToolbarFab),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(fabMaterial().color, _scheme.primaryContainer);
      expect(_iconColor(tester, Icons.add), _scheme.onPrimaryContainer);
      expect(
        fabMaterial().shape,
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      );
      expect(fabMaterial().elevation, 3);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byType(M3EFloatingToolbarFab)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(fabMaterial().elevation, inExclusiveRange(3, 6));
      await tester.pumpAndSettle();
      expect(fabMaterial().elevation, 6);
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(fabMaterial().elevation, 3);

      await tester.pumpWidget(_app(_withFab(true, vibrant: true)));
      await tester.pumpAndSettle();
      expect(fabMaterial().color, _scheme.tertiaryContainer);
      expect(_iconColor(tester, Icons.add), _scheme.onTertiaryContainer);
      expect(
        _container2Color(tester).toARGB32(),
        _scheme.primaryContainer.toARGB32(),
      );
    });

    testWidgets('reduced motion jumps to the end state', (tester) async {
      final expanded = ValueNotifier(false);
      addTearDown(expanded.dispose);
      await tester.pumpWidget(
        _app(_listening(expanded, _withFab), disableAnimations: true),
      );
      expanded.value = true;
      await tester.pump();
      expect(tester.getSize(find.byType(M3EFloatingToolbarFab)).width, 56);
      expect(tester.getSize(_fabToolbarBox).width, 112);
      // One more frame, for the toolbar's scroll view to take its new
      // size; no animation runs.
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(tester.getSize(find.byType(M3EFloatingToolbarFab)).width, 56);
    });

    testWidgets('keyboard: Tab reaches the toolbar buttons and the button, '
        'which Enter presses', (tester) async {
      var presses = 0;
      await tester.pumpWidget(_app(_withFab(true, onFab: () => presses++)));

      final focused = <String>[];
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final focus = FocusManager.instance.primaryFocus!;
        final context = focus.context!;
        final fab = context
            .findAncestorWidgetOfExactType<M3EFloatingToolbarFab>();
        final tooltip = context.findAncestorWidgetOfExactType<Tooltip>();
        focused.add(fab != null ? 'fab' : tooltip?.message ?? '?');
      }
      expect(focused, ['Edit', 'Share', 'fab']);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(presses, 1);
    });

    testWidgets('meets the tap target, label and contrast guidelines', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(_withFab(true, vibrant: true)));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      await tester.pumpWidget(_app(_withFab(false)));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  });

  group('accessibility', () {
    const collapse = CustomSemanticsAction(label: 'Collapse toolbar');
    const expand = CustomSemanticsAction(label: 'Expand toolbar');

    List<int> actionsOf(WidgetTester tester, String name) =>
        _data(name).customSemanticsActionIds ?? const [];

    testWidgets('touch exploration keeps the toolbar expanded; each content '
        'button offers to collapse it, and then to expand it again', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(_horizontal(false), accessibleNavigation: true),
      );
      expect(find.byIcon(Icons.undo), findsOneWidget);

      final collapseId = CustomSemanticsAction.getIdentifier(collapse);
      final expandId = CustomSemanticsAction.getIdentifier(expand);
      expect(actionsOf(tester, 'Edit'), [collapseId]);
      expect(actionsOf(tester, 'Share'), [collapseId]);
      // The leading and trailing groups do not carry it, as upstream.
      expect(actionsOf(tester, 'Undo'), isEmpty);
      final edit = _data('Edit');
      expect(edit.flagsCollection.isButton, isTrue);
      expect(edit.hasAction(SemanticsAction.tap), isTrue);

      tester.semantics.customAction(_named('Edit'), collapse);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.undo), findsNothing);
      expect(actionsOf(tester, 'Edit'), [expandId]);

      tester.semantics.customAction(_named('Edit'), expand);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.undo), findsOneWidget);
      handle.dispose();
    });

    testWidgets('beside a button, the button carries the action, and a '
        'collapsed toolbar has neither semantics nor focus', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(_withFab(false)));
      await tester.pumpAndSettle();

      final fab = _data('Add');
      expect(fab.flagsCollection.isButton, isTrue);
      expect(fab.hasAction(SemanticsAction.tap), isTrue);
      expect(fab.customSemanticsActionIds, [
        CustomSemanticsAction.getIdentifier(expand),
      ]);
      expect(_named('Edit'), findsNothing);
      expect(
        Focus.of(tester.element(find.byIcon(Icons.edit))).canRequestFocus,
        isFalse,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        FocusManager.instance.primaryFocus!.context!
            .findAncestorWidgetOfExactType<M3EFloatingToolbarFab>(),
        isNotNull,
      );
      handle.dispose();
    });

    testWidgets('a content child holding several buttons keeps a node for '
        'each, in a node of its own that carries the action', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          M3EHorizontalFloatingToolbar(
            expanded: true,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _button(Icons.undo, 'Undo'),
                  _button(Icons.redo, 'Redo'),
                ],
              ),
              _button(Icons.edit, 'Edit'),
            ],
          ),
        ),
      );
      final collapseId = CustomSemanticsAction.getIdentifier(collapse);
      final undo = _named('Undo').evaluate().single;
      final redo = _named('Redo').evaluate().single;
      expect(undo, isNot(same(redo)));
      for (final button in [undo, redo]) {
        final data = button.getSemanticsData();
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.hasAction(SemanticsAction.tap), isTrue);
      }
      // Both buttons sit in the group's node, which carries the action.
      final group = undo.parent!;
      expect(redo.parent, same(group));
      expect(group.getSemanticsData().customSemanticsActionIds, [collapseId]);
      // A single button still carries it in its own node.
      expect(actionsOf(tester, 'Edit'), [collapseId]);

      tester.semantics.customAction(
        find.semantics.byPredicate((node) => identical(node, group)),
        collapse,
      );
      await tester.pumpAndSettle();
      expect(_data('Edit').customSemanticsActionIds, [
        CustomSemanticsAction.getIdentifier(expand),
      ]);
      handle.dispose();
    });

    testWidgets('a single button behind a tooltip, semantics or a key still '
        'carries the action in its own node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          M3EHorizontalFloatingToolbar(
            expanded: true,
            children: [
              Tooltip(
                message: 'Undo',
                child: IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.undo),
                ),
              ),
              KeyedSubtree(
                key: const ValueKey('redo'),
                child: Semantics(
                  label: 'Redo',
                  child: FilledButton(
                    onPressed: () {},
                    child: const Icon(Icons.redo),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      final collapseId = CustomSemanticsAction.getIdentifier(collapse);
      for (final name in ['Undo', 'Redo']) {
        final data = _data(name);
        expect(data.flagsCollection.isButton, isTrue, reason: name);
        expect(data.customSemanticsActionIds, [collapseId], reason: name);
      }
      handle.dispose();
    });

    testWidgets('labels follow the app language', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(_horizontal(true), locale: const Locale('zh', 'TW')),
      );
      expect(actionsOf(tester, 'Edit'), [
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: '收合工具列'),
        ),
      ]);
      await tester.pumpWidget(
        _app(_horizontal(true), locale: const Locale('zh', 'CN')),
      );
      expect(actionsOf(tester, 'Edit'), [
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: '收起工具栏'),
        ),
      ]);
      handle.dispose();
    });
  });

  group('exit-always scroll behavior', () {
    late M3EFloatingToolbarScrollBehavior behavior;
    late ScrollController controller;

    setUp(() {
      controller = ScrollController();
    });

    tearDown(() {
      controller.dispose();
      behavior.dispose();
    });

    Widget list() => NotificationListener<ScrollNotification>(
      onNotification: behavior.handleScrollNotification,
      child: ListView(
        controller: controller,
        children: [
          for (var i = 0; i < 60; i++)
            SizedBox(height: 100, child: Text('Row $i')),
        ],
      ),
    );

    /// Drags the list by [dy] slowly, so it does not fling, and holds before
    /// lifting.
    Future<void> slowDrag(
      WidgetTester tester,
      double dy, {
      bool lift = true,
    }) async {
      final start = controller.offset;
      final gesture = await tester.startGesture(const Offset(400, 200));
      await gesture.moveBy(Offset(0, dy.sign * kDragSlopDefault));
      await tester.pump(const Duration(milliseconds: 100));
      // The list takes the slop too; the rest makes up [dy].
      final rest = dy + (controller.offset - start);
      const steps = 10;
      for (var i = 0; i < steps; i++) {
        await gesture.moveBy(Offset(0, rest / steps));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(seconds: 1));
      if (lift) await gesture.up();
    }

    testWidgets('pulling the content up moves the toolbar down by as much, '
        'until it has left the screen; pulling it down brings it back', (
      tester,
    ) async {
      behavior = M3EFloatingToolbarScrollBehavior.exitAlways(
        exitDirection: M3EFloatingToolbarExitDirection.bottom,
      );
      await tester.pumpWidget(
        _app(_horizontal(true, scrollBehavior: behavior), body: list()),
      );
      final resting = tester.getRect(_moving);
      // The rest of the screen below its top.
      final limit = _screen.height - resting.top;

      final gesture = await tester.startGesture(const Offset(400, 200));
      await gesture.moveBy(const Offset(0, -kDragSlopDefault));
      await gesture.moveBy(const Offset(0, -10));
      await tester.pump();
      final scrolled = controller.offset;
      expect(scrolled, inExclusiveRange(0, limit));
      expect(behavior.state.offset, -scrolled);
      expect(behavior.state.offsetLimit, -limit);
      expect(behavior.state.contentOffset, -scrolled);
      expect(tester.getRect(_moving), resting.shift(Offset(0, scrolled)));
      // The layout itself stays: only the painting moves.
      expect(tester.getRect(_toolbar), resting);

      await gesture.moveBy(const Offset(0, -200));
      await tester.pump();
      expect(behavior.state.offset, -limit);
      expect(tester.getRect(_moving).top, _screen.height);

      await gesture.moveBy(const Offset(0, 40));
      await tester.pump();
      expect(behavior.state.offset, -limit + 40);
      expect(tester.getRect(_moving).top, _screen.height - 40);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a scroll ending with the toolbar partly hidden springs it '
        'to the nearer end on the theme\'s default effects spring', (
      tester,
    ) async {
      behavior = M3EFloatingToolbarScrollBehavior.exitAlways(
        exitDirection: M3EFloatingToolbarExitDirection.bottom,
      );
      // None given: the theme's default effects spring.
      expect(behavior.snapAnimationSpec, isNull);
      await tester.pumpWidget(
        _app(_horizontal(true, scrollBehavior: behavior), body: list()),
      );
      final resting = tester.getRect(_moving);
      final limit = _screen.height - resting.top; // 80

      // A third of the way: back to shown.
      await slowDrag(tester, -limit / 3);
      expect(behavior.state.offset, closeTo(-limit / 3, 0.01));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(behavior.state.offset, inExclusiveRange(-limit / 3, 0));
      await tester.pumpAndSettle();
      expect(behavior.state.offset, 0);
      expect(tester.getRect(_moving), resting);

      // Two thirds of the way: on to hidden.
      await slowDrag(tester, -limit * 2 / 3);
      expect(behavior.state.offset, closeTo(-limit * 2 / 3, 0.01));
      await tester.pumpAndSettle();
      expect(behavior.state.offset, -limit);
      expect(tester.getRect(_moving).top, _screen.height);
    });

    testWidgets('dragging the toolbar itself moves it; a fling down hides '
        'it', (tester) async {
      behavior = M3EFloatingToolbarScrollBehavior.exitAlways(
        exitDirection: M3EFloatingToolbarExitDirection.bottom,
      );
      await tester.pumpWidget(
        _app(_horizontal(true, scrollBehavior: behavior), body: list()),
      );
      final resting = tester.getRect(_toolbar);
      final limit = _screen.height - resting.top;

      final gesture = await tester.startGesture(resting.center);
      await gesture.moveBy(const Offset(0, kDragSlopDefault));
      await gesture.moveBy(const Offset(0, 10));
      await tester.pump();
      expect(behavior.state.offset, -10);
      expect(tester.getRect(_moving), resting.shift(const Offset(0, 10)));
      await gesture.up();
      await tester.pumpAndSettle();
      // Released an eighth of the way: back to shown.
      expect(behavior.state.offset, 0);

      // Moved about 40 (half way), then flung down.
      await tester.fling(find.byIcon(Icons.edit), const Offset(0, 60), 1000);
      expect(behavior.state.offset, inExclusiveRange(-limit, -limit / 4));
      await tester.pumpAndSettle();
      expect(behavior.state.offset, -limit);
      expect(controller.offset, 0);
    });

    /// Flings the toolbar down and stops two frames into its settling, with
    /// the toolbar partly hidden.
    Future<void> flingPartway(WidgetTester tester) async {
      await tester.fling(find.byIcon(Icons.edit), const Offset(0, 60), 600);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 16));
      expect(
        behavior.state.offset,
        inExclusiveRange(behavior.state.offsetLimit, 0),
      );
    }

    testWidgets('removing the toolbar while it settles stops the settling', (
      tester,
    ) async {
      behavior = M3EFloatingToolbarScrollBehavior.exitAlways(
        exitDirection: M3EFloatingToolbarExitDirection.bottom,
      );
      final shown = ValueNotifier(true);
      addTearDown(shown.dispose);
      await tester.pumpWidget(
        _app(
          _listening(
            shown,
            (shown) => shown
                ? M3EHorizontalFloatingToolbar(
                    expanded: true,
                    scrollBehavior: behavior,
                    children: [_button(Icons.edit, 'Edit')],
                  )
                : const SizedBox.shrink(),
          ),
        ),
      );
      await flingPartway(tester);

      shown.value = false;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull);
      expect(_toolbar, findsNothing);
      // Upstream cancels the settling with the toolbar's scope: the offset
      // stays where it was.
      final offset = behavior.state.offset;
      await tester.pumpAndSettle();
      expect(behavior.state.offset, offset);
    });

    testWidgets('turning touch exploration on while the toolbar settles '
        'stops the settling', (tester) async {
      behavior = M3EFloatingToolbarScrollBehavior.exitAlways(
        exitDirection: M3EFloatingToolbarExitDirection.bottom,
      );
      final touchExploration = ValueNotifier(false);
      addTearDown(touchExploration.dispose);
      await tester.pumpWidget(
        ValueListenableBuilder<bool>(
          valueListenable: touchExploration,
          builder: (context, value, _) => _app(
            M3EHorizontalFloatingToolbar(
              expanded: true,
              scrollBehavior: behavior,
              children: [_button(Icons.edit, 'Edit')],
            ),
            accessibleNavigation: value,
          ),
        ),
      );
      await flingPartway(tester);

      touchExploration.value = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull);
      // The behavior is off: the toolbar sits at its place.
      final offset = behavior.state.offset;
      await tester.pumpAndSettle();
      expect(behavior.state.offset, offset);
      expect(tester.getRect(_moving).bottom, _screen.height - 16);
    });

    testWidgets('an offscreen toolbar takes no keyboard focus', (tester) async {
      behavior = M3EFloatingToolbarScrollBehavior.exitAlways(
        exitDirection: M3EFloatingToolbarExitDirection.bottom,
      );
      await tester.pumpWidget(
        _app(_horizontal(true, scrollBehavior: behavior), body: list()),
      );
      bool editFocusable() =>
          Focus.of(tester.element(find.byIcon(Icons.edit))).canRequestFocus;
      final excluded = find.descendant(
        of: _toolbar,
        matching: find.byWidgetPredicate(
          (widget) => widget is ExcludeFocus && widget.excluding,
        ),
      );
      expect(excluded, findsNothing);
      expect(editFocusable(), isTrue);

      behavior.state.offset = -10;
      await tester.pump();
      expect(excluded, findsOneWidget);
      expect(editFocusable(), isFalse);

      behavior.state.offset = 0;
      await tester.pump();
      expect(excluded, findsNothing);
      expect(editFocusable(), isTrue);
    });

    testWidgets('exits towards the end: left in right-to-left layouts', (
      tester,
    ) async {
      behavior = M3EFloatingToolbarScrollBehavior.exitAlways(
        exitDirection: M3EFloatingToolbarExitDirection.end,
      );
      await tester.pumpWidget(
        _app(
          M3EVerticalFloatingToolbar(
            expanded: true,
            scrollBehavior: behavior,
            children: [_button(Icons.edit, 'Edit')],
          ),
          body: list(),
          alignment: AlignmentDirectional.centerEnd,
          textDirection: TextDirection.rtl,
        ),
      );
      final resting = tester.getRect(_moving);
      expect(resting.left, 16);

      final gesture = await tester.startGesture(const Offset(400, 300));
      await gesture.moveBy(const Offset(0, -kDragSlopDefault));
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump();
      expect(behavior.state.offsetLimit, -resting.right);
      expect(behavior.state.offset, lessThan(0));
      expect(
        tester.getRect(_moving),
        resting.shift(Offset(behavior.state.offset, 0)),
      );
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('horizontal scrolling leaves it be; touch exploration turns '
        'it off', (tester) async {
      behavior = M3EFloatingToolbarScrollBehavior.exitAlways(
        exitDirection: M3EFloatingToolbarExitDirection.bottom,
      );
      final horizontal = ScrollController();
      addTearDown(horizontal.dispose);
      await tester.pumpWidget(
        _app(
          _horizontal(true, scrollBehavior: behavior),
          body: NotificationListener<ScrollNotification>(
            onNotification: behavior.handleScrollNotification,
            child: ListView(
              controller: horizontal,
              scrollDirection: Axis.horizontal,
              children: [
                for (var i = 0; i < 30; i++) const SizedBox(width: 100),
              ],
            ),
          ),
        ),
      );
      final resting = tester.getRect(_moving);
      await tester.drag(find.byType(ListView), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(horizontal.offset, greaterThan(0));
      expect(behavior.state.offset, 0);
      expect(tester.getRect(_moving), resting);

      behavior.state.offset = -30;
      await tester.pumpWidget(
        _app(
          _horizontal(true, scrollBehavior: behavior),
          body: list(),
          accessibleNavigation: true,
        ),
      );
      expect(tester.getRect(_moving), resting);
      await tester.drag(find.byIcon(Icons.edit), const Offset(0, 50));
      await tester.pumpAndSettle();
      expect(behavior.state.offset, -30);
    });

    testWidgets('reduced motion settles without animating', (tester) async {
      behavior = M3EFloatingToolbarScrollBehavior.exitAlways(
        exitDirection: M3EFloatingToolbarExitDirection.bottom,
      );
      await tester.pumpWidget(
        _app(
          _horizontal(true, scrollBehavior: behavior),
          body: list(),
          disableAnimations: true,
        ),
      );
      final limit = _screen.height - tester.getRect(_moving).top;
      await slowDrag(tester, -limit * 2 / 3);
      await tester.pump();
      expect(behavior.state.offset, -limit);
    });

    testWidgets('a toolbar with a button moves as a whole', (tester) async {
      behavior = M3EFloatingToolbarScrollBehavior.exitAlways(
        exitDirection: M3EFloatingToolbarExitDirection.bottom,
      );
      await tester.pumpWidget(
        _app(_withFab(true, scrollBehavior: behavior), body: list()),
      );
      final resting = tester.getRect(_moving);
      final fab = tester.getRect(find.byType(M3EFloatingToolbarFab));
      final gesture = await tester.startGesture(const Offset(400, 200));
      await gesture.moveBy(const Offset(0, -kDragSlopDefault));
      await gesture.moveBy(const Offset(0, -5));
      await tester.pump();
      final moved = Offset(0, -behavior.state.offset);
      expect(moved.dy, greaterThan(0));
      expect(tester.getRect(_moving), resting.shift(moved));
      expect(
        tester.getRect(find.byType(M3EFloatingToolbarFab)),
        fab.shift(moved),
      );
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

  group('vertical nested scroll', () {
    testWidgets('collapses after 40 of scrolling down the content and '
        'expands after 40 back', (tester) async {
      final events = <String>[];
      final expanded = ValueNotifier(true);
      addTearDown(expanded.dispose);
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          _listening(expanded, _withFab),
          alignment: AlignmentDirectional.bottomEnd,
          body: ValueListenableBuilder<bool>(
            valueListenable: expanded,
            builder: (context, value, child) =>
                M3EFloatingToolbarVerticalNestedScroll(
                  expanded: value,
                  onExpand: () {
                    events.add('expand');
                    expanded.value = true;
                  },
                  onCollapse: () {
                    events.add('collapse');
                    expanded.value = false;
                  },
                  child: child!,
                ),
            child: ListView(
              controller: controller,
              children: [
                for (var i = 0; i < 60; i++) const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      );

      controller.jumpTo(30);
      await tester.pump();
      expect(events, isEmpty);
      controller.jumpTo(40);
      await tester.pump();
      expect(events, ['collapse']);
      expect(expanded.value, isFalse);

      // Back by less than 40 keeps it collapsed; 40 expands it.
      controller.jumpTo(10);
      await tester.pump();
      expect(events, ['collapse']);
      controller.jumpTo(0);
      await tester.pump();
      expect(events, ['collapse', 'expand']);
      await tester.pumpAndSettle();

      // Reversed content runs the other way, and so does the threshold.
      events.clear();
      final reversed = ScrollController();
      addTearDown(reversed.dispose);
      await tester.pumpWidget(
        _app(
          const SizedBox(),
          body: M3EFloatingToolbarVerticalNestedScroll(
            expanded: true,
            onExpand: () => events.add('expand'),
            onCollapse: () => events.add('collapse'),
            child: ListView(
              controller: reversed,
              reverse: true,
              children: [
                for (var i = 0; i < 60; i++) const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      );
      reversed.jumpTo(40);
      await tester.pump();
      expect(events, ['collapse']);
    });
  });

  group('repaint', () {
    late _Neighbour neighbour;

    Future<void> pumpPage(WidgetTester tester, Widget toolbar) async {
      neighbour = _Neighbour();
      await tester.pumpWidget(
        _app(
          toolbar,
          body: CustomPaint(painter: neighbour, size: const Size(100, 100)),
        ),
      );
      await tester.pump();
    }

    testWidgets('moving with the exit-always behavior repaints only the '
        'toolbar', (tester) async {
      final scroll = M3EFloatingToolbarScrollBehavior.exitAlways(
        exitDirection: M3EFloatingToolbarExitDirection.bottom,
      );
      addTearDown(scroll.dispose);
      await pumpPage(tester, _withFab(true, scrollBehavior: scroll));
      final before = neighbour.paints;
      for (var offset = 1; offset <= 10; offset++) {
        scroll.state.offset = -offset * 4.0;
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(neighbour.paints, before);
    });

    testWidgets('the button\'s hover elevation repaints only the toolbar', (
      tester,
    ) async {
      await pumpPage(tester, _withFab(true));
      final before = neighbour.paints;
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byType(M3EFloatingToolbarFab)));
      for (var frame = 0; frame < 10; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(neighbour.paints, before);
    });

    // Not covered: expanding and collapsing. The groups and the button
    // change size, which the toolbar's parent has to lay out, as for any
    // Flutter widget whose size animates.
  });
}

/// The vibrant toolbar's fill, in the layout with a button.
Color _container2Color(WidgetTester tester) {
  final render = tester.renderObject(
    find.descendant(
      of: _toolbar,
      matching: _byTypeName('_ToolbarWithFabLayout'),
    ),
  );
  Color? fill;
  expect(
    render,
    paints..something((method, arguments) {
      if (method != #drawPath) return false;
      fill = (arguments[1] as Paint).color;
      return true;
    }),
  );
  return fill!;
}

/// Counts its paints: a stand-in for the page around the toolbar.
class _Neighbour extends CustomPainter {
  int paints = 0;

  @override
  void paint(Canvas canvas, Size size) => paints++;

  @override
  bool shouldRepaint(_Neighbour oldDelegate) => false;
}
