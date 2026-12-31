// The kit's own app bars, confirm dialog, confirm button and input
// decorations against their KMP counterparts (Flutter follows KMP Android):
// shell/M3EAppBars.kt, components/M3EConfirmDialog.kt,
// components/M3EControlsAndStates.kt (M3EConfirmButton) and
// components/M3EFormControls.kt (M3EInputField, M3EAmountField).
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.build(useDynamicColor: false);
final ColorScheme _cs = _theme.colorScheme;
final M3ETypography _type = _theme.extension<M3ETypography>()!;

const Color _red = Color(0xFFFF0000);

/// A theme with none of the kit's component overrides, but with some that
/// contradict the KMP look, to show the widgets set their own values.
final ThemeData _bareTheme = ThemeData(
  colorScheme: _cs,
  extensions: [_type],
  appBarTheme: const AppBarTheme(
    titleSpacing: 40,
    centerTitle: true,
    backgroundColor: _red,
    foregroundColor: _red,
    actionsPadding: EdgeInsets.zero,
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: _red,
    elevation: 10,
    insetPadding: const EdgeInsets.all(40),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      padding: EdgeInsets.zero,
      minimumSize: const Size(10, 60),
      tapTargetSize: MaterialTapTargetSize.padded,
      textStyle: const TextStyle(fontSize: 30),
    ),
  ),
  inputDecorationTheme: const InputDecorationTheme(
    helperStyle: TextStyle(fontSize: 20, color: _red),
    errorStyle: TextStyle(fontSize: 20, color: _red),
    hoverColor: _red,
    contentPadding: EdgeInsets.all(30),
  ),
);

String _themeName(ThemeData theme) =>
    identical(theme, _theme) ? 'kit theme' : 'bare theme';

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

    for (final direction in TextDirection.values) {
      testWidgets('the back button is a 40dp secondaryContainer circle '
          '16dp in (${direction.name})', (tester) async {
        await pumpBar(
          tester,
          M3ESecondaryAppBar(title: 'Detail', onBack: () {}),
          direction: direction,
        );
        final circle = find
            .ancestor(
              of: find.byIcon(Icons.arrow_back_rounded),
              matching: find.byType(Material),
            )
            .first;
        final material = tester.widget<Material>(circle);
        expect(material.color, _cs.secondaryContainer);
        expect(material.shape, M3ERoundedCornerShape.full);
        expect(
          tester.getRect(circle),
          direction == TextDirection.ltr
              ? const Rect.fromLTWH(16, 12, 40, 40)
              : const Rect.fromLTWH(800 - 56, 12, 40, 40),
        );
        final icon = tester.widget<Icon>(find.byIcon(Icons.arrow_back_rounded));
        expect(icon.size, 20);
        expect(icon.color, _cs.onSecondaryContainer);
        expect(icon.icon!.matchTextDirection, isTrue);
      });
    }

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
                confirmLabel: 'Delete',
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

    Finder card() => find
        .descendant(of: find.byType(Dialog), matching: find.byType(Material))
        .first;
    Finder button(String label) => find.widgetWithText(FilledButton, label);

    for (final theme in [_theme, _bareTheme]) {
      testWidgets('layout (${_themeName(theme)}): 320dp tintedCardColor card, '
          '28dp radius, flat; 52dp badge, gaps 24/16/10/24, 46dp pills 10dp '
          'apart', (tester) async {
        phone(tester);
        await open(tester, theme: theme);

        final material = tester.widget<Material>(card());
        expect(material.color, _cs.surfaceContainer);
        expect(material.elevation, 0);
        expect(
          material.shape,
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        );
        final cardRect = tester.getRect(card());
        expect(cardRect.width, 320);
        expect(cardRect.center.dx, closeTo(1080 / 2.625 / 2, 0.01));

        final badge = find.ancestor(
          of: find.byIcon(Icons.delete_outline),
          matching: find.byType(Container),
        );
        final badgeRect = tester.getRect(badge);
        expect(badgeRect.size, const Size(52, 52));
        expect(badgeRect.top, cardRect.top + 24);
        final decoration = tester.widget<Container>(badge).decoration!;
        expect(
          decoration,
          BoxDecoration(color: _cs.secondaryContainer, shape: BoxShape.circle),
        );
        final icon = tester.widget<Icon>(find.byIcon(Icons.delete_outline));
        expect(icon.size, 24);
        expect(icon.color, _cs.onSecondaryContainer);

        final title = tester.getRect(find.text('Delete entry?'));
        final message = tester.getRect(find.text('This cannot be undone.'));
        final cancel = tester.getRect(button('Cancel'));
        final confirm = tester.getRect(button('Delete'));
        expect(title.top, badgeRect.bottom + 16);
        expect(message.top, title.bottom + 10);
        expect(cancel.top, message.bottom + 24);
        expect(cardRect.bottom, cancel.bottom + 24);
        // Pills at least 46dp high that grow to fit their label (which
        // wraps in the test font), in 48dp touch targets.
        for (final label in ['Cancel', 'Delete']) {
          final pill = tester.getRect(
            find
                .descendant(of: button(label), matching: find.byType(Material))
                .first,
          );
          final text = tester.getRect(find.text(label));
          expect(pill.height, math.max(46, text.height + 16));
          expect(
            tester.getRect(button(label)).height,
            math.max(48, pill.height),
          );
        }
        expect(cancel.left, cardRect.left + 24);
        expect(confirm.left, cancel.right + 10);
        expect(confirm.right, cardRect.right - 24);
        expect(cancel.width, confirm.width);
      });
    }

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

    testWidgets('no cancel label: the confirm pill alone, full width', (
      tester,
    ) async {
      phone(tester);
      await open(tester, cancelLabel: null, icon: null);
      expect(find.byType(FilledButton), findsOneWidget);
      expect(tester.getSize(button('Delete')).width, 320 - 48);
      expect(find.byType(Icon), findsNothing);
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

    testWidgets('a press: nothing on the way down and no size change, its '
        'corners squeezing to 12dp; light haptic on release, then onPressed', (
      tester,
    ) async {
      await pump(tester);
      final rect = tester.getRect(button());
      final gesture = await tester.startGesture(tester.getCenter(button()));
      await tester.pump(const Duration(milliseconds: 300));
      // The press registers within that pump; the squeeze runs after it.
      await tester.pump(const Duration(milliseconds: 300));
      expect(_log, isEmpty);
      expect(
        _materialOf(tester, button()).shape,
        const M3ERoundedCornerShape.all(M3ECornerSize.dp(12)),
      );
      final transforms = tester.widgetList<Transform>(
        find.ancestor(of: button(), matching: find.byType(Transform)),
      );
      for (final transform in transforms) {
        expect(transform.transform, Matrix4.identity());
      }
      expect(tester.getRect(button()), rect);

      await gesture.up();
      expect(_log, ['haptic light', 'pressed']);
    });

    testWidgets('loading: a 20dp onPrimary spinner alone on primary; '
        'presses do nothing', (tester) async {
      await pump(tester, state: M3EConfirmButtonState.loading);
      expect(
        find.descendant(of: button(), matching: find.byType(Text)),
        findsNothing,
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

    testWidgets('loading with a loadingLabel (a Flutter extra) shows it', (
      tester,
    ) async {
      await pump(
        tester,
        state: M3EConfirmButtonState.loading,
        loadingLabel: 'Saving',
      );
      expect(find.text('Saving'), findsOneWidget);
      expect(tester.getSize(find.byType(CircularProgressIndicator)).width, 20);
    });
  });
}
