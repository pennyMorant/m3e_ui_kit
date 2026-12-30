import 'package:material_ui/material_ui.dart';

/// At least as wide as Compose's `DropdownMenuItem`, 112, which its menu
/// is then too. Internal: not exported.
final ButtonStyle m3eMenuItemStyle = MenuItemButton.styleFrom(
  minimumSize: const Size(112, 48),
);

/// Closes the menu of a [MenuAnchor] with Android's back button before the
/// page goes, as Compose's `DropdownMenu` does: a [MenuAnchor] leaves back to
/// the page. Internal: not exported.
class M3EMenuBackScope extends StatelessWidget {
  /// Creates a scope around the anchor, [child].
  const M3EMenuBackScope({
    super.key,
    required this.menuState,
    required this.isShowing,
    required this.dismiss,
    required this.child,
  });

  /// Tells when [isShowing] changes.
  final Listenable menuState;

  /// Whether the menu is open.
  final ValueGetter<bool> isShowing;

  /// Closes the menu.
  final VoidCallback dismiss;

  /// The anchor.
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: menuState,
    builder: (context, child) => PopScope(
      canPop: !isShowing(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isShowing()) dismiss();
      },
      child: child!,
    ),
    child: child,
  );
}
