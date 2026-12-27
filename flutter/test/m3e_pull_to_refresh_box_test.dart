// M3EPullToRefreshBox, as Compose's PullToRefreshBox (PullToRefresh.kt).

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);

void main() {
  late Completer<void> loading;
  late int refreshes;
  setUp(() => refreshes = 0);

  Future<void> refresh() {
    refreshes++;
    return loading.future;
  }

  Future<void> show(
    WidgetTester tester, {
    Key? key,
    bool loadingIndicator = false,
    bool enabled = true,
    bool reverse = false,
    ScrollPhysics physics = const ClampingScrollPhysics(),
    RefreshCallback? onRefresh,
  }) {
    // Made in the test's own zone, whose time it is completed in.
    loading = Completer<void>();
    final list = ListView(
      physics: AlwaysScrollableScrollPhysics(parent: physics),
      reverse: reverse,
      children: [
        for (var i = 0; i < 30; i++) SizedBox(height: 50, child: Text('$i')),
      ],
    );
    return tester.pumpWidget(
      MaterialApp(
        theme: _theme,
        home: loadingIndicator
            ? M3EPullToRefreshBox.loadingIndicator(
                key: key,
                enabled: enabled,
                onRefresh: onRefresh ?? refresh,
                child: list,
              )
            : M3EPullToRefreshBox(
                key: key,
                enabled: enabled,
                onRefresh: onRefresh ?? refresh,
                child: list,
              ),
      ),
    );
  }

  Finder refreshLabel() => find.bySemanticsLabel('Refresh');

  Future<TestGesture> pull(WidgetTester tester, double distance) async {
    final gesture = await tester.startGesture(const Offset(400, 200));
    await gesture.moveBy(Offset(0, distance));
    await tester.pump();
    return gesture;
  }

  testWidgets('moves half as far as the finger, damped past 80', (
    tester,
  ) async {
    await show(tester);
    expect(refreshLabel(), findsNothing);
    final gesture = await pull(tester, 80);
    expect(tester.getSize(refreshLabel()), const Size.square(40));
    expect(tester.getRect(refreshLabel()).bottom, moreOrLessEquals(40));
    await gesture.moveBy(const Offset(0, 80));
    await tester.pump();
    expect(tester.getRect(refreshLabel()).bottom, moreOrLessEquals(80));
    // Twice the threshold: 1 + 1 - 1/4.
    await gesture.moveBy(const Offset(0, 160));
    await tester.pump();
    expect(tester.getRect(refreshLabel()).bottom, moreOrLessEquals(140));
    // Back up.
    await gesture.moveBy(const Offset(0, -240));
    await tester.pump();
    expect(tester.getRect(refreshLabel()).bottom, moreOrLessEquals(40));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(refreshLabel(), findsNothing);
    expect(refreshes, 0);
  });

  testWidgets('let go past the threshold, it stays until the refresh ends', (
    tester,
  ) async {
    await show(tester);
    final gesture = await pull(tester, 200);
    expect(refreshes, 0);
    await gesture.up();
    await tester.pump();
    expect(refreshes, 1);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getRect(refreshLabel()).bottom, moreOrLessEquals(80));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    // Another pull does nothing meanwhile.
    final again = await pull(tester, 300);
    await again.up();
    await tester.pump(const Duration(seconds: 1));
    expect(refreshes, 1);
    loading.complete();
    await tester.pumpAndSettle();
    expect(refreshLabel(), findsNothing);
  });

  testWidgets('the Expressive one shows a LoadingIndicator', (tester) async {
    await show(tester, loadingIndicator: true);
    final gesture = await pull(tester, 120);
    expect(tester.getSize(refreshLabel()), const Size.square(48));
    LoadingIndicator shape() =>
        tester.widget(find.byType(LoadingIndicator).last);
    expect(shape().value, moreOrLessEquals(0.75));
    await gesture.moveBy(const Offset(0, 80));
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LoadingIndicator), findsOneWidget);
    expect(shape().value, isNull);
    loading.complete();
    await tester.pumpAndSettle();
    expect(find.byType(LoadingIndicator), findsNothing);
  });

  testWidgets('a pull that starts further down the list counts at the top', (
    tester,
  ) async {
    await show(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -100));
    await tester.pumpAndSettle();
    final gesture = await pull(tester, 90);
    expect(refreshLabel(), findsNothing);
    await gesture.moveBy(const Offset(0, 90));
    await tester.pump();
    expect(tester.getRect(refreshLabel()).bottom, moreOrLessEquals(40));
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a fling to the top does not pull', (tester) async {
    await show(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.fling(find.byType(ListView), const Offset(0, 100), 5000);
    await tester.pumpAndSettle();
    expect(refreshes, 0);
    expect(refreshLabel(), findsNothing);
  });

  testWidgets('works with bouncing physics', (tester) async {
    await show(tester, physics: const BouncingScrollPhysics());
    final gesture = await tester.startGesture(const Offset(400, 100));
    for (var i = 0; i < 20; i++) {
      await gesture.moveBy(const Offset(0, 25));
      await tester.pump();
    }
    expect(refreshLabel(), findsOneWidget);
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(refreshes, 1);
    loading.complete();
    await tester.pumpAndSettle();
    expect(refreshLabel(), findsNothing);
  });

  testWidgets('a reversed list pulls from its end, at the top', (tester) async {
    await show(tester, reverse: true);
    var gesture = await pull(tester, -200);
    expect(refreshLabel(), findsNothing);
    await gesture.up();
    await tester.pumpAndSettle();
    tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position
        .jumpTo(30 * 50 - 600);
    await tester.pump();
    gesture = await pull(tester, 200);
    expect(refreshLabel(), findsOneWidget);
    await gesture.up();
    await tester.pump();
    expect(refreshes, 1);
    loading.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('disabled, it does not pull', (tester) async {
    await show(tester, enabled: false);
    final gesture = await pull(tester, 300);
    expect(refreshLabel(), findsNothing);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(refreshes, 0);
  });

  testWidgets('show() refreshes, and its future carries an error', (
    tester,
  ) async {
    final key = GlobalKey<M3EPullToRefreshBoxState>();
    await show(tester, key: key);
    final done = key.currentState!.show();
    Object? error;
    unawaited(done.then((_) {}, onError: (Object e) => error = e));
    expect(key.currentState!.show(), same(done));
    expect(refreshes, 1);
    await tester.pump(const Duration(milliseconds: 500));
    expect(key.currentState!.isRefreshing, isTrue);
    loading.completeError(StateError('offline'));
    await tester.pumpAndSettle();
    expect(error, isStateError);
    expect(key.currentState!.isRefreshing, isFalse);
    expect(refreshLabel(), findsNothing);
  });

  testWidgets('can go while it refreshes', (tester) async {
    await show(tester);
    final gesture = await pull(tester, 200);
    await gesture.up();
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    loading.complete();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
