import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import 'm3e_fab_menu.dart';
import '../platform/m3e_strings.dart';

/// The button starts as tall as the floating navigation bar (64dp) so the two
/// line up.
const double _fabSize = 64;
const double _fabCornerRadius = 22;

/// A single action of an [M3EExpandableFab].
class M3EFabAction {
  /// Creates an action labelled [label].
  const M3EFabAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.backgroundColor,
    this.foregroundColor,
  });

  /// The item's text.
  final String label;

  /// The item's icon, before [label].
  final IconData icon;

  /// Called, after a selection haptic, when the item is tapped.
  ///
  /// The menu stays open unless this closes it.
  final VoidCallback onTap;

  /// The item's container color; defaults to primaryContainer.
  final Color? backgroundColor;

  /// The item's label and icon color; defaults to the "on" color for
  /// [backgroundColor] (onPrimaryContainer by default).
  final Color? foregroundColor;
}

/// The FAB beside the kit's floating navigation bar: Material's toggle FAB
/// in a FAB menu ([M3EToggleFab] in an [M3EFabMenu]) that opens [actions]
/// above it. Mirrors the KMP kit's `M3EExpandableFab`.
///
/// Everything but the closed size is the official component's: the colors,
/// the shape change to the round close button, the staggered item animation
/// and the expressive springs. Closed, the button is 64dp with 22dp corners
/// instead of Material's 56dp/16dp, to match the floating bar's height.
///
/// Like Material's FAB menu, it keeps Material's FAB margins itself (16dp at
/// the sides and below the button). As a [Scaffold.floatingActionButton],
/// give the scaffold an [M3EFabMenuLocation], which adds none. Otherwise put
/// it at the bottom end of the screen over the content, without margins of
/// its own, such as in the last child of a [Stack] that fills the screen:
///
/// ```dart
/// Align(
///   alignment: AlignmentDirectional.bottomEnd,
///   child: SafeArea(
///     child: M3EExpandableFab(
///       expanded: expanded,
///       onToggle: () => setState(() => expanded = !expanded),
///       actions: actions,
///     ),
///   ),
/// )
/// ```
class M3EExpandableFab extends StatelessWidget {
  /// Creates a FAB menu of [actions].
  const M3EExpandableFab({
    super.key,
    required this.expanded,
    required this.onToggle,
    required this.actions,
    this.openSemanticLabel,
    this.closeSemanticLabel,
  });

  /// Whether the menu is open.
  final bool expanded;

  /// Called, after a light haptic, when the button is tapped, and by the
  /// system's back while the menu is open: that closes the menu before it
  /// leaves the page.
  ///
  /// The menu does not open or close itself: rebuild it with [expanded]
  /// flipped.
  final VoidCallback onToggle;

  /// The menu's items, top first.
  final List<M3EFabAction> actions;

  /// What the button is called to assistive tech while the menu is closed,
  /// as the KMP kit's `openContentDescription`.
  ///
  /// `null`, the default, is "Quick actions", or in Chinese "快捷操作": the
  /// app's language picks it. Pass the app's own translation for others.
  final String? openSemanticLabel;

  /// What the button is called to assistive tech while the menu is open, as
  /// the KMP kit's `closeContentDescription`.
  ///
  /// `null`, the default, is "Close actions", or in Chinese "关闭操作" /
  /// "關閉操作", picked as [openSemanticLabel]'s.
  final String? closeSemanticLabel;

  @override
  Widget build(BuildContext context) {
    // Back closes the menu first, as Compose's sample of it has it.
    return PopScope(
      canPop: !expanded,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && expanded) onToggle();
      },
      child: M3EFabMenu(
        expanded: expanded,
        button: M3EToggleFab(
          checked: expanded,
          onCheckedChange: (_) {
            M3EHaptics.lightImpact();
            onToggle();
          },
          semanticLabel: expanded
              ? closeSemanticLabel ?? M3EString.closeActions.of(context)
              : openSemanticLabel ?? M3EString.quickActions.of(context),
          containerSize: M3EToggleFabDefaults.containerSize(_fabSize),
          containerCornerRadius: M3EToggleFabDefaults.containerCornerRadius(
            _fabCornerRadius,
          ),
          builder: (context, checkedProgress) =>
              M3EToggleFabDefaults.animateIcon(
                checkedProgress: checkedProgress,
                child: Icon(
                  checkedProgress > 0.5
                      ? Icons.close_rounded
                      : Icons.add_rounded,
                ),
              ),
        ),
        children: [
          for (final action in actions)
            M3EFabMenuItem(
              onPressed: () {
                M3EHaptics.selectionClick();
                action.onTap();
              },
              text: Text(action.label),
              icon: Icon(action.icon),
              containerColor: action.backgroundColor,
              contentColor: action.foregroundColor,
            ),
        ],
      ),
    );
  }
}
