import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../theme/m3e_colors.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_typography.dart';

/// How a [M3ESelectablePillChip] draws its unselected state.
enum M3ESelectablePillStyle {
  /// Filled with `insetSurfaceColor`, as the KMP kit's chips.
  filled,

  /// Transparent with an `outlineVariant` border (Flutter kit only).
  filledSelectedOutlineRest,
}

/// Wrapping row of borderless M3 Expressive selectable pills, the
/// counterpart of the KMP kit's `M3ESelectablePillGroup`.
///
/// As there, the row fills the available width and puts 8dp between pills
/// both ways; tapping an unselected pill plays a selection haptic and calls
/// [onSelected], and tapping the selected pill again does nothing (unless
/// [onReselected] is set).
class M3ESelectablePillWrap<T> extends StatelessWidget {
  const M3ESelectablePillWrap({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.valueBuilder,
    required this.labelBuilder,
    required this.onSelected,
    this.onReselected,
    this.iconBuilder,
    this.style = M3ESelectablePillStyle.filled,
    this.sideBuilder,
    this.spacing = 8,
    this.runSpacing = 8,
  });

  final List<T> items;
  final Object? selectedValue;
  final Object? Function(T item) valueBuilder;
  final String Function(BuildContext context, T item) labelBuilder;

  /// Called with the tapped pill's item when it was not selected.
  final ValueChanged<T> onSelected;

  /// Called, with no haptic, when the selected pill is tapped again. The KMP
  /// kit's group has no such hook: a re-tap does nothing there, as here while
  /// this is null.
  final ValueChanged<T>? onReselected;
  final IconData? Function(T item)? iconBuilder;
  final M3ESelectablePillStyle style;
  final BorderSide Function(bool selected, ColorScheme colorScheme)?
  sideBuilder;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    // The KMP kit's FlowRow fills the width (fillMaxWidth) with its pills at
    // the start; a Wrap alone would shrink to its pills. Align fills a
    // bounded width only, as fillMaxWidth does.
    return Align(
      alignment: AlignmentDirectional.topStart,
      heightFactor: 1,
      child: Wrap(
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
            onReselected: onReselected == null
                ? null
                : () => onReselected!(item),
          );
        }).toList(),
      ),
    );
  }
}

/// Single borderless M3 Expressive selectable pill, as each chip of the KMP
/// kit's `M3ESelectablePillGroup`.
///
/// A full pill, `secondaryContainer` with `onSecondaryContainer` text when
/// selected and `insetSurfaceColor` with `onSurfaceVariant` text otherwise,
/// in the `chipLabel` style with 14dp by 8dp of padding. Its colors animate
/// over 160ms (at once under reduced motion); it neither scales nor changes
/// shape. Tapping it when unselected plays a selection haptic and calls
/// [onSelected]; tapping it when selected does nothing but call
/// [onReselected], if set. A null [onSelected] disables it.
class M3ESelectablePillChip<T> extends StatelessWidget {
  const M3ESelectablePillChip({
    super.key,
    required this.item,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.onReselected,
    this.icon,
    this.style = M3ESelectablePillStyle.filled,
    this.sideBuilder,
    this.selectedBackgroundColor,
    this.selectedForegroundColor,
    this.unselectedBackgroundColor,
    this.unselectedForegroundColor,
  });

  final T item;
  final bool selected;
  final String label;
  final VoidCallback? onSelected;

  /// Called, with no haptic, when the pill is tapped while [selected].
  final VoidCallback? onReselected;
  final IconData? icon;
  final M3ESelectablePillStyle style;
  final BorderSide Function(bool selected, ColorScheme colorScheme)?
  sideBuilder;
  final Color? selectedBackgroundColor;
  final Color? selectedForegroundColor;
  final Color? unselectedBackgroundColor;
  final Color? unselectedForegroundColor;

  /// The KMP kit's `tween(160)`, whose easing is Compose's default
  /// `FastOutSlowInEasing`.
  static const Duration _colorDuration = Duration(milliseconds: 160);
  static const Curve _colorCurve = Curves.fastOutSlowIn;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final enabled = onSelected != null;
    final colors = _resolveColors(cs);
    final side = sideBuilder?.call(selected, cs) ?? colors.side;
    final duration = m3eReducedMotionOf(context)
        ? Duration.zero
        : _colorDuration;
    final targetBg = selected ? colors.selectedBackground : colors.background;
    final targetFg = selected ? colors.selectedForeground : colors.foreground;

    return Semantics(
      selected: selected,
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.5,
        // Container and content colors animate in Oklab, as Compose's
        // animateColorAsState.
        child: TweenAnimationBuilder<Color?>(
          tween: M3EColorTween(end: targetBg),
          duration: duration,
          curve: _colorCurve,
          builder: (context, animatedBg, _) => TweenAnimationBuilder<Color?>(
            tween: M3EColorTween(end: targetFg),
            duration: duration,
            curve: _colorCurve,
            builder: (context, animatedFg, _) {
              final bg = animatedBg ?? targetBg;
              final fg = animatedFg ?? targetFg;
              return Material(
                color: bg,
                shape: StadiumBorder(side: side),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: enabled ? _onTap : null,
                  customBorder: const StadiumBorder(),
                  splashColor: fg.withValues(alpha: 0.14),
                  highlightColor: Colors.transparent,
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      icon == null ? 14 : 11,
                      8,
                      14,
                      8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, size: 18, color: fg),
                          const SizedBox(width: 7),
                        ],
                        Flexible(
                          child: Text(
                            label,
                            style: context.m3eTypography.chipLabel.copyWith(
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
          ),
        ),
      ),
    );
  }

  void _onTap() {
    if (selected) {
      onReselected?.call();
      return;
    }
    M3EHaptics.selectionClick();
    onSelected!();
  }

  _PillColors _resolveColors(ColorScheme cs) {
    final defaults = switch (style) {
      M3ESelectablePillStyle.filled => _PillColors(
        foreground: cs.onSurfaceVariant,
        selectedForeground: cs.onSecondaryContainer,
        background: cs.insetSurfaceColor,
        selectedBackground: cs.secondaryContainer,
        side: BorderSide.none,
      ),
      M3ESelectablePillStyle.filledSelectedOutlineRest => _PillColors(
        foreground: cs.onSurfaceVariant,
        selectedForeground: cs.onSecondaryContainer,
        background: Colors.transparent,
        selectedBackground: cs.secondaryContainer,
        side: BorderSide(
          color: selected ? Colors.transparent : cs.outlineVariant,
        ),
      ),
    };
    return _PillColors(
      foreground: unselectedForegroundColor ?? defaults.foreground,
      selectedForeground:
          selectedForegroundColor ?? defaults.selectedForeground,
      background: unselectedBackgroundColor ?? defaults.background,
      selectedBackground:
          selectedBackgroundColor ?? defaults.selectedBackground,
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
