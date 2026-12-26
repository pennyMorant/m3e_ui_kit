import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../primitives/m3e_icon_badge.dart';
import '../primitives/m3e_state_layer.dart';
import '../theme/m3e_typography.dart';

/// Compose's `StateTokens.PressedStateLayerOpacity`: the theme ripple's
/// alpha on press (Ripple.kt).
const double _pressedRippleAlpha = 0.10;

/// A settings or detail row that opens something, made for the items of
/// `M3ESegmentedCardList` and the body of `showM3EBottomSheet`: the KMP
/// kit's `M3ESettingRow`.
///
/// The whole row is one tap target, as wide as it may be, padded 16dp at
/// the sides and 14dp above and below. From start to end: an optional
/// [M3EIconBadge] of [icon] and 14dp, [title] (`listTitle`, `onSurface`)
/// over [subtitle] (`supporting`, `onSurfaceVariant`, 2dp below), then
/// [trailingText] (`supportingLabel`, `primary`, 8dp before it) and a 20dp
/// `onSurfaceVariant` chevron (6dp before it) that points to the end side,
/// so it turns round in a right-to-left layout.
///
/// Tapping it plays a selection haptic, then calls [onTap]. Its press ripple
/// is Compose's `clickable`'s: the theme ripple in the content colour
/// (`onSurface` on the kit's cards and sheets) at 10%. To assistive tech it
/// is one node that says its texts and can be tapped, without the button
/// role, as Compose's `clickable` without a role.
class M3ESettingRow extends StatelessWidget {
  /// Creates a setting row titled [title].
  const M3ESettingRow({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.trailingText,
    this.showChevron = true,
  });

  /// The row's title.
  final String title;

  /// Called when the row is tapped, after a selection haptic: the KMP row's
  /// `onClick`.
  final VoidCallback onTap;

  /// A line under [title]; none when null or blank.
  final String? subtitle;

  /// The icon of a leading [M3EIconBadge]; no badge when null.
  final IconData? icon;

  /// The badge's icon colour, and at 9% its fill, as the KMP row's
  /// `iconTint`; the scheme's primary when null.
  final Color? iconColor;

  /// A short value before the chevron, in the scheme's primary; none when
  /// null or blank.
  final String? trailingText;

  /// Whether to show the trailing chevron. Defaults to true.
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    final subtitle = this.subtitle;
    final trailingText = this.trailingText;
    final icon = this.icon;
    return SizedBox(
      width: double.infinity,
      // One node, as Compose's clickable merges its descendants.
      child: MergeSemantics(
        child: InkWell(
          onTap: () {
            M3EHaptics.selectionClick();
            onTap();
          },
          splashColor: cs.onSurface.withValues(alpha: _pressedRippleAlpha),
          highlightColor: Colors.transparent,
          hoverColor: cs.onSurface.withValues(alpha: m3eHoverStateLayerOpacity),
          focusColor: cs.onSurface.withValues(alpha: m3eFocusStateLayerOpacity),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                if (icon != null) ...[
                  M3EIconBadge(icon, iconColor: iconColor ?? cs.primary),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: _RowTexts(title: title, subtitle: subtitle),
                ),
                if (trailingText != null && trailingText.trim().isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Text(
                    trailingText,
                    style: typography.supportingLabel.copyWith(
                      color: cs.primary,
                    ),
                  ),
                ],
                if (showChevron) ...[
                  const SizedBox(width: 6),
                  // Compose's AutoMirrored KeyboardArrowRight: the same
                  // glyph, turned round in a right-to-left layout.
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: cs.onSurfaceVariant,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A row that is one switch, with a title, an optional subtitle and an
/// optional icon badge: the KMP kit's `M3EToggleRow`, made for the items of
/// `M3ESegmentedCardList`.
///
/// The row is as wide as it may be, padded 16dp at the sides and 12dp above
/// and below, and lays out as [M3ESettingRow] up to its texts; 12dp after
/// them is Material's [Switch] (52 by 48dp), whose thumb shows a 14dp check
/// while on.
///
/// The whole row is the switch: one focus stop that says the title (and
/// subtitle), that it is a switch and whether it is on, toggled by a tap
/// anywhere on it. A tap plays a selection haptic, then calls [onChanged]
/// with the new state. The [Switch] itself takes no input and says nothing,
/// as the KMP row's passive `Switch` (`onCheckedChange = null`); it keeps
/// its enabled colours.
class M3EToggleRow extends StatelessWidget {
  /// Creates a toggle row titled [title].
  const M3EToggleRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
    this.iconColor,
  });

  /// The row's title.
  final String title;

  /// Whether the switch is on: the KMP row's `checked`.
  final bool value;

  /// Called with the new state when the row is tapped, after a selection
  /// haptic: the KMP row's `onCheckedChange`.
  ///
  /// The row does not toggle itself: rebuild it with the new [value].
  final ValueChanged<bool> onChanged;

  /// A line under [title]; none when null or blank.
  final String? subtitle;

  /// The icon of a leading [M3EIconBadge]; no badge when null.
  final IconData? icon;

  /// The badge's icon colour, and at 9% its fill, as the KMP row's
  /// `iconTint`; the scheme's primary when null.
  final Color? iconColor;

  void _toggle() {
    M3EHaptics.selectionClick();
    onChanged(!value);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final icon = this.icon;
    return SizedBox(
      width: double.infinity,
      // As Compose's `toggleable` with the switch role (Switch.kt): the
      // texts and the state merge into one node.
      child: MergeSemantics(
        child: Semantics(
          toggled: value,
          child: InkWell(
            onTap: _toggle,
            splashColor: cs.onSurface.withValues(alpha: _pressedRippleAlpha),
            highlightColor: Colors.transparent,
            hoverColor: cs.onSurface.withValues(
              alpha: m3eHoverStateLayerOpacity,
            ),
            focusColor: cs.onSurface.withValues(
              alpha: m3eFocusStateLayerOpacity,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  if (icon != null) ...[
                    M3EIconBadge(icon, iconColor: iconColor ?? cs.primary),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: _RowTexts(title: title, subtitle: subtitle),
                  ),
                  const SizedBox(width: 12),
                  // Passive, as the KMP row's: the row takes the taps, the
                  // focus and says the state.
                  ExcludeSemantics(
                    child: ExcludeFocus(
                      child: IgnorePointer(
                        child: Switch(
                          value: value,
                          onChanged: (_) => _toggle(),
                          // Compose's Switch is 52dp wide in its 48dp touch
                          // target; Flutter's pads it to 60 by default.
                          padding: EdgeInsets.zero,
                          thumbIcon: WidgetStateProperty.resolveWith(
                            (states) => states.contains(WidgetState.selected)
                                ? const Icon(Icons.check_rounded, size: 14)
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The rows' [title] (`listTitle`, `onSurface`) over an optional
/// [subtitle] (`supporting`, `onSurfaceVariant`), 2dp apart.
class _RowTexts extends StatelessWidget {
  const _RowTexts({required this.title, required this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    final subtitle = this.subtitle;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: typography.listTitle.copyWith(color: cs.onSurface)),
        if (subtitle != null && subtitle.trim().isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: typography.supporting.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}
