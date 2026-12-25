// The examples in the guide in docs/ for the figures, motion and loading
// primitives, each between its [START name] and [END name], as in
// doc_snippets.dart (tools/check_docs.py keeps the guide word for word in
// step with them). doc_snippets_primitives_test.dart renders every one.
//
// Examples that keep state show the body of a State class.

import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

// ------------------------------------------------------ figures and charts

Widget ringProgressSnippet(BuildContext context) {
  // [START ring_progress]
  return M3EAnimatedRingProgress(
    value: 0.62,
    child: Text('62%', style: context.m3eTypography.featuredMetric),
  );
  // [END ring_progress]
}

Widget statBentoSnippet(VoidCallback openSpending) {
  // [START stat_bento]
  return Row(
    children: [
      Expanded(
        child: M3EStatBentoCard(
          label: 'Spent',
          value: r'$820',
          icon: Icons.shopping_cart_rounded,
          trendLabel: '+12%',
          isNegativeTrend: true,
          onPressed: openSpending,
        ),
      ),
      const SizedBox(width: 12),
      const Expanded(
        child: M3EStatBentoCard(
          label: 'Saved',
          value: r'$310',
          icon: Icons.savings_rounded,
          tone: M3EMetricTone.positive,
        ),
      ),
    ],
  );
  // [END stat_bento]
}

class CapsuleBarChartDemo extends StatefulWidget {
  const CapsuleBarChartDemo({super.key});

  @override
  State<CapsuleBarChartDemo> createState() => _CapsuleBarChartDemoState();
}

class _CapsuleBarChartDemoState extends State<CapsuleBarChartDemo> {
  // [START capsule_bar_chart]
  static const week = [
    M3EBarDatum(label: 'Mon', value: 32, formattedValue: r'$32'),
    M3EBarDatum(label: 'Tue', value: 18, formattedValue: r'$18'),
    M3EBarDatum(label: 'Wed', value: 45, formattedValue: r'$45'),
  ];
  int day = week.length - 1;

  @override
  Widget build(BuildContext context) {
    return M3ECapsuleBarChart(
      data: week,
      selectedIndex: day,
      onSelected: (index) => setState(() => day = index),
    );
  }
  // [END capsule_bar_chart]
}

Widget pressableCardSnippet(BuildContext context, VoidCallback openBudget) {
  // [START pressable_card]
  return M3EPressableCard(
    onPressed: openBudget,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Budget', style: context.m3eTypography.cardTitle),
          Text(r'$180 left', style: context.m3eTypography.supporting),
        ],
      ),
    ),
  );
  // [END pressable_card]
}

// ------------------------------------------------------ loading and motion

Widget pulseBoxSnippet() {
  // [START pulse_box]
  // One placeholder block; it takes its width from its parent.
  return const SizedBox(width: double.infinity, child: M3EPulseBox(height: 72));
  // [END pulse_box]
}

Widget staggeredEntranceSnippet() {
  // [START staggered_entrance]
  const entries = ['Coffee', 'Bus', 'Lunch'];
  return Column(
    children: [
      for (final (index, entry) in entries.indexed)
        M3EStaggeredEntrance(
          index: index,
          child: Padding(padding: const EdgeInsets.all(12), child: Text(entry)),
        ),
    ],
  );
  // [END staggered_entrance]
}
