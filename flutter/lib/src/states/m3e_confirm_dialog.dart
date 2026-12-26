import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../controls/m3e_press_shape.dart';
import '../platform/m3e_haptics.dart';
import '../theme/m3e_colors.dart';
import '../theme/m3e_radius.dart';
import '../theme/m3e_typography.dart';

/// Shows the kit's confirmation dialog, as the KMP kit's `M3EConfirmDialog`:
/// a `tintedCardColor` card with a 28dp radius holding an optional 52dp icon
/// badge, a centred title and message, and two full-pill buttons at least
/// 46dp high, which grow to fit a label that wraps.
///
/// As Compose's AlertDialog lays out its text (`weight(1f, fill = false)`,
/// AlertDialog.kt), the message takes the height that is left and scrolls
/// in it, so the title and the buttons stay on screen at any text size.
///
/// A destructive dialog has an `errorContainer` badge and an `error` /
/// `onError` confirm button. Pass a null [cancelLabel] for no cancel button.
/// Resolves to true when the confirm button is pressed, false otherwise.
Future<bool> showM3EConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String? cancelLabel,
  required String confirmLabel,
  bool isDestructive = false,
  IconData? icon,
}) async {
  final result = await showDialog<bool>(
    context: context,
    // Android dims behind a dialog window by the theme's
    // backgroundDimAmount: 0.6 in Theme.Material.Light, the KMP sample's.
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (dialogContext) => _M3EConfirmDialog(
      title: title,
      message: message,
      cancelLabel: cancelLabel,
      confirmLabel: confirmLabel,
      isDestructive: isDestructive,
      icon: icon,
    ),
  );
  return result == true;
}

/// The dialog [showM3EConfirmDialog] shows; it pops its route with true
/// (confirm) or false (cancel).
class _M3EConfirmDialog extends StatelessWidget {
  const _M3EConfirmDialog({
    required this.title,
    required this.message,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.isDestructive,
    required this.icon,
  });

  final String title;
  final String message;
  final String? cancelLabel;
  final String confirmLabel;
  final bool isDestructive;
  final IconData? icon;

  /// Compose's AlertDialog width range (`DialogMinWidth`, `DialogMaxWidth`
  /// in AlertDialog.kt), which the KMP dialog keeps with
  /// `sizeIn(minWidth = 280.dp, maxWidth = 560.dp)`.
  static const double minWidth = 280;
  static const double maxWidth = 560;

  /// The width Android gives the KMP dialog, a Compose `Dialog` with the
  /// platform's default width whose content fills it: ViewRootImpl lays a
  /// wrap-content dialog window out at `config_prefDialogWidth` first, which
  /// is 320dp, 440dp on large screens and 580dp from sw600dp on, and the
  /// dialog keeps to AlertDialog's [minWidth]..[maxWidth] in it: 320dp,
  /// 440dp or 560dp. On a narrower screen the layout gives it the screen's
  /// width.
  static double platformWidth(Size screen) {
    final shortest = screen.shortestSide;
    final longest = screen.longestSide;
    final window = shortest >= 600
        ? 580.0
        : longest >= 640 && shortest >= 480
        ? 440.0
        : 320.0;
    return window.clamp(minWidth, maxWidth);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    // Screen readers get what they got from AlertDialog, which this dialog
    // used to be.
    final String? semanticLabel = switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => null,
      _ => MaterialLocalizations.of(context).alertDialogLabel,
    };

    Widget content = Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: isDestructive
                    ? cs.errorContainer
                    : cs.secondaryContainer,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 24,
                color: isDestructive
                    ? cs.onErrorContainer
                    : cs.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 16),
          ],
          Semantics(
            namesRoute:
                semanticLabel == null &&
                defaultTargetPlatform != TargetPlatform.iOS,
            container: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: typography.secondaryPageTitle.copyWith(
                color: cs.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 10),
          // AlertDialog's text: the height that is left, scrolling in it.
          Flexible(
            child: SingleChildScrollView(
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: typography.body.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            // A Compose Row's default Alignment.Top, for buttons whose
            // labels wrap to different heights.
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (cancelLabel case final cancel?) ...[
                Expanded(
                  child: _DialogButton(
                    label: cancel,
                    background: cs.secondaryContainer,
                    foreground: cs.onSecondaryContainer,
                    onPressed: () {
                      M3EHaptics.selectionClick();
                      Navigator.of(context).pop(false);
                    },
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: _DialogButton(
                  label: confirmLabel,
                  background: isDestructive ? cs.error : cs.primary,
                  foreground: isDestructive ? cs.onError : cs.onPrimary,
                  onPressed: () {
                    if (isDestructive) {
                      M3EHaptics.mediumImpact();
                    } else {
                      M3EHaptics.lightImpact();
                    }
                    Navigator.of(context).pop(true);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (semanticLabel != null) {
      content = Semantics(
        scopesRoute: true,
        explicitChildNodes: true,
        namesRoute: true,
        label: semanticLabel,
        child: content,
      );
    }

    return Dialog(
      backgroundColor: cs.tintedCardColor,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: M3ERadius.dialogBorder),
      insetPadding: EdgeInsets.zero,
      constraints: BoxConstraints.tightFor(
        width: platformWidth(MediaQuery.sizeOf(context)),
      ),
      child: content,
    );
  }
}

/// One of the dialog's full-pill buttons: Compose's `Button` (confirm) or
/// `FilledTonalButton` (cancel) with `CircleShape`, the default content
/// padding and an `actionLabel` label, at least 46dp high and as high as a
/// wrapped label needs. As there, it keeps a 48dp touch target (Surface.kt
/// `minimumInteractiveComponentSize()`) under the theme's
/// [MaterialTapTargetSize.padded].
class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  static const double minHeight = 46;

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // ButtonDefaults.shapes(): fully round, squeezing to 8dp while pressed.
    return M3EPressShape(
      pressedShape: m3eSmallPressedShape,
      builder: (context, states, shape) => FilledButton(
        onPressed: onPressed,
        statesController: states,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          minimumSize: const Size.fromHeight(minHeight),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          shape: shape,
          animationDuration: Duration.zero,
          textStyle: context.m3eTypography.actionLabel,
        ),
        child: Text(label),
      ),
    );
  }
}
