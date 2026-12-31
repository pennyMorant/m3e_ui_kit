import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../theme/m3e_colors.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_radius.dart';
import '../theme/m3e_springs.dart';
import '../theme/m3e_tokens.g.dart';
import 'm3e_state_layer.dart';

/// Tactile M3 Expressive card that shrinks a little while pressed and springs
/// back, as the KMP kit's `M3EPressableCard`.
///
/// While a finger is down it scales to 97.5% about its centre with the
/// theme's fast spatial spring ([M3EMotionScheme]), as the KMP card does,
/// and springs back on release.
/// The scale is its only press feedback: it has no ripple. While a pointer
/// hovers it, or it has keyboard focus, it shows Compose's ripple state
/// layer in its content color: 8% hovered, 10% focused. Under reduced motion
/// it does not scale. A tap plays a selection haptic, unless [enableHaptics]
/// is false, then calls [onPressed].
///
/// Like Compose's `Surface`, it clips [child] to [shape], and gives it the
/// content color Compose's `contentColorFor` gives [color] (onSurface on the
/// default card), with Compose's default text style, bodyLarge. To
/// assistive tech it is one tappable node that reads [child]'s text, as a
/// Compose `clickable`, with no role.
class M3EPressableCard extends StatefulWidget {
  /// Creates a pressable card around [child].
  const M3EPressableCard({
    super.key,
    required this.onPressed,
    this.shape,
    this.color,
    this.padding = EdgeInsets.zero,
    this.enableHaptics = true,
    required this.child,
  });

  /// Called when the card is tapped, after its selection haptic; KMP's
  /// `onClick`.
  final VoidCallback onPressed;

  /// The card's outline, which also clips [child]; the kit's card shape
  /// ([M3ERadius.card], 24, on every corner) when null.
  final ShapeBorder? shape;

  /// The card's color, KMP's `containerColor`; the scheme's
  /// [M3EColorSchemeX.tintedCardColor] when null.
  final Color? color;

  /// The space between the card's edges and [child], KMP's `contentPadding`;
  /// none by default. It is part of the card, so it takes taps.
  final EdgeInsetsGeometry padding;

  /// Whether a tap plays the card's selection haptic. Defaults to true.
  ///
  /// `M3EHaptics.enabled` silences the whole kit instead.
  final bool enableHaptics;

  /// The card's content, inside its surface and [padding].
  final Widget child;

  @override
  State<M3EPressableCard> createState() => _M3EPressableCardState();
}

class _M3EPressableCardState extends State<M3EPressableCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scale = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  bool _pressed = false;

  void _setPressed(bool pressed) {
    if (pressed == _pressed) return;
    _pressed = pressed;
    _animateScale();
  }

  /// Springs to the scale the press state asks for, from where the scale is
  /// and at the speed it has, as `animateFloatAsState` retargets.
  void _animateScale() {
    final target = _pressed && !m3eReducedMotionOf(context)
        ? M3ETokens.motionPressScale
        : 1.0;
    if (_scale.value == target && !_scale.isAnimating) return;
    m3eAnimateSpring(_scale, target, M3EMotionScheme.of(context).fastSpatial);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduced motion turned on while pressed: back to full size, as KMP's
    // target does.
    if (_pressed) _animateScale();
  }

  void _handleTap() {
    if (widget.enableHaptics) M3EHaptics.selectionClick();
    widget.onPressed();
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = widget.color ?? theme.colorScheme.tintedCardColor;
    final contentColor = _contentColorFor(context, color);
    return ScaleTransition(
      scale: _scale,
      // One node that merges the content's text, with the tap action, as a
      // Compose clickable (mergeDescendants) without a role.
      child: Semantics(
        container: true,
        child: Material(
          color: color,
          shape:
              widget.shape ??
              RoundedRectangleBorder(borderRadius: M3ERadius.cardBorder),
          clipBehavior: Clip.antiAlias,
          // Compose's LocalTextStyle under MaterialTheme, in the Surface's
          // content color.
          textStyle: theme.textTheme.bodyLarge?.copyWith(color: contentColor),
          child: IconTheme.merge(
            data: IconThemeData(color: contentColor),
            child: InkWell(
              onTap: _handleTap,
              onHighlightChanged: _setPressed,
              // KMP's card: no ripple, as the press is the scale, but the
              // ripple's hover and focus state layers in the content colour.
              splashFactory: NoSplash.splashFactory,
              highlightColor: Colors.transparent,
              hoverColor: contentColor.withValues(
                alpha: m3eHoverStateLayerOpacity,
              ),
              focusColor: contentColor.withValues(
                alpha: m3eFocusStateLayerOpacity,
              ),
              child: Padding(padding: widget.padding, child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compose's `contentColorFor`: the theme's "on" color for [background], or
/// the ambient content color when [background] is not a theme color. The
/// icon theme's color stands in for Compose's `LocalContentColor`; the
/// deprecated `background` and `surfaceVariant` roles are left out.
Color _contentColorFor(BuildContext context, Color background) {
  final cs = Theme.of(context).colorScheme;
  final pairs = <(Color, Color)>[
    (cs.primary, cs.onPrimary),
    (cs.secondary, cs.onSecondary),
    (cs.tertiary, cs.onTertiary),
    (cs.error, cs.onError),
    (cs.primaryContainer, cs.onPrimaryContainer),
    (cs.secondaryContainer, cs.onSecondaryContainer),
    (cs.tertiaryContainer, cs.onTertiaryContainer),
    (cs.errorContainer, cs.onErrorContainer),
    (cs.inverseSurface, cs.onInverseSurface),
    (cs.surface, cs.onSurface),
    (cs.surfaceBright, cs.onSurface),
    (cs.surfaceContainer, cs.onSurface),
    (cs.surfaceContainerHigh, cs.onSurface),
    (cs.surfaceContainerHighest, cs.onSurface),
    (cs.surfaceContainerLow, cs.onSurface),
    (cs.surfaceContainerLowest, cs.onSurface),
    (cs.surfaceDim, cs.onSurface),
    (cs.primaryFixed, cs.onPrimaryFixed),
    (cs.primaryFixedDim, cs.onPrimaryFixed),
    (cs.secondaryFixed, cs.onSecondaryFixed),
    (cs.secondaryFixedDim, cs.onSecondaryFixed),
    (cs.tertiaryFixed, cs.onTertiaryFixed),
    (cs.tertiaryFixedDim, cs.onTertiaryFixed),
  ];
  for (final (container, content) in pairs) {
    if (container == background) return content;
  }
  return IconTheme.of(context).color ?? cs.onSurface;
}
