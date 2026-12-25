import 'package:material_ui/material_ui.dart';

import '../theme/m3e_radius.dart';
import '../theme/m3e_typography.dart';

/// Standard M3 Expressive 24dp form container card (`surfaceContainerLow`).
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

  /// A widget after [title] in the header, such as an action: at the
  /// header's end when there is a title, at its start when there is none.
  final Widget? trailing;

  /// The space between the card's edge and its content. Defaults to 16
  /// logical pixels on every side.
  final EdgeInsetsGeometry padding;

  /// The card's fill; the scheme's surfaceContainerLow when null.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? cs.surfaceContainerLow,
        borderRadius: M3ERadius.cardBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null || trailing != null) ...[
            Row(
              children: [
                if (title != null)
                  Expanded(
                    child: Text(title!, style: context.m3eTypography.cardTitle),
                  ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}
