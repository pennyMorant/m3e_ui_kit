import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../primitives/m3e_primitives.dart';
import '../theme/m3e_radius.dart';
import '../theme/m3e_typography.dart';

/// M3 Expressive empty-state card featuring a scalloped badge and optional CTA.
class M3EEmptyStateCard extends StatelessWidget {
  const M3EEmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.badgeColor,
    this.badgeIconColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? badgeColor;
  final Color? badgeIconColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: M3ERadius.cardBorder,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          M3EScallopedBadge(
            size: 76,
            color: badgeColor ?? cs.secondaryContainer,
            child: Icon(
              icon,
              size: 34,
              color: badgeIconColor ?? cs.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.m3eTypography.cardTitle,
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: context.m3eTypography.body.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            FilledButton.tonal(
              style: FilledButton.styleFrom(shape: const StadiumBorder()),
              onPressed: () {
                HapticFeedback.lightImpact();
                onAction!();
              },
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
