import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../theme/m3e_typography.dart';

/// A floating message pill with an optional icon and action that clears the
/// kit's floating navigation bar: the KMP kit's `M3EFloatingSnackBar`.
///
/// An `inverseSurface` card with 20dp corners and a 4dp shadow, as wide as
/// it may be less 16dp at each side, with [bottomClearance] below it. Inside,
/// padded 12dp above and below and 16dp at the sides (8dp at the end when
/// there is an action): an optional 18dp [icon] in `inversePrimary` and
/// 10dp, the [message] (`body`, `onInverseSurface`), and a [TextButton]
/// labelled [actionLabel] (`actionLabel`, `inversePrimary`).
///
/// Like Material's snack bars, it is a polite live region, so screen readers
/// announce the message when it appears, and [onDismiss], when given, is its
/// dismiss accessibility action.
///
/// It shows while it is in the tree: it neither times out nor animates in or
/// out, so the app decides when to show and hide it. Place it at the bottom
/// of the screen, for example with `Align(alignment: Alignment.bottomCenter)`
/// as the last child of a [Stack] that fills the screen.
class M3EFloatingSnackBar extends StatelessWidget {
  /// Creates a floating snack bar that shows [message].
  const M3EFloatingSnackBar({
    super.key,
    required this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.bottomClearance = 96,
    this.onDismiss,
  });

  /// The text.
  final String message;

  /// An 18dp icon before [message] in `inversePrimary`; none when null.
  /// Decorative: it says nothing to assistive tech.
  final IconData? icon;

  /// The action button's text. The button shows only when both
  /// [actionLabel] and [onAction] are given.
  final String? actionLabel;

  /// Called when the action button is pressed, after a selection haptic.
  final VoidCallback? onAction;

  /// The space left below the snack bar, in logical pixels, so it clears a
  /// floating navigation bar. Defaults to 96.
  final double bottomClearance;

  /// The snack bar's dismiss accessibility action; none when null. It has no
  /// visible dismiss control.
  final VoidCallback? onDismiss;

  /// The icon's size, and the gap after it.
  static const double _iconSize = 18;
  static const double _iconGap = 10;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    final icon = this.icon;
    final actionLabel = this.actionLabel;
    final onAction = this.onAction;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomClearance),
      // As Flutter's own SnackBar: the message is the live region's text.
      child: Semantics(
        container: true,
        liveRegion: true,
        onDismiss: onDismiss,
        child: SizedBox(
          width: double.infinity,
          child: Material(
            color: cs.inverseSurface,
            elevation: 4,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(20)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                16,
                12,
                actionLabel != null ? 8 : 16,
                12,
              ),
              // As Compose's Row: the icon and its gap first, then the
              // action, at most as wide as what they leave, then the
              // message in the rest. A Flutter Row gives the action all it
              // asks for, and overflows when a long label at a large text
              // size asks for more than the row.
              child: LayoutBuilder(
                builder: (context, constraints) => Row(
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: _iconSize, color: cs.inversePrimary),
                      const SizedBox(width: _iconGap),
                    ],
                    Expanded(
                      child: Text(
                        message,
                        style: typography.body.copyWith(
                          color: cs.onInverseSurface,
                        ),
                      ),
                    ),
                    if (actionLabel != null && onAction != null)
                      // Material's TextButton, whose ripple keeps its own
                      // content colour (primary), as Compose's does; only the
                      // label is inversePrimary.
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: math.max(
                            0,
                            constraints.maxWidth -
                                (icon != null ? _iconSize + _iconGap : 0),
                          ),
                        ),
                        child: TextButton(
                          // Compose's ButtonDefaults.TextButtonContentPadding,
                          // which, unlike Flutter's, keeps its size at large
                          // text sizes.
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          onPressed: () {
                            M3EHaptics.selectionClick();
                            onAction();
                          },
                          child: Text(
                            actionLabel,
                            style: typography.actionLabel.copyWith(
                              color: cs.inversePrimary,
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
      ),
    );
  }
}
