// The Material pictures of the guide in docs/: each of its Flutter examples,
// drawn light and dark. tools/guide_shots.py runs this file and puts the
// pictures into the pages. It is not a test of the suite (no `_test` in its
// name), and needs --dart-define=SHOTS=DIR for where to write.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'doc_snippets.dart' as main_;
import 'doc_snippets_adaptive.dart' as adaptive;
import 'doc_snippets_button_group.dart' as groups;
import 'doc_snippets_controls.dart' as controls;
import 'doc_snippets_flexible_app_bars.dart' as bars;
import 'doc_snippets_primitives.dart' as primitives;
import 'doc_snippets_split_button.dart' as split;
import 'doc_snippets_toolbar.dart' as toolbar;
import 'doc_snippets_wavy_progress.dart' as wavy;
import 'doc_snippets_wide_rail.dart' as rail;

const _out = String.fromEnvironment('SHOTS');
const _boundary = ValueKey('shot');

/// Works the example before its picture is taken.
typedef _Act = Future<void> Function(WidgetTester tester);

class _Shot {
  /// An example as high as it is, with a margin.
  const _Shot(this.name, this.build, {this.act}) : height = null, width = 400;

  /// An example that fills a page, of a phone's width and [height].
  const _Shot.page(
    this.name,
    this.build, {
    required double this.height,
    this.act,
    this.width = 400,
  });

  final String name;
  final WidgetBuilder build;
  final double? height;
  final double width;
  final _Act? act;
}

void _nothing() {}

/// Lets springs settle; an animation that never ends does not hold it up.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 60; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

_Act _tap(Finder Function() finder) => (tester) async {
  await tester.tap(finder());
  await _settle(tester);
};

Widget _column(List<Widget> children) =>
    Column(mainAxisSize: MainAxisSize.min, spacing: 16, children: children);

Widget _button(String label, void Function(BuildContext context) onPressed) =>
    Builder(
      builder: (context) => Center(
        child: TextButton(
          onPressed: () => onPressed(context),
          child: Text(label),
        ),
      ),
    );

final _shots = [
  // Buttons and choices
  _Shot('confirm_button', (_) => const main_.ConfirmButtonDemo()),
  _Shot(
    'pill_segmented_control',
    (_) => const main_.PillSegmentedControlDemo(),
  ),
  _Shot('selectable_pill_group', (_) => const main_.SelectablePillWrapDemo()),
  _Shot(
    'expandable_pill_tile',
    (_) => const main_.ExpandablePillTileDemo(),
    act: _tap(() => find.text('Currency')),
  ),
  _Shot('step_slider_card', (_) => const controls.StepSliderCardDemo()),
  _Shot('slider', (_) => const controls.SlidersDemo()),
  _Shot.page('add_fab', (_) => main_.addFabSnippet(_nothing), height: 220),
  _Shot('toggle_button', (_) => const groups.ToggleButtonDemo()),
  _Shot(
    'button_group',
    (_) => _column([
      groups.editActions(copy: _nothing, paste: _nothing, share: _nothing),
      const groups.ConnectedButtonGroupDemo(),
    ]),
  ),
  _Shot.page(
    'split_button',
    (_) => const Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.all(24),
        child: split.SplitButtonDemo(
          onSend: _nothing,
          onSchedule: _nothing,
          onSaveDraft: _nothing,
        ),
      ),
    ),
    height: 260,
    act: _tap(() => find.byType(M3ESplitButtonTrailingButton)),
  ),
  _Shot.page(
    'dropdown_menu',
    (_) => const Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.all(8),
        child: controls.MenuDemo(onShare: _nothing),
      ),
    ),
    height: 400,
    act: _tap(() => find.byIcon(Icons.more_vert_rounded)),
  ),
  _Shot('radio_button', (_) => const controls.RadioButtonDemo()),
  // Lists and forms
  _Shot(
    'segmented_card_list',
    (_) => const controls.SettingRowsDemo(openCurrencyPicker: _nothing),
  ),
  _Shot('list_item', (_) => const controls.ListItemDemo()),
  _Shot.page(
    'swipe_to_dismiss',
    (_) => const controls.SwipeDemo(),
    height: 200,
    act: (tester) async {
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Lunch')),
      );
      await finger.moveBy(const Offset(-30, 0));
      await finger.moveBy(const Offset(-90, 0));
      await _settle(tester);
    },
  ),
  _Shot('form', (_) => const main_.FormDemo()),
  _Shot('search_bar', (_) => const controls.SearchBarDemo()),
  _Shot.page(
    'search_view',
    (_) => const Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: controls.SearchViewDemo(),
      ),
    ),
    height: 360,
    act: _tap(() => find.text('Search places')),
  ),
  // Navigation
  _Shot.page('nav_bar', (_) => const main_.NavBarDemo(), height: 280),
  _Shot.page(
    'nav_bar_standard',
    (_) => const main_.StandardNavBarDemo(),
    height: 280,
  ),
  _Shot.page(
    'navigation_suite',
    (_) => const adaptive.NavigationSuiteDemo(destinations: main_.destinations),
    height: 560,
    width: 900,
  ),
  _Shot.page(
    'wide_navigation_rail',
    (_) => const rail.WideNavigationRailDemo(),
    height: 360,
    width: 600,
  ),
  _Shot.page(
    'vertical_drag_handle',
    (_) => const Padding(
      padding: EdgeInsets.all(16),
      child: toolbar.DragHandleDemo(),
    ),
    height: 80,
  ),
  _Shot.page('tabs', (_) => controls.tabsSnippet(), height: 180),
  _Shot.page(
    'expandable_fab',
    (_) => const main_.FloatingFabMenuDemo(
      addExpense: _nothing,
      addIncome: _nothing,
    ),
    height: 300,
    act: _tap(() => find.byType(M3EToggleFab)),
  ),
  _Shot.page(
    'floating_toolbar',
    (_) => const toolbar.FloatingToolbarDemo(
      onUndo: _nothing,
      onFormat: _nothing,
      onShare: _nothing,
    ),
    height: 280,
  ),
  _Shot.page(
    'app_bars',
    (context) => main_.appBarsSnippet(context, _nothing),
    height: 160,
  ),
  _Shot.page(
    'medium_flexible_top_app_bar',
    (_) => const bars.MediumFlexibleTopAppBarDemo(onBack: _nothing),
    height: 300,
  ),
  // Dialogs, sheets and messages
  _Shot.page(
    'confirm_dialog',
    (_) => _button(
      'Delete entry',
      (context) => main_.confirmDelete(context, _nothing),
    ),
    height: 420,
    act: _tap(() => find.text('Delete entry')),
  ),
  _Shot.page(
    'bottom_sheet',
    (_) => _button('Sort', (context) => controls.chooseSort(context, (_) {})),
    height: 420,
    act: _tap(() => find.text('Sort')),
  ),
  _Shot.page(
    'bottom_sheet_scaffold',
    (_) => const controls.BottomSheetScaffoldDemo(
      tracks: ['Overture', 'Aria', 'Finale'],
    ),
    height: 420,
  ),
  _Shot.page(
    'option_sheet',
    (_) => const Center(child: controls.OptionSheetDemo()),
    height: 420,
    act: _tap(() => find.text('Sort by Date')),
  ),
  _Shot.page(
    'floating_snack_bar',
    (_) => const controls.FloatingSnackBarDemo(undo: _nothing),
    height: 220,
  ),
  _Shot.page(
    'rich_tooltip',
    (_) => const Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: controls.RichTooltipDemo(onLearnMore: _nothing),
      ),
    ),
    height: 240,
    act: _tap(() => find.byType(IconButton)),
  ),
  // Empty, error and loading states
  _Shot('empty_state', (_) => main_.emptyStateSnippet(_nothing)),
  _Shot('error_state', (_) => main_.errorStateSnippet(_nothing)),
  _Shot.page(
    'loading',
    (_) => main_.loadingSnippet(loading: true),
    height: 480,
  ),
  _Shot.page(
    'pull_to_refresh',
    (_) => controls.pullToRefreshSnippet([
      'Coffee',
      'Bus',
      'Lunch',
    ], () => Future<void>.delayed(const Duration(minutes: 1))),
    height: 240,
    act: (tester) async {
      await tester.drag(find.text('Coffee'), const Offset(0, 250));
      await _settle(tester);
    },
  ),
  // Figures and charts
  _Shot('currency_text', main_.currencyTextSnippet),
  _Shot(
    'progress',
    (context) => _column([
      main_.progressSnippet(),
      primitives.ringProgressSnippet(context),
    ]),
  ),
  _Shot(
    'wavy_progress',
    (context) => _column([
      wavy.linearWavyProgressSnippet(context, 0.6),
      wavy.circularWavyProgressSnippet(0.6),
    ]),
  ),
  _Shot('stat_bento', (_) => primitives.statBentoSnippet(_nothing)),
  _Shot('capsule_bar_chart', (_) => const primitives.CapsuleBarChartDemo()),
  _Shot(
    'pressable_card',
    (context) => primitives.pressableCardSnippet(context, _nothing),
  ),
  _Shot(
    'carousel',
    (_) => const controls.CarouselDemo(
      albums: ['Coast', 'Forest', 'Desert', 'Glacier', 'Canyon'],
    ),
  ),
  // Badges and shapes
  _Shot(
    'badges',
    (context) => _column([
      main_.badgesSnippet(),
      main_.expressiveShapesSnippet(context),
    ]),
  ),
];

/// The fonts a phone has, from Flutter's own cache: tests draw every letter
/// as a box without them.
Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  final fonts = '$root/bin/cache/artifacts/material_fonts';
  Future<ByteData> file(String name) async =>
      ByteData.sublistView(await File('$fonts/$name').readAsBytes());
  final roboto = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold', 'Black']) {
    roboto.addFont(file('Roboto-$weight.ttf'));
  }
  await roboto.load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(file('MaterialIcons-Regular.otf'))).load();
}

void main() {
  setUpAll(_loadFonts);
  setUp(M3EDynamicColor.reset);

  for (final shot in _shots) {
    for (final dark in [false, true]) {
      final name = '${shot.name}-material-${dark ? 'dark' : 'light'}';
      testWidgets(name, (tester) async {
        debugDisableShadows = false;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        void size(double height) =>
            tester.view.physicalSize = Size(shot.width, height) * 2;
        size(shot.height ?? 1200);
        final theme = dark
            ? M3ETheme.dark(useDynamicColor: false)
            : M3ETheme.light(useDynamicColor: false);
        const content = ValueKey('content');
        await tester.pumpWidget(
          RepaintBoundary(
            key: _boundary,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              home: Scaffold(
                body: Builder(
                  builder: (context) => shot.height != null
                      ? shot.build(context)
                      : SingleChildScrollView(
                          child: Padding(
                            key: content,
                            padding: const EdgeInsets.all(24),
                            child: Center(child: shot.build(context)),
                          ),
                        ),
                ),
              ),
            ),
          ),
        );
        await _settle(tester);
        await shot.act?.call(tester);
        if (shot.height == null) {
          size(tester.getSize(find.byKey(content)).height.ceilToDouble());
          await _settle(tester);
        }
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(_boundary),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$_out/$name.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(bytes!.buffer.asUint8List());
        });
        debugDisableShadows = true;
        // Whatever still waits (a refresh, a message) ends with its page.
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(minutes: 2));
      });
    }
  }
}
