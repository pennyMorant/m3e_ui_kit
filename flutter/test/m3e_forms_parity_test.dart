import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.build(useDynamicColor: false);
final ColorScheme _cs = _theme.colorScheme;

/// Every kit haptic, in order, through the Android plugin's channel.
final List<String> _log = [];

void _recordHaptics() {
  var now = Duration.zero;
  // A second between calls, so the throttle never drops one.
  M3EHaptics.clock = () => now += const Duration(seconds: 1);
  M3EHaptics.resetThrottle();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(const MethodChannel('m3e_ui_kit/haptics'), (
        call,
      ) async {
        _log.add('haptic ${call.arguments}');
        return true;
      });
}

Material _materialOf(WidgetTester tester, Finder finder) => tester
    .widgetList<Material>(
      find.descendant(of: finder, matching: find.byType(Material)),
    )
    .first;

void main() {
  setUp(() {
    _log.clear();
    _recordHaptics();
  });

  tearDown(() {
    M3EHaptics.resetClock();
    M3EHaptics.resetThrottle();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('m3e_ui_kit/haptics'),
          null,
        );
  });

  group('app bars, as Compose TopAppBar / CenterAlignedTopAppBar', () {
    Future<void> pumpBar(
      WidgetTester tester,
      PreferredSizeWidget bar, {
      ThemeData? theme,
      TextDirection direction = TextDirection.ltr,
      Widget? body,
    }) {
      return tester.pumpWidget(
        MaterialApp(
          theme: theme ?? _theme,
          home: Directionality(
            textDirection: direction,
            child: Scaffold(appBar: bar, body: body),
          ),
        ),
      );
    }

    testWidgets('the shell bar never implies a back button', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: _theme,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      const Scaffold(appBar: M3EShellAppBar(title: 'Pushed')),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(BackButton), findsNothing);
      expect(tester.getTopLeft(find.text('Pushed')).dx, 16);
    });

    testWidgets('back: a "Back" button; selection haptic on release, then '
        'onBack', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpBar(
        tester,
        M3ESecondaryAppBar(title: 'Detail', onBack: () => _log.add('back')),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Back')),
        isSemantics(label: 'Back', hasTapAction: true, isButton: true),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byIcon(Icons.arrow_back_rounded)),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(_log, isEmpty);
      await gesture.up();
      await tester.pump();
      expect(_log, ['haptic selection', 'back']);
      handle.dispose();
    });
  });

  group('confirm dialog, as KMP M3EConfirmDialog', () {
    /// A 411 x 891dp phone, a Pixel's.
    void phone(WidgetTester tester, {Size size = const Size(1080, 2340)}) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);
    }

    Future<Future<bool>> open(
      WidgetTester tester, {
      bool isDestructive = false,
      String? cancelLabel = 'Cancel',
      String confirmLabel = 'Delete',
      IconData? icon = Icons.delete_outline,
      ThemeData? theme,
    }) async {
      late Future<bool> result;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme ?? _theme,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => result = showM3EConfirmDialog(
                context,
                title: 'Delete entry?',
                message: 'This cannot be undone.',
                cancelLabel: cancelLabel,
                confirmLabel: confirmLabel,
                isDestructive: isDestructive,
                icon: icon,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return result;
    }

    Finder button(String label) => find.widgetWithText(FilledButton, label);

    for (final (label, isDestructive, haptic, expected) in [
      ('Cancel', false, 'selection', false),
      ('Delete', false, 'light', true),
      ('Delete', true, 'medium', true),
    ]) {
      testWidgets('$label (destructive: $isDestructive): $haptic haptic on '
          'release, then closes with $expected', (tester) async {
        phone(tester);
        final result = await open(tester, isDestructive: isDestructive);
        final gesture = await tester.startGesture(
          tester.getCenter(button(label)),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(_log, isEmpty);
        await gesture.up();
        expect(_log, ['haptic $haptic']);
        await tester.pumpAndSettle();
        expect(await result, expected);
        expect(find.byType(Dialog), findsNothing);
      });
    }

    testWidgets('its buttons stack where a label would wrap', (tester) async {
      phone(tester);
      await open(tester, cancelLabel: 'No', confirmLabel: 'Yes');
      expect(
        tester.getTopLeft(button('No')).dy,
        tester.getTopLeft(button('Yes')).dy,
      );
      await tester.tap(button('No'));
      await tester.pumpAndSettle();
      const long = 'Delete this entry permanently';
      await open(tester, cancelLabel: 'No', confirmLabel: long);
      final confirm = tester.getRect(button(long));
      final cancel = tester.getRect(button('No'));
      expect(confirm.bottom, lessThanOrEqualTo(cancel.top));
      expect(confirm.width, cancel.width);
    });

    testWidgets('a tap outside closes it with false and no haptic', (
      tester,
    ) async {
      phone(tester);
      final result = await open(tester);
      await tester.tapAt(const Offset(8, 8));
      await tester.pumpAndSettle();
      expect(await result, isFalse);
      expect(_log, isEmpty);
    });
  });

  group('confirm button, as KMP M3EConfirmButton', () {
    Future<void> pump(
      WidgetTester tester, {
      M3EConfirmButtonState state = M3EConfirmButtonState.idle,
      VoidCallback? onPressed,
      bool enabled = true,
      String? loadingLabel,
      bool disableAnimations = false,
      ThemeData? theme,
    }) {
      return tester.pumpWidget(
        MaterialApp(
          theme: theme ?? _theme,
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: disableAnimations),
            child: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 300,
                  child: M3EConfirmButton(
                    label: 'Save',
                    state: state,
                    loadingLabel: loadingLabel,
                    onPressed: enabled
                        ? onPressed ?? () => _log.add('pressed')
                        : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    Finder button() => find.byType(FilledButton);

    testWidgets('loading: a 20dp onPrimary spinner alone on primary; '
        'presses do nothing', (tester) async {
      await pump(tester, state: M3EConfirmButtonState.loading);
      expect(
        tester
            .widget<Visibility>(
              find
                  .ancestor(
                    of: find.byType(Text),
                    matching: find.byType(Visibility),
                  )
                  .first,
            )
            .visible,
        isFalse,
      );
      final spinner = find.byType(CircularProgressIndicator);
      expect(tester.getSize(spinner), const Size(20, 20));
      expect(tester.getCenter(spinner), tester.getCenter(button()));
      final indicator = tester.widget<CircularProgressIndicator>(spinner);
      expect(indicator.value, isNull);
      expect(indicator.color, _cs.onPrimary);
      expect(indicator.strokeWidth, 2.2);
      expect(indicator.strokeCap, StrokeCap.round);
      expect(
        indicator.strokeAlign,
        CircularProgressIndicator.strokeAlignInside,
      );
      expect(indicator.backgroundColor, Colors.transparent);
      expect(_materialOf(tester, button()).color, _cs.primary);

      await tester.tap(button(), warnIfMissed: false);
      await tester.pump();
      expect(_log, isEmpty);
    });
  });
}
