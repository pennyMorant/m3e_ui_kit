import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'shared.dart';

/// The Overview tab, as the KMP sample's `OverviewShowcaseTab`: the hero
/// metric card, two stat bento cards, the capsule bar chart, the hero ring
/// and a segmented card list, each brought in with a staggered entrance.
class OverviewPage extends StatefulWidget {
  const OverviewPage({super.key, required this.onShowSnack});

  final ValueChanged<String> onShowSnack;

  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> {
  bool _altAmount = false;
  double _progress = 0.74;
  int _selectedBar = 4;

  static const _weeklyBars = [
    M3EBarDatum(label: 'Mon', value: 180, formattedValue: r'$180.00'),
    M3EBarDatum(label: 'Tue', value: 240, formattedValue: r'$240.00'),
    M3EBarDatum(label: 'Wed', value: 155, formattedValue: r'$155.00'),
    M3EBarDatum(label: 'Thu', value: 310, formattedValue: r'$310.00'),
    M3EBarDatum(label: 'Fri', value: 420, formattedValue: r'$420.00'),
    M3EBarDatum(label: 'Sat', value: 365, formattedValue: r'$365.00'),
    M3EBarDatum(label: 'Sun', value: 290, formattedValue: r'$290.00'),
  ];

  static const _rows = [
    ('Spring Slide Tab Stack', 'stiffness=340, damping=30', Icons.bolt_rounded),
    (
      'Floating Capsule NavBar',
      '0.6dp outline + drag physics',
      Icons.receipt_long_rounded,
    ),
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
        M3EStaggeredEntrance(index: 0, child: _heroCard(context)),
        M3EStaggeredEntrance(
          index: 1,
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: M3EStatBentoCard(
                  label: 'WEEKLY NET',
                  value: r'$1,960.00',
                  icon: Icons.trending_up_rounded,
                  tone: M3EMetricTone.positive,
                  trendLabel: '+12.4%',
                  onPressed: () => widget.onShowSnack('Weekly net tapped'),
                ),
              ),
              Expanded(
                child: M3EStatBentoCard(
                  label: 'TAX RESERVE',
                  value: r'$490.00',
                  icon: Icons.savings_rounded,
                  trendLabel: '25%',
                  onPressed: () => widget.onShowSnack('Tax reserve tapped'),
                ),
              ),
            ],
          ),
        ),
        M3EStaggeredEntrance(
          index: 2,
          child: M3ECapsuleBarChart(
            data: _weeklyBars,
            selectedIndex: _selectedBar,
            onSelected: (index) => setState(() => _selectedBar = index),
          ),
        ),
        M3EStaggeredEntrance(index: 3, child: _ringCard(context)),
        M3EStaggeredEntrance(
          index: 4,
          child: SampleSection(
            title: 'Segmented Card List',
            gap: 8,
            child: M3ESegmentedCardList(
              children: [
                for (final (title, subtitle, icon) in _rows)
                  M3ESettingRow(
                    title: title,
                    subtitle: subtitle,
                    icon: icon,
                    onTap: () => widget.onShowSnack(title),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _ringCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    return Material(
      color: cs.tintedCardColor,
      shape: RoundedRectangleBorder(borderRadius: M3ERadius.cardBorder),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          spacing: 20,
          children: [
            M3EAnimatedRingProgress(
              value: _progress,
              size: 124,
              strokeWidth: 20,
              child: Text(
                '${(_progress * 100).toInt()}%',
                style: typography.supportingMetric.copyWith(
                  color: cs.onSurface,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hero Ring Sweep',
                    style: typography.cardTitle.copyWith(color: cs.onSurface),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Material's circular indicator, moved by its progress "
                    'spring.',
                    style: typography.body.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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
              child: Text('Animate Metrics', style: typography.actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
