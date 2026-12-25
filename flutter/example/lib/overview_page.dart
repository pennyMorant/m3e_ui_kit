import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'shared.dart';

/// The Overview tab, as the KMP sample's `OverviewShowcaseTab`: the hero
/// metric card and a segmented card list.
///
/// The KMP tab also shows two stat bento cards, the capsule bar chart and
/// the hero ring, and brings each section in with a staggered entrance. The
/// Flutter kit has none of those components yet, so they are left out.
class OverviewPage extends StatefulWidget {
  const OverviewPage({super.key, required this.onShowSnack});

  final ValueChanged<String> onShowSnack;

  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> {
  bool _altAmount = false;
  double _progress = 0.74;

  static const _rows = [
    ('Spring Slide Tab Stack', 'stiffness=340, damping=30', Icons.bolt_rounded),
    (
      'Floating Capsule NavBar',
      '0.6dp outline + drag physics',
      Icons.receipt_long_rounded,
    ),
    // The KMP sample says "54% dimmed cents", from before the kits drew the
    // cents at 69% alpha for contrast.
    (
      'Tabular Currency Text',
      'tnum + cents at 69% alpha',
      Icons.auto_awesome_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SampleTabList(
      spacing: 14,
      children: [
        _heroCard(context),
        SampleSection(
          title: 'Segmented Card List',
          gap: 8,
          child: M3ESegmentedCardList(
            children: [
              for (final (title, subtitle, icon) in _rows)
                SampleSettingTile(
                  title: title,
                  subtitle: subtitle,
                  icon: icon,
                  onTap: () => widget.onShowSnack(title),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _heroCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    return Material(
      color: cs.heroSurface,
      shape: RoundedRectangleBorder(borderRadius: M3ERadius.cardBorder),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NET RESERVE',
                        style: typography.supportingLabel.copyWith(
                          color: cs.onHeroSurface.withValues(alpha: 0.72),
                        ),
                      ),
                      const SizedBox(height: 6),
                      M3ECurrencyText(
                        formatted: _altAmount ? r'$4,820.50' : r'$3,195.25',
                        style: typography.heroMetric,
                        color: cs.onHeroSurface,
                      ),
                    ],
                  ),
                ),
                M3EScallopedBadge(
                  color: cs.primary,
                  contentColor: cs.onPrimary,
                  child: const Icon(Icons.shield_rounded),
                ),
              ],
            ),
            const SizedBox(height: 16),
            M3EGappedLinearProgress(
              value: _progress,
              activeColor: cs.primary,
              trackColor: cs.onHeroSurface.withValues(alpha: 0.14),
            ),
            const SizedBox(height: 14),
            FilledButton.tonal(
              onPressed: () => setState(() {
                _altAmount = !_altAmount;
                _progress = _altAmount ? 0.91 : 0.74;
              }),
              child: const Text('Animate Metrics'),
            ),
          ],
        ),
      ),
    );
  }
}
