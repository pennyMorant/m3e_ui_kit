// Examples for the guide in docs/ of the wide navigation rail, each between
// its [START name] and [END name], as in doc_snippets.dart.
// doc_snippets_wide_rail_test.dart renders every one.
//
// Examples that keep state show the body of a State class.

import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

/// The destinations of the examples.
const List<(IconData, IconData, String)> destinations = [
  (Icons.home_outlined, Icons.home, 'Home'),
  (Icons.search, Icons.search, 'Search'),
  (Icons.settings_outlined, Icons.settings, 'Settings'),
];

class WideNavigationRailDemo extends StatefulWidget {
  const WideNavigationRailDemo({super.key});

  @override
  State<WideNavigationRailDemo> createState() => _WideNavigationRailDemoState();
}

class _WideNavigationRailDemoState extends State<WideNavigationRailDemo> {
  // [START wide_navigation_rail]
  bool expanded = false;
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        M3EWideNavigationRail(
          expanded: expanded,
          header: Padding(
            // Centers the button on the collapsed rail.
            padding: const EdgeInsetsDirectional.only(start: 24),
            child: IconButton(
              tooltip: expanded ? 'Collapse rail' : 'Expand rail',
              onPressed: () => setState(() => expanded = !expanded),
              icon: expanded
                  // Mirrored right to left, as Compose's AutoMirrored icon.
                  ? Transform.flip(
                      flipX: Directionality.of(context) == TextDirection.rtl,
                      child: const Icon(Icons.menu_open),
                    )
                  : const Icon(Icons.menu),
            ),
          ),
          children: [
            for (final (index, (icon, selectedIcon, label))
                in destinations.indexed)
              M3EWideNavigationRailItem(
                selected: selected == index,
                onTap: () => setState(() => selected = index),
                icon: Icon(selected == index ? selectedIcon : icon),
                // Below the icon while collapsed, beside it while expanded.
                label: Text(label),
              ),
          ],
        ),
        Expanded(child: Center(child: Text(destinations[selected].$3))),
      ],
    );
  }

  // [END wide_navigation_rail]
}

class ModalWideNavigationRailDemo extends StatefulWidget {
  const ModalWideNavigationRailDemo({super.key});

  @override
  State<ModalWideNavigationRailDemo> createState() =>
      _ModalWideNavigationRailDemoState();
}

class _ModalWideNavigationRailDemoState
    extends State<ModalWideNavigationRailDemo> {
  // [START modal_wide_navigation_rail]
  bool expanded = false;
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Collapsed, it is a rail in the row; expanded, it opens over the
        // screen, above a scrim, and the row doesn't change.
        M3EModalWideNavigationRail(
          expanded: expanded,
          // A tap on the scrim, Escape or back.
          onDismissRequest: () => setState(() => expanded = false),
          header: Padding(
            padding: const EdgeInsetsDirectional.only(start: 24),
            child: IconButton(
              tooltip: expanded ? 'Collapse rail' : 'Expand rail',
              onPressed: () => setState(() => expanded = !expanded),
              icon: expanded
                  // Mirrored right to left, as Compose's AutoMirrored icon.
                  ? Transform.flip(
                      flipX: Directionality.of(context) == TextDirection.rtl,
                      child: const Icon(Icons.menu_open),
                    )
                  : const Icon(Icons.menu),
            ),
          ),
          children: [
            for (final (index, (icon, selectedIcon, label))
                in destinations.indexed)
              M3EWideNavigationRailItem(
                selected: selected == index,
                onTap: () => setState(() {
                  selected = index;
                  expanded = false;
                }),
                icon: Icon(selected == index ? selectedIcon : icon),
                label: Text(label),
              ),
          ],
        ),
        Expanded(child: Center(child: Text(destinations[selected].$3))),
      ],
    );
  }

  // [END modal_wide_navigation_rail]
}

class DismissibleModalWideNavigationRailDemo extends StatefulWidget {
  const DismissibleModalWideNavigationRailDemo({super.key});

  @override
  State<DismissibleModalWideNavigationRailDemo> createState() =>
      _DismissibleModalWideNavigationRailDemoState();
}

class _DismissibleModalWideNavigationRailDemoState
    extends State<DismissibleModalWideNavigationRailDemo> {
  // [START dismissible_modal_wide_navigation_rail]
  bool expanded = false;
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Open navigation',
          onPressed: () => setState(() => expanded = true),
          icon: const Icon(Icons.menu),
        ),
        title: Text(destinations[selected].$3),
      ),
      body: Row(
        children: [
          // Offscreen while collapsed: it takes no room, slides in when
          // expanded, and swipes out towards its edge.
          M3EModalWideNavigationRail(
            expanded: expanded,
            hideOnCollapse: true,
            onDismissRequest: () => setState(() => expanded = false),
            children: [
              for (final (index, (icon, selectedIcon, label))
                  in destinations.indexed)
                M3EWideNavigationRailItem(
                  selected: selected == index,
                  onTap: () => setState(() {
                    selected = index;
                    expanded = false;
                  }),
                  icon: Icon(selected == index ? selectedIcon : icon),
                  label: Text(label),
                ),
            ],
          ),
          Expanded(child: Center(child: Text(destinations[selected].$3))),
        ],
      ),
    );
  }

  // [END dismissible_modal_wide_navigation_rail]
}
