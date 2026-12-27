// M3ESnackBarHost, as Compose's SnackbarHost and SnackbarHostState.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<M3ESnackBarHostState> host(
    WidgetTester tester, {
    MediaQueryData Function(MediaQueryData)? media,
    double bottomClearance = 96,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: M3ETheme.light(useDynamicColor: false),
        builder: (context, child) => MediaQuery(
          data: media?.call(MediaQuery.of(context)) ?? MediaQuery.of(context),
          child: M3ESnackBarHost(
            bottomClearance: bottomClearance,
            child: child!,
          ),
        ),
        home: const Scaffold(body: Text('Page')),
      ),
    );
    return M3ESnackBarHost.of(tester.element(find.text('Page')));
  }

  testWidgets('leaves by itself after 4 seconds', (tester) async {
    final state = await host(tester);
    M3ESnackBarResult? result;
    state.show(message: 'Saved').then((r) => result = r);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 3900));
    expect(find.text('Saved'), findsOneWidget);
    expect(result, isNull);
    await tester.pump(const Duration(milliseconds: 200));
    expect(result, M3ESnackBarResult.dismissed);
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('with an action it stays until that is pressed', (tester) async {
    final state = await host(tester);
    M3ESnackBarResult? result;
    state.show(message: 'Deleted', actionLabel: 'Undo').then((r) => result = r);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('Deleted'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(result, M3ESnackBarResult.actionPerformed);
    expect(find.text('Deleted'), findsNothing);
  });

  testWidgets('shows one at a time, in order', (tester) async {
    final state = await host(tester);
    final done = <String>[];
    state.show(message: 'One').then((_) => done.add('One'));
    state.show(message: 'Two').then((_) => done.add('Two'));
    await tester.pumpAndSettle();
    expect(find.text('One'), findsOneWidget);
    expect(find.text('Two'), findsNothing);
    state.dismissCurrent();
    await tester.pumpAndSettle();
    expect(done, ['One']);
    expect(find.text('One'), findsNothing);
    expect(find.text('Two'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(done, ['One', 'Two']);
  });

  testWidgets('fades in from 80%, and appears at once under reduced motion', (
    tester,
  ) async {
    double opacity() => tester
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.byType(M3EFloatingSnackBar),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;
    double scale() => tester
        .widget<ScaleTransition>(
          find
              .ancestor(
                of: find.byType(M3EFloatingSnackBar),
                matching: find.byType(ScaleTransition),
              )
              .first,
        )
        .scale
        .value;

    var state = await host(tester);
    state.show(message: 'Saved');
    await tester.pump();
    expect((opacity(), scale()), (0, 0.8));
    await tester.pumpAndSettle();
    expect((opacity(), scale()), (1, 1));

    await tester.pumpWidget(const SizedBox());
    state = await host(
      tester,
      media: (data) => data.copyWith(disableAnimations: true),
    );
    state.show(message: 'Again');
    await tester.pump();
    expect((opacity(), scale()), (1, 1));
    state.dismissCurrent();
    await tester.pump();
    await tester.pump();
    expect(find.text('Again'), findsNothing);
  });

  testWidgets('one with an action stays while a screen reader is on', (
    tester,
  ) async {
    final state = await host(
      tester,
      media: (data) => data.copyWith(accessibleNavigation: true),
    );
    state.show(
      message: 'Deleted',
      actionLabel: 'Undo',
      duration: const Duration(seconds: 1),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Deleted'), findsOneWidget);
  });

  testWidgets('sits above the navigation bar, or the keyboard', (tester) async {
    double bottom() => tester
        .getRect(
          find
              .descendant(
                of: find.byType(M3EFloatingSnackBar),
                matching: find.byType(Material),
              )
              .first,
        )
        .bottom;
    EdgeInsets padding = const EdgeInsets.only(bottom: 24);
    var state = await host(
      tester,
      media: (data) => data.copyWith(viewPadding: padding),
    );
    state.show(message: 'Saved');
    await tester.pumpAndSettle();
    expect(bottom(), 600 - 24 - 96);

    await tester.pumpWidget(const SizedBox());
    state = await host(
      tester,
      media: (data) => data.copyWith(
        viewPadding: padding,
        viewInsets: const EdgeInsets.only(bottom: 300),
      ),
    );
    state.show(message: 'Saved');
    await tester.pumpAndSettle();
    expect(bottom(), 600 - 300 - 16);
  });

  testWidgets('ends its snack bars as dismissed when it goes', (tester) async {
    final state = await host(tester);
    final results = Future.wait([
      state.show(message: 'One'),
      state.show(message: 'Two'),
    ]);
    await tester.pumpWidget(const SizedBox());
    expect(await results, [
      M3ESnackBarResult.dismissed,
      M3ESnackBarResult.dismissed,
    ]);
    expect(await state.show(message: 'Late'), M3ESnackBarResult.dismissed);
  });

  testWidgets('says so when there is no host', (tester) async {
    await tester.pumpWidget(const SizedBox());
    expect(
      () => showM3ESnackBar(
        tester.element(find.byType(SizedBox)),
        message: 'Saved',
      ),
      throwsA(isA<FlutterError>()),
    );
  });
}
