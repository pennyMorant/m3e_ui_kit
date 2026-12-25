// Renders each example of doc_snippets_flexible_app_bars.dart and works it
// once, so the guide shows code that compiles and does what the text says.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'doc_snippets_flexible_app_bars.dart' as snippets;

Widget _app(Widget home) =>
    MaterialApp(theme: M3ETheme.light(useDynamicColor: false), home: home);

/// The bar's height: its layout, under the system bars' padding.
double _barHeight(WidgetTester tester) => tester
    .getSize(
      find.byWidgetPredicate(
        (widget) => widget.runtimeType.toString() == '_TopAppBarLayout',
      ),
    )
    .height;

void main() {
  setUp(M3EHaptics.resetThrottle);

  testWidgets('top app bar with a subtitle', (tester) async {
    var back = 0;
    var search = 0;
    await tester.pumpWidget(
      _app(
        snippets.TopAppBarSubtitleDemo(
          onBack: () => back++,
          onSearch: () => search++,
        ),
      ),
    );
    expect(find.text('Inbox'), findsOneWidget);
    expect(find.text('3 unread'), findsOneWidget);
    expect(_barHeight(tester), 64);
    expect(
      tester.getCenter(find.text('Inbox')).dx,
      moreOrLessEquals(tester.getSize(find.byType(Scaffold)).width / 2),
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.tap(find.byTooltip('Search'));
    expect((back, search), (1, 1));
  });

  testWidgets('medium flexible top app bar', (tester) async {
    var back = 0;
    await tester.pumpWidget(
      _app(snippets.MediumFlexibleTopAppBarDemo(onBack: () => back++)),
    );
    expect(_barHeight(tester), 136);
    await tester.drag(find.text('Message 3'), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(_barHeight(tester), 64);
    await tester.tap(find.byTooltip('Back'));
    expect(back, 1);
  });

  testWidgets('large flexible top app bar', (tester) async {
    await tester.pumpWidget(_app(const snippets.LargeFlexibleTopAppBarDemo()));
    expect(_barHeight(tester), 152);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(_barHeight(tester), 64);
    // enterAlways: a short pull down brings it back, snapping open.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 80));
    await tester.pumpAndSettle();
    expect(_barHeight(tester), 152);
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    expect(position.pixels, greaterThan(0));
  });

  testWidgets('app bar row', (tester) async {
    final calls = <String>[];
    await tester.pumpWidget(
      _app(
        snippets.AppBarRowDemo(
          onEdit: () => calls.add('edit'),
          onShare: () => calls.add('share'),
          onDelete: () => calls.add('delete'),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byTooltip('Edit'));
    await tester.tap(find.byTooltip('Star'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star), findsOneWidget);
    expect(find.byTooltip('Share').hitTestable(), findsNothing);
    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(calls, ['edit', 'delete']);
    expect(find.widgetWithText(MenuItemButton, 'Share'), findsNothing);
  });

  testWidgets('app bar column', (tester) async {
    final calls = <String>[];
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: snippets.AppBarColumnDemo(
              onZoomIn: () => calls.add('in'),
              onZoomOut: () => calls.add('out'),
              onLayers: () => calls.add('layers'),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    // 120dp: room for the indicator and one item.
    await tester.tap(find.byTooltip('Zoom in'));
    expect(find.byTooltip('Zoom out').hitTestable(), findsNothing);
    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'Layers'));
    await tester.pumpAndSettle();
    expect(calls, ['in', 'layers']);
  });
}
