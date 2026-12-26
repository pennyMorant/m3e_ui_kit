// The add FAB's tooltip against the KMP FAB's: a screen reader's long press
// opens it, and its long-press haptic follows the kit's haptics switch.

import 'dart:ui' show SemanticsAction;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

Widget _fab({String? tooltip = 'Add entry'}) => MaterialApp(
  theme: M3ETheme.light(useDynamicColor: false),
  home: Scaffold(
    body: Center(
      child: M3EAddFab(onPressed: () {}, tooltip: tooltip),
    ),
  ),
);

/// The FAB's node, which its tooltip names.
final _fabNode = find.semantics.byPredicate(
  (node) => node.tooltip == 'Add entry',
);

void main() {
  late List<String> platformCalls;

  setUp(() {
    platformCalls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method.startsWith('HapticFeedback')) {
            platformCalls.add(call.method);
          }
          return null;
        });
  });

  tearDown(() {
    M3EHaptics.enabled = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  testWidgets('a screen reader\'s long press opens the tooltip, with the '
      'long-press haptic', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_fab());
    await tester.pumpAndSettle();
    final node = tester.getSemantics(find.byType(M3EAddFab));
    expect(node.tooltip, 'Add entry');
    expect(
      node.getSemanticsData().hasAction(SemanticsAction.longPress),
      isTrue,
    );
    expect(find.text('Add entry'), findsNothing);

    tester.semantics.longPress(_fabNode);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Add entry'), findsOneWidget);
    expect(platformCalls, ['HapticFeedback.vibrate']);
    handle.dispose();
  });

  testWidgets('with no tooltip there is no long press', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_fab(tooltip: null));
    await tester.pumpAndSettle();
    final node = tester.getSemantics(find.byType(M3EAddFab));
    expect(
      node.getSemanticsData().hasAction(SemanticsAction.longPress),
      isFalse,
    );
    handle.dispose();
  });

  for (final screenReader in [false, true]) {
    testWidgets('with the kit\'s haptics off, a '
        '${screenReader ? 'screen reader\'s' : 'touch'} long press opens the '
        'tooltip without a haptic', (tester) async {
      M3EHaptics.enabled = false;
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_fab());
      await tester.pumpAndSettle();
      if (screenReader) {
        tester.semantics.longPress(_fabNode);
      } else {
        await tester.longPress(find.byType(M3EAddFab));
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Add entry'), findsOneWidget);
      expect(platformCalls, isEmpty);
      handle.dispose();
    });
  }
}
