// M3ESearchView, as the KMP kit's, whose bar and layers are Compose's own.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

const _places = ['Berlin', 'Bern', 'Vienna'];

class _App extends StatefulWidget {
  const _App({this.follows = true, this.expanded = false});

  /// Whether the app does what the user asks.
  final bool follows;
  final bool expanded;

  @override
  State<_App> createState() => _AppState();
}

class _AppState extends State<_App> {
  String query = '';
  late bool expanded = widget.expanded;

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: M3ETheme.light(useDynamicColor: false),
    home: Scaffold(
      appBar: AppBar(title: const Text('Page')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            M3ESearchView(
              query: query,
              onChanged: (value) => setState(() => query = value),
              expanded: expanded,
              onExpandedChanged: (value) {
                if (widget.follows) setState(() => expanded = value);
              },
              hintText: 'Places',
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  for (final place in _places)
                    if (place.toLowerCase().contains(query.toLowerCase()))
                      ListTile(
                        title: Text(place),
                        onTap: () => setState(() {
                          query = place;
                          expanded = false;
                        }),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void _window(WidgetTester tester, double width, double height) {
  tester.view
    ..physicalSize = Size(width, height)
    ..devicePixelRatio = 1
    ..padding = const FakeViewPadding(top: 40, bottom: 20)
    ..viewPadding = const FakeViewPadding(top: 40, bottom: 20);
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('it opens at the top of the window, over the page', (
    tester,
  ) async {
    _window(tester, 400, 800);
    await tester.pumpWidget(const _App());
    expect(find.text('Vienna'), findsNothing);
    await tester.tap(find.text('Places'));
    await tester.pumpAndSettle();
    // 4 under the status bar, 8 from the sides.
    final field = tester.getRect(find.byType(TextField));
    expect(field.center.dy, 40 + 4 + 28);
    expect(
      tester.getRect(find.byType(ListView)),
      const Rect.fromLTRB(0, 40 + 4 + 56 + 8, 400, 800),
    );
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.enterText(find.byType(TextField), 'ber');
    await tester.pump();
    expect(find.text('Vienna'), findsNothing);
    await tester.tap(find.text('Berlin'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Bern'), findsNothing);
    expect(find.text('Berlin'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('the bar moves from where it is', (tester) async {
    _window(tester, 400, 800);
    await tester.pumpWidget(const _App());
    final closed = tester.getRect(find.byIcon(Icons.search_rounded));
    await tester.tap(find.text('Places'));
    await tester.pump();
    await tester.pump();
    final icon = tester.getRect(find.byIcon(Icons.search_rounded).last);
    expect(icon.left, moreOrLessEquals(closed.left, epsilon: 4));
    expect(icon.top, moreOrLessEquals(closed.top, epsilon: 4));
    await tester.pump(const Duration(milliseconds: 60));
    final under = tester.getRect(find.byIcon(Icons.search_rounded).last);
    expect(under.top, lessThan(closed.top));
    await tester.pumpAndSettle();
  });

  testWidgets('in a wide window its results drop down from it', (tester) async {
    _window(tester, 1000, 800);
    await tester.pumpWidget(const _App());
    final bar = tester.getRect(find.byType(M3ESearchView));
    await tester.tap(find.text('Places'));
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.byType(TextField)).dy, bar.center.dy);
    final list = tester.getRect(find.byType(ListView));
    expect(list.top, bar.bottom + 2);
    expect(list.width, bar.width);
    // Half of the window's height, with the bar.
    expect(list.bottom, bar.top + 400);
    // A tap outside closes it.
    await tester.tapAt(const Offset(500, 780));
    await tester.pumpAndSettle();
    expect(find.byType(ListView), findsNothing);
  });

  testWidgets('back and Escape close it, and clear empties it', (tester) async {
    _window(tester, 400, 800);
    await tester.pumpWidget(const _App());
    await tester.tap(find.text('Places'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ber');
    await tester.pump();
    await tester.tap(find.byTooltip('Clear'));
    await tester.pump();
    expect(find.text('Vienna'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Vienna'), findsNothing);
    expect(find.text('Page'), findsOneWidget);

    await tester.tap(find.text('Places'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Vienna'), findsNothing);

    await tester.tap(find.text('Places'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Vienna'), findsNothing);
  });

  testWidgets('opened again on its way out, it opens', (tester) async {
    _window(tester, 400, 800);
    await tester.pumpWidget(const _App());
    await tester.tap(find.text('Places'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    tester.state<_AppState>(find.byType(_App))
      // ignore: invalid_use_of_protected_member
      ..setState(() {})
      ..expanded = true;
    await tester.pumpAndSettle();
    expect(find.text('Vienna'), findsOneWidget);
    expect(tester.getCenter(find.byType(TextField)).dy, 72);
  });

  testWidgets('an app that keeps it closed has it closed', (tester) async {
    await tester.pumpWidget(const _App(follows: false));
    await tester.tap(find.text('Places'));
    await tester.pumpAndSettle();
    expect(find.text('Vienna'), findsNothing);
  });

  testWidgets('it can be open from the start, without motion', (tester) async {
    _window(tester, 400, 800);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const _App(expanded: true));
    await tester.pump();
    expect(find.text('Vienna'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Vienna'), findsNothing);
  });

  testWidgets('a phone on its side has it full screen', (tester) async {
    _window(tester, 800, 360);
    await tester.pumpWidget(const _App(expanded: true));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(ListView)).width, 800);
  });

  testWidgets('its search runs the way of the page', (tester) async {
    _window(tester, 400, 800);
    await tester.pumpWidget(
      MaterialApp(
        theme: M3ETheme.light(useDynamicColor: false),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: M3ESearchView(
              query: '',
              onChanged: (_) {},
              expanded: true,
              onExpandedChanged: (_) {},
              child: const Text('Result'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      Directionality.of(tester.element(find.text('Result'))),
      TextDirection.rtl,
    );
    expect(tester.getCenter(find.byTooltip('Back')).dx, greaterThan(300));
  });

  testWidgets('its results end at the keyboard', (tester) async {
    _window(tester, 400, 800);
    await tester.pumpWidget(const _App(expanded: true));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(ListView)).bottom, 500);
  });

  testWidgets('a screen reader finds the bar, and the search alone', (
    tester,
  ) async {
    _window(tester, 400, 800);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const _App());
    expect(
      tester.getSemantics(find.bySemanticsLabel('Places')),
      isSemantics(
        isButton: true,
        hasExpandedState: true,
        isExpanded: false,
        label: 'Places',
        hasTapAction: true,
      ),
    );
    await tester.tap(find.text('Places'));
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('Page'), findsNothing);
    expect(find.semantics.byLabel('Berlin'), findsOne);
    handle.dispose();
  });
}
