import 'dart:math' as math;

import 'package:flutter/rendering.dart';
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
/// so it turns round in a right-to-left layout. The value takes at most half
/// the width it shares with the title (less the 8dp between), and wraps past
/// that, so that with large text the title keeps the rest, as in the KMP
/// row.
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
                  child: trailingText != null && trailingText.trim().isNotEmpty
                      ? _TitleAndValue(
                          title: _RowTexts(title: title, subtitle: subtitle),
                          value: Text(
                            trailingText,
                            textAlign: TextAlign.end,
                            style: typography.supportingLabel.copyWith(
                              color: cs.primary,
                            ),
                          ),
                        )
                      : _RowTexts(title: title, subtitle: subtitle),
                ),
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
