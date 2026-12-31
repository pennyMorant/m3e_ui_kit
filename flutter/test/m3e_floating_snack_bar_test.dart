// M3EFloatingSnackBar, as the KMP kit's (M3EOverlays.kt): a polite live
// region with a dismiss action when onDismiss is given, and a selection haptic
// before the action.

import 'dart:ui' show SemanticsAction;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);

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
}
