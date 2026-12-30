// Examples for the guide in docs/ of the split button, each between its
// [START name] and [END name], as in doc_snippets.dart.
// doc_snippets_split_button_test.dart renders every one.
//
// Examples that keep state show the body of a State class.

import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

class SplitButtonDemo extends StatefulWidget {
  const SplitButtonDemo({
    super.key,
    required this.onSend,
    required this.onSchedule,
    required this.onSaveDraft,
  });

  final VoidCallback onSend;
  final VoidCallback onSchedule;
  final VoidCallback onSaveDraft;

  @override
  State<SplitButtonDemo> createState() => _SplitButtonDemoState();
}

class _SplitButtonDemoState extends State<SplitButtonDemo> {
  // [START split_button]
  final MenuController menu = MenuController();
  bool menuOpen = false;

  @override
  Widget build(BuildContext context) {
    return M3EDropdownMenu(
      controller: menu,
      onOpen: () => setState(() => menuOpen = true),
      onClose: () => setState(() => menuOpen = false),
      groups: [
        M3EDropdownMenuGroup(
          children: [
            M3EDropdownMenuItem(
              onPressed: widget.onSchedule,
              child: const Text('Schedule send'),
            ),
            M3EDropdownMenuItem(
              onPressed: widget.onSaveDraft,
              child: const Text('Save draft'),
            ),
          ],
        ),
      ],
      child: M3ESplitButtonLayout(
        leadingButton: M3ESplitButtonLeadingButton(
          onPressed: widget.onSend,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Icon(Icons.send, size: M3ESplitButtonDefaults.leadingIconSize),
              Text('Send'),
            ],
          ),
        ),
        // Checked while the menu is open: it turns round, and its arrow
        // turns over.
        trailingButton: M3ESplitButtonTrailingButton(
          value: menuOpen,
          onChanged: (open) => open ? menu.open() : menu.close(),
          semanticLabel: 'More send options',
          child: M3ESplitButtonTrailingIcon(checked: menuOpen),
        ),
      ),
    );
  }

  // [END split_button]
}

class SplitButtonSizesDemo extends StatefulWidget {
  const SplitButtonSizesDemo({super.key, required this.onShare});

  final VoidCallback onShare;

  @override
  State<SplitButtonSizesDemo> createState() => _SplitButtonSizesDemoState();
}

class _SplitButtonSizesDemoState extends State<SplitButtonSizesDemo> {
  // [START split_button_sizes]
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    // Both buttons get the medium height, and that size's shapes, padding,
    // icon sizes and type.
    const height = M3ESplitButtonDefaults.mediumContainerHeight;
    return M3ESplitButtonLayout(
      leadingButton: SizedBox(
        height: height,
        child: M3ESplitButtonLeadingButton.tonal(
          onPressed: widget.onShare,
          shapes: M3ESplitButtonDefaults.leadingButtonShapesFor(height),
          contentPadding: M3ESplitButtonDefaults.leadingButtonContentPaddingFor(
            height,
          ),
          textStyle: M3ESplitButtonDefaults.textStyleFor(
            Theme.of(context).textTheme,
            height,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: M3ESplitButtonDefaults.iconSpacingFor(height),
            children: [
              Icon(
                Icons.share,
                size: M3ESplitButtonDefaults.leadingButtonIconSizeFor(height),
              ),
              const Text('Share'),
            ],
          ),
        ),
      ),
      trailingButton: SizedBox(
        height: height,
        child: M3ESplitButtonTrailingButton.tonal(
          value: expanded,
          onChanged: (value) => setState(() => expanded = value),
          shapes: M3ESplitButtonDefaults.trailingButtonShapesFor(height),
          contentPadding:
              M3ESplitButtonDefaults.trailingButtonContentPaddingFor(height),
          semanticLabel: 'Share options',
          child: M3ESplitButtonTrailingIcon(
            checked: expanded,
            size: M3ESplitButtonDefaults.trailingButtonIconSizeFor(height),
          ),
        ),
      ),
    );
  }

  // [END split_button_sizes]
}
