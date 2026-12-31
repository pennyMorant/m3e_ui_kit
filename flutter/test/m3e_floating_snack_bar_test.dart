// M3EFloatingSnackBar, as the KMP kit's (M3EOverlays.kt): a polite live
// region with a dismiss action when onDismiss is given, and a selection haptic
// before the action.

import 'dart:ui' show SemanticsAction;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;

/// [snackBar] at the bottom of an 800 by 600 screen, as the KMP sample
/// aligns it (`Modifier.align(Alignment.BottomCenter)`).
Widget _app(Widget snackBar, {TextDirection direction = TextDirection.ltr}) =>
    MaterialApp(
      theme: _theme,
      home: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: Stack(
            children: [
              const SizedBox.expand(),
              Align(alignment: Alignment.bottomCenter, child: snackBar),
            ],
          ),
        ),
      ),
    );

Finder get _card => find
    .descendant(
      of: find.byType(M3EFloatingSnackBar),
      matching: find.byType(Material),
    )
    .first;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const pluginChannel = MethodChannel('m3e_ui_kit/haptics');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> haptics;

  setUp(() {
    haptics = [];
    var now = Duration.zero;
    // Each haptic a second after the last, so the throttle drops none.
    M3EHaptics.clock = () => now += const Duration(seconds: 1);
    M3EHaptics.resetThrottle();
    messenger.setMockMethodCallHandler(pluginChannel, (call) async {
      haptics.add('${call.method} ${call.arguments}');
      return true;
    });
  });

  tearDown(() {
    M3EHaptics.resetClock();
    M3EHaptics.resetThrottle();
    messenger.setMockMethodCallHandler(pluginChannel, null);
  });

  group('semantics, as the KMP snack bar\'s', () {
    testWidgets('a polite live region that says the message and can be '
        'dismissed', (tester) async {
      final handle = tester.ensureSemantics();
      var dismissed = 0;
      await tester.pumpWidget(
        _app(
          M3EFloatingSnackBar(message: 'Saved', onDismiss: () => dismissed++),
        ),
      );
      final node = tester.getSemantics(find.text('Saved'));
      expect(
        node,
        isSemantics(label: 'Saved', isLiveRegion: true, hasDismissAction: true),
      );
      tester.semantics.performAction(
        find.semantics.byLabel('Saved'),
        SemanticsAction.dismiss,
      );
      expect(dismissed, 1);
      handle.dispose();
    });

    testWidgets('has no dismiss action without onDismiss', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(const M3EFloatingSnackBar(message: 'Saved')),
      );
      expect(
        tester.getSemantics(find.text('Saved')),
        isSemantics(
          label: 'Saved',
          isLiveRegion: true,
          hasDismissAction: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('the icon is decorative; the action is a button of its own', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          M3EFloatingSnackBar(
            message: 'Saved',
            icon: Icons.check_circle_rounded,
            actionLabel: 'Undo',
            onAction: () {},
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Saved')),
        isSemantics(label: 'Saved', isLiveRegion: true),
      );
      expect(
        tester.getSemantics(find.text('Undo')),
        isSemantics(label: 'Undo', isButton: true, hasTapAction: true),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });

  group('the action', () {
    testWidgets('plays a selection haptic, then calls onAction', (
      tester,
    ) async {
      final order = <String>[];
      messenger.setMockMethodCallHandler(pluginChannel, (call) async {
        order.add('${call.method} ${call.arguments}');
        return true;
      });
      await tester.pumpWidget(
        _app(
          M3EFloatingSnackBar(
            message: 'Saved',
            actionLabel: 'Undo',
            onAction: () => order.add('action'),
          ),
        ),
      );
      await tester.tap(find.text('Undo'));
      await tester.pump();
      expect(order, ['perform selection', 'action']);
    });

    testWidgets('shows only with both a label and a callback', (tester) async {
      await tester.pumpWidget(
        _app(const M3EFloatingSnackBar(message: 'Saved', actionLabel: 'Undo')),
      );
      expect(find.byType(TextButton), findsNothing);
      await tester.pumpWidget(
        _app(M3EFloatingSnackBar(message: 'Saved', onAction: () {})),
      );
      expect(find.byType(TextButton), findsNothing);
    });
  });

  group('looks and placement', () {
    testWidgets('an inverseSurface card with 20dp corners and a 4dp shadow; '
        'the message body in onInverseSurface', (tester) async {
      await tester.pumpWidget(
        _app(const M3EFloatingSnackBar(message: 'Saved')),
      );
      final card = tester.widget<Material>(_card);
      expect(card.color, _cs.inverseSurface);
      expect(card.elevation, 4);
      expect(
        card.shape,
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      );
      final typography = tester.element(find.text('Saved')).m3eTypography;
      expect(
        tester.widget<Text>(find.text('Saved')).style,
        typography.body.copyWith(color: _cs.onInverseSurface),
      );
    });

    testWidgets('neither times out nor animates', (tester) async {
      await tester.pumpWidget(
        _app(const M3EFloatingSnackBar(message: 'Saved')),
      );
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pump(const Duration(seconds: 30));
      expect(find.text('Saved'), findsOneWidget);
    });
  });
}
