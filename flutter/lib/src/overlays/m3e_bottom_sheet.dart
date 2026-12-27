import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/m3e_colors.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_typography.dart';

/// Shows the kit's modal bottom sheet, as the KMP kit's `M3EBottomSheet`:
/// Material's modal bottom sheet with 28dp top corners on `tintedCardColor`,
/// Material's drag handle in `onSurfaceVariant` at 36%, a scrim of the
/// scheme's `scrim` at 36% (light) or 56% (dark), and a header of [title]
/// (`sectionTitle`, `onSurface`) over an optional [subtitle] (`body`,
/// `onSurfaceVariant`, 4dp below).
///
/// [builder] builds the sheet's body, 16dp below the header, as a child of
/// the [Column] the KMP sheet gives its content (aligned at the start), so it
/// may be a [Flexible] holding a scrolling list. The header and the body are
/// inset 20dp at the sides and below, and lifted clear of the system
/// navigation bar or, while it shows, the keyboard.
///
/// The sheet opens fully expanded, as KMP's does (no half-expanded stop), as
/// tall as its content up to the screen below the status bar, and at most
/// 640dp wide. It opens and closes at once under reduced motion. Swiping it
/// down, tapping the scrim or going back closes it, and the returned future
/// completes with null; pop the sheet's route with a value (for example
/// `Navigator.pop(context, value)` in [builder]) to complete it with that.
/// The KMP sheet's `onDismissRequest` is that future completing.
///
/// The sheet goes on the root navigator, over the whole app, as the KMP
/// sheet is a window of its own: over a shell's floating bar and FAB when
/// each tab has a navigator of its own. Set [useRootNavigator] to false for
/// the nearest navigator, as Flutter's `showModalBottomSheet` does by
/// default. Its title is a heading for assistive tech.
Future<T?> showM3EBottomSheet<T>(
  BuildContext context, {
  required String title,
  String? subtitle,
  required WidgetBuilder builder,
  bool useRootNavigator = true,
}) => m3eShowSheet<T>(
  context,
  title: title,
  subtitle: subtitle,
  builder: builder,
  useRootNavigator: useRootNavigator,
);

/// [showM3EBottomSheet], whose content may instead be [flexible]: given the
/// height the header leaves, to scroll in.
Future<T?> m3eShowSheet<T>(
  BuildContext context, {
  required String title,
  String? subtitle,
  required WidgetBuilder builder,
  bool useRootNavigator = true,
  bool flexible = false,
}) {
  final theme = Theme.of(context);
  final cs = theme.colorScheme;
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final localizations = MaterialLocalizations.of(context);
  return navigator.push(
    _M3EBottomSheetRoute<T>(
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      // Material's drag handle, in the KMP sheet's colour.
      sheetTheme: theme.copyWith(
        bottomSheetTheme: theme.bottomSheetTheme.copyWith(
          dragHandleColor: cs.onSurfaceVariant.withValues(alpha: 0.36),
        ),
      ),
      builder: (sheetContext) => _M3EBottomSheetBody(
        title: title,
        subtitle: subtitle,
        flexible: flexible,
        child: builder(sheetContext),
      ),
      barrierLabel: localizations.scrimLabel,
      barrierOnTapHint: localizations.scrimOnTapHint(
        localizations.bottomSheetLabel,
      ),
      backgroundColor: cs.tintedCardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      modalBarrierColor: cs.scrim.withValues(alpha: cs.isLight ? 0.36 : 0.56),
      showDragHandle: true,
      // As tall as its content, up to the screen below the status bar: the
      // KMP sheet has no half-expanded stop.
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: m3eReducedMotionOf(context)
          ? AnimationStyle.noAnimation
          : null,
    ),
  );
}

/// Material's modal bottom sheet route, with a theme of its own over the
/// captured ones: showModalBottomSheet takes no drag handle colour, and the
/// route wraps the handle in the themes it captured.
class _M3EBottomSheetRoute<T> extends ModalBottomSheetRoute<T> {
  _M3EBottomSheetRoute({
    required this.themes,
    required this.sheetTheme,
    required super.builder,
    super.barrierLabel,
    super.barrierOnTapHint,
    super.backgroundColor,
    super.shape,
    super.clipBehavior,
    super.modalBarrierColor,
    super.showDragHandle,
    required super.isScrollControlled,
    super.useSafeArea,
    super.sheetAnimationStyle,
  });

  final CapturedThemes themes;
  final ThemeData sheetTheme;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => themes.wrap(
    Theme(
      data: sheetTheme,
      child: super.buildPage(context, animation, secondaryAnimation),
    ),
  );
}

/// The KMP sheet's content column: the header, 16dp, and [child], as wide as
/// the sheet may be, inset 20dp at the sides and below the larger of the
/// navigation bar and the keyboard.
class _M3EBottomSheetBody extends StatelessWidget {
  const _M3EBottomSheetBody({
    required this.title,
    required this.subtitle,
    required this.flexible,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final bool flexible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    final subtitle = this.subtitle;
    // navigationBarsPadding() then imePadding(): the keyboard's inset where
    // it is the larger, as Compose's insets consume each other.
    final bottomInset = math.max(
      MediaQuery.viewPaddingOf(context).bottom,
      MediaQuery.viewInsetsOf(context).bottom,
    );
    // As wide as the sheet may be (fillMaxWidth), whatever the content.
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // A heading, as the KMP sheet's title.
          Semantics(
            header: true,
            child: Text(
              title,
              style: typography.sectionTitle.copyWith(color: cs.onSurface),
            ),
          ),
          if (subtitle != null && subtitle.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: typography.body.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: 16),
          if (flexible) Flexible(child: child) else child,
        ],
      ),
    );
  }
}
