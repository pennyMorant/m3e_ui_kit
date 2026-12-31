import 'package:material_ui/material_ui.dart';

import '../platform/m3e_large_text.dart';
import '../theme/m3e_radius.dart';
import '../theme/m3e_typography.dart';

/// Standard M3 Expressive 24dp form container card (`surfaceContainerLow`).
///
/// A [Material], as the KMP kit's card is a `Card`: the rows inside it draw
/// their ripple and hover and focus layers on it, and it clips them to its
/// corners. Its title is a heading for assistive tech.
class M3EFormCard extends StatelessWidget {
  /// Creates a form card around [child].
  const M3EFormCard({
    super.key,
    required this.child,
    this.title,
    this.trailing,
    this.padding = const EdgeInsets.all(16),
    this.backgroundColor,
  });

  /// The card's content, below the header.
  final Widget child;

  /// The header's title, in the [M3ETypography.cardTitle] style.
  ///
  /// The header shows, 12 logical pixels above [child], when [title] or
  /// [trailing] is given.
  final String? title;

  /// A widget at the header's end, after [title], such as an action.
  final Widget? trailing;

  /// The space between the card's edge and its content. Defaults to 16
  /// logical pixels on every side.
  final EdgeInsetsGeometry padding;

  /// The card's fill; the scheme's surfaceContainerLow when null.
  final Color? backgroundColor;

  /// A heading, so that headings lead from one form section to the next, as
  /// in the KMP card.
  Widget _title(BuildContext context, String title) => Semantics(
    header: true,
    child: Text(title, style: context.m3eTypography.cardTitle),
  );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // A Material, as the KMP card is a Card: the ink of the rows inside it
    // (a ripple, a hover or focus layer) is drawn on it.
    return Material(
      color: backgroundColor ?? cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: M3ERadius.cardBorder),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null || trailing != null) ...[
              if (title != null &&
                  trailing != null &&
                  m3eStacksForLargeText(context)) ...[
                _title(context, title!),
                const SizedBox(height: 4),
                trailing!,
              ] else
                Row(
                  children: [
                    if (title != null)
                      Expanded(child: _title(context, title!))
                    else
                      const Spacer(),
                    ?trailing,
                  ],
                ),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
  }
}
