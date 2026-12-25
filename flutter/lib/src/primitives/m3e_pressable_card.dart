import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../theme/m3e_colors.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_radius.dart';
import '../theme/m3e_tokens.g.dart';

/// Tactile M3 Expressive card that shrinks a little while pressed and springs
/// back, as the KMP kit's `M3EPressableCard`.
///
/// While a finger is down it scales to 97.5% about its centre, on KMP's
/// spring (damping ratio 0.65, stiffness 480), and springs back on release.
/// The scale is its only press feedback: it has no ripple, nor hover or
/// focus highlight. Under reduced motion it does not scale. A tap plays a
/// selection haptic, then calls [onPressed].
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
    required this.child,
  });

  /// Called when the card is tapped, after a selection haptic; KMP's
  /// `onClick`.
  final VoidCallback onPressed;

  /// The card's outline, which also clips [child]; the kit's card shape
  /// ([M3ERadius.card], 24, on every corner) when null.
  final ShapeBorder? shape;

  /// The card's color, KMP's `containerColor`; the scheme's
  /// [M3EColorSchemeX.tintedCardColor] when null.
  final Color? color;

  /// The card's content, inside its surface.
  final Widget child;

  @override
  State<M3EPressableCard> createState() => _M3EPressableCardState();
}

/// KMP's `spring(dampingRatio = 0.65f, stiffness = 480f)` for the press.
final SpringDescription _pressSpring = SpringDescription.withDampingRatio(
  mass: 1,
  stiffness: 480,
  ratio: 0.65,
);

/// The visibility threshold of a Compose `spring()` that names none
/// (`Spring.DefaultDisplacementThreshold`), which `animateFloatAsState` uses
/// with a spec of its own.
const double _visibilityThreshold = 0.01;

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
    // Compose ends a spring once it is within its visibility threshold of the
    // target and snaps it there.
    final omega = math.sqrt(_pressSpring.stiffness / _pressSpring.mass);
    _scale.animateWith(
      SpringSimulation(
        _pressSpring,
        _scale.value,
        target,
        _scale.velocity,
        tolerance: Tolerance(
          distance: _visibilityThreshold,
          velocity: _visibilityThreshold * omega,
        ),
        snapToEnd: true,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduced motion turned on while pressed: back to full size, as KMP's
    // target does.
    if (_pressed) _animateScale();
  }

  void _handleTap() {
    M3EHaptics.selectionClick();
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
              // KMP's clickable(indication = null): no ripple, and no hover,
              // focus or press overlay.
              splashFactory: NoSplash.splashFactory,
              overlayColor: const WidgetStatePropertyAll<Color>(
                Colors.transparent,
              ),
              child: widget.child,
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
