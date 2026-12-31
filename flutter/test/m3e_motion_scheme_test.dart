// M3EMotionScheme against the KMP kit's MaterialTheme.motionScheme:
// Material's two schemes, and how M3ETheme carries the one it is given.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'support/springs.dart';

final ThemeData _measuredTheme = M3ETheme.light(
  useDynamicColor: false,
  motionScheme: measured,
);

void main() {
  group('M3EMotionScheme', () {
    test('expressive and standard are Material\'s schemes', () {
      expect(
        M3EMotionScheme.expressive.fastSpatial,
        Springs.expressiveFastSpatial,
      );
      expect(
        M3EMotionScheme.expressive.defaultSpatial,
        Springs.expressiveDefaultSpatial,
      );
      expect(
        M3EMotionScheme.expressive.slowSpatial,
        Springs.expressiveSlowSpatial,
      );
      expect(
        M3EMotionScheme.expressive.fastEffects,
        Springs.expressiveFastEffects,
      );
      expect(
        M3EMotionScheme.expressive.defaultEffects,
        Springs.expressiveDefaultEffects,
      );
      expect(
        M3EMotionScheme.expressive.slowEffects,
        Springs.expressiveSlowEffects,
      );
      expect(M3EMotionScheme.standard.fastSpatial, Springs.standardFastSpatial);
      expect(
        M3EMotionScheme.standard.defaultSpatial,
        Springs.standardDefaultSpatial,
      );
      expect(M3EMotionScheme.standard.slowSpatial, Springs.standardSlowSpatial);
      expect(M3EMotionScheme.standard.fastEffects, Springs.standardFastEffects);
      expect(
        M3EMotionScheme.standard.defaultEffects,
        Springs.standardDefaultEffects,
      );
      expect(M3EMotionScheme.standard.slowEffects, Springs.standardSlowEffects);
    });

    test('M3ETheme carries the expressive scheme unless given another', () {
      expect(
        M3ETheme.light(useDynamicColor: false).extension<M3EMotionScheme>(),
        M3EMotionScheme.expressive,
      );
      expect(
        M3ETheme.dark(
          useDynamicColor: false,
          motionScheme: M3EMotionScheme.standard,
        ).extension<M3EMotionScheme>(),
        M3EMotionScheme.standard,
      );
      expect(_measuredTheme.extension<M3EMotionScheme>(), measured);
    });

    testWidgets('of() is the theme\'s, or the expressive scheme without one', (
      tester,
    ) async {
      late M3EMotionScheme kit;
      late M3EMotionScheme plain;
      await tester.pumpWidget(
        MaterialApp(
          theme: _measuredTheme,
          home: Builder(
            builder: (context) {
              kit = M3EMotionScheme.of(context);
              return Theme(
                data: ThemeData(),
                child: Builder(
                  builder: (context) {
                    plain = M3EMotionScheme.of(context);
                    return const SizedBox();
                  },
                ),
              );
            },
          ),
        ),
      );
      expect(kit, measured);
      expect(plain, M3EMotionScheme.expressive);
    });

    test('copyWith replaces only the springs given', () {
      final copy = M3EMotionScheme.expressive.copyWith(
        fastSpatial: Springs.standardFastSpatial,
      );
      expect(copy.fastSpatial, Springs.standardFastSpatial);
      expect(copy.defaultSpatial, Springs.expressiveDefaultSpatial);
      expect(copy.defaultEffects, Springs.expressiveDefaultEffects);
      expect(copy, isNot(M3EMotionScheme.expressive));
      expect(M3EMotionScheme.expressive.copyWith(), M3EMotionScheme.expressive);
    });

    test('a theme change switches schemes halfway, as springs cannot be '
        'blended', () {
      const a = M3EMotionScheme.expressive;
      const b = M3EMotionScheme.standard;
      expect(a.lerp(b, 0.49), a);
      expect(a.lerp(b, 0.5), b);
      expect(a.lerp(null, 0.9), a);
    });
  });
}
