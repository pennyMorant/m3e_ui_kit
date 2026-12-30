import 'dart:math' as math;
import 'dart:ui' show SemanticsRole, lerpDouble;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_typography.dart';
import 'm3e_nav_destination.dart';
import 'm3e_shell_nav_bar_style.dart';

/// A Material 3 Expressive floating pill navigation bar whose active indicator
/// can be dragged continuously across destinations with spring physics,
/// velocity stretch, icon micro-bounce, and release-to-commit page switching.
class M3EShellNavBar extends StatefulWidget {
  /// Creates a floating navigation bar.
  const M3EShellNavBar({
    super.key,
    required this.currentIndex,
    required this.destinations,
    required this.onDestinationSelected,
    this.onPreviewIndexChanged,
    this.style = const M3EShellNavBarStyle(),
  });

  /// The index of the current destination in [destinations].
  final int currentIndex;

  /// The destinations, from the start side: left to right, or right to left
  /// in a right-to-left layout.
  final List<M3ENavDestination> destinations;

  /// Called with the index of the destination the user picks, by a tap or
  /// by releasing (or flicking) the dragged indicator; never with
  /// [currentIndex].
  ///
  /// The bar does not change its own selection: rebuild it with the new
  /// [currentIndex].
  final ValueChanged<int> onDestinationSelected;

  /// Called while the indicator is dragged, with the index of the
  /// destination under it each time that changes, and with null when the
  /// drag ends or is cancelled.
  final ValueChanged<int?>? onPreviewIndexChanged;

  /// The bar's colors, sizes and behaviour.
  final M3EShellNavBarStyle style;

  @override
  State<M3EShellNavBar> createState() => _M3EShellNavBarState();
}

class _SlotMetric {
  const _SlotMetric({required this.left, required this.width});

  final double left;
  final double width;

  double get center => left + width / 2;

  bool closeTo(_SlotMetric other) =>
      (left - other.left).abs() < 0.5 && (width - other.width).abs() < 0.5;
}

class _M3EShellNavBarState extends State<M3EShellNavBar>
    with SingleTickerProviderStateMixin {
  static const _snapSpring = SpringDescription(
    mass: 1,
    stiffness: 520,
    damping: 32,
  );

  final GlobalKey _trackKey = GlobalKey();
  final List<GlobalKey> _itemKeys = [];
  late final AnimationController _snapController;

  List<_SlotMetric> _slots = const [];
  double _trackWidth = 0;
  bool _measureScheduled = false;

  bool _isDragging = false;
  double? _pointerDownLocalX;

  /// The pointer of the current drag was cancelled (by the system taking
  /// the gesture, say). Flutter's drag recognizer then still reports a drag
  /// end, which must not commit the previewed destination: the KMP bar
  /// snaps back without selecting.
  bool _pointerCancelled = false;
  double _dragPillLeft = 0;
  double _dragPillWidth = 0;
  double _dragStretch = 0;
  double _grabAnchor = 0.5;
  int? _previewIndex;

  double? _snapFromLeft;
  double? _snapFromWidth;

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController.unbounded(vsync: this, value: 1);
    _syncItemKeys();
    _scheduleMeasure();
  }

  @override
  void didUpdateWidget(covariant M3EShellNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncItemKeys();
    if (oldWidget.destinations.length != widget.destinations.length) {
      _isDragging = false;
      _dragStretch = 0;
      _previewIndex = null;
      _snapFromLeft = null;
      _snapFromWidth = null;
      _snapController.value = 1;
      _scheduleMeasure();
      return;
    }
    if (oldWidget.currentIndex != widget.currentIndex && !_isDragging) {
      // Start from wherever the pill is drawn right now (resting on the old
      // slot, mid-snap, or at a drag release point), never from the origin of
      // an earlier, already finished snap.
      final origin = _currentDisplayedPill(targetIndex: oldWidget.currentIndex);
      _snapFromLeft = origin?.$1;
      _snapFromWidth = origin?.$2;
      _runSnap(velocityPxPerSec: 0);
      _scheduleMeasure();
    }
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  void _runSnap({required double velocityPxPerSec}) {
    if (m3eReducedMotionOf(context)) {
      _snapController.value = 1;
      return;
    }
    var normalizedVelocity = 0.0;
    final target = _metricFor(widget.currentIndex);
    final fromLeft = _snapFromLeft;
    if (target != null && fromLeft != null) {
      final delta = target.left - fromLeft;
      if (delta.abs() > 8) {
        normalizedVelocity = (velocityPxPerSec / delta).clamp(-3.2, 3.2);
      }
    }
    _snapController.animateWith(
      SpringSimulation(_snapSpring, 0, 1, normalizedVelocity),
    );
  }

  void _syncItemKeys() {
    while (_itemKeys.length < widget.destinations.length) {
      _itemKeys.add(GlobalKey());
    }
    if (_itemKeys.length > widget.destinations.length) {
      _itemKeys.removeRange(widget.destinations.length, _itemKeys.length);
    }
  }

  void _scheduleMeasure() {
    if (_measureScheduled) return;
    _measureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      if (!mounted) return;
      _measureSlots();
    });
  }

  bool _measureSlots() {
    final trackBox = _trackKey.currentContext?.findRenderObject() as RenderBox?;
    if (trackBox == null || !trackBox.hasSize) return false;

    final nextSlots = <_SlotMetric>[];
    for (final key in _itemKeys) {
      final box = key.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) return false;
      final offset = box.localToGlobal(Offset.zero, ancestor: trackBox);
      nextSlots.add(_SlotMetric(left: offset.dx, width: box.size.width));
    }

    final nextTrackWidth = trackBox.size.width;
    var changed =
        nextSlots.length != _slots.length ||
        (nextTrackWidth - _trackWidth).abs() >= 0.5;
    if (!changed) {
      for (var i = 0; i < nextSlots.length; i++) {
        if (!nextSlots[i].closeTo(_slots[i])) {
          changed = true;
          break;
        }
      }
    }

    if (changed) {
      setState(() {
        _slots = nextSlots;
        _trackWidth = nextTrackWidth;
      });
    }
    return true;
  }

  _SlotMetric? _metricFor(int index) {
    if (_slots.isEmpty) return null;
    final clamped = index.clamp(0, _slots.length - 1);
    return _slots[clamped];
  }

  double? _localFingerX(Offset globalPosition) {
    final trackBox = _trackKey.currentContext?.findRenderObject() as RenderBox?;
    if (trackBox == null || !trackBox.hasSize) return null;
    return trackBox.globalToLocal(globalPosition).dx;
  }

  /// The pill's on-screen (left, width). While a snap runs it is interpolated
  /// toward [targetIndex], which defaults to the current index.
  (double, double)? _currentDisplayedPill({int? targetIndex}) {
    if (_isDragging) {
      return (_dragPillLeft, _dragPillWidth);
    }
    final target = _metricFor(targetIndex ?? widget.currentIndex);
    if (target == null) return null;
    if (_snapFromLeft == null ||
        _snapFromWidth == null ||
        !_snapController.isAnimating) {
      return (target.left, target.width);
    }
    final t = _snapController.value;
    final width = math.max(
      44.0,
      lerpDouble(_snapFromWidth!, target.width, t.clamp(0.0, 1.0)) ??
          target.width,
    );
    final rawLeft = lerpDouble(_snapFromLeft!, target.left, t) ?? target.left;
    final maxLeft = (_trackWidth - width).clamp(0.0, double.infinity);
    final left = rawLeft.clamp(-4.0, maxLeft + 4.0);
    return (left, width);
  }

  double _interpolatedWidthFor(double fingerX) {
    if (_slots.isEmpty) return 48;
    if (_slots.length == 1) return _slots.first.width;
    // Left to right, whatever the text direction (in RTL, index 0 is
    // rightmost).
    final slots = _slots.first.center > _slots.last.center
        ? _slots.reversed.toList(growable: false)
        : _slots;
    if (fingerX <= slots.first.center) return slots.first.width;
    if (fingerX >= slots.last.center) return slots.last.width;

    for (var i = 0; i < slots.length - 1; i++) {
      final a = slots[i];
      final b = slots[i + 1];
      if (fingerX >= a.center && fingerX <= b.center) {
        final span = (b.center - a.center).abs();
        if (span < 0.01) return a.width;
        final t = ((fingerX - a.center) / span).clamp(0.0, 1.0);
        return lerpDouble(a.width, b.width, t) ?? a.width;
      }
    }
    return slots.last.width;
  }

  int _nearestSlotIndex(double centerX) {
    var bestIndex = 0;
    var bestDistance = double.infinity;
    for (var i = 0; i < _slots.length; i++) {
      final dist = (centerX - _slots[i].center).abs();
      if (dist < bestDistance) {
        bestDistance = dist;
        bestIndex = i;
      }
    }
    return bestIndex;
  }

  void _triggerSelectionHaptic() {
    if (widget.style.enableHaptics) {
      M3EHaptics.selectionClick();
    }
  }

  void _handleDragStart(DragStartDetails details) {
    if (!widget.style.enableDrag || widget.destinations.length <= 1) return;
    _measureSlots();
    if (_slots.length != widget.destinations.length) return;

    final fingerX = _localFingerX(details.globalPosition);
    final current = _currentDisplayedPill();
    if (fingerX == null || current == null) return;

    final (pillLeft, pillWidth) = current;
    final startX = _pointerDownLocalX ?? fingerX;
    final insidePill =
        startX >= pillLeft && startX <= pillLeft + pillWidth && pillWidth > 0;
    final anchor = insidePill
        ? ((startX - pillLeft) / pillWidth).clamp(0.15, 0.85)
        : 0.5;

    _isDragging = true;
    _grabAnchor = anchor;
    _dragPillLeft = pillLeft;
    _dragPillWidth = pillWidth;
    _dragStretch = 0;
    _previewIndex = widget.currentIndex;
    _snapFromLeft = null;
    _snapFromWidth = null;
    _triggerSelectionHaptic();
    _updateDragForFingerX(fingerX, deltaDx: 0);
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (!_isDragging || _slots.length != widget.destinations.length) return;
    final fingerX = _localFingerX(details.globalPosition);
    if (fingerX == null) return;
    _updateDragForFingerX(fingerX, deltaDx: details.delta.dx);
  }

  void _updateDragForFingerX(double fingerX, {required double deltaDx}) {
    final width = _interpolatedWidthFor(fingerX);
    final maxLeft = (_trackWidth - width).clamp(0.0, double.infinity);
    final rawLeft = fingerX - width * _grabAnchor;
    final double clampedLeft;
    if (rawLeft < 0) {
      clampedLeft = (rawLeft * 0.15).clamp(-4.0, 0.0);
    } else if (rawLeft > maxLeft) {
      clampedLeft = maxLeft + ((rawLeft - maxLeft) * 0.15).clamp(0.0, 4.0);
    } else {
      clampedLeft = rawLeft;
    }

    final nearest = _nearestSlotIndex(clampedLeft + width / 2);
    if (nearest != _previewIndex) {
      _triggerSelectionHaptic();
      widget.onPreviewIndexChanged?.call(nearest);
    }

    setState(() {
      _dragPillLeft = clampedLeft;
      _dragPillWidth = width;
      _dragStretch = (deltaDx.abs() / 22.0).clamp(0.0, 1.0);
      _previewIndex = nearest;
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    if (!_isDragging) return;
    if (_pointerCancelled) {
      _handleDragCancel();
      return;
    }
    var targetIndex = _previewIndex ?? widget.currentIndex;
    final velocity = details.primaryVelocity ?? 0;

    if (velocity.abs() > 450 &&
        targetIndex == widget.currentIndex &&
        _slots.length == widget.destinations.length) {
      final currentSlot = _slots[widget.currentIndex];
      final movedDelta =
          (_dragPillLeft + _dragPillWidth / 2) - currentSlot.center;
      // Velocity and travel are positive to the right; in RTL the
      // destinations run right to left, so rightward is the previous one.
      final rightward = Directionality.of(context) == TextDirection.rtl
          ? -1
          : 1;
      final step = velocity > 0 && movedDelta > 8
          ? rightward
          : velocity < 0 && movedDelta < -8
          ? -rightward
          : 0;
      final flicked = targetIndex + step;
      if (flicked >= 0 && flicked < widget.destinations.length) {
        targetIndex = flicked;
      }
    }

    final fromLeft = _dragPillLeft;
    final fromWidth = _dragPillWidth;

    setState(() {
      _isDragging = false;
      _dragStretch = 0;
      _previewIndex = null;
      _snapFromLeft = fromLeft;
      _snapFromWidth = fromWidth;
    });
    widget.onPreviewIndexChanged?.call(null);

    _runSnap(velocityPxPerSec: velocity);

    if (targetIndex != widget.currentIndex) {
      widget.onDestinationSelected(targetIndex);
    }
  }

  void _handleDragCancel() {
    if (!_isDragging) return;
    final fromLeft = _dragPillLeft;
    final fromWidth = _dragPillWidth;

    setState(() {
      _isDragging = false;
      _dragStretch = 0;
      _previewIndex = null;
      _snapFromLeft = fromLeft;
      _snapFromWidth = fromWidth;
    });
    widget.onPreviewIndexChanged?.call(null);

    _runSnap(velocityPxPerSec: 0);
  }

  void _handleTap(int index) {
    if (index == widget.currentIndex) return;
    _triggerSelectionHaptic();
    // didUpdateWidget picks the snap origin once the parent applies the index.
    widget.onDestinationSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    _syncItemKeys();
    if (_slots.length != widget.destinations.length) {
      _scheduleMeasure();
    }

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final style = widget.style;
    final isDark = cs.brightness == Brightness.dark;
    final disableAnimations = m3eReducedMotionOf(context);
    final highlightedIndex = _isDragging
        ? (_previewIndex ?? widget.currentIndex)
        : widget.currentIndex;

    final backgroundColor = style.backgroundColor ?? cs.surfaceContainer;
    final indicatorColor = style.indicatorColor ?? cs.secondaryContainer;
    final shadowColor =
        style.shadowColor ?? cs.shadow.withValues(alpha: isDark ? 0.45 : 0.20);
    final targetScaleX = _isDragging
        ? style.dragScale + _dragStretch * 0.05
        : 1.0;
    final targetScaleY = _isDragging
        ? style.dragScale - _dragStretch * 0.06
        : 1.0;

    // The bar repaints on every frame of a drag or a move between
    // destinations; on a layer of its own, the page around it does not.
    return RepaintBoundary(
      child: Listener(
        onPointerDown: (event) {
          _pointerCancelled = false;
          _pointerDownLocalX = _localFingerX(event.position);
        },
        onPointerUp: (_) => _pointerDownLocalX = null,
        // Runs before the drag recognizer sees the cancel.
        onPointerCancel: (_) {
          _pointerCancelled = true;
          _pointerDownLocalX = null;
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: style.enableDrag ? _handleDragStart : null,
          onHorizontalDragUpdate: style.enableDrag ? _handleDragUpdate : null,
          onHorizontalDragEnd: style.enableDrag ? _handleDragEnd : null,
          onHorizontalDragCancel: style.enableDrag ? _handleDragCancel : null,
          child: Material(
            color: backgroundColor,
            elevation: style.elevation,
            shadowColor: shadowColor,
            shape: StadiumBorder(
              side: BorderSide(
                color: cs.outlineVariant.withValues(
                  alpha: isDark ? 0.22 : 0.30,
                ),
                width: 0.6,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: style.minHeight),
              child: Padding(
                padding: style.padding,
                child: NotificationListener<SizeChangedLayoutNotification>(
                  onNotification: (_) {
                    if (!_isDragging) _scheduleMeasure();
                    return false;
                  },
                  child: AnimatedBuilder(
                    animation: _snapController,
                    builder: (context, rowChild) {
                      final pill = _currentDisplayedPill();
                      return Stack(
                        key: _trackKey,
                        clipBehavior: Clip.none,
                        children: [
                          // The pill moves on every frame of a drag or a
                          // snap. A Positioned would lay the Stack out again
                          // each time, and the Scaffold with it; laid out by
                          // _PillLayout under constraints that never change,
                          // only the pill is.
                          if (pill != null)
                            Positioned.fill(
                              child: CustomSingleChildLayout(
                                delegate: _PillLayout(
                                  left: pill.$1,
                                  width: pill.$2,
                                ),
                                child: IgnorePointer(
                                  child: TweenAnimationBuilder<double>(
                                    tween: Tween<double>(end: targetScaleX),
                                    duration: disableAnimations
                                        ? Duration.zero
                                        : const Duration(milliseconds: 110),
                                    curve: Curves.easeOutCubic,
                                    builder: (context, sx, child) =>
                                        TweenAnimationBuilder<double>(
                                          tween: Tween<double>(
                                            end: targetScaleY,
                                          ),
                                          duration: disableAnimations
                                              ? Duration.zero
                                              : const Duration(
                                                  milliseconds: 110,
                                                ),
                                          curve: Curves.easeOutCubic,
                                          builder: (context, sy, inner) =>
                                              Transform.scale(
                                                scaleX: sx,
                                                scaleY: sy,
                                                child: inner,
                                              ),
                                          child: child,
                                        ),
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: indicatorColor,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                        border: _isDragging
                                            ? Border.all(
                                                color: cs.onSecondaryContainer
                                                    .withValues(
                                                      alpha: isDark
                                                          ? 0.14
                                                          : 0.08,
                                                    ),
                                                width: 0.6,
                                              )
                                            : null,
                                        boxShadow: _isDragging
                                            ? [
                                                BoxShadow(
                                                  color: cs.shadow.withValues(
                                                    alpha: isDark ? 0.34 : 0.14,
                                                  ),
                                                  blurRadius: 12,
                                                  offset: const Offset(0, 3),
                                                ),
                                              ]
                                            : const [],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          rowChild!,
                        ],
                      );
                    },
                    child: SizeChangedLayoutNotifier(
                      // A tab bar of tabs, one selected, as Compose's
                      // NavigationBar (a selectableGroup of Role.Tab items)
                      // and the KMP bar's track.
                      child: Semantics(
                        role: SemanticsRole.tabBar,
                        container: true,
                        explicitChildNodes: true,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (
                              var index = 0;
                              index < widget.destinations.length;
                              index++
                            ) ...[
                              if (index > 0) SizedBox(width: style.itemSpacing),
                              // The current one is measured after the others,
                              // in the room they leave: on a narrow window or
                              // with large text its label is cut short, rather
                              // than the row running over.
                              Flexible(
                                flex: index == widget.currentIndex ? 1 : 0,
                                child: SizeChangedLayoutNotifier(
                                  child: _FloatingNavItem(
                                    key: _itemKeys[index],
                                    destination: widget.destinations[index],
                                    style: style,
                                    selected: index == widget.currentIndex,
                                    expanded:
                                        style.showSelectedLabel &&
                                        index == widget.currentIndex,
                                    highlighted: index == highlightedIndex,
                                    showFallbackPill:
                                        _slots.length !=
                                            widget.destinations.length &&
                                        index == widget.currentIndex,
                                    indicatorColor: indicatorColor,
                                    disableAnimations: disableAnimations,
                                    dragging: _isDragging,
                                    onTap: () => _handleTap(index),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingNavItem extends StatefulWidget {
  const _FloatingNavItem({
    super.key,
    required this.destination,
    required this.style,
    required this.selected,
    required this.expanded,
    required this.highlighted,
    required this.showFallbackPill,
    required this.indicatorColor,
    required this.disableAnimations,
    required this.dragging,
    required this.onTap,
  });

  final M3ENavDestination destination;
  final M3EShellNavBarStyle style;

  /// Whether this is the current destination (reported to accessibility).
  final bool selected;

  /// Whether the label is shown; false for every item when
  /// [M3EShellNavBarStyle.showSelectedLabel] is off.
  final bool expanded;
  final bool highlighted;
  final bool showFallbackPill;
  final Color indicatorColor;
  final bool disableAnimations;

  /// Whether the bar is being dragged: the drag owns the gesture, so the
  /// item offers no long press meanwhile, as the KMP item.
  final bool dragging;
  final VoidCallback onTap;

  @override
  State<_FloatingNavItem> createState() => _FloatingNavItemState();
}

class _FloatingNavItemState extends State<_FloatingNavItem> {
  final GlobalKey<TooltipState> _tooltipKey = GlobalKey<TooltipState>();

  // Its long-press vibration follows the kit's haptics switch and the bar's
  // own.
  bool get _feedbackEnabled => M3EHaptics.enabled && widget.style.enableHaptics;

  /// The long press a screen reader offers, as the KMP item's onLongClick:
  /// it opens the tooltip a touch long press opens, with the same haptic
  /// (Tooltip plays Feedback.forLongPress as a long press opens it).
  void _showTooltip() {
    final shown = _tooltipKey.currentState?.ensureTooltipVisible() ?? false;
    if (shown && _feedbackEnabled) Feedback.forLongPress(context);
  }

  @override
  Widget build(BuildContext context) {
    final destination = widget.destination;
    final style = widget.style;
    final expanded = widget.expanded;
    final highlighted = widget.highlighted;
    final disableAnimations = widget.disableAnimations;
    final onTap = widget.onTap;
    final cs = Theme.of(context).colorScheme;
    final selectedFg = style.selectedForegroundColor ?? cs.onSecondaryContainer;
    final unselectedFg = style.unselectedForegroundColor ?? cs.onSurfaceVariant;
    final targetFg = highlighted ? selectedFg : unselectedFg;
    final duration = disableAnimations ? Duration.zero : style.snapDuration;
    final colorDuration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 160);
    final baseLabelStyle =
        style.labelStyle ?? context.m3eTypography.segmentLabel;
    const labelPadding = EdgeInsetsDirectional.only(start: 8);
    Widget label(Color fg) => ConstrainedBox(
      constraints: BoxConstraints(maxWidth: style.maxLabelWidth),
      child: Text(
        destination.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: baseLabelStyle.copyWith(color: fg),
      ),
    );

    // One node that says the label once, as the KMP bar's item does: the
    // tooltip and the visible label would otherwise repeat it. A tab with
    // its selected state, as a Compose NavigationBarItem (Role.Tab), and the
    // tooltip's long press, which the excluded Tooltip cannot offer.
    return Semantics(
      container: true,
      selected: widget.selected,
      role: SemanticsRole.tab,
      label: destination.label,
      tooltip: destination.tooltip,
      onTap: onTap,
      onLongPress: widget.dragging ? null : _showTooltip,
      excludeSemantics: true,
      child: Tooltip(
        key: _tooltipKey,
        message: destination.tooltip ?? destination.label,
        enableFeedback: _feedbackEnabled,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            customBorder: const StadiumBorder(),
            splashFactory: NoSplash.splashFactory,
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            child: TweenAnimationBuilder<Color?>(
              tween: M3EColorTween(end: targetFg),
              duration: colorDuration,
              curve: Curves.easeOutCubic,
              builder: (context, animatedFg, _) {
                final fg = animatedFg ?? targetFg;
                return AnimatedContainer(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: expanded ? 16 : 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: widget.showFallbackPill
                        ? widget.indicatorColor
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _NavItemIcon(
                        icon: destination.icon,
                        selectedIcon: destination.selectedIcon,
                        size: style.iconSize,
                        color: fg,
                        highlighted: highlighted,
                        disableAnimations: disableAnimations,
                      ),
                      // Under reduced motion the label snaps in and out, as
                      // the KMP bar's tween(0). An AnimatedSize with a zero
                      // duration would instead finish its animation inside
                      // its own layout, which Flutter rejects.
                      if (disableAnimations)
                        expanded
                            ? Flexible(
                                child: Padding(
                                  padding: labelPadding,
                                  child: label(fg),
                                ),
                              )
                            : const SizedBox.shrink()
                      else
                        Flexible(
                          child: AnimatedSize(
                            duration: duration,
                            curve: Curves.easeOutCubic,
                            // From the start side, as the KMP bar's CenterStart:
                            // the label is revealed as it grows, and goes at
                            // once on collapse.
                            alignment: AlignmentDirectional.centerStart,
                            child: expanded
                                ? Padding(
                                    padding: labelPadding,
                                    child: label(fg),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItemIcon extends StatefulWidget {
  const _NavItemIcon({
    required this.icon,
    required this.selectedIcon,
    required this.size,
    required this.color,
    required this.highlighted,
    required this.disableAnimations,
  });

  final IconData icon;
  final IconData selectedIcon;
  final double size;
  final Color color;
  final bool highlighted;
  final bool disableAnimations;

  @override
  State<_NavItemIcon> createState() => _NavItemIconState();
}

class _NavItemIconState extends State<_NavItemIcon>
    with TickerProviderStateMixin {
  late final AnimationController _fillController;
  late final AnimationController _bounceController;

  @override
  void initState() {
    super.initState();
    _fillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      reverseDuration: const Duration(milliseconds: 180),
      value: widget.highlighted ? 1.0 : 0.0,
    );
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
  }

  @override
  void didUpdateWidget(covariant _NavItemIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.highlighted != widget.highlighted) {
      if (widget.disableAnimations) {
        _fillController.value = widget.highlighted ? 1.0 : 0.0;
      } else if (widget.highlighted) {
        _fillController.forward();
        _bounceController.forward(from: 0);
      } else {
        _fillController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _fillController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isVariableIcon = widget.icon == widget.selectedIcon;
    return AnimatedBuilder(
      animation: Listenable.merge([_fillController, _bounceController]),
      builder: (context, _) {
        final bounceT = _bounceController.value;
        final double scale;
        if (bounceT <= 0 || bounceT >= 1) {
          scale = 1.0;
        } else if (bounceT < 0.25) {
          scale = lerpDouble(1.0, 0.92, bounceT / 0.25)!;
        } else if (bounceT < 0.65) {
          scale = lerpDouble(
            0.92,
            1.08,
            Curves.easeOutCubic.transform((bounceT - 0.25) / 0.40),
          )!;
        } else {
          scale = lerpDouble(
            1.08,
            1.0,
            Curves.easeOutCubic.transform((bounceT - 0.65) / 0.35),
          )!;
        }

        final fillT = Curves.easeOutCubic.transform(_fillController.value);
        final Widget iconWidget;
        if (isVariableIcon) {
          iconWidget = Icon(
            widget.icon,
            size: widget.size,
            color: widget.color,
            fill: fillT,
            weight: 400 + 200 * fillT,
          );
        } else {
          iconWidget = SizedBox.square(
            dimension: widget.size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Opacity(
                  opacity: (1.0 - fillT * 0.78).clamp(0.0, 1.0),
                  child: Icon(
                    widget.icon,
                    size: widget.size,
                    color: widget.color,
                  ),
                ),
                if (fillT > 0.001)
                  Opacity(
                    opacity: fillT.clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: 0.78 + 0.22 * fillT,
                      child: ClipPath(
                        clipper: _RadialFillClipper(fillT),
                        child: Icon(
                          widget.selectedIcon,
                          size: widget.size,
                          color: widget.color,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }

        return Transform.scale(scale: scale, child: iconWidget);
      },
    );
  }
}

class _RadialFillClipper extends CustomClipper<Path> {
  const _RadialFillClipper(this.progress);

  final double progress;

  @override
  Path getClip(Size size) {
    final center = size.center(Offset.zero);
    final maxRadius = size.longestSide * 0.75;
    final radius = maxRadius * progress.clamp(0.0, 1.0);
    return Path()..addOval(Rect.fromCircle(center: center, radius: radius));
  }

  @override
  bool shouldReclip(covariant _RadialFillClipper oldClipper) {
    return oldClipper.progress != progress;
  }
}

/// Places the shell nav bar's pill: [width] wide and the track's height, its
/// left edge [left] from the track's.
class _PillLayout extends SingleChildLayoutDelegate {
  const _PillLayout({required this.left, required this.width});

  final double left;
  final double width;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tightFor(width: width, height: constraints.maxHeight);

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(left, 0);

  @override
  bool shouldRelayout(_PillLayout oldDelegate) =>
      oldDelegate.left != left || oldDelegate.width != width;
}
