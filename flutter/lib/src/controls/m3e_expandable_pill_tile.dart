/*
 * Copyright 2022 The Android Open Source Project
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Modified for m3e_ui_kit: the tile's header row is a Dart port of the
 * clickable ListItem of androidx.compose.material3 1.5.0 (ListItem.kt's
 * InteractiveListItem and its decorators; m3e_list_item_layout.dart has the
 * layout, the tokens and the shape morph). Its spring is the
 * theme's fast spatial one (M3EMotionScheme, for Compose's MotionScheme),
 * and the shape jumps to its end state when the platform asks for reduced
 * motion.
 */

import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../platform/m3e_large_text.dart';
import '../primitives/m3e_icon_badge.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_springs.dart';
import '../theme/m3e_typography.dart';
import 'm3e_list_item_layout.dart';
import 'm3e_selectable_pill_group.dart';

/// A settings list tile that displays the active selection as a pill badge on
/// the main bar and smoothly expands an inline [M3ESelectablePillGroup] below
/// the header instead of interrupting flow with a modal bottom sheet. The
/// options open and close, sliding and fading, and the chevron turns, with
/// the theme's default springs ([M3EMotionScheme]: spatial for the size and
/// the turn, effects for the fade), as the KMP tile's; under reduced motion
/// they appear and go at once.
///
/// The header is Compose's clickable `ListItem` on a transparent container,
/// as the KMP kit's: padded 16 at the sides and 10 above and below, 12
/// between the icon badge, the text and the selection badge, and at least 56
/// tall (72 with a [subtitle]). Its ripple is clipped to its shape, which
/// rounds from 4 to 12 under a mouse and to 16 while focused or pressed, on
/// the theme's fast spatial spring (at once under reduced motion).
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
  /// when null or blank.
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

class _M3EExpandablePillTileState<T> extends State<M3EExpandablePillTile<T>>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;

  /// The header's hover, focus and press states, which pick its shape.
  final WidgetStatesController _states = WidgetStatesController();
  late final M3EListItemShapeMorph _morph;

  @override
  void initState() {
    super.initState();
    _morph = M3EListItemShapeMorph(this, m3eListItemShape);
    _states.addListener(_handleStatesChanged);
  }

  @override
  void dispose() {
    _states.dispose();
    _morph.dispose();
    super.dispose();
  }

  void _handleStatesChanged() {
    // The ink well can update its states while it is built; morphing then
    // would rebuild an ancestor of it during the build, so that waits for
    // the frame's end.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncShape();
      });
      return;
    }
    _syncShape();
  }

  // ListItemShapes.shapeForInteraction: pressed, then focused, then hovered.
  void _syncShape() {
    final states = _states.value;
    final target = states.contains(WidgetState.pressed)
        ? m3eListItemActiveShape
        : states.contains(WidgetState.focused)
        ? m3eListItemActiveShape
        : states.contains(WidgetState.hovered)
        ? m3eListItemHoveredShape
        : m3eListItemShape;
    if (m3eReducedMotionOf(context)) {
      _morph.snapTo(target);
    } else {
      _morph.animateTo(target, M3EMotionScheme.of(context).fastSpatial);
    }
  }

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
    // The theme's springs, as the KMP tile's; none under reduced motion.
    final motion = disableAnimations ? null : M3EMotionScheme.of(context);

    // ListItemDefaults.colors(): the leading and trailing content in
    // ItemLeadingIconColor and ItemTrailingIconColor, the ripple in the
    // content color (ItemLabelTextColor).
    final sideIcons = IconThemeData(color: cs.onSurfaceVariant);
    final rippleColor = cs.onSurface;

    // Large text puts the badge under the title and the subtitle, which then
    // wraps, as a setting row's value.
    final stacked = m3eStacksForLargeText(context);
    final subtitle = (widget.subtitle?.trim().isEmpty ?? true)
        ? null
        : Text(
            widget.subtitle!,
            maxLines: stacked ? null : 1,
            overflow: stacked ? null : TextOverflow.ellipsis,
            style: context.m3eTypography.supporting.copyWith(
              color: cs.onSurfaceVariant,
            ),
          );
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
    );

    // The kit's row type, as the KMP kit's setting rows: a listTitle title
    // over a supporting subtitle.
    final row = M3EListItemLayout(
      // LeadingDecorator.
      leading: Padding(
        padding: const EdgeInsetsDirectional.only(
          end: m3eListItemInternalSpacing,
        ),
        child: IconTheme.merge(
          data: sideIcons,
          child: M3EIconBadge(widget.icon),
        ),
      ),
      content: Text(
        widget.title,
        style: context.m3eTypography.listTitle.copyWith(color: cs.onSurface),
      ),
      supporting: !stacked
          ? subtitle
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [?subtitle, badge],
            ),
      // TrailingDecorator.
      trailing: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: m3eListItemInternalSpacing,
        ),
        child: IconTheme.merge(
          data: sideIcons,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!stacked) ...[
                // Squeezed, the badge wraps its text rather than overflow,
                // as Compose's Row lets it.
                Flexible(child: badge),
                const SizedBox(width: 6),
              ],
              M3ESpringTweenBuilder<double>(
                tween: Tween<double>(end: _expanded ? math.pi : 0.0),
                spring: motion?.defaultSpatial,
                builder: (context, angle, chevron) =>
                    Transform.rotate(angle: angle, child: chevron),
                child: const Icon(Icons.expand_more_rounded),
              ),
            ],
          ),
        ),
      ),
    );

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
        // A node of its own, as the KMP tile's header: the options below are
        // beside it, not in it.
        Semantics(
          container: true,
          expanded: _expanded,
          // InteractiveListItem: a transparent container clipped to the
          // morphing shape, clickable with Compose's ripple.
          child: AnimatedBuilder(
            animation: _morph.progress,
            builder: (context, child) => InkWell(
              onTap: _toggle,
              statesController: _states,
              // The ink well clips its ripple and state layers to this, and
              // updates them as it changes.
              customBorder: _morph.value,
              splashFactory: InkRipple.splashFactory,
              splashColor: rippleColor.withValues(
                alpha: m3eListItemPressedOpacity,
              ),
              highlightColor: Colors.transparent,
              focusColor: rippleColor.withValues(
                alpha: m3eListItemFocusOpacity,
              ),
              hoverColor: rippleColor.withValues(
                alpha: m3eListItemHoverOpacity,
              ),
              child: child,
            ),
            // Marked for assistive tech as ListTile marked the row: a
            // button, enabled and not selected.
            child: Semantics(
              button: true,
              selected: false,
              enabled: true,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  m3eListItemStartPadding,
                  m3eListItemTopPadding,
                  m3eListItemEndPadding,
                  m3eListItemBottomPadding,
                ),
                child: row,
              ),
            ),
          ),
        ),
        _ExpandVertically(visible: _expanded, motion: motion, child: options),
      ],
    );
  }
}

/// KMP's `AnimatedVisibility(expandVertically(expandFrom = Alignment.Top) +
/// fadeIn, shrinkVertically(shrinkTowards = Alignment.Top) + fadeOut)`:
/// [child] is revealed from the top down as it fades in, and hidden from
/// the bottom up as it fades out, the size with [motion]'s default spatial
/// spring and the opacity with its default effects spring, each from where
/// it is. Once hidden, [child] is not built. With no [motion] (reduced
/// motion) it shows and goes at once.
class _ExpandVertically extends StatefulWidget {
  const _ExpandVertically({
    required this.visible,
    required this.motion,
    required this.child,
  });

  final bool visible;
  final M3EMotionScheme? motion;
  final Widget child;

  @override
  State<_ExpandVertically> createState() => _ExpandVerticallyState();
}

class _ExpandVerticallyState extends State<_ExpandVertically>
    with TickerProviderStateMixin {
  // The share of the child's height shown, which the spatial spring may
  // take past either end, and its opacity.
  late final AnimationController _size = AnimationController.unbounded(
    vsync: this,
    value: widget.visible ? 1 : 0,
  );
  // Compose's expandVertically springs the clip's height in pixels, to
  // within 0.01px. This springs a share of the height, so the spring's
  // usual 0.01 would end it up to 1% short, a jump that shows: it ends
  // within a hundredth of that instead.
  static const double _sizeThreshold = 1e-4;

  late final AnimationController _alpha = AnimationController(
    vsync: this,
    value: widget.visible ? 1 : 0,
  );

  @override
  void didUpdateWidget(covariant _ExpandVertically oldWidget) {
    super.didUpdateWidget(oldWidget);
    final motion = widget.motion;
    final target = widget.visible ? 1.0 : 0.0;
    if (motion == null) {
      _size.value = target;
      _alpha.value = target;
      return;
    }
    if (widget.visible == oldWidget.visible) return;
    m3eAnimateSpring(
      _size,
      target,
      motion.defaultSpatial,
      visibilityThreshold: _sizeThreshold,
    );
    m3eAnimateSpring(_alpha, target, motion.defaultEffects);
  }

  @override
  void dispose() {
    _size.dispose();
    _alpha.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_size, _alpha]),
      builder: (context, child) {
        final hidden =
            !widget.visible && !_size.isAnimating && !_alpha.isAnimating;
        if (hidden) return const SizedBox(width: double.infinity);
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: math.max(_size.value, 0),
            child: Opacity(opacity: _alpha.value, child: child),
          ),
        );
      },
      child: widget.child,
    );
  }
}
