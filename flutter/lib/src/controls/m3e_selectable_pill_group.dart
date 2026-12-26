import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show SemanticsRole;
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../primitives/m3e_state_layer.dart';
import '../primitives/m3e_touch_target.dart';
import '../theme/m3e_colors.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_springs.dart';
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
///
/// It is a single choice, as Compose's single-choice segmented buttons are
/// (a `selectableGroup()` of `Role.RadioButton` items, SegmentedButton.kt):
/// a radio group of pills that each say whether they are the checked one.
/// Each pill keeps a 48dp touch target in the layout (see
/// [M3ESelectablePillChip]), so the rows sit further apart than [runSpacing]
/// on a touch platform.
class M3ESelectablePillGroup<T> extends StatelessWidget {
  /// Creates a group with a pill for each of [items].
  const M3ESelectablePillGroup({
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
    this.enableHaptics = true,
  });

  /// The items, a pill each, in order from the start side.
  final List<T> items;

  /// The selected item's value: the pill whose item [valueBuilder] maps to a
  /// value equal to it is selected. With no such item, none is.
  final Object? selectedValue;

  /// The value an item stands for, compared with [selectedValue].
  final Object? Function(T item) valueBuilder;

  /// The text of an item's pill.
  final String Function(BuildContext context, T item) labelBuilder;

  /// Called with the tapped pill's item when it was not selected.
  ///
  /// The group does not change its own selection: rebuild it with the new
  /// [selectedValue].
  final ValueChanged<T> onSelected;

  /// Called, with no haptic, when the selected pill is tapped again. The KMP
  /// kit's group has no such hook: a re-tap does nothing there, as here while
  /// this is null.
  final ValueChanged<T>? onReselected;

  /// The icon of an item's pill, before its label; no icon when this or what
  /// it returns is null.
  final IconData? Function(T item)? iconBuilder;

  /// How the pills draw their unselected state. Defaults to
  /// [M3ESelectablePillStyle.filled].
  final M3ESelectablePillStyle style;

  /// Each pill's border, given whether it is selected and the color scheme;
  /// the [style]'s border when null.
  final BorderSide Function(bool selected, ColorScheme colorScheme)?
  sideBuilder;

  /// The horizontal space between pills, in logical pixels. Defaults to 8.
  final double spacing;

  /// The vertical space between rows of pills, in logical pixels. Defaults
  /// to 8.
  final double runSpacing;

  /// Whether selecting a pill plays a selection haptic. Defaults to true.
  ///
  /// [M3EHaptics.enabled] turns off every kit haptic; this turns off this
  /// group's only.
  final bool enableHaptics;

  @override
  Widget build(BuildContext context) {
    // The KMP kit's FlowRow fills the width (fillMaxWidth) with its pills at
    // the start; a Wrap alone would shrink to its pills. Align fills a
    // bounded width only, as fillMaxWidth does.
    final wrap = Align(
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
            enableHaptics: enableHaptics,
            onSelected: () => onSelected(item),
            onReselected: onReselected == null
                ? null
                : () => onReselected!(item),
          );
        }).toList(),
      ),
    );
    // The group around the pills, as Flutter's RadioGroup marks its radios
    // (radio_group.dart) and the KMP group's selectableGroup() its pills.
    return Semantics(
      container: true,
      role: SemanticsRole.radioGroup,
      child: wrap,
    );
  }
}

/// Single borderless M3 Expressive selectable pill, as each chip of the KMP
/// kit's `M3ESelectablePillGroup`.
///
/// A full pill, `secondaryContainer` with `onSecondaryContainer` text when
/// selected and `insetSurfaceColor` with `onSurfaceVariant` text otherwise,
/// in the `chipLabel` style with 14dp by 8dp of padding. Its colors animate
/// with the theme's default effects spring ([M3EMotionScheme]; at once
/// under reduced motion); it neither scales nor changes shape. Tapping it when unselected plays a selection haptic and calls
/// [onSelected]; tapping it when selected does nothing but call
/// [onReselected], if set. A null [onSelected] disables it.
///
/// Its press ripple is the KMP pill's: Compose's theme ripple
/// (`LocalIndication`, MaterialTheme.kt) in the content colour
/// (`LocalContentColor`, Ripple.kt `DelegatingThemeAwareRippleNode
/// .calculateColor`), which the KMP pill sets to its label's colour, as a
/// `SegmentedButton`'s Surface does (SegmentedButton.kt), at the pressed
/// state's 10% (`StateTokens.PressedStateLayerOpacity`). So it is the label's
/// colour at 10%, selected or not.
///
/// To assistive tech it is a radio button, reported as Flutter's [Radio]
/// reports one (raw_radio.dart): in a mutually exclusive group, checked when
/// [selected], and on iOS and macOS also selected, with a "not selected"
/// hint when it is not. Like Compose's chips (`Surface(onClick)` applies
/// `minimumInteractiveComponentSize()`), it reserves a 48dp touch target
/// around its drawn pill under [MaterialTapTargetSize.padded], as
/// [ChoiceChip] does, and none under [MaterialTapTargetSize.shrinkWrap].
class M3ESelectablePillChip<T> extends StatelessWidget {
  /// Creates a pill labelled [label].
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
    this.enableHaptics = true,
  });

  /// The item the pill stands for. The pill only carries it.
  final T item;

  /// Whether this is the selected pill.
  final bool selected;

  /// The pill's text, in the [M3ETypography.chipLabel] style.
  final String label;

  /// Called when the pill is tapped while not [selected], after a selection
  /// haptic.
  ///
  /// When null, the pill is disabled. As the KMP pill, it keeps its fill,
  /// as Compose's `SegmentedButton` does, so it still shows which pill is
  /// selected; its label and icon are in Compose's disabled colour,
  /// `onSurface` at 38%, and its border, if any, in `onSurface` at 12%, as a
  /// disabled chip's.
  final VoidCallback? onSelected;

  /// Called, with no haptic, when the pill is tapped while [selected].
  final VoidCallback? onReselected;

  /// An 18-logical-pixel icon before [label]; none when null.
  final IconData? icon;

  /// How the pill draws its unselected state. Defaults to
  /// [M3ESelectablePillStyle.filled].
  final M3ESelectablePillStyle style;

  /// The pill's border, given whether it is selected and the color scheme;
  /// the [style]'s border when null.
  final BorderSide Function(bool selected, ColorScheme colorScheme)?
  sideBuilder;

  /// The fill when [selected]; the scheme's secondaryContainer when null.
  final Color? selectedBackgroundColor;

  /// The label and icon color when [selected]; the scheme's
  /// onSecondaryContainer when null.
  final Color? selectedForegroundColor;

  /// The fill when not [selected]; when null, the scheme's
  /// [M3EColorSchemeX.insetSurfaceColor] for
  /// [M3ESelectablePillStyle.filled], and transparent for
  /// [M3ESelectablePillStyle.filledSelectedOutlineRest].
  final Color? unselectedBackgroundColor;

  /// The label and icon color when not [selected]; the scheme's
  /// onSurfaceVariant when null.
  final Color? unselectedForegroundColor;

  /// Whether selecting the pill plays a selection haptic. Defaults to true.
  final bool enableHaptics;

  /// Compose's `StateTokens.PressedStateLayerOpacity`, the alpha of the
  /// theme ripple on press (Ripple.kt).
  static const double _pressedRippleAlpha = 0.10;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final enabled = onSelected != null;
    final colors = _resolveColors(cs);
    final resolvedSide = sideBuilder?.call(selected, cs) ?? colors.side;
    // A disabled chip's outline (FilterChip's disabledBorderColor).
    final side = enabled || resolvedSide.style == BorderStyle.none
        ? resolvedSide
        : resolvedSide.copyWith(color: cs.onSurface.withValues(alpha: 0.12));
    final colorSpring = m3eReducedMotionOf(context)
        ? null
        : M3EMotionScheme.of(context).defaultEffects;
    final targetBg = selected ? colors.selectedBackground : colors.background;
    final targetFg = !enabled
        ? cs.onSurface.withValues(alpha: 0.38)
        : selected
        ? colors.selectedForeground
        : colors.foreground;
    final apple = switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };

    return Semantics(
      container: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      selected: apple ? selected : null,
      hint: apple && !selected
          ? WidgetsLocalizations.of(context).radioButtonUnselectedLabel
          : null,
      enabled: enabled,
      child: M3ETouchTarget(
        minSize: M3ETouchTarget.minSizeOf(context),
        child: M3ESpringTweenBuilder<Color?>(
          tween: M3EColorTween(end: targetBg),
          spring: colorSpring,
          builder: (context, animatedBg, _) => M3ESpringTweenBuilder<Color?>(
            tween: M3EColorTween(end: targetFg),
            spring: colorSpring,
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
                  // The label's colour, as the KMP pill's content colour.
                  splashColor: fg.withValues(alpha: _pressedRippleAlpha),
                  highlightColor: Colors.transparent,
                  hoverColor: fg.withValues(alpha: m3eHoverStateLayerOpacity),
                  focusColor: fg.withValues(alpha: m3eFocusStateLayerOpacity),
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
    if (enableHaptics) M3EHaptics.selectionClick();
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
