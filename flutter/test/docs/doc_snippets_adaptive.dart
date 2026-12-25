// Examples for the guide in docs/ on large screens, each between its
// [START name] and [END name], as in doc_snippets.dart.
// doc_snippets_adaptive_test.dart renders every one.
//
// Examples that keep state show the body of a State class.

import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

class NavigationSuiteDemo extends StatefulWidget {
  const NavigationSuiteDemo({super.key, required this.destinations});

  final List<M3ENavDestination> destinations;

  @override
  State<NavigationSuiteDemo> createState() => _NavigationSuiteDemoState();
}

class _NavigationSuiteDemoState extends State<NavigationSuiteDemo> {
  List<M3ENavDestination> get destinations => widget.destinations;

  // [START navigation_suite]
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    // The floating bar on a phone, Material's rail on a tablet or desktop.
    return M3ENavigationSuiteScaffold(
      currentIndex: tab,
      destinations: destinations,
      onDestinationSelected: (index) => setState(() => tab = index),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(destinations[tab].label),
      ),
    );
  }

  // [END navigation_suite]
}
