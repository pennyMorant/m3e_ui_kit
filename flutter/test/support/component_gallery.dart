// The components the page-level tests (large text, accessibility) go
// through, each in the slot it is made for.

import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

/// [componentCase] as a phone page: [words] for its labels, [theme] and
/// [textScale] as given.
Widget componentPage(
  ComponentCase componentCase,
  List<String> words, {
  required ThemeData theme,
  double textScale = 1,
}) => MaterialApp(
  theme: theme,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: child!,
  ),
  home: Scaffold(
    appBar: componentCase.appBar?.call(words),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: componentCase.body(words),
    ),
    bottomNavigationBar: componentCase.bottom?.call(words),
  ),
);

/// A component in a page: in the body, or in the app bar or bottom bar
/// slot it is made for.
class ComponentCase {
  /// Creates a case named [name].
  const ComponentCase(
    this.name,
    this.body, {
    this.appBar,
    this.bottom,
    this.tilesTapTargets = false,
  });

  /// The test's name for it.
  final String name;

  /// The page's body.
  final Widget Function(List<String> words) body;

  /// The page's app bar, if the component is one.
  final PreferredSizeWidget Function(List<String> words)? appBar;

  /// The page's bottom bar, if the component is one.
  final Widget Function(List<String> words)? bottom;

  /// Whether its tap targets meet edge to edge, leaving no room to make
  /// them larger, as the bars of a week's chart on a phone. The tap target
  /// size guidelines then do not apply; the KMP kit's accessibility sweep
  /// passes targets that meet likewise.
  final bool tilesTapTargets;
}

/// Labels in English.
const englishWords = ['Overview', 'Statistics', 'Settings', 'Profile', 'Month'];

/// Labels in Chinese, whose glyphs are wider.
const chineseWords = ['总览', '统计分析', '设置', '我的账户', '本月'];

List<M3ENavDestination> _navDestinations(List<String> w) => [
  M3ENavDestination(icon: Icons.home_outlined, label: w[0]),
  M3ENavDestination(icon: Icons.bar_chart, label: w[1]),
  M3ENavDestination(icon: Icons.settings_outlined, label: w[2]),
  M3ENavDestination(icon: Icons.person_outline, label: w[3]),
];

/// Every component, built from five words of the language under test.
final componentCases = <ComponentCase>[
  ComponentCase(
    'M3EConfirmButton',
    (w) => M3EConfirmButton(onPressed: () {}, label: w[2], icon: Icons.check),
  ),
  ComponentCase(
    'M3EPillSegmentedControl',
    (w) => M3EPillSegmentedControl<int>(
      value: 0,
      onChanged: (_) {},
      items: [
        for (var i = 0; i < 3; i++) M3EPillSegmentItem(value: i, label: w[i]),
      ],
    ),
  ),
  ComponentCase(
    'M3ESelectablePillGroup',
    (w) => M3ESelectablePillGroup<String>(
      items: w,
      selectedValue: w[0],
      valueBuilder: (item) => item,
      labelBuilder: (context, item) => item,
      onSelected: (_) {},
    ),
  ),
  ComponentCase(
    'M3EExpandablePillTile',
    (w) => M3EExpandablePillTile<String>(
      icon: Icons.payments_rounded,
      title: w[1],
      subtitle: w[3],
      items: w,
      selectedValue: w[0],
      valueBuilder: (item) => item,
      labelBuilder: (context, item) => item,
      selectedBadgeLabel: w[0],
      onChanged: (_) {},
    ),
  ),
  ComponentCase(
    'M3ESegmentedCardList',
    (w) => M3ESegmentedCardList(
      title: w[1],
      children: [
        for (final word in w.take(3))
          ListTile(title: Text(word), subtitle: Text(w[4])),
      ],
    ),
  ),
  ComponentCase(
    'M3ESettingRow, M3EToggleRow',
    (w) => M3ESegmentedCardList(
      title: w[2],
      children: [
        M3ESettingRow(
          title: w[0],
          subtitle: w[3],
          icon: Icons.palette_outlined,
          trailingText: w[4],
          onTap: () {},
        ),
        M3EToggleRow(
          title: w[1],
          subtitle: w[3],
          icon: Icons.notifications_outlined,
          value: true,
          onChanged: (_) {},
        ),
      ],
    ),
  ),
  ComponentCase(
    'M3EStepSliderCard',
    (w) => M3EStepSliderCard(
      title: w[1],
      subtitle: w[3],
      value: 3,
      min: 1,
      max: 7,
      divisions: 6,
      valueFormatter: (v) => '${v.round()} ${w[4]}',
      onChanged: (_) {},
    ),
  ),
  ComponentCase(
    'M3ESearchBar',
    (w) => M3ESearchBar(query: w[1], onChanged: (_) {}),
  ),
  ComponentCase(
    'M3EFormCard',
    (w) => M3EFormCard(
      title: w[1],
      trailing: TextButton(onPressed: () {}, child: Text(w[2])),
      child: Builder(
        builder: (context) => TextField(
          decoration: M3EInputDecoration.standard(context, labelText: w[3]),
        ),
      ),
    ),
  ),
  ComponentCase(
    'M3EEmptyStateCard',
    (w) => M3EEmptyStateCard(
      title: w[1],
      subtitle: w[3],
      actionLabel: w[2],
      onAction: () {},
    ),
  ),
  ComponentCase(
    'M3EErrorStateCard',
    (w) => M3EErrorStateCard(
      title: w[1],
      message: w[3],
      retryLabel: w[2],
      onRetry: () {},
    ),
  ),
  ComponentCase(
    'M3EInlineErrorCard',
    (w) => M3EInlineErrorCard(message: w[3], retryLabel: w[2], onRetry: () {}),
  ),
  ComponentCase(
    'M3ECurrencyText',
    (w) => Builder(
      builder: (context) => M3ECurrencyText(
        formatted: '¥1,234,567.89',
        style: const TextStyle(fontSize: 32),
        color: Theme.of(context).colorScheme.onSurface,
      ),
    ),
  ),
  ComponentCase(
    'M3EStatBentoCard',
    (w) => M3EStatBentoCard(
      label: w[1],
      value: '¥12,345.67',
      icon: Icons.star,
      trendLabel: '+12% ${w[4]}',
    ),
  ),
  ComponentCase(
    'M3EStatBentoCard, pressable',
    (w) => M3EStatBentoCard(
      label: w[1],
      value: '¥12,345.67',
      icon: Icons.star,
      onPressed: () {},
    ),
  ),
  ComponentCase(
    'M3ECapsuleBarChart',
    (w) => M3ECapsuleBarChart(
      data: [
        for (var i = 0; i < 7; i++)
          M3EBarDatum(
            label: w[i % 5].characters.take(3).toString(),
            value: i + 1,
            formattedValue: '¥${i}00',
          ),
      ],
      selectedIndex: 2,
      onSelected: (_) {},
    ),
    // Seven bars on a 360dp phone are 43dp apart.
    tilesTapTargets: true,
  ),
  ComponentCase(
    'M3EAnimatedRingProgress',
    (w) => M3EAnimatedRingProgress(value: 0.62, child: Text(w[4])),
  ),
  ComponentCase(
    'M3EPressableCard',
    (w) => M3EPressableCard(
      onPressed: () {},
      child: Padding(padding: const EdgeInsets.all(16), child: Text(w[1])),
    ),
  ),
  ComponentCase(
    'M3EFloatingSnackBar',
    (w) => M3EFloatingSnackBar(
      message: w[3],
      icon: Icons.check_circle_outline,
      actionLabel: w[2],
      onAction: () {},
      bottomClearance: 0,
    ),
  ),
  ComponentCase(
    'M3EAppLoadingScreen',
    (w) => const SizedBox(height: 480, child: M3EAppLoadingScreen()),
  ),
  ComponentCase(
    'M3EPageSkeleton',
    (w) => const M3EPageSkeleton(scrollable: false),
  ),
  ComponentCase(
    'M3EShellAppBar',
    (w) => const SizedBox(),
    appBar: (w) => M3EShellAppBar(
      title: w[1],
      actions: [
        IconButton(
          onPressed: () {},
          tooltip: 'Search',
          icon: const Icon(Icons.search),
        ),
      ],
    ),
  ),
  ComponentCase(
    'M3ESecondaryAppBar',
    (w) => const SizedBox(),
    appBar: (w) => M3ESecondaryAppBar(title: w[3]),
  ),
  ComponentCase(
    'M3ENavBar, floating',
    (w) => const SizedBox(),
    bottom: (w) => M3ENavBar(
      currentIndex: 1,
      destinations: _navDestinations(w),
      onDestinationSelected: (_) {},
    ),
  ),
  ComponentCase(
    'M3ENavBar, floating, styled',
    (w) => const SizedBox(),
    bottom: (w) => M3ENavBar(
      currentIndex: 1,
      destinations: _navDestinations(w),
      onDestinationSelected: (_) {},
      floatingStyle: const M3EShellNavBarStyle(
        showSelectedLabel: false,
        iconSize: 26,
      ),
    ),
  ),
  ComponentCase(
    'M3ENavBar, standard',
    (w) => const SizedBox(),
    bottom: (w) => M3ENavBar(
      currentIndex: 1,
      variant: M3ENavBarVariant.standard,
      destinations: _navDestinations(w),
      onDestinationSelected: (_) {},
    ),
  ),
  ComponentCase(
    'M3EExpandableFab, open',
    (w) => Align(
      alignment: AlignmentDirectional.bottomEnd,
      child: M3EExpandableFab(
        expanded: true,
        onToggle: () {},
        actions: [
          for (final word in w.take(3))
            M3EFabAction(label: word, icon: Icons.add, onTap: () {}),
        ],
      ),
    ),
  ),
  ComponentCase(
    'M3EAddFab',
    (w) => Align(
      alignment: AlignmentDirectional.bottomEnd,
      child: M3EAddFab(onPressed: () {}, tooltip: w[2]),
    ),
  ),
];
