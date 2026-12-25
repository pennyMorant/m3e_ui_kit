// Every component on a 360 x 800 phone with text at 200%, the largest font
// scale Android offers: nothing may overflow. Labels in English and in
// Chinese, whose glyphs are wider.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

class _Case {
  const _Case(this.name, this.body, {this.appBar, this.bottom});

  final String name;
  final Widget Function(List<String> words) body;
  final PreferredSizeWidget Function(List<String> words)? appBar;
  final Widget Function(List<String> words)? bottom;
}

const _english = ['Overview', 'Statistics', 'Settings', 'Profile', 'Month'];
const _chinese = ['总览', '统计分析', '设置', '我的账户', '本月'];

List<M3ENavDestination> _destinations(List<String> w) => [
  M3ENavDestination(icon: Icons.home_outlined, label: w[0]),
  M3ENavDestination(icon: Icons.bar_chart, label: w[1]),
  M3ENavDestination(icon: Icons.settings_outlined, label: w[2]),
  M3ENavDestination(icon: Icons.person_outline, label: w[3]),
];

final _cases = <_Case>[
  _Case(
    'M3EConfirmButton',
    (w) => M3EConfirmButton(onPressed: () {}, label: w[2], icon: Icons.check),
  ),
  _Case(
    'M3EPillSegmentedControl',
    (w) => M3EPillSegmentedControl<int>(
      value: 0,
      onChanged: (_) {},
      items: [
        for (var i = 0; i < 3; i++) M3EPillSegmentItem(value: i, label: w[i]),
      ],
    ),
  ),
  _Case(
    'M3ESelectablePillGroup',
    (w) => M3ESelectablePillGroup<String>(
      items: w,
      selectedValue: w[0],
      valueBuilder: (item) => item,
      labelBuilder: (context, item) => item,
      onSelected: (_) {},
    ),
  ),
  _Case(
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
  _Case(
    'M3ESegmentedCardList',
    (w) => M3ESegmentedCardList(
      title: w[1],
      children: [
        for (final word in w.take(3))
          ListTile(title: Text(word), subtitle: Text(w[4])),
      ],
    ),
  ),
  _Case(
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
  _Case(
    'M3EEmptyStateCard',
    (w) => M3EEmptyStateCard(
      title: w[1],
      subtitle: w[3],
      actionLabel: w[2],
      onAction: () {},
    ),
  ),
  _Case(
    'M3EErrorStateCard',
    (w) => M3EErrorStateCard(
      title: w[1],
      message: w[3],
      retryLabel: w[2],
      onRetry: () {},
    ),
  ),
  _Case(
    'M3EInlineErrorCard',
    (w) => M3EInlineErrorCard(message: w[3], retryLabel: w[2], onRetry: () {}),
  ),
  _Case(
    'M3ECurrencyText',
    (w) => const M3ECurrencyText(
      formatted: '¥1,234,567.89',
      style: TextStyle(fontSize: 32),
      color: Colors.black,
    ),
  ),
  _Case('M3EPageSkeleton', (w) => const M3EPageSkeleton(scrollable: false)),
  _Case(
    'M3EShellAppBar',
    (w) => const SizedBox(),
    appBar: (w) => M3EShellAppBar(
      title: w[1],
      actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.search))],
    ),
  ),
  _Case(
    'M3ESecondaryAppBar',
    (w) => const SizedBox(),
    appBar: (w) => M3ESecondaryAppBar(title: w[3]),
  ),
  _Case(
    'M3ENavBar, floating',
    (w) => const SizedBox(),
    bottom: (w) => M3ENavBar(
      currentIndex: 1,
      destinations: _destinations(w),
      onDestinationSelected: (_) {},
    ),
  ),
  _Case(
    'M3ENavBar, standard',
    (w) => const SizedBox(),
    bottom: (w) => M3ENavBar(
      currentIndex: 1,
      variant: M3ENavBarVariant.standard,
      destinations: _destinations(w),
      onDestinationSelected: (_) {},
    ),
  ),
  _Case(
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
];

void main() {
  for (final (language, words) in [
    ('English', _english),
    ('Chinese', _chinese),
  ]) {
    group('200% text, $language', () {
      for (final c in _cases) {
        testWidgets('${c.name} does not overflow', (tester) async {
          tester.view.physicalSize = const Size(360, 800) * 3;
          tester.view.devicePixelRatio = 3;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            MaterialApp(
              theme: M3ETheme.light(useDynamicColor: false),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2)),
                child: child!,
              ),
              home: Scaffold(
                appBar: c.appBar?.call(words),
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: c.body(words),
                ),
                bottomNavigationBar: c.bottom?.call(words),
              ),
            ),
          );
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull);
        });
      }
    });
  }
}
