// M3EToggleButton and its variants against Compose's ToggleButton.kt
// (material3 1.5.0): sizes from the button tokens, colors by role in each
// state, the shape morph on the expressive fast spatial spring, elevation,
// the outlined border, semantics, keyboard and the accessibility guidelines.

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;

Widget _app(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  bool reduceMotion = false,
  ThemeData? theme,
}) {
  return MaterialApp(
    theme: theme ?? _theme,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: Directionality(
          textDirection: direction,
          child: Scaffold(body: Center(child: child)),
        ),
      ),
    ),
  );
}

/// A toggle button that keeps its own value.
class _Toggle extends StatefulWidget {
  const _Toggle({this.builder, this.onChanged});

  final Widget Function(bool value, ValueChanged<bool> onChanged)? builder;
  final ValueChanged<bool>? onChanged;

  @override
  State<_Toggle> createState() => _ToggleState();
}

class _ToggleState extends State<_Toggle> {
  bool value = false;

  void _set(bool v) {
    setState(() => value = v);
    widget.onChanged?.call(v);
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder?.call(value, _set) ??
      M3EToggleButton(value: value, onChanged: _set, child: const Text('Bold'));
}

/// The toggle button, of any variant.
Finder get _button => find.byWidgetPredicate((w) => w is M3EToggleButton);

Finder get _material =>
    find.descendant(of: _button, matching: find.byType(Material));

Material _materialOf(WidgetTester tester) =>
    tester.widget<Material>(_material.first);

/// The top-start corner radius of the container as drawn.
BorderRadius _radii(WidgetTester tester, {TextDirection? direction}) {
  final shape = _materialOf(tester).shape! as M3ERoundedCornerShape;
  final size = tester.getSize(_material.first);
  return shape.resolveRadii(Offset.zero & size, direction ?? TextDirection.ltr);
}

double _topLeft(WidgetTester tester) => _radii(tester).topLeft.x;

Color _labelColor(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
  return paragraph.text.style!.color!;
}

void main() {
  group('size, from the button tokens', () {
    testWidgets('a small toggle button is 40 high in a 48 touch target', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          M3EToggleButton(
            value: false,
            onChanged: (_) {},
            child: const Text('Bold'),
          ),
        ),
      );
      final container = tester.getSize(_material);
      expect(container.height, 40);
      final textWidth = tester.getSize(find.text('Bold')).width;
      // 16 each side (ButtonSmallTokens.LeadingSpace / TrailingSpace).
      expect(container.width, moreOrLessEquals(textWidth + 32));
      final target = tester.getSize(_button);
      expect(target.height, 48);
      expect(
        tester.getTopLeft(find.text('Bold')).dx -
            tester.getTopLeft(_material).dx,
        moreOrLessEquals(16),
      );
    });

    for (final (size, height, iconSize, spacing, start) in [
      (M3EToggleButtonSize.extraSmall, 32.0, 20.0, 4.0, 12.0),
      (M3EToggleButtonSize.small, 40.0, 20.0, 8.0, 16.0),
      (M3EToggleButtonSize.medium, 56.0, 24.0, 8.0, 24.0),
      (M3EToggleButtonSize.large, 96.0, 32.0, 12.0, 48.0),
      (M3EToggleButtonSize.extraLarge, 136.0, 40.0, 16.0, 64.0),
    ]) {
      testWidgets(
        '${size.name}: $height high, icon $iconSize, spacing $spacing',
        (tester) async {
          await tester.pumpWidget(
            _app(
              M3EToggleButton(
                value: false,
                onChanged: (_) {},
                size: size,
                icon: const Icon(Icons.edit),
                child: const Text('Edit'),
              ),
            ),
          );
          expect(tester.getSize(_material).height, height);
          final icon = tester.getRect(find.byType(Icon));
          expect(icon.width, iconSize);
          expect(icon.left - tester.getTopLeft(_material).dx, start);
          expect(tester.getTopLeft(find.text('Edit')).dx - icon.right, spacing);
        },
      );
    }

    testWidgets('the label takes the text style of the size', (tester) async {
      await tester.pumpWidget(_app(const SizedBox()));
      // The theme as the app resolves it, its type scale localized.
      final textTheme = Theme.of(tester.element(find.byType(SizedBox)))
          .textTheme;
      for (final (size, style) in [
        (M3EToggleButtonSize.extraSmall, textTheme.labelLarge),
        (M3EToggleButtonSize.small, textTheme.labelLarge),
        (M3EToggleButtonSize.medium, textTheme.titleMedium),
        (M3EToggleButtonSize.large, textTheme.headlineSmall),
        (M3EToggleButtonSize.extraLarge, textTheme.headlineLarge),
      ]) {
        await tester.pumpWidget(
          _app(
            M3EToggleButton(
              value: false,
              onChanged: (_) {},
              size: size,
              child: const Text('Label'),
            ),
          ),
        );
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text('Label'),
        );
        expect(
          paragraph.text.style!.fontSize,
          style!.fontSize,
          reason: '$size',
        );
      }
    });

    test('defaults match ToggleButtonDefaults', () {
      expect(M3EToggleButtonDefaults.minHeight, 40);
      expect(M3EToggleButtonDefaults.iconSize, 20);
      expect(M3EToggleButtonDefaults.iconSpacing, 8);
      expect(M3EToggleButtonDefaults.size, M3EToggleButtonSize.small);
      expect(
        M3EToggleButtonDefaults.contentPaddingForHeight(32),
        const EdgeInsetsDirectional.fromSTEB(12, 6, 12, 6),
      );
      expect(
        M3EToggleButtonDefaults.contentPaddingForHeight(40),
        const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
      );
      expect(
        M3EToggleButtonDefaults.contentPaddingForHeight(56),
        const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 16),
      );
      expect(
        M3EToggleButtonDefaults.contentPaddingForHeight(96),
        const EdgeInsetsDirectional.fromSTEB(48, 32, 48, 32),
      );
      expect(
        M3EToggleButtonDefaults.contentPaddingForHeight(200),
        const EdgeInsetsDirectional.fromSTEB(64, 48, 64, 48),
      );
    });

    test('shapesFor gives the pressed and checked corners per size', () {
      for (final (height, pressed, checked) in [
        (32.0, 8.0, 12.0),
        (40.0, 8.0, 12.0),
        (56.0, 12.0, 16.0),
        (96.0, 16.0, 28.0),
        (136.0, 16.0, 28.0),
        // Between sizes, the nearest one's.
        (48.0, 8.0, 12.0),
        (49.0, 12.0, 16.0),
        (117.0, 16.0, 28.0),
      ]) {
        final shapes = M3EToggleButtonDefaults.shapesForHeight(height);
        final rect = Rect.fromLTWH(0, 0, 200, height);
        expect(shapes.shape, M3ERoundedCornerShape.full);
        expect(
          (shapes.pressedShape as M3ERoundedCornerShape)
              .resolveRadii(rect)
              .topLeft
              .x,
          pressed,
          reason: 'pressed at $height',
        );
        expect(
          (shapes.checkedShape as M3ERoundedCornerShape)
              .resolveRadii(rect)
              .topLeft
              .x,
          checked,
          reason: 'checked at $height',
        );
      }
    });
  });

  group('colors by role', () {
    Future<void> expectColors(
      WidgetTester tester,
      Widget Function(bool value, ValueChanged<bool>? onChanged) build, {
      required Color container,
      required Color content,
      required Color checkedContainer,
      required Color checkedContent,
      required Color disabledContainer,
      required Color disabledContent,
    }) async {
      for (final (value, enabled, wantContainer, wantContent) in [
        (false, true, container, content),
        (true, true, checkedContainer, checkedContent),
        (false, false, disabledContainer, disabledContent),
        (true, false, disabledContainer, disabledContent),
      ]) {
        await tester.pumpWidget(_app(build(value, enabled ? (_) {} : null)));
        await tester.pumpAndSettle();
        final reason = 'checked $value, enabled $enabled';
        expect(_materialOf(tester).color, wantContainer, reason: reason);
        expect(_labelColor(tester, 'Label'), wantContent, reason: reason);
        final icon = tester.widget<Icon>(find.byType(Icon));
        final iconTheme = IconTheme.of(tester.element(find.byWidget(icon)));
        expect(iconTheme.color, wantContent, reason: reason);
      }
    }

    testWidgets('filled: surfaceContainer, primary when checked', (
      tester,
    ) async {
      await expectColors(
        tester,
        (value, onChanged) => M3EToggleButton(
          value: value,
          onChanged: onChanged,
          icon: const Icon(Icons.edit),
          child: const Text('Label'),
        ),
        container: _cs.surfaceContainer,
        content: _cs.onSurfaceVariant,
        checkedContainer: _cs.primary,
        checkedContent: _cs.onPrimary,
        disabledContainer: _cs.onSurface.withValues(alpha: 0.1),
        disabledContent: _cs.onSurfaceVariant.withValues(alpha: 0.38),
      );
    });

    testWidgets('elevated: surfaceContainerLow and primary content', (
      tester,
    ) async {
      await expectColors(
        tester,
        (value, onChanged) => M3EElevatedToggleButton(
          value: value,
          onChanged: onChanged,
          icon: const Icon(Icons.edit),
          child: const Text('Label'),
        ),
        container: _cs.surfaceContainerLow,
        content: _cs.primary,
        checkedContainer: _cs.primary,
        checkedContent: _cs.onPrimary,
        disabledContainer: _cs.onSurface.withValues(alpha: 0.1),
        disabledContent: _cs.onSurfaceVariant.withValues(alpha: 0.38),
      );
    });

    testWidgets('tonal: secondaryContainer, secondary when checked', (
      tester,
    ) async {
      await expectColors(
        tester,
        (value, onChanged) => M3EFilledTonalToggleButton(
          value: value,
          onChanged: onChanged,
          icon: const Icon(Icons.edit),
          child: const Text('Label'),
        ),
        container: _cs.secondaryContainer,
        content: _cs.onSecondaryContainer,
        checkedContainer: _cs.secondary,
        checkedContent: _cs.onSecondary,
        disabledContainer: _cs.onSurface.withValues(alpha: 0.1),
        disabledContent: _cs.onSurfaceVariant.withValues(alpha: 0.38),
      );
    });

    testWidgets('outlined: no container, inverseSurface when checked', (
      tester,
    ) async {
      await expectColors(
        tester,
        (value, onChanged) => M3EOutlinedToggleButton(
          value: value,
          onChanged: onChanged,
          icon: const Icon(Icons.edit),
          child: const Text('Label'),
        ),
        container: Colors.transparent,
        content: _cs.onSurfaceVariant,
        checkedContainer: _cs.inverseSurface,
        checkedContent: _cs.onInverseSurface,
        disabledContainer: _cs.outlineVariant.withValues(alpha: 0.1),
        disabledContent: _cs.onSurfaceVariant.withValues(alpha: 0.38),
      );
    });

    testWidgets('given colors replace the defaults', (tester) async {
      late M3EToggleButtonColors colors;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) {
              colors = M3EToggleButtonDefaults.colors(
                context,
                checkedContainerColor: const Color(0xFF123456),
              );
              return M3EToggleButton(
                value: true,
                onChanged: (_) {},
                colors: colors,
                child: const Text('Label'),
              );
            },
          ),
        ),
      );
      expect(_materialOf(tester).color, const Color(0xFF123456));
      expect(colors.containerColor, _cs.surfaceContainer);
      expect(
        colors.copyWith(contentColor: const Color(0xFF000001)).contentColor,
        const Color(0xFF000001),
      );
    });

    testWidgets('the pressed state layer is the content color at 10%', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          M3EToggleButton(
            value: false,
            onChanged: (_) {},
            child: const Text('Label'),
          ),
        ),
      );
      final ink = tester.widget<InkWell>(find.byType(InkWell));
      expect(ink.splashColor, _cs.onSurfaceVariant.withValues(alpha: 0.1));
      expect(ink.focusColor, _cs.onSurfaceVariant.withValues(alpha: 0.1));
      expect(ink.hoverColor, _cs.onSurfaceVariant.withValues(alpha: 0.08));
      expect(ink.highlightColor, Colors.transparent);
    });
  });

  group('shape morph', () {
    testWidgets('round unchecked, squarer checked', (tester) async {
      await tester.pumpWidget(_app(const _Toggle()));
      expect(_topLeft(tester), 20);
      await tester.tap(_button);
      await tester.pumpAndSettle();
      expect(_topLeft(tester), 12);
      await tester.tap(_button);
      await tester.pumpAndSettle();
      expect(_topLeft(tester), 20);
    });

    testWidgets('pressing morphs to 8dp on a spring that overshoots', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const _Toggle()));
      final gesture = await tester.startGesture(tester.getCenter(_button));
      await tester.pump();
      var smallest = double.infinity;
      final seen = <double>[];
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 8));
        final r = _topLeft(tester);
        seen.add(r);
        if (r < smallest) smallest = r;
      }
      // It passes 8 and comes back: the fast spatial spring's overshoot.
      expect(smallest, lessThan(8));
      expect(seen.last, moreOrLessEquals(8, epsilon: 0.05));
      // The morph is a spring, not a jump.
      expect(seen.first, greaterThan(8));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_topLeft(tester), 12);
    });

    testWidgets('a quick release reverses the morph from where it is', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const _Toggle()));
      final gesture = await tester.startGesture(tester.getCenter(_button));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      final midway = _topLeft(tester);
      expect(midway, inExclusiveRange(8, 20));
      await gesture.up();
      await tester.pump();
      // Released before the morph finished: checked, so it heads for 12
      // from where it was, without a jump.
      final next = _topLeft(tester);
      expect((next - midway).abs(), lessThan(4));
      await tester.pumpAndSettle();
      expect(_topLeft(tester), 12);
    });

    testWidgets('reduced motion jumps to each shape', (tester) async {
      await tester.pumpWidget(_app(const _Toggle(), reduceMotion: true));
      final gesture = await tester.startGesture(tester.getCenter(_button));
      await tester.pump();
      expect(_topLeft(tester), 8);
      await gesture.up();
      await tester.pump();
      expect(_topLeft(tester), 12);
      await tester.pump(const Duration(milliseconds: 16));
      expect(_topLeft(tester), 12);
    });

    testWidgets('RoundedRectangleBorder and StadiumBorder morph too', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _Toggle(
            builder: (value, onChanged) => M3EToggleButton(
              value: value,
              onChanged: onChanged,
              shapes: const M3EToggleButtonShapes(
                shape: StadiumBorder(),
                pressedShape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(2)),
                ),
                checkedShape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(6)),
                ),
              ),
              child: const Text('Label'),
            ),
          ),
        ),
      );
      expect(_topLeft(tester), 20);
      await tester.tap(_button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(_topLeft(tester), inExclusiveRange(2, 20));
      await tester.pumpAndSettle();
      expect(_topLeft(tester), 6);
    });

    testWidgets('other shapes switch without a morph', (tester) async {
      await tester.pumpWidget(
        _app(
          _Toggle(
            builder: (value, onChanged) => M3EToggleButton(
              value: value,
              onChanged: onChanged,
              shapes: const M3EToggleButtonShapes(
                shape: StadiumBorder(),
                pressedShape: BeveledRectangleBorder(),
                checkedShape: ContinuousRectangleBorder(),
              ),
              child: const Text('Label'),
            ),
          ),
        ),
      );
      expect(_materialOf(tester).shape, isA<StadiumBorder>());
      final gesture = await tester.startGesture(tester.getCenter(_button));
      await tester.pump();
      expect(_materialOf(tester).shape, isA<BeveledRectangleBorder>());
      await gesture.up();
      await tester.pump();
      expect(_materialOf(tester).shape, isA<ContinuousRectangleBorder>());
    });

    testWidgets('asymmetric corners mirror in RTL', (tester) async {
      const shape = M3ERoundedCornerShape(
        topStart: M3ECornerSize.full,
        bottomStart: M3ECornerSize.full,
        topEnd: M3ECornerSize.dp(8),
        bottomEnd: M3ECornerSize.dp(8),
      );
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          _app(
            M3EToggleButton(
              value: false,
              onChanged: (_) {},
              shapes: const M3EToggleButtonShapes(
                shape: shape,
                pressedShape: shape,
                checkedShape: shape,
              ),
              child: const Text('Label'),
            ),
            direction: direction,
          ),
        );
        final radii = _radii(tester, direction: direction);
        final ltr = direction == TextDirection.ltr;
        expect(radii.topLeft.x, ltr ? 20 : 8);
        expect(radii.topRight.x, ltr ? 8 : 20);
      }
    });

    test('corner sizes resolve and lerp as Compose', () {
      const size = Size(100, 40);
      expect(M3ECornerSize.full.toPx(size), 20);
      expect(const M3ECornerSize.percent(25).toPx(size), 10);
      expect(const M3ECornerSize.dp(8).toPx(size), 8);
      expect(
        M3ECornerSize.lerp(
          M3ECornerSize.full,
          const M3ECornerSize.dp(8),
          0.5,
        ).toPx(size),
        14,
      );
      // Unclamped, for a spring's overshoot.
      expect(
        M3ECornerSize.lerp(
          M3ECornerSize.full,
          const M3ECornerSize.dp(8),
          1.25,
        ).toPx(size),
        5,
      );
      // Corners too big for the shape shrink in pairs, as CornerBasedShape.
      const tooBig = M3ERoundedCornerShape(
        topStart: M3ECornerSize.dp(30),
        bottomStart: M3ECornerSize.dp(30),
        topEnd: M3ECornerSize.dp(4),
        bottomEnd: M3ECornerSize.dp(4),
      );
      final radii = tooBig.resolveRadii(Offset.zero & size);
      expect(radii.topLeft.x, 20);
      expect(radii.bottomLeft.x, 20);
      expect(radii.topRight.x, 4);
    });
  });

  group('elevation', () {
    testWidgets('elevated: 1 at rest, 3 while hovered, 0 disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          M3EElevatedToggleButton(
            value: false,
            onChanged: (_) {},
            child: const Text('Label'),
          ),
        ),
      );
      expect(_materialOf(tester).elevation, 1);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(_button));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      // A 120ms tween on its way.
      expect(_materialOf(tester).elevation, inExclusiveRange(1, 3));
      await tester.pumpAndSettle();
      expect(_materialOf(tester).elevation, 3);
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(_materialOf(tester).elevation, 1);

      await tester.pumpWidget(
        _app(
          const M3EElevatedToggleButton(
            value: false,
            onChanged: null,
            child: Text('Label'),
          ),
        ),
      );
      await tester.pump();
      expect(_materialOf(tester).elevation, 0);
    });

    testWidgets('filled and tonal rise to 1 only when hovered', (tester) async {
      for (final button in [
        M3EToggleButton(
          value: false,
          onChanged: (_) {},
          child: const Text('Label'),
        ),
        M3EFilledTonalToggleButton(
          value: false,
          onChanged: (_) {},
          child: const Text('Label'),
        ),
      ]) {
        await tester.pumpWidget(_app(button));
        expect(_materialOf(tester).elevation, 0);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: tester.getCenter(_button));
        await tester.pumpAndSettle();
        expect(_materialOf(tester).elevation, 1);
        await mouse.removePointer();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('outlined has none, and none can be asked for', (tester) async {
      await tester.pumpWidget(
        _app(
          M3EOutlinedToggleButton(
            value: false,
            onChanged: (_) {},
            child: const Text('Label'),
          ),
        ),
      );
      expect(_materialOf(tester).elevation, 0);
      await tester.pumpWidget(
        _app(
          M3EElevatedToggleButton(
            value: false,
            onChanged: (_) {},
            elevation: M3EToggleButtonElevation.none,
            child: const Text('Label'),
          ),
        ),
      );
      expect(_materialOf(tester).elevation, 0);
    });
  });

  group('outlined border', () {
    testWidgets('1dp outlineVariant unchecked, springs away when checked', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _Toggle(
            builder: (value, onChanged) => M3EOutlinedToggleButton(
              value: value,
              onChanged: onChanged,
              child: const Text('Label'),
            ),
          ),
        ),
      );
      BorderSide side() => (_materialOf(tester).shape! as OutlinedBorder).side;
      expect(side().width, 1);
      expect(side().color, _cs.outlineVariant);
      await tester.tap(_button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(side().width, inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(side(), BorderSide.none);
    });

    testWidgets('disabled: outlineVariant at 10%; BorderSide.none removes it', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const M3EOutlinedToggleButton(
            value: false,
            onChanged: null,
            child: Text('Label'),
          ),
        ),
      );
      final side = (_materialOf(tester).shape! as OutlinedBorder).side;
      expect(side.color, _cs.outlineVariant.withValues(alpha: 0.1));
      await tester.pumpWidget(
        _app(
          M3EOutlinedToggleButton(
            value: false,
            onChanged: (_) {},
            border: BorderSide.none,
            child: const Text('Label'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        (_materialOf(tester).shape! as OutlinedBorder).side,
        BorderSide.none,
      );
    });

    testWidgets('a border can be given to the other variants', (tester) async {
      await tester.pumpWidget(
        _app(
          M3EToggleButton(
            value: false,
            onChanged: (_) {},
            border: const BorderSide(color: Color(0xFFFF0000), width: 2),
            child: const Text('Label'),
          ),
        ),
      );
      final side = (_materialOf(tester).shape! as OutlinedBorder).side;
      expect(side.width, 2);
      expect(side.color, const Color(0xFFFF0000));
    });
  });

  group('interaction and semantics', () {
    testWidgets('a tap calls onChanged with the new value', (tester) async {
      final values = <bool>[];
      await tester.pumpWidget(_app(_Toggle(onChanged: values.add)));
      await tester.tap(_button);
      await tester.pump();
      await tester.tap(_button);
      expect(values, [true, false]);
    });

    testWidgets('a checkbox to accessibility services', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(const _Toggle()));
      expect(
        tester.getSemantics(_button),
        isSemantics(
          label: 'Bold',
          hasCheckedState: true,
          isChecked: false,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      // The semantic node covers the touch target.
      expect(tester.getSemantics(_button).rect.height, 48);
      tester.semantics.tap(find.semantics.byLabel('Bold'));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(_button),
        isSemantics(
          label: 'Bold',
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a radio button in a mutually exclusive group', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          M3EToggleButton(
            value: true,
            onChanged: (_) {},
            inMutuallyExclusiveGroup: true,
            child: const Text('Day'),
          ),
        ),
      );
      expect(
        tester.getSemantics(_button),
        isSemantics(
          label: 'Day',
          hasCheckedState: true,
          isChecked: true,
          isInMutuallyExclusiveGroup: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('disabled: no tap, reported disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          const M3EToggleButton(
            value: false,
            onChanged: null,
            child: Text('Bold'),
          ),
        ),
      );
      expect(
        tester.getSemantics(_button),
        isSemantics(
          label: 'Bold',
          hasCheckedState: true,
          isChecked: false,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('disabling mid-press settles on the unpressed shape', (
      tester,
    ) async {
      var enabled = true;
      late StateSetter setOuter;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) {
              setOuter = setState;
              return M3EToggleButton(
                value: false,
                onChanged: enabled ? (_) {} : null,
                child: const Text('Bold'),
              );
            },
          ),
        ),
      );
      final gesture = await tester.startGesture(tester.getCenter(_button));
      await tester.pumpAndSettle();
      expect(_topLeft(tester), moreOrLessEquals(8, epsilon: 0.05));
      setOuter(() => enabled = false);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(_topLeft(tester), 20);
      await gesture.up();
    });

    testWidgets('Space and Enter toggle it when focused', (tester) async {
      final values = <bool>[];
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _app(
          _Toggle(
            onChanged: values.add,
            builder: (value, onChanged) => M3EToggleButton(
              value: value,
              onChanged: onChanged,
              focusNode: focusNode,
              child: const Text('Bold'),
            ),
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(values, [true, false]);
    });

    testWidgets('a states controller sees the press', (tester) async {
      final states = WidgetStatesController();
      addTearDown(states.dispose);
      await tester.pumpWidget(
        _app(
          M3EToggleButton(
            value: false,
            onChanged: (_) {},
            statesController: states,
            child: const Text('Bold'),
          ),
        ),
      );
      final gesture = await tester.startGesture(tester.getCenter(_button));
      await tester.pump();
      expect(states.value, contains(WidgetState.pressed));
      await gesture.up();
      await tester.pump();
      expect(states.value, isNot(contains(WidgetState.pressed)));
      await tester.pumpAndSettle();
    });

    testWidgets('the icon comes after the label in RTL', (tester) async {
      await tester.pumpWidget(
        _app(
          M3EToggleButton(
            value: false,
            onChanged: (_) {},
            icon: const Icon(Icons.edit),
            child: const Text('Edit'),
          ),
          direction: TextDirection.rtl,
        ),
      );
      final icon = tester.getRect(find.byType(Icon));
      final label = tester.getRect(find.text('Edit'));
      expect(icon.left, greaterThan(label.right));
      expect(tester.getTopRight(_material).dx - icon.right, 16);
    });
  });

  group('accessibility guidelines', () {
    for (final (name, theme) in [
      ('light', M3ETheme.light(useDynamicColor: false)),
      ('dark', M3ETheme.dark(useDynamicColor: false)),
    ]) {
      testWidgets('every variant, checked and not, $name', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(
            Wrap(
              children: [
                for (final value in [false, true]) ...[
                  M3EToggleButton(
                    value: value,
                    onChanged: (_) {},
                    child: const Text('Filled'),
                  ),
                  M3EElevatedToggleButton(
                    value: value,
                    onChanged: (_) {},
                    child: const Text('Elevated'),
                  ),
                  M3EFilledTonalToggleButton(
                    value: value,
                    onChanged: (_) {},
                    child: const Text('Tonal'),
                  ),
                  M3EOutlinedToggleButton(
                    value: value,
                    onChanged: (_) {},
                    child: const Text('Outlined'),
                  ),
                  M3EToggleButton(
                    value: value,
                    onChanged: (_) {},
                    size: M3EToggleButtonSize.extraSmall,
                    child: const Text('Small'),
                  ),
                ],
              ],
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  });

  testWidgets('a narrow toggle button with an icon does not overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      _centred(
        SizedBox(
          width: 56,
          child: M3EToggleButton(
            value: false,
            onChanged: (_) {},
            icon: const Icon(Icons.add),
            child: const Text('B'),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}

/// A centred child, no other frame.
Widget _centred(Widget child) => MaterialApp(
  theme: _theme,
  home: Scaffold(body: Center(child: child)),
);
