// M3EToggleButton, as Compose's ToggleButton.kt: its colors and shape checked
// and not, taps, semantics and keyboard.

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
