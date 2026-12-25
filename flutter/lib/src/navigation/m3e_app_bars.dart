import 'package:material_ui/material_ui.dart';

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
  const M3EShellAppBar({super.key, required this.title, this.actions});

  /// The bars' height: Compose's TopAppBar
  /// (AppBarSmallTokens.ContainerHeight), which the KMP kit's bars are.
  static const double height = 64;

  final String title;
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
        style: context.m3eTypography.pageTitle.copyWith(color: cs.onSurface),
      ),
      actionsPadding: const EdgeInsetsDirectional.only(end: _kBarPadding),
      actions: actions == null || actions!.isEmpty ? _noActions : actions,
    );
  }
}

/// Flat secondary page AppBar, as the KMP kit's `M3ESecondaryAppBar`
/// (Compose's `CenterAlignedTopAppBar`): `surface`, a centred
/// `secondaryPageTitle` and a 40dp circular `secondaryContainer` back button.
class M3ESecondaryAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const M3ESecondaryAppBar({
    super.key,
    required this.title,
    this.actions,
    this.onBack,
    this.showBackButton = true,
  });

  final String title;
  final List<Widget>? actions;

  /// Called after the back button's selection haptic; pops the route when
  /// null.
  final VoidCallback? onBack;
  final bool showBackButton;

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
            )
          : const SizedBox.shrink(),
      leadingWidth: showBackButton
          ? _kBarPadding + _M3EBackButton.startPadding + _M3EBackButton.size
          : _kTitleInset,
      titleSpacing: _kBarPadding,
      centerTitle: true,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.m3eTypography.secondaryPageTitle.copyWith(
          color: cs.onSurface,
        ),
      ),
      actionsPadding: const EdgeInsetsDirectional.only(end: _kBarPadding),
      actions: actions == null || actions!.isEmpty ? _noActions : actions,
    );
  }
}

/// The KMP secondary bar's back button: a clickable 40dp `secondaryContainer`
/// circle (a `Surface(onClick)`, so no button role) 12dp after the bar's own
/// 4dp, with a 20dp auto-mirrored back arrow.
class _M3EBackButton extends StatelessWidget {
  const _M3EBackButton({required this.onPressed});

  static const double size = 40;
  static const double startPadding = 12;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: _kBarPadding + startPadding,
      ),
      child: Center(
        child: SizedBox.square(
          dimension: size,
          child: Material(
            color: cs.secondaryContainer,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                M3EHaptics.selectionClick();
                onPressed();
              },
              child: Center(
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 20,
                  color: cs.onSecondaryContainer,
                  semanticLabel: 'Back',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
