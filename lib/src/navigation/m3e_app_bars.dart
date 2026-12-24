import 'package:material_ui/material_ui.dart';

import '../theme/m3e_typography.dart';

/// Flat top-level shell AppBar aligned with M3 Expressive typography.
class M3EShellAppBar extends StatelessWidget implements PreferredSizeWidget {
  const M3EShellAppBar({super.key, required this.title, this.actions});

  final String title;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.m3eTypography.pageTitle,
      ),
      actions: actions,
    );
  }
}

/// Flat secondary page AppBar with circular back button and safe title ellipsis.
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
  final VoidCallback? onBack;
  final bool showBackButton;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: showBackButton ? 8 : 20,
      leading: showBackButton
          ? IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            )
          : null,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.m3eTypography.secondaryPageTitle.copyWith(
          color: cs.onSurface,
        ),
      ),
      actions: actions,
    );
  }
}
