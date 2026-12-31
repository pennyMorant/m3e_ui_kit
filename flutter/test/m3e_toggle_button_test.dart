// M3EToggleButton and its variants against Compose's ToggleButton.kt: size,
// colors by role, the shape it morphs to, semantics, keyboard and the
// accessibility guidelines.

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
