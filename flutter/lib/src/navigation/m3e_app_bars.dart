import 'package:material_ui/material_ui.dart';

import '../controls/m3e_press_shape.dart';
import '../platform/m3e_haptics.dart';
import '../theme/m3e_typography.dart';

// Compose's TopAppBar layout (material3 1.5.0, AppBar.kt TopAppBarLayout),
// which both of the KMP kit's bars are: 4dp before the navigation icon,
// after the actions and on each side of the title, which starts at least
// TopAppBarTitleInset (16dp - 4dp) from the start edge.
const double _kBarPadding = 4;
const double _kTitleInset = 12;

/// The KMP bars pass no scroll behaviour, so Compose never shows their
/// `scrolledContainerColor` (AppBar.kt SingleRowTopAppBar): content scrolled
/// under them leaves them `surface`.
bool _neverScrolledUnder(ScrollNotification _) => false;

/// An empty action, so the 4dp end padding is there with no actions too.
const List<Widget> _noActions = [SizedBox.shrink()];

/// Flat top-level shell AppBar, as the KMP kit's `M3EShellAppBar` (Compose's
/// `TopAppBar`): `surface`, with a start-aligned `pageTitle` 16dp in.
class M3EShellAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// Creates a shell app bar titled [title].
  const M3EShellAppBar({super.key, required this.title, this.actions});

  /// The bars' height: Compose's TopAppBar
  /// (AppBarSmallTokens.ContainerHeight), which the KMP kit's bars are.
  static const double height = 64;

  /// The page's title, on one line, in the [M3ETypography.pageTitle] style.
  final String title;

  /// Widgets at the bar's end, such as [IconButton]s; none when null or
  /// empty.
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AppBar(
      toolbarHeight: height,
      backgroundColor: cs.surface,
      notificationPredicate: _neverScrolledUnder,
      // The KMP bar has no navigation icon, and so no implied back button.
      leading: const SizedBox.shrink(),
      leadingWidth: _kTitleInset,
      titleSpacing: _kBarPadding,
      centerTitle: false,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        // The page's text scale, which AppBar would cap at 1.34: Compose's
        // TopAppBar scales its title with the rest of the page.
        textScaler: MediaQuery.textScalerOf(context),
        style: context.m3eTypography.pageTitle.copyWith(color: cs.onSurface),
      ),
      actionsPadding: const EdgeInsetsDirectional.only(end: _kBarPadding),
      actions: actions == null || actions!.isEmpty ? _noActions : actions,
    );
  }
}

/// Flat secondary page AppBar, as the KMP kit's `M3ESecondaryAppBar`
/// (Compose's `CenterAlignedTopAppBar`): `surface`, a centred
/// `secondaryPageTitle` and a filled tonal back button: a 40dp
/// `secondaryContainer` circle in a 48dp touch target.
class M3ESecondaryAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  /// Creates a secondary app bar titled [title].
  const M3ESecondaryAppBar({
    super.key,
    required this.title,
    this.actions,
    this.onBack,
    this.showBackButton = true,
    this.backSemanticLabel,
  });

  /// The page's title, centred on one line, in the
  /// [M3ETypography.secondaryPageTitle] style.
  final String title;

  /// Widgets at the bar's end, such as [IconButton]s; none when null or
  /// empty.
  final List<Widget>? actions;

  /// Called after the back button's selection haptic; pops the route when
  /// null.
  final VoidCallback? onBack;

  /// Whether the bar shows its back button. Defaults to true.
  final bool showBackButton;

  /// What the back button is called to assistive tech, as the KMP bar's
  /// `backContentDescription`. When null, the app's
  /// [MaterialLocalizations.backButtonTooltip], as Flutter's [BackButton].
  final String? backSemanticLabel;

  @override
  Size get preferredSize => const Size.fromHeight(M3EShellAppBar.height);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AppBar(
      toolbarHeight: M3EShellAppBar.height,
      backgroundColor: cs.surface,
      notificationPredicate: _neverScrolledUnder,
      automaticallyImplyLeading: false,
      leading: showBackButton
          ? _M3EBackButton(
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              semanticLabel:
                  backSemanticLabel ??
                  MaterialLocalizations.of(context).backButtonTooltip,
            )
          : const SizedBox.shrink(),
      leadingWidth: showBackButton
          ? _kBarPadding +
                _M3EBackButton.startPadding +
                _M3EBackButton.touchTargetSize
          : _kTitleInset,
      titleSpacing: _kBarPadding,
      centerTitle: true,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        // As M3EShellAppBar's: not capped at AppBar's 1.34.
        textScaler: MediaQuery.textScalerOf(context),
        style: context.m3eTypography.secondaryPageTitle.copyWith(
          color: cs.onSurface,
        ),
      ),
      actionsPadding: const EdgeInsetsDirectional.only(end: _kBarPadding),
      actions: actions == null || actions!.isEmpty ? _noActions : actions,
    );
  }
}

/// The KMP secondary bar's back button, Compose's `FilledTonalIconButton`
/// (IconButton.kt): a 40dp `secondaryContainer` circle in a 48dp touch
/// target (`minimumInteractiveComponentSize()`), a button named
/// [semanticLabel], with a 20dp auto-mirrored back arrow in
/// `onSecondaryContainer`. The circle stays where it was, 16dp from the start
/// edge: the bar's 4dp, 8dp, and the touch target's 4dp margin.
class _M3EBackButton extends StatelessWidget {
  const _M3EBackButton({required this.onPressed, required this.semanticLabel});

  static const double startPadding = 8;

  /// Compose's minimum interactive size, which the button lays out at.
  static const double touchTargetSize = kMinInteractiveDimension;

  final VoidCallback onPressed;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: _kBarPadding + startPadding,
      ),
      child: Center(
        // Material's filled tonal icon button: 40dp drawn, secondaryContainer
        // and onSecondaryContainer, padded to 48dp by the theme's
        // MaterialTapTargetSize; round, squeezing to 8dp while pressed
        // (IconButtonDefaults.shapes()).
        child: M3EPressShape(
          pressedShape: m3eSmallPressedShape,
          builder: (context, states, shape) => IconButton.filledTonal(
            statesController: states,
            style: IconButton.styleFrom(
              shape: shape,
              animationDuration: Duration.zero,
            ),
            onPressed: () {
              M3EHaptics.selectionClick();
              onPressed();
            },
            icon: Icon(
              Icons.arrow_back_rounded,
              size: 20,
              color: Theme.of(context).colorScheme.onSecondaryContainer,
              semanticLabel: semanticLabel,
            ),
          ),
        ),
      ),
    );
  }
}
