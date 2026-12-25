// More examples for the guide in docs/, each between its [START name] and
// [END name], as in doc_snippets.dart: the search bar, the step slider card,
// the setting and switch rows, the bottom sheet, the floating snack bar and
// the app loading screen. doc_snippets_controls_test.dart renders every
// one.
//
// Examples that keep state show the body of a State class.

import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------- controls

class StepSliderCardDemo extends StatefulWidget {
  const StepSliderCardDemo({super.key});

  @override
  State<StepSliderCardDemo> createState() => _StepSliderCardDemoState();
}

class _StepSliderCardDemoState extends State<StepSliderCardDemo> {
  // [START step_slider_card]
  double budget = 500;

  @override
  Widget build(BuildContext context) {
    return M3EStepSliderCard(
      title: 'Monthly budget',
      value: budget,
      onChanged: (value) => setState(() => budget = value),
      max: 1000,
      divisions: 10, // stops at 0, 100, 200 … 1000
      valueFormatter: (value) => '\$${value.round()}',
    );
  }
  // [END step_slider_card]
}

// ------------------------------------------------------- lists and forms

class SettingRowsDemo extends StatefulWidget {
  const SettingRowsDemo({super.key, required this.openCurrencyPicker});

  final VoidCallback openCurrencyPicker;

  @override
  State<SettingRowsDemo> createState() => _SettingRowsDemoState();
}

class _SettingRowsDemoState extends State<SettingRowsDemo> {
  // [START setting_rows]
  bool reminders = true;

  @override
  Widget build(BuildContext context) {
    return M3ESegmentedCardList(
      children: [
        M3ESettingRow(
          title: 'Currency',
          onTap: widget.openCurrencyPicker,
          icon: Icons.payments_rounded,
          trailingText: 'USD',
        ),
        M3EToggleRow(
          title: 'Daily reminder',
          value: reminders,
          onChanged: (value) => setState(() => reminders = value),
          icon: Icons.notifications_rounded,
        ),
      ],
    );
  }
  // [END setting_rows]
}

class SearchBarDemo extends StatefulWidget {
  const SearchBarDemo({super.key});

  @override
  State<SearchBarDemo> createState() => _SearchBarDemoState();
}

class _SearchBarDemoState extends State<SearchBarDemo> {
  // [START search_bar]
  String query = '';

  @override
  Widget build(BuildContext context) {
    return M3ESearchBar(
      query: query,
      onChanged: (value) => setState(() => query = value),
      hintText: 'Search entries',
    );
  }
  // [END search_bar]
}

// ------------------------------------------------- sheets and messages

// [START bottom_sheet]
Future<void> chooseSort(
  BuildContext context,
  ValueChanged<String> sortBy,
) async {
  final sort = await showM3EBottomSheet<String>(
    context,
    title: 'Sort by',
    builder: (context) => Column(
      children: [
        M3ESettingRow(
          title: 'Date',
          onTap: () => Navigator.pop(context, 'date'),
          showChevron: false,
        ),
        M3ESettingRow(
          title: 'Amount',
          onTap: () => Navigator.pop(context, 'amount'),
          showChevron: false,
        ),
      ],
    ),
  );
  if (sort != null) sortBy(sort); // null: dismissed
}
// [END bottom_sheet]

class FloatingSnackBarDemo extends StatefulWidget {
  const FloatingSnackBarDemo({super.key, required this.undo});

  final VoidCallback undo;

  @override
  State<FloatingSnackBarDemo> createState() => _FloatingSnackBarDemoState();
}

class _FloatingSnackBarDemoState extends State<FloatingSnackBarDemo> {
  // [START floating_snack_bar]
  bool saved = true;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (saved)
          Align(
            alignment: Alignment.bottomCenter,
            child: M3EFloatingSnackBar(
              message: 'Entry saved',
              icon: Icons.check_circle_rounded,
              actionLabel: 'Undo',
              onAction: () {
                setState(() => saved = false);
                widget.undo();
              },
              onDismiss: () => setState(() => saved = false),
            ),
          ),
      ],
    );
  }
  // [END floating_snack_bar]
}

// -------------------------------------------------------------- loading

Widget appLoadingSnippet() {
  // [START app_loading]
  return const M3EAppLoadingScreen(icon: Icons.wallet_rounded);
  // [END app_loading]
}
