import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const haptics = MethodChannel('m3e_ui_kit/haptics');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late List<Object?> native;
  late List<Object?> flutter;
  var now = DateTime(2026);

  /// Answers the plugin's channel with [played], or leaves it unregistered
  /// when [played] is null.
  void plugin({bool? played = true}) {
    messenger.setMockMethodCallHandler(
      haptics,
      played == null
          ? null
          : (call) async {
              native.add('${call.method} ${call.arguments}');
              return played;
            },
    );
  }

  setUp(() {
    native = [];
    flutter = [];
    now = DateTime(2026);
    M3EHaptics.enabled = true;
    M3EHaptics.resetThrottle();
    M3EHaptics.clock = () => now;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') flutter.add(call.arguments);
      return null;
    });
  });

  tearDown(() {
    M3EHaptics.enabled = true;
    M3EHaptics.clock = DateTime.now;
    M3EHaptics.resetThrottle();
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    messenger.setMockMethodCallHandler(haptics, null);
    debugDefaultTargetPlatformOverride = null;
  });

  group('on Android', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.android);

    test('the plugin plays each style by name', () async {
      plugin();
      for (final play in [
        M3EHaptics.selectionClick,
        M3EHaptics.lightImpact,
        M3EHaptics.mediumImpact,
        M3EHaptics.heavyImpact,
      ]) {
        play();
        now = now.add(M3EHaptics.minInterval);
      }
      await pumpEventQueue();
      expect(native, [
        'perform selection',
        'perform light',
        'perform medium',
        'perform heavy',
      ]);
      expect(flutter, isEmpty);
    });

    test('drops haptics closer together than 55ms, like the KMP kit', () async {
      plugin();
      M3EHaptics.selectionClick();
      now = now.add(const Duration(milliseconds: 54));
      M3EHaptics.lightImpact();
      now = now.add(const Duration(milliseconds: 1));
      M3EHaptics.mediumImpact();
      await pumpEventQueue();
      expect(native, ['perform selection', 'perform medium']);
    });

    test('plays nothing while disabled', () async {
      plugin();
      M3EHaptics.enabled = false;
      M3EHaptics.heavyImpact();
      await pumpEventQueue();
      expect(native, isEmpty);
      expect(flutter, isEmpty);
    });

    test('falls back to Flutter when the plugin is missing', () async {
      plugin(played: null);
      M3EHaptics.mediumImpact();
      await pumpEventQueue();
      expect(flutter, ['HapticFeedbackType.mediumImpact']);
    });

    test(
      'falls back to Flutter when the plugin had nothing to play on',
      () async {
        plugin(played: false);
        M3EHaptics.selectionClick();
        await pumpEventQueue();
        expect(native, ['perform selection']);
        expect(flutter, ['HapticFeedbackType.selectionClick']);
      },
    );
  });

  test('other platforms use Flutter and never the plugin', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    plugin();
    M3EHaptics.lightImpact();
    expect(flutter, ['HapticFeedbackType.lightImpact']);
    await pumpEventQueue();
    expect(native, isEmpty);
  });
}
