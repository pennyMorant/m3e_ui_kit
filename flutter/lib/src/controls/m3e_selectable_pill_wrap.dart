import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../theme/m3e_colors.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_typography.dart';

enum M3ESelectablePillStyle { filled, filledSelectedOutlineRest }

/// Responsive `Wrap` of M3 Expressive selectable pills that spring-pop and
/// morph cleanly between squircle (`12dp`) and pill (`20dp`) when selected.
class M3ESelectablePillWrap<T> extends StatelessWidget {
  const M3ESelectablePillWrap({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.valueBuilder,
    required this.labelBuilder,
    required this.onSelected,
    this.iconBuilder,
    this.style = M3ESelectablePillStyle.filled,
    this.sideBuilder,
    this.spacing = 10,
    this.runSpacing = 10,
  });

  final List<T> items;
  final Object? selectedValue;
  final Object? Function(T item) valueBuilder;
  final String Function(BuildContext context, T item) labelBuilder;
  final ValueChanged<T> onSelected;
  final IconData? Function(T item)? iconBuilder;
  final M3ESelectablePillStyle style;
  final BorderSide Function(bool selected, ColorScheme colorScheme)?
  sideBuilder;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: spacing,
      runSpacing: runSpacing,
      children: items.map((item) {
        final selected = valueBuilder(item) == selectedValue;
        return M3ESelectablePillChip<T>(
          item: item,
          selected: selected,
          label: labelBuilder(context, item),
          icon: iconBuilder?.call(item),
          style: style,
          sideBuilder: sideBuilder,
          onSelected: () => onSelected(item),
        );
      }).toList(),
    );
  }
}

/// Single M3 Expressive spring-pop selectable pill chip.
class M3ESelectablePillChip<T> extends StatefulWidget {
  const M3ESelectablePillChip({
    super.key,
    required this.item,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.icon,
    this.style = M3ESelectablePillStyle.filled,
    this.sideBuilder,
    this.selectedBackgroundColor,
    this.selectedForegroundColor,
    this.unselectedBackgroundColor,
    this.unselectedForegroundColor,
  });

  static const double unselectedRadius = 12;
  static const double selectedRadius = 20;

  final T item;
  final bool selected;
  final String label;
  final VoidCallback? onSelected;
  final IconData? icon;
  final M3ESelectablePillStyle style;
  final BorderSide Function(bool selected, ColorScheme colorScheme)?
  sideBuilder;
  final Color? selectedBackgroundColor;
  final Color? selectedForegroundColor;
  final Color? unselectedBackgroundColor;
  final Color? unselectedForegroundColor;

  @override
  State<M3ESelectablePillChip<T>> createState() =>
      _M3ESelectablePillChipState<T>();
}

class _M3ESelectablePillChipState<T> extends State<M3ESelectablePillChip<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _popController;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      value: 1.0,
    );
  }

  @override
  void didUpdateWidget(covariant M3ESelectablePillChip<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.selected &&
        widget.selected &&
        !MediaQuery.disableAnimationsOf(context)) {
      _popController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _popController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final enabled = widget.onSelected != null;
    final colors = _resolveColors(cs);
    final side = widget.sideBuilder?.call(widget.selected, cs) ?? colors.side;
    final morphDuration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 240);
    final pressDuration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 90);
    final targetBg = widget.selected
        ? colors.selectedBackground
        : colors.background;
    final targetFg = widget.selected
        ? colors.selectedForeground
        : colors.foreground;

    return Semantics(
      selected: widget.selected,
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.5,
        child: AnimatedBuilder(
          animation: _popController,
          builder: (context, child) {
            final popScale = disableAnimations
                ? 1.0
                : 0.94 +
                      0.06 * Curves.easeOutBack.transform(_popController.value);
            return AnimatedScale(
              scale: _pressed && enabled ? 0.94 : popScale,
              duration: pressDuration,
              curve: M3EEasing.easeOutCubic,
              child: child,
            );
          },
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: widget.selected ? 1.0 : 0.0),
            duration: morphDuration,
            curve: M3EEasing.easeOutCubic,
            builder: (context, t, _) {
              final radius = BorderRadius.circular(
                lerpDouble(
                  M3ESelectablePillChip.unselectedRadius,
                  M3ESelectablePillChip.selectedRadius,
                  t,
                )!,
              );
              return TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: targetBg),
                duration: morphDuration,
                curve: M3EEasing.easeOutCubic,
                builder: (context, animatedBg, _) {
                  final bg = animatedBg ?? targetBg;
                  return TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: targetFg),
                    duration: morphDuration,
                    curve: M3EEasing.easeOutCubic,
                    builder: (context, animatedFg, _) {
                      final fg = animatedFg ?? targetFg;
                      return Material(
                        color: bg,
                        shape: RoundedRectangleBorder(
                          borderRadius: radius,
                          side: side,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: enabled
                              ? () {
                                  M3EHaptics.selectionClick();
                                  widget.onSelected!();
                                }
                              : null,
                          onHighlightChanged: enabled
                              ? (value) {
                                  if (_pressed != value) {
                                    setState(() => _pressed = value);
                                  }
                                }
                              : null,
                          borderRadius: radius,
                          splashColor: fg.withValues(alpha: 0.14),
                          highlightColor: Colors.transparent,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              widget.icon == null ? 14 : 11,
                              9,
                              14,
                              9,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (widget.icon != null) ...[
                                  Icon(widget.icon, size: 18, color: fg),
                                  const SizedBox(width: 7),
                                ],
                                Flexible(
                                  child: Text(
                                    widget.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.m3eTypography.label.copyWith(
                                      color: fg,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  _PillColors _resolveColors(ColorScheme cs) {
    final defaults = switch (widget.style) {
      M3ESelectablePillStyle.filled => _PillColors(
        foreground: cs.onSurfaceVariant,
        selectedForeground: cs.onPrimaryContainer,
        background: cs.insetSurfaceColor,
        selectedBackground: cs.primaryContainer,
        side: BorderSide.none,
      ),
      M3ESelectablePillStyle.filledSelectedOutlineRest => _PillColors(
        foreground: cs.onSurfaceVariant,
        selectedForeground: cs.onPrimaryContainer,
        background: Colors.transparent,
        selectedBackground: cs.primaryContainer,
        side: BorderSide(
          color: widget.selected ? Colors.transparent : cs.outlineVariant,
        ),
      ),
    };
    return _PillColors(
      foreground: widget.unselectedForegroundColor ?? defaults.foreground,
      selectedForeground:
          widget.selectedForegroundColor ?? defaults.selectedForeground,
      background: widget.unselectedBackgroundColor ?? defaults.background,
      selectedBackground:
          widget.selectedBackgroundColor ?? defaults.selectedBackground,
      side: defaults.side,
    );
  }
}

class _PillColors {
  const _PillColors({
    required this.foreground,
    required this.selectedForeground,
    required this.background,
    required this.selectedBackground,
    required this.side,
  });

  final Color foreground;
  final Color selectedForeground;
  final Color background;
  final Color selectedBackground;
  final BorderSide side;
}
