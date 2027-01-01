import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_figures.dart';
import '../platform/m3e_haptics.dart';
import '../platform/m3e_large_text.dart';
import '../primitives/m3e_icon_badge.dart';
import '../primitives/m3e_state_layer.dart';
import '../theme/m3e_typography.dart';

/// Compose's `StateTokens.PressedStateLayerOpacity`: the theme ripple's
/// alpha on press (Ripple.kt).
const double _pressedRippleAlpha = 0.10;

/// The colour a row draws a part in: [color] while enabled; disabled, the
/// KMP rows' colour for every part, Compose's for a disabled list item:
/// `onSurface` at 38% (`ListTokens.ItemDisabled*`).
Color _rowTone(ColorScheme cs, Color color, {required bool enabled}) =>
    enabled ? color : cs.onSurface.withValues(alpha: 0.38);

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
/// so it turns round in a right-to-left layout. The value takes at most half
/// the width it shares with the title (less the 8dp between), and wraps past
/// that, so that with large text the title keeps the rest, as in the KMP
/// row. At text half as large again or larger it goes under the title.
///
/// Tapping it plays a selection haptic, then calls [onTap]. Its press ripple
/// is Compose's `clickable`'s: the theme ripple in the content colour
/// (`onSurface` on the kit's cards and sheets) at 10%. To assistive tech it
/// is one node that says its texts and can be tapped, without the button
/// role, as Compose's `clickable` without a role.
///
/// With a null [onTap] it only shows something, such as the app's version,
/// as a [ListTile] without one: it takes no taps or focus, and has no
/// chevron.
///
/// With [enabled] false it is disabled, as the KMP row: it takes no taps or focus, and every part is in Compose's colour
/// for a disabled list item, `onSurface` at 38%, the badge too (its icon in
/// that colour, on that colour at 9%). Assistive tech hears that it is
/// disabled.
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
    this.enabled = true,
  });

  /// The row's title.
  final String title;

  /// Called when the row is tapped, after a selection haptic: the KMP row's
  /// `onClick`.
  ///
  /// Null for a row that only shows something. To disable one that can
  /// otherwise be tapped, set [enabled] to false.
  final VoidCallback? onTap;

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

  /// Whether to show the trailing chevron, on a row with an [onTap].
  /// Defaults to true.
  final bool showChevron;

  /// Whether the row takes taps and focus: the KMP row's `enabled`.
  /// Defaults to true.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    final subtitle = this.subtitle;
    final trailingText = this.trailingText;
    final icon = this.icon;
    final onTap = this.onTap;
    final value = trailingText != null && trailingText.trim().isNotEmpty
        ? m3eIsolatedFigure(context, trailingText)
        : null;
    final stacked = m3eStacksForLargeText(context);
    Color tone(Color color) => _rowTone(cs, color, enabled: enabled);
    return SizedBox(
      width: double.infinity,
      // One node, as Compose's clickable merges its descendants; disabled,
      // it says so, as Compose's disabled clickable.
      child: MergeSemantics(
        child: Semantics(
          enabled: enabled ? null : false,
          child: InkWell(
            onTap: onTap == null || !enabled
                ? null
                : () {
                    M3EHaptics.selectionClick();
                    onTap();
                  },
            splashColor: cs.onSurface.withValues(alpha: _pressedRippleAlpha),
            highlightColor: Colors.transparent,
            hoverColor: cs.onSurface.withValues(
              alpha: m3eHoverStateLayerOpacity,
            ),
            focusColor: cs.onSurface.withValues(
              alpha: m3eFocusStateLayerOpacity,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  if (icon != null) ...[
                    M3EIconBadge(
                      icon,
                      iconColor: tone(iconColor ?? cs.primary),
                    ),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: value != null && !stacked
                        ? _TitleAndValue(
                            title: _RowTexts(
                              title: title,
                              subtitle: subtitle,
                              enabled: enabled,
                            ),
                            value: Text(
                              value,
                              textAlign: TextAlign.end,
                              style: typography.supportingLabel.copyWith(
                                color: tone(cs.primary),
                              ),
                            ),
                          )
                        : _RowTexts(
                            title: title,
                            subtitle: subtitle,
                            value: value,
                            enabled: enabled,
                          ),
                  ),
                  if (showChevron && onTap != null) ...[
                    const SizedBox(width: 6),
                    // Compose's AutoMirrored KeyboardArrowRight: the same
                    // glyph, turned round in a right-to-left layout.
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: tone(cs.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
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
/// its enabled colours while the row is enabled.
///
/// With a null [onChanged] it is disabled, as the KMP row with `enabled =
/// false` and Material's [SwitchListTile]: it takes no taps or focus, its
/// texts and badge are in Compose's colour for a disabled list item, as
/// [M3ESettingRow]'s, and the switch is in its disabled colours. Assistive
/// tech hears that it is disabled, and still whether it is on.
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
  /// The row does not toggle itself: rebuild it with the new [value]. Null
  /// disables the row, as `enabled = false` does the KMP row's.
  final ValueChanged<bool>? onChanged;

  /// A line under [title]; none when null or blank.
  final String? subtitle;

  /// The icon of a leading [M3EIconBadge]; no badge when null.
  final IconData? icon;

  /// The badge's icon colour, and at 9% its fill, as the KMP row's
  /// `iconTint`; the scheme's primary when null.
  final Color? iconColor;

  void _toggle(ValueChanged<bool> onChanged) {
    M3EHaptics.selectionClick();
    onChanged(!value);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final icon = this.icon;
    final onChanged = this.onChanged;
    final toggle = onChanged == null ? null : () => _toggle(onChanged);
    final enabled = toggle != null;
    return SizedBox(
      width: double.infinity,
      // As Compose's `toggleable` with the switch role (Switch.kt): the
      // texts and the state merge into one node, which says when it is
      // disabled.
      child: MergeSemantics(
        child: Semantics(
          toggled: value,
          enabled: enabled ? null : false,
          child: InkWell(
            onTap: toggle,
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
                    M3EIconBadge(
                      icon,
                      iconColor: _rowTone(
                        cs,
                        iconColor ?? cs.primary,
                        enabled: enabled,
                      ),
                    ),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: _RowTexts(
                      title: title,
                      subtitle: subtitle,
                      enabled: enabled,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Passive, as the KMP row's: the row takes the taps, the
                  // focus and says the state.
                  ExcludeSemantics(
                    child: ExcludeFocus(
                      child: IgnorePointer(
                        child: Switch(
                          value: value,
                          // Null disables it, in its disabled colours.
                          onChanged: toggle == null ? null : (_) => toggle(),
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
/// [subtitle] (`supporting`, `onSurfaceVariant`), 2dp apart; both in the
/// disabled colour unless [enabled].
class _RowTexts extends StatelessWidget {
  const _RowTexts({
    required this.title,
    required this.subtitle,
    required this.enabled,
    this.value,
  });

  final String title;
  final String? subtitle;

  /// A setting row's value, where large text puts it under the title.
  final String? value;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    final subtitle = this.subtitle;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: typography.listTitle.copyWith(
            color: _rowTone(cs, cs.onSurface, enabled: enabled),
          ),
        ),
        if (subtitle != null && subtitle.trim().isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: typography.supporting.copyWith(
              color: _rowTone(cs, cs.onSurfaceVariant, enabled: enabled),
            ),
          ),
        ],
        if (value case final value?) ...[
          const SizedBox(height: 2),
          Text(
            value,
            style: typography.supportingLabel.copyWith(
              color: _rowTone(cs, cs.primary, enabled: enabled),
            ),
          ),
        ],
      ],
    );
  }
}

/// A setting row's title and its value, side by side as the KMP row lays them
/// out: the value first, at most half the width they share (less the 8dp
/// between), then the title in the rest, so that with large text the title
/// keeps half the row and a long value wraps. Each is centred on the other.
class _TitleAndValue extends MultiChildRenderObjectWidget {
  _TitleAndValue({required Widget title, required Widget value})
    : super(children: [title, value]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTitleAndValue(Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTitleAndValue renderObject,
  ) {
    renderObject.textDirection = Directionality.of(context);
  }
}

class _TitleAndValueData extends ContainerBoxParentData<RenderBox> {}

class _RenderTitleAndValue extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TitleAndValueData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TitleAndValueData> {
  _RenderTitleAndValue(this._textDirection);

  /// The space between the title and the value.
  static const double _gap = 8;

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _title => firstChild!;
  RenderBox get _value => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TitleAndValueData) {
      child.parentData = _TitleAndValueData();
    }
  }

  /// The most the value may take of [width].
  static double _valueMax(double width) =>
      width.isFinite ? math.max(0, (width - _gap) / 2) : double.infinity;

  /// The value's width in [width], and the title's.
  (double, double) _widths(double width) {
    final value = math.min(
      _value.getMaxIntrinsicWidth(double.infinity),
      _valueMax(width),
    );
    return (value, math.max(0, width - _gap - value));
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _title.getMinIntrinsicWidth(height) +
      _gap +
      _value.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _title.getMaxIntrinsicWidth(height) +
      _gap +
      _value.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) {
    final (value, title) = _widths(width);
    return math.max(
      _title.getMinIntrinsicHeight(title),
      _value.getMinIntrinsicHeight(value),
    );
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final (value, title) = _widths(width);
    return math.max(
      _title.getMaxIntrinsicHeight(title),
      _value.getMaxIntrinsicHeight(value),
    );
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  /// The constraints of the value, then the title's for the value's width.
  BoxConstraints _valueConstraints(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: _valueMax(constraints.maxWidth));

  BoxConstraints _titleConstraints(BoxConstraints constraints, double value) {
    if (!constraints.hasBoundedWidth) return const BoxConstraints();
    // The rest, as the Expanded the title is in a row without a value.
    return BoxConstraints.tightFor(
      width: math.max(0, constraints.maxWidth - _gap - value),
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final value = _value.getDryLayout(_valueConstraints(constraints));
    final title = _title.getDryLayout(
      _titleConstraints(constraints, value.width),
    );
    return constraints.constrain(
      Size(
        title.width + _gap + value.width,
        math.max(title.height, value.height),
      ),
    );
  }

  @override
  void performLayout() {
    _value.layout(_valueConstraints(constraints), parentUsesSize: true);
    _title.layout(
      _titleConstraints(constraints, _value.size.width),
      parentUsesSize: true,
    );
    final title = _title.size;
    final value = _value.size;
    size = constraints.constrain(
      Size(
        title.width + _gap + value.width,
        math.max(title.height, value.height),
      ),
    );
    final ltr = _textDirection == TextDirection.ltr;
    (_title.parentData! as _TitleAndValueData).offset = Offset(
      ltr ? 0 : size.width - title.width,
      (size.height - title.height) / 2,
    );
    (_value.parentData! as _TitleAndValueData).offset = Offset(
      ltr ? size.width - value.width : 0,
      (size.height - value.height) / 2,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
