import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../primitives/m3e_primitives.dart';
import '../theme/m3e_radius.dart';
import '../theme/m3e_typography.dart';

/// Full-page load error state with scalloped error badge and retry CTA.
class M3ELoadErrorState extends StatelessWidget {
  const M3ELoadErrorState({
    super.key,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
    this.icon = Icons.error_outline_rounded,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            M3EScallopedBadge(
              size: 72,
              color: cs.errorContainer,
              child: Icon(icon, size: 32, color: cs.onErrorContainer),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.m3eTypography.body.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              style: FilledButton.styleFrom(shape: const StadiumBorder()),
              onPressed: () {
                HapticFeedback.lightImpact();
                onRetry();
              },
              icon: const Icon(Icons.refresh_rounded),
              label: Text(retryLabel),
            ),
          ],
        ),
      ),
    );
  }
}

/// Inline card variant for section-level load errors.
class M3ELoadErrorCard extends StatelessWidget {
  const M3ELoadErrorCard({
    super.key,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.errorContainer.withValues(alpha: 0.45),
        borderRadius: M3ERadius.cardBorder,
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: cs.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: context.m3eTypography.body.copyWith(color: cs.onSurface),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(onPressed: onRetry, child: Text(retryLabel)),
        ],
      ),
    );
  }
}
