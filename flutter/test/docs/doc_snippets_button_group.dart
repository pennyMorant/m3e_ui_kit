// More examples for the guide in docs/, each between its [START name] and
// [END name], as in doc_snippets.dart: the toggle button, a button group of
// ordinary buttons and a connected button group (a single-select row of
// toggle buttons). doc_snippets_button_group_test.dart renders every one.
//
// Examples that keep state show the body of a State class.

import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

class ToggleButtonDemo extends StatefulWidget {
  const ToggleButtonDemo({super.key});

  @override
  State<ToggleButtonDemo> createState() => _ToggleButtonDemoState();
}

class _ToggleButtonDemoState extends State<ToggleButtonDemo> {
  // [START toggle_button]
  bool starred = false;

  @override
  Widget build(BuildContext context) {
    // Round when off, a primary rounded square when on; the corners
    // squeeze while pressed. Elevated, FilledTonal and Outlined variants
    // take the same arguments.
    return M3EToggleButton(
      value: starred,
      onChanged: (value) => setState(() => starred = value),
      icon: Icon(starred ? Icons.star_rounded : Icons.star_border_rounded),
      child: const Text('Starred'),
    );
  }
  // [END toggle_button]
}

// [START button_group]
Widget editActions({
  required VoidCallback copy,
  required VoidCallback paste,
  required VoidCallback share,
}) {
  // The pressed button grows and its neighbours give way. Buttons that do
  // not fit go into a menu behind a "more" button.
  return M3EButtonGroup(
    items: [
      M3EButtonGroupItem.clickable(
        onPressed: copy,
        label: 'Copy',
        icon: const Icon(Icons.copy_rounded),
      ),
      M3EButtonGroupItem.clickable(
        onPressed: paste,
        label: 'Paste',
        icon: const Icon(Icons.content_paste_rounded),
      ),
      M3EButtonGroupItem.clickable(onPressed: share, label: 'Share'),
    ],
  );
}
// [END button_group]

class ConnectedButtonGroupDemo extends StatefulWidget {
  const ConnectedButtonGroupDemo({super.key});

  @override
  State<ConnectedButtonGroupDemo> createState() =>
      _ConnectedButtonGroupDemoState();
}

class _ConnectedButtonGroupDemoState extends State<ConnectedButtonGroupDemo> {
  // [START connected_button_group]
  static const ranges = ['Day', 'Week', 'Month'];
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    // Toggle buttons 2 apart, round only at the group's ends; the selected
    // one turns fully round.
    return Row(
      spacing: M3EButtonGroupDefaults.connectedSpaceBetween,
      children: [
        for (var i = 0; i < ranges.length; i++)
          Expanded(
            child: M3EToggleButton(
              value: selected == i,
              onChanged: (_) => setState(() => selected = i),
              shapes: i == 0
                  ? M3EButtonGroupDefaults.connectedLeadingButtonShapes()
                  : i == ranges.length - 1
                  ? M3EButtonGroupDefaults.connectedTrailingButtonShapes()
                  : M3EButtonGroupDefaults.connectedMiddleButtonShapes(),
              inMutuallyExclusiveGroup: true, // radio buttons to TalkBack
              child: Text(ranges[i]),
            ),
          ),
      ],
    );
  }
  // [END connected_button_group]
}
