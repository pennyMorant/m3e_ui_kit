// Parity tests for M3ESplitButtonLayout and its buttons against Compose's
// SplitButton.kt (material3 1.5.0) and the tokens it reads.

import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _scheme => _theme.colorScheme;

Widget _app(
  Widget child, {
  TextDirection textDirection = TextDirection.ltr,
  bool reducedMotion = false,
}) {
  return MaterialApp(
    theme: _theme,
    home: Directionality(
      textDirection: textDirection,
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: reducedMotion),
          child: Scaffold(body: Center(child: child)),
        ),
      ),
    ),
  );
}

enum _Variant { filled, tonal, elevated, outlined }

Widget _leading(
  _Variant variant, {
  VoidCallback? onPressed,
  bool enabled = true,
  String label = 'Edit',
  M3ESplitButtonShapes? shapes,
  EdgeInsetsGeometry? contentPadding,
}) {
  final child = Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      const Icon(Icons.edit, size: M3ESplitButtonDefaults.leadingIconSize),
      Text(label),
    ],
  );
  final pressed = onPressed ?? () {};
  return switch (variant) {
    _Variant.filled => M3ESplitButtonLeadingButton(
      onPressed: pressed,
      enabled: enabled,
      shapes: shapes,
      contentPadding: contentPadding,
      child: child,
    ),
    _Variant.tonal => M3ESplitButtonLeadingButton.tonal(
      onPressed: pressed,
      enabled: enabled,
      shapes: shapes,
      contentPadding: contentPadding,
      child: child,
    ),
    _Variant.elevated => M3ESplitButtonLeadingButton.elevated(
      onPressed: pressed,
      enabled: enabled,
      shapes: shapes,
      contentPadding: contentPadding,
      child: child,
    ),
    _Variant.outlined => M3ESplitButtonLeadingButton.outlined(
      onPressed: pressed,
      enabled: enabled,
      shapes: shapes,
      contentPadding: contentPadding,
      child: child,
    ),
  };
}

Widget _trailing(
  _Variant variant, {
  bool value = false,
  ValueChanged<bool>? onChanged,
  bool enabled = true,
  M3ESplitButtonShapes? shapes,
  EdgeInsetsGeometry? contentPadding,
  double iconSize = M3ESplitButtonDefaults.trailingIconSize,
}) {
  final child = M3ESplitButtonTrailingIcon(checked: value, size: iconSize);
  final changed = onChanged ?? (_) {};
  return switch (variant) {
    _Variant.filled => M3ESplitButtonTrailingButton(
      value: value,
      onChanged: changed,
      enabled: enabled,
      shapes: shapes,
      contentPadding: contentPadding,
      semanticLabel: 'More options',
      child: child,
    ),
    _Variant.tonal => M3ESplitButtonTrailingButton.tonal(
      value: value,
      onChanged: changed,
      enabled: enabled,
      shapes: shapes,
      contentPadding: contentPadding,
      semanticLabel: 'More options',
      child: child,
    ),
    _Variant.elevated => M3ESplitButtonTrailingButton.elevated(
      value: value,
      onChanged: changed,
      enabled: enabled,
      shapes: shapes,
      contentPadding: contentPadding,
      semanticLabel: 'More options',
      child: child,
    ),
    _Variant.outlined => M3ESplitButtonTrailingButton.outlined(
      value: value,
      onChanged: changed,
      enabled: enabled,
      shapes: shapes,
      contentPadding: contentPadding,
      semanticLabel: 'More options',
      child: child,
    ),
  };
}

/// A split button that keeps its trailing button's checked state.
Widget _splitButton({
  _Variant variant = _Variant.filled,
  bool initiallyChecked = false,
  VoidCallback? onPressed,
  ValueChanged<bool>? onChanged,
  bool enabled = true,
}) {
  var checked = initiallyChecked;
  return StatefulBuilder(
    builder: (context, setState) => M3ESplitButtonLayout(
      leadingButton: _leading(variant, onPressed: onPressed, enabled: enabled),
      trailingButton: _trailing(
        variant,
        value: checked,
        enabled: enabled,
        onChanged: (value) {
          onChanged?.call(value);
          setState(() => checked = value);
        },
      ),
    ),
  );
}

Finder get _leadingFinder => find.byType(M3ESplitButtonLeadingButton);
Finder get _trailingFinder => find.byType(M3ESplitButtonTrailingButton);

Finder _materialOf(Finder button) =>
    find.descendant(of: button, matching: find.byType(Material)).first;

Material _material(WidgetTester tester, Finder button) =>
    tester.widget<Material>(_materialOf(button));

InkWell _inkWell(WidgetTester tester, Finder button) => tester.widget<InkWell>(
  find.descendant(of: button, matching: find.byType(InkWell)),
);

/// The radius of each corner of [button]'s shape (top left, top right,
/// bottom right, bottom left), measured on its outline at the button's
/// size: the smallest step along each corner's diagonal that is inside the
/// outline is r(1 - 1/sqrt2).
List<double> _radii(
  WidgetTester tester,
  Finder button, {
  TextDirection textDirection = TextDirection.ltr,
}) {
  final material = _materialOf(button);
  final size = tester.getSize(material);
  final shape = tester.widget<Material>(material).shape!;
  final path = shape.getOuterPath(
    Offset.zero & size,
    textDirection: textDirection,
  );
  const k = 1 - 1 / math.sqrt2;
  double measure(Offset corner, Offset inward) {
    var lo = 0.0;
    var hi = size.shortestSide * k;
    for (var i = 0; i < 40; i++) {
      final mid = (lo + hi) / 2;
      if (path.contains(corner + inward * mid)) {
        hi = mid;
      } else {
        lo = mid;
      }
    }
    return hi / k;
  }

  return [
    measure(Offset.zero, const Offset(1, 1)),
    measure(Offset(size.width, 0), const Offset(-1, 1)),
    measure(Offset(size.width, size.height), const Offset(-1, -1)),
    measure(Offset(0, size.height), const Offset(1, -1)),
  ];
}

Matcher _radiiAre(List<double> expected) => pairwiseCompare<double, double>(
  expected,
  (a, b) => (a - b).abs() < 0.05,
  'radii within 0.05 of',
);

// Paint stores its color as 32-bit floats, so compare with a tolerance.
// Ink features paint with an 8-bit alpha, so allow one step of it.
bool _sameColor(Color a, Color b) =>
    (a.r - b.r).abs() < 1e-3 &&
    (a.g - b.g).abs() < 1e-3 &&
    (a.b - b.b).abs() < 1e-3 &&
    (a.a - b.a).abs() <= 1 / 255;

/// The progress of the expressive default-effects spring from rest, [t]
/// seconds in.
double _defaultEffects(double t) =>
    SpringSimulation(Springs.expressiveDefaultEffects, 0, 1, 0).x(t);

void main() {
  group('layout', () {
    testWidgets('lays the small buttons out 2dp apart in a 48dp touch '
        'target, with the Compose paddings and minimum sizes', (tester) async {
      await tester.pumpWidget(_app(_splitButton()));

      final layout = tester.getRect(find.byType(M3ESplitButtonLayout));
      final leading = tester.getRect(_leadingFinder);
      final trailing = tester.getRect(_trailingFinder);
      final icon = tester.getRect(find.byIcon(Icons.edit));
      final label = tester.getRect(find.text('Edit'));

      expect(leading.height, 40);
      expect(trailing.height, 40);
      // SplitButtonSmallTokens: 13dp, a 22dp icon, 13dp.
      expect(trailing.width, 48);
      expect(trailing.left - leading.right, 2);
      // 16dp before the content and 12dp after it.
      expect(icon.left - leading.left, 16);
      expect(leading.right - label.right, 12);
      // minimumInteractiveComponentSize on the layout.
      expect(layout.height, 48);
      expect(layout.width, leading.width + 2 + 48);
      expect(leading.top - layout.top, 4);
      expect(trailing.top - layout.top, 4);
    });

    testWidgets('mirrors right to left', (tester) async {
      await tester.pumpWidget(
        _app(_splitButton(), textDirection: TextDirection.rtl),
      );
      final leading = tester.getRect(_leadingFinder);
      final trailing = tester.getRect(_trailingFinder);
      final icon = tester.getRect(find.byIcon(Icons.edit));
      expect(leading.left - trailing.right, 2);
      expect(leading.right - icon.right, 16);
      // The start corners, on the right, are round; the inner ones 4dp.
      expect(
        _radii(tester, _leadingFinder, textDirection: TextDirection.rtl),
        _radiiAre([4, 20, 20, 4]),
      );
      expect(
        _radii(tester, _trailingFinder, textDirection: TextDirection.rtl),
        _radiiAre([20, 4, 4, 20]),
      );
    });

    testWidgets('the trailing button keeps its width when space is short; '
        'the leading button takes the rest', (tester) async {
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 150,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: M3ESplitButtonLayout(
                leadingButton: M3ESplitButtonLeadingButton(
                  onPressed: () {},
                  child: const Text('A label far too long for the space'),
                ),
                trailingButton: _trailing(_Variant.filled),
              ),
            ),
          ),
        ),
      );
      final leading = tester.getRect(_leadingFinder);
      final trailing = tester.getRect(_trailingFinder);
      expect(trailing.width, 48);
      expect(leading.width, 150 - 48 - 2);
      expect(trailing.left - leading.right, 2);
      // The label wraps, and both buttons take the taller height.
      expect(leading.height, greaterThan(40));
      expect(trailing.height, leading.height);
    });

    testWidgets('has a dry layout and intrinsic sizes that match its layout', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_splitButton()));
      final body = tester.renderObject<RenderBox>(
        find.descendant(
          of: find.byType(M3ESplitButtonLayout),
          matching: find.byWidgetPredicate(
            (w) => w.runtimeType.toString() == '_SplitButtonLayoutBody',
          ),
        ),
      );
      expect(body.getDryLayout(const BoxConstraints()), body.size);
      expect(body.getMaxIntrinsicWidth(double.infinity), body.size.width);
      expect(body.getMaxIntrinsicHeight(double.infinity), body.size.height);
    });

    for (final (
          name,
          height,
          innerCorner,
          pressedCorner,
          leadingPadding,
          trailingPadding,
          trailingIcon,
        )
        in const [
          ('extra small', 32.0, 4.0, 8.0, (12.0, 10.0), 13.0, 22.0),
          ('small', 40.0, 4.0, 12.0, (16.0, 12.0), 13.0, 22.0),
          ('medium', 56.0, 4.0, 12.0, (24.0, 24.0), 15.0, 26.0),
          ('large', 96.0, 8.0, 20.0, (48.0, 48.0), 29.0, 38.0),
          ('extra large', 136.0, 12.0, 20.0, (64.0, 64.0), 43.0, 50.0),
        ]) {
      testWidgets(
        'the $name size has the SplitButton${name.replaceAll(' ', '')}'
        'Tokens sizes and corners',
        (tester) async {
          expect(
            M3ESplitButtonDefaults.leadingButtonContentPaddingFor(height),
            EdgeInsetsDirectional.only(
              start: leadingPadding.$1,
              end: leadingPadding.$2,
            ),
          );
          expect(
            M3ESplitButtonDefaults.trailingButtonContentPaddingFor(height),
            EdgeInsetsDirectional.only(
              start: trailingPadding,
              end: trailingPadding,
            ),
          );
          expect(
            M3ESplitButtonDefaults.trailingButtonIconSizeFor(height),
            trailingIcon,
          );

          await tester.pumpWidget(
            _app(
              M3ESplitButtonLayout(
                leadingButton: SizedBox(
                  height: height,
                  child: _leading(
                    _Variant.filled,
                    shapes: M3ESplitButtonDefaults.leadingButtonShapesFor(
                      height,
                    ),
                    contentPadding:
                        M3ESplitButtonDefaults.leadingButtonContentPaddingFor(
                          height,
                        ),
                  ),
                ),
                trailingButton: SizedBox(
                  height: height,
                  child: _trailing(
                    _Variant.filled,
                    shapes: M3ESplitButtonDefaults.trailingButtonShapesFor(
                      height,
                    ),
                    contentPadding:
                        M3ESplitButtonDefaults.trailingButtonContentPaddingFor(
                          height,
                        ),
                    iconSize: M3ESplitButtonDefaults.trailingButtonIconSizeFor(
                      height,
                    ),
                  ),
                ),
              ),
            ),
          );

          final leading = tester.getRect(_leadingFinder);
          final trailing = tester.getRect(_trailingFinder);
          final icon = tester.getRect(find.byIcon(Icons.edit));
          expect(leading.height, height);
          expect(trailing.height, height);
          expect(trailing.width, 2 * trailingPadding + trailingIcon);
          expect(icon.left - leading.left, leadingPadding.$1);
          expect(
            tester.getSize(find.byType(M3ESplitButtonLayout)).height,
            math.max(height, 48),
          );
          final outer = height / 2;
          expect(
            _radii(tester, _leadingFinder),
            _radiiAre([outer, innerCorner, innerCorner, outer]),
          );
          expect(
            _radii(tester, _trailingFinder),
            _radiiAre([innerCorner, outer, outer, innerCorner]),
          );

          // Pressed, the inner corners grow to the pressed corner size.
          final gesture = await tester.startGesture(leading.center);
          await tester.pumpAndSettle();
          expect(
            _radii(tester, _leadingFinder),
            _radiiAre([outer, pressedCorner, pressedCorner, outer]),
          );
          await gesture.up();
          await tester.pumpAndSettle();
        },
      );
    }

    test('the ...For functions pick the nearest size as upstream does', () {
      M3ESplitButtonShapes leading(double h) =>
          M3ESplitButtonDefaults.leadingButtonShapesFor(h);
      // Shapes switch halfway between the sizes' heights, inclusive.
      expect(leading(36), leading(32));
      expect(leading(36.5), leading(40));
      expect(leading(48), leading(40));
      expect(leading(48.5), leading(56));
      expect(leading(76), leading(56));
      expect(leading(76.5), leading(96));
      expect(leading(116), leading(96));
      expect(leading(116.5), leading(136));
      expect(leading(32), isNot(leading(40)));
      // Paddings and icon sizes switch at each size's height.
      expect(
        M3ESplitButtonDefaults.leadingButtonContentPaddingFor(39.9),
        M3ESplitButtonDefaults.extraSmallLeadingButtonContentPadding,
      );
      expect(
        M3ESplitButtonDefaults.leadingButtonContentPaddingFor(40),
        M3ESplitButtonDefaults.smallLeadingButtonContentPadding,
      );
      expect(M3ESplitButtonDefaults.leadingButtonIconSizeFor(32), 20);
      expect(M3ESplitButtonDefaults.leadingButtonIconSizeFor(56), 24);
      expect(M3ESplitButtonDefaults.leadingButtonIconSizeFor(96), 32);
      expect(M3ESplitButtonDefaults.leadingButtonIconSizeFor(136), 40);
      expect(M3ESplitButtonDefaults.iconSpacingFor(32), 4);
      expect(M3ESplitButtonDefaults.iconSpacingFor(40), 8);
      expect(M3ESplitButtonDefaults.iconSpacingFor(96), 12);
      expect(M3ESplitButtonDefaults.iconSpacingFor(136), 16);
      final textTheme = _theme.textTheme;
      expect(
        M3ESplitButtonDefaults.textStyleFor(textTheme, 40),
        textTheme.labelLarge,
      );
      expect(
        M3ESplitButtonDefaults.textStyleFor(textTheme, 56),
        textTheme.titleMedium,
      );
      expect(
        M3ESplitButtonDefaults.textStyleFor(textTheme, 96),
        textTheme.headlineSmall,
      );
      expect(
        M3ESplitButtonDefaults.textStyleFor(textTheme, 136),
        textTheme.headlineLarge,
      );
      expect(M3ESplitButtonDefaults.spacing, 2);
    });

    testWidgets('a touch in the touch target\'s margin reaches the button', (
      tester,
    ) async {
      var pressed = 0;
      const height = M3ESplitButtonDefaults.extraSmallContainerHeight;
      await tester.pumpWidget(
        _app(
          M3ESplitButtonLayout(
            leadingButton: SizedBox(
              height: height,
              child: _leading(_Variant.filled, onPressed: () => pressed++),
            ),
            trailingButton: SizedBox(
              height: height,
              child: _trailing(_Variant.filled),
            ),
          ),
        ),
      );
      final layout = tester.getRect(find.byType(M3ESplitButtonLayout));
      final leading = tester.getRect(_leadingFinder);
      expect(layout.height, 48);
      expect(leading.height, 32);
      await tester.tapAt(Offset(leading.center.dx, layout.top + 2));
      expect(pressed, 1);
    });

    testWidgets('a button out of a layout reserves its own touch target', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_leading(_Variant.filled)));
      expect(tester.getSize(_leadingFinder).height, 48);
      expect(tester.getSize(_materialOf(_leadingFinder)).height, 40);
    });
  });

  group('colors', () {
    for (final (variant, container, content) in [
      (_Variant.filled, () => _scheme.primary, () => _scheme.onPrimary),
      (
        _Variant.tonal,
        () => _scheme.secondaryContainer,
        () => _scheme.onSecondaryContainer,
      ),
      (
        _Variant.elevated,
        () => _scheme.surfaceContainerLow,
        () => _scheme.primary,
      ),
      (
        _Variant.outlined,
        () => const Color(0x00000000),
        () => _scheme.onSurfaceVariant,
      ),
    ]) {
      testWidgets('the ${variant.name} buttons use the button tokens', (
        tester,
      ) async {
        await tester.pumpWidget(_app(_splitButton(variant: variant)));
        for (final button in [_leadingFinder, _trailingFinder]) {
          final material = _material(tester, button);
          expect(material.color, container());
          expect(material.textStyle!.color, content());
          expect(
            (material.shape! as OutlinedBorder).side,
            variant == _Variant.outlined
                ? BorderSide(color: _scheme.outlineVariant)
                : BorderSide.none,
          );
          final iconFinder = find.descendant(
            of: button,
            matching: find.byType(Icon),
          );
          expect(IconTheme.of(tester.element(iconFinder)).color, content());
          final ink = _inkWell(tester, button);
          expect(ink.splashFactory, InkRipple.splashFactory);
          expect(ink.splashColor, content().withValues(alpha: 0.1));
          expect(ink.focusColor, content().withValues(alpha: 0.1));
          expect(ink.hoverColor, content().withValues(alpha: 0.08));
          expect(ink.highlightColor, const Color(0x00000000));
        }
        expect(
          DefaultTextStyle.of(tester.element(find.text('Edit'))).style.color,
          content(),
        );
        final labelLarge = Theme.of(tester.element(find.text('Edit')))
            .textTheme
            .labelLarge!;
        final style = DefaultTextStyle.of(tester.element(find.text('Edit')))
            .style;
        expect(style.fontSize, labelLarge.fontSize);
        expect(style.fontWeight, labelLarge.fontWeight);
      });

      testWidgets('the ${variant.name} buttons use the disabled tokens', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(_splitButton(variant: variant, enabled: false)),
        );
        final material = _material(tester, _leadingFinder);
        final (disabledContainer, disabledContent) = switch (variant) {
          _Variant.filled || _Variant.elevated => (
            _scheme.onSurface.withValues(alpha: 0.1),
            _scheme.onSurfaceVariant.withValues(alpha: 0.38),
          ),
          _Variant.tonal => (
            _scheme.onSurface.withValues(alpha: 0.12),
            _scheme.onSurface.withValues(alpha: 0.38),
          ),
          _Variant.outlined => (
            const Color(0x00000000),
            _scheme.onSurfaceVariant.withValues(alpha: 0.38),
          ),
        };
        expect(material.color, disabledContainer);
        expect(material.textStyle!.color, disabledContent);
        expect(material.elevation, 0);
        if (variant == _Variant.outlined) {
          expect(
            (material.shape! as OutlinedBorder).side,
            BorderSide(color: _scheme.outlineVariant.withValues(alpha: 0.1)),
          );
        }
      });
    }

    testWidgets('a checked trailing button draws its content color at 10% '
        'over itself', (tester) async {
      await tester.pumpWidget(_app(_splitButton(initiallyChecked: true)));
      await tester.pumpAndSettle();
      final decorated = find.descendant(
        of: _trailingFinder,
        matching: find.byType(DecoratedBox),
      );
      final box = tester.renderObject<RenderBox>(decorated.first);
      expect(
        box,
        paints..something((method, arguments) {
          if (method != #drawRRect) return false;
          final paint = arguments[1] as Paint;
          final rrect = arguments[0] as RRect;
          return _sameColor(
                paint.color,
                _scheme.onPrimary.withValues(alpha: 0.1),
              ) &&
              (rrect.tlRadiusX - 20).abs() < 0.01 &&
              rrect.width == 48;
        }),
      );

      // Unchecked, it draws none.
      await tester.tap(_trailingFinder);
      await tester.pumpAndSettle();
      expect(
        tester.renderObject<RenderBox>(decorated.first),
        isNot(
          paints..something((method, arguments) {
            if (method != #drawRRect) return false;
            final paint = arguments[1] as Paint;
            return _sameColor(
              paint.color,
              _scheme.onPrimary.withValues(alpha: 0.1),
            );
          }),
        ),
      );
    });
  });

  group('shapes and motion', () {
    testWidgets('the small buttons have round outer and 4dp inner corners', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_splitButton()));
      expect(_radii(tester, _leadingFinder), _radiiAre([20, 4, 4, 20]));
      expect(_radii(tester, _trailingFinder), _radiiAre([4, 20, 20, 4]));
    });

    testWidgets('pressed, the inner corners grow to 12dp on the expressive '
        'default-effects spring, and shrink back on release', (tester) async {
      await tester.pumpWidget(_app(_splitButton()));
      final gesture = await tester.startGesture(
        tester.getCenter(_leadingFinder),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final inner = 4 + 8 * _defaultEffects(0.05);
      expect(_radii(tester, _leadingFinder), _radiiAre([20, inner, inner, 20]));
      await tester.pumpAndSettle();
      expect(_radii(tester, _leadingFinder), _radiiAre([20, 12, 12, 20]));
      // The trailing button keeps its shape.
      expect(_radii(tester, _trailingFinder), _radiiAre([4, 20, 20, 4]));

      await gesture.up();
      await tester.pumpAndSettle();
      expect(_radii(tester, _leadingFinder), _radiiAre([20, 4, 4, 20]));
    });

    testWidgets('a press released mid-morph runs back from where it is', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_splitButton()));
      final gesture = await tester.startGesture(
        tester.getCenter(_leadingFinder),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));
      final before = _radii(tester, _leadingFinder)[1];
      expect(before, inExclusiveRange(4, 12));
      await gesture.up();
      await tester.pump();
      // No jump: the morph reverses from the shape shown.
      expect(_radii(tester, _leadingFinder)[1], closeTo(before, 0.05));
      await tester.pump(const Duration(milliseconds: 16));
      final after = _radii(tester, _leadingFinder)[1];
      expect(after, inExclusiveRange(4, 12));
      await tester.pumpAndSettle();
      expect(_radii(tester, _leadingFinder), _radiiAre([20, 4, 4, 20]));
    });

    testWidgets('checked, the trailing button turns round; pressed, it '
        'takes its pressed shape', (tester) async {
      await tester.pumpWidget(_app(_splitButton()));
      await tester.tap(_trailingFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final start = 4 + 16 * _defaultEffects(0.05);
      expect(
        _radii(tester, _trailingFinder),
        _radiiAre([start, 20, 20, start]),
      );
      await tester.pumpAndSettle();
      expect(_radii(tester, _trailingFinder), _radiiAre([20, 20, 20, 20]));

      final gesture = await tester.startGesture(
        tester.getCenter(_trailingFinder),
      );
      await tester.pumpAndSettle();
      expect(_radii(tester, _trailingFinder), _radiiAre([12, 20, 20, 12]));
      await gesture.up();
      await tester.pumpAndSettle();
      // Released, it unchecks and goes back to its resting shape.
      expect(_radii(tester, _trailingFinder), _radiiAre([4, 20, 20, 4]));
    });

    testWidgets('under reduced motion the corners jump', (tester) async {
      await tester.pumpWidget(_app(_splitButton(), reducedMotion: true));
      final gesture = await tester.startGesture(
        tester.getCenter(_leadingFinder),
      );
      await tester.pump();
      expect(_radii(tester, _leadingFinder), _radiiAre([20, 12, 12, 20]));
      await gesture.up();
      await tester.pump();
      expect(_radii(tester, _leadingFinder), _radiiAre([20, 4, 4, 20]));
      await tester.tap(_trailingFinder);
      await tester.pump();
      expect(_radii(tester, _trailingFinder), _radiiAre([20, 20, 20, 20]));
    });

    testWidgets('Flutter shapes morph when Compose could morph them, and '
        'switch at once otherwise', (tester) async {
      Widget withShapes(M3ESplitButtonShapes shapes) => _app(
        M3ESplitButtonLayout(
          leadingButton: _leading(_Variant.filled, shapes: shapes),
          trailingButton: _trailing(_Variant.filled),
        ),
      );

      await tester.pumpWidget(
        withShapes(
          M3ESplitButtonShapes(
            shape: const StadiumBorder(),
            pressedShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      );
      expect(_radii(tester, _leadingFinder), _radiiAre([20, 20, 20, 20]));
      var gesture = await tester.startGesture(tester.getCenter(_leadingFinder));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final morphed = 20 - 12 * _defaultEffects(0.05);
      expect(_radii(tester, _leadingFinder)[0], closeTo(morphed, 0.05));
      await gesture.up();
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        withShapes(
          const M3ESplitButtonShapes(
            shape: StadiumBorder(),
            pressedShape: BeveledRectangleBorder(),
          ),
        ),
      );
      gesture = await tester.startGesture(tester.getCenter(_leadingFinder));
      await tester.pump();
      expect(
        _material(tester, _leadingFinder).shape,
        isA<BeveledRectangleBorder>(),
      );
      await gesture.up();
      await tester.pump();
      expect(_material(tester, _leadingFinder).shape, isA<StadiumBorder>());
    });

    testWidgets('the trailing content sits a little towards the start, as '
        'horizontalCenterOptically moves it, and centred once round', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(_app(_splitButton(), textDirection: direction));
        await tester.pumpAndSettle();
        final trailing = tester.getRect(_trailingFinder);
        final arrow = tester.getRect(find.byIcon(Icons.keyboard_arrow_down));
        // 0.11 * (4dp start corners - 20dp end corners), towards the start.
        final towardsStart = direction == TextDirection.ltr ? -1.76 : 1.76;
        expect(
          arrow.center.dx - trailing.center.dx,
          closeTo(towardsStart, 0.001),
        );

        await tester.tap(_trailingFinder);
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byIcon(Icons.keyboard_arrow_down)).center.dx,
          closeTo(trailing.center.dx, 0.001),
        );
        await tester.tap(_trailingFinder);
        await tester.pumpAndSettle();
      }
    });

    testWidgets('the trailing icon turns over on animateFloatAsState\'s '
        'default spring, or at once under reduced motion', (tester) async {
      double angle() => tester
          .widget<Transform>(
            find.descendant(
              of: find.byType(M3ESplitButtonTrailingIcon),
              matching: find.byType(Transform),
            ),
          )
          .transform
          .getRotation()
          .entry(1, 0);

      await tester.pumpWidget(_app(_splitButton()));
      expect(angle(), closeTo(0, 1e-9));
      expect(
        tester.getSize(find.byType(M3ESplitButtonTrailingIcon)),
        const Size.square(22),
      );
      await tester.tap(_trailingFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final degrees =
          180 *
          SpringSimulation(
            const SpringDescription(
              mass: 1,
              stiffness: 1500,
              damping: 77.45966692414834,
            ),
            0,
            1,
            0,
          ).x(0.05);
      expect(angle(), closeTo(math.sin(degrees * math.pi / 180), 1e-3));
      await tester.pumpAndSettle();
      final settled = tester
          .widget<Transform>(
            find.descendant(
              of: find.byType(M3ESplitButtonTrailingIcon),
              matching: find.byType(Transform),
            ),
          )
          .transform;
      // Upside down: cos 180 = -1.
      expect(settled.entry(0, 0), closeTo(-1, 1e-9));

      // A new split button, under reduced motion.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_app(_splitButton(), reducedMotion: true));
      await tester.tap(_trailingFinder);
      await tester.pump();
      expect(
        tester
            .widget<Transform>(
              find.descendant(
                of: find.byType(M3ESplitButtonTrailingIcon),
                matching: find.byType(Transform),
              ),
            )
            .transform
            .entry(0, 0),
        closeTo(-1, 1e-9),
      );
    });
  });

  group('elevation', () {
    testWidgets('the elevated buttons rise from 1dp to 3dp while hovered, on '
        'Compose\'s elevation tweens', (tester) async {
      await tester.pumpWidget(_app(_splitButton(variant: _Variant.elevated)));
      expect(_material(tester, _leadingFinder).elevation, 1);
      expect(_material(tester, _leadingFinder).shadowColor, Colors.black);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(_leadingFinder));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      // 120ms of FastOutSlowInEasing.
      expect(
        _material(tester, _leadingFinder).elevation,
        closeTo(1 + 2 * Curves.fastOutSlowIn.transform(0.5), 0.01),
      );
      await tester.pumpAndSettle();
      expect(_material(tester, _leadingFinder).elevation, 3);

      // Out again: 120ms of the outgoing easing.
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(
        _material(tester, _leadingFinder).elevation,
        closeTo(3 - 2 * const Cubic(0.4, 0, 0.6, 1).transform(0.5), 0.01),
      );
      await tester.pumpAndSettle();
      expect(_material(tester, _leadingFinder).elevation, 1);
    });

    testWidgets('the filled buttons have no shadow but 1dp while hovered', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_splitButton()));
      expect(_material(tester, _trailingFinder).elevation, 0);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(_trailingFinder));
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();
      expect(_material(tester, _trailingFinder).elevation, 1);
      // Pressed after the hover, the press is the latest interaction.
      final press = await tester.startGesture(
        tester.getCenter(_trailingFinder),
      );
      await tester.pumpAndSettle();
      expect(_material(tester, _trailingFinder).elevation, 0);
      await press.up();
      await tester.pumpAndSettle();
      expect(_material(tester, _trailingFinder).elevation, 1);
    });

    testWidgets('outlined buttons have none', (tester) async {
      await tester.pumpWidget(_app(_splitButton(variant: _Variant.outlined)));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(_leadingFinder));
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();
      expect(_material(tester, _leadingFinder).elevation, 0);
    });
  });

  group('input and semantics', () {
    testWidgets('the leading button calls onPressed; the trailing button '
        'toggles its value', (tester) async {
      var pressed = 0;
      final changes = <bool>[];
      await tester.pumpWidget(
        _app(_splitButton(onPressed: () => pressed++, onChanged: changes.add)),
      );
      await tester.tap(_leadingFinder);
      expect(pressed, 1);
      await tester.tap(_trailingFinder);
      await tester.pump();
      await tester.tap(_trailingFinder);
      expect(changes, [true, false]);
    });

    testWidgets('an uncheckable trailing button calls onPressed and never '
        'turns round', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(
        _app(
          M3ESplitButtonLayout(
            leadingButton: _leading(_Variant.filled),
            trailingButton: M3ESplitButtonTrailingButton.uncheckable(
              onPressed: () => pressed++,
              semanticLabel: 'More options',
              child: const Icon(Icons.keyboard_arrow_down),
            ),
          ),
        ),
      );
      final semantics = tester.ensureSemantics();
      await tester.tap(_trailingFinder);
      await tester.pumpAndSettle();
      expect(pressed, 1);
      expect(_radii(tester, _trailingFinder), _radiiAre([4, 20, 20, 4]));
      expect(
        tester.getSemantics(_trailingFinder),
        isSemantics(
          label: 'More options',
          isButton: true,
          hasCheckedState: false,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('disabled while pressed, a button lets go of its pressed '
        'shape and drops its shadow at once', (tester) async {
      final enabled = ValueNotifier(true);
      addTearDown(enabled.dispose);
      await tester.pumpWidget(
        _app(
          ValueListenableBuilder<bool>(
            valueListenable: enabled,
            builder: (context, value, _) => M3ESplitButtonLayout(
              leadingButton: _leading(_Variant.elevated, enabled: value),
              trailingButton: _trailing(_Variant.elevated, enabled: value),
            ),
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(_leadingFinder),
      );
      await tester.pumpAndSettle();
      expect(_radii(tester, _leadingFinder), _radiiAre([20, 12, 12, 20]));

      enabled.value = false;
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(_material(tester, _leadingFinder).elevation, 0);
      await tester.pumpAndSettle();
      expect(_radii(tester, _leadingFinder), _radiiAre([20, 4, 4, 20]));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_radii(tester, _leadingFinder), _radiiAre([20, 4, 4, 20]));
    });

    testWidgets('a shape that brings its own outline keeps it, unless a '
        'border is given', (tester) async {
      const outline = BorderSide(color: Color(0xFF00FF00), width: 2);
      await tester.pumpWidget(
        _app(
          M3ESplitButtonLayout(
            leadingButton: _leading(
              _Variant.filled,
              shapes: const M3ESplitButtonShapes(
                shape: StadiumBorder(side: outline),
              ),
            ),
            trailingButton: M3ESplitButtonTrailingButton.outlined(
              value: false,
              onChanged: (_) {},
              border: BorderSide.none,
              semanticLabel: 'More options',
              child: const M3ESplitButtonTrailingIcon(checked: false),
            ),
          ),
        ),
      );
      expect(
        (_material(tester, _leadingFinder).shape! as OutlinedBorder).side,
        outline,
      );
      expect(
        (_material(tester, _trailingFinder).shape! as OutlinedBorder).side,
        BorderSide.none,
      );
    });

    testWidgets('disabled, the buttons ignore input', (tester) async {
      var pressed = 0;
      final changes = <bool>[];
      await tester.pumpWidget(
        _app(
          _splitButton(
            enabled: false,
            onPressed: () => pressed++,
            onChanged: changes.add,
          ),
        ),
      );
      await tester.tap(_leadingFinder, warnIfMissed: false);
      await tester.tap(_trailingFinder, warnIfMissed: false);
      expect(pressed, 0);
      expect(changes, isEmpty);
    });

    testWidgets('the buttons are buttons, the trailing one checkable, with '
        'their touch target as bounds', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(_splitButton()));

      expect(
        tester.getSemantics(_leadingFinder),
        isSemantics(
          label: 'Edit',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          hasCheckedState: false,
        ),
      );
      expect(
        tester.getSemantics(_trailingFinder),
        isSemantics(
          label: 'More options',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasCheckedState: true,
          isChecked: false,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
        ),
      );
      expect(tester.getSemantics(_leadingFinder).rect.height, 48);
      expect(
        tester.getSemantics(_trailingFinder).rect.size,
        const Size(48, 48),
      );

      // The semantic tap checks it.
      tester.semantics.tap(find.semantics.byLabel('More options'));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(_trailingFinder),
        isSemantics(label: 'More options', isChecked: true),
      );
      semantics.dispose();
    });

    testWidgets('disabled buttons say so', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(_splitButton(enabled: false)));
      expect(
        tester.getSemantics(_leadingFinder),
        isSemantics(
          label: 'Edit',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      expect(
        tester.getSemantics(_trailingFinder),
        isSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasCheckedState: true,
          hasTapAction: false,
        ),
      );
      semantics.dispose();
    });

    for (final direction in TextDirection.values) {
      testWidgets('the keyboard reaches the leading button first, and Enter '
          'presses it (${direction.name})', (tester) async {
        var pressed = 0;
        final changes = <bool>[];
        await tester.pumpWidget(
          _app(
            _splitButton(onPressed: () => pressed++, onChanged: changes.add),
            textDirection: direction,
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(
          Focus.of(tester.element(find.text('Edit'))).hasPrimaryFocus,
          isTrue,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(pressed, 1);
        // The press morphs the shape as a touch does.
        await tester.pump(const Duration(milliseconds: 50));
        expect(_radii(tester, _leadingFinder)[1], greaterThan(4));
        await tester.pumpAndSettle();

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pumpAndSettle();
        expect(changes, [true]);
      });
    }

    testWidgets('a focused button shows the focus state layer', (tester) async {
      await tester.pumpWidget(_app(_splitButton()));
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final material = tester.renderObject(_materialOf(_leadingFinder));
      expect(
        material,
        paints..something((method, arguments) {
          if (method != #drawRect) return false;
          final paint = arguments[1] as Paint;
          return _sameColor(
            paint.color,
            _scheme.onPrimary.withValues(alpha: 0.1),
          );
        }),
      );
    });

    testWidgets('meets the tap target, label and contrast guidelines', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      for (final variant in _Variant.values) {
        await tester.pumpWidget(_app(_splitButton(variant: variant)));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      // The extra small size, whose touch target is wider than it.
      const height = M3ESplitButtonDefaults.extraSmallContainerHeight;
      await tester.pumpWidget(
        _app(
          M3ESplitButtonLayout(
            leadingButton: SizedBox(
              height: height,
              child: _leading(_Variant.filled),
            ),
            trailingButton: SizedBox(
              height: height,
              child: _trailing(_Variant.filled),
            ),
          ),
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });
  });
}
