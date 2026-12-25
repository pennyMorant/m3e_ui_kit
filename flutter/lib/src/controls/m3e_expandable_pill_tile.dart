import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../primitives/m3e_icon_badge.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_typography.dart';
import 'm3e_selectable_pill_group.dart';

/// A settings list tile that displays the active selection as a pill badge on
/// the main bar and smoothly expands an inline [M3ESelectablePillGroup] below
/// the header instead of interrupting flow with a modal bottom sheet. Under
/// reduced motion the options appear and go at once.
///
/// Its header tells assistive tech whether the options are expanded or
/// collapsed, as [PopupMenuButton] and [SubmenuButton] mark theirs.
class M3EExpandablePillTile<T> extends StatefulWidget {
  /// Creates a collapsed tile with a pill for each of [items].
  const M3EExpandablePillTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.items,
    required this.selectedValue,
    required this.valueBuilder,
    required this.labelBuilder,
    required this.selectedBadgeLabel,
    required this.onChanged,
    this.enableHaptics = true,
  });

  /// The header's leading icon, drawn in an [M3EIconBadge].
  final IconData icon;

  /// The header's title.
  final String title;

  /// A line under [title], ending in an ellipsis when it does not fit; none
  /// when null.
  final String? subtitle;

  /// The options, a pill each, as [M3ESelectablePillGroup.items].
  final List<T> items;

  /// The selected option's value, as [M3ESelectablePillGroup.selectedValue].
  final Object? selectedValue;

  /// The value an option stands for, compared with [selectedValue].
  final Object? Function(T item) valueBuilder;

  /// The text of an option's pill.
  final String Function(BuildContext context, T item) labelBuilder;

  /// The text of the badge at the end of the header, which shows the
  /// current selection.
  final String selectedBadgeLabel;

  /// Called with the option the user picks; the tile then collapses.
  ///
  /// Tapping the selected option only collapses the tile. The tile does not
  /// change its own selection: rebuild it with the new [selectedValue] and
  /// [selectedBadgeLabel].
  final ValueChanged<T> onChanged;

  /// Whether the tile plays its selection haptics, when the header is
  /// tapped and when an option is picked. Defaults to true.
  final bool enableHaptics;

  @override
  State<M3EExpandablePillTile<T>> createState() =>
      _M3EExpandablePillTileState<T>();
}

class _M3EExpandablePillTileState<T> extends State<M3EExpandablePillTile<T>> {
  bool _expanded = false;

  void _toggle() {
    if (widget.enableHaptics) {
      M3EHaptics.selectionClick();
    }
    setState(() => _expanded = !_expanded);
  }

  void _select(T item) {
    widget.onChanged(item);
    _collapse();
  }

  void _collapse() => setState(() => _expanded = false);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final disableAnimations = m3eReducedMotionOf(context);
    final duration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 240);

    final options = Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: M3ESelectablePillGroup<T>(
        items: widget.items,
        selectedValue: widget.selectedValue,
        valueBuilder: widget.valueBuilder,
        labelBuilder: widget.labelBuilder,
        onSelected: _select,
        // Tapping the current option closes the tile too.
        onReselected: (_) => _collapse(),
        enableHaptics: widget.enableHaptics,
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: _expanded,
          child: ListTile(
            // The kit's row type, as the KMP kit's setting rows: a listTitle
            // title over a supporting subtitle.
            titleTextStyle: context.m3eTypography.listTitle.copyWith(
              color: cs.onSurface,
            ),
            subtitleTextStyle: context.m3eTypography.supporting.copyWith(
              color: cs.onSurfaceVariant,
            ),
            leading: M3EIconBadge(widget.icon),
            title: Text(widget.title),
            subtitle: widget.subtitle == null
                ? null
                : Text(
                    widget.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    widget.selectedBadgeLabel,
                    style: context.m3eTypography.label.copyWith(
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0.0,
                  duration: duration,
                  curve: M3EEasing.easeOutCubic,
                  child: const Icon(Icons.expand_more_rounded),
                ),
              ],
            ),
            onTap: _toggle,
          ),
        ),
        // Under reduced motion the options appear and go at once, as the
        // kit's other components snap (KMP's tween(0)). An AnimatedCrossFade
        // with a zero duration would instead finish its size animation
        // inside its own layout, which Flutter rejects.
        if (!disableAnimations)
          AnimatedCrossFade(
            duration: duration,
            sizeCurve: M3EEasing.easeOutCubic,
            firstCurve: M3EEasing.easeOutCubic,
            secondCurve: M3EEasing.easeOutCubic,
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox(width: double.infinity),
            secondChild: options,
          )
        else if (_expanded)
          options,
      ],
    );
  }
}
