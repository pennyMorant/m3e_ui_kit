// Examples for the guide in docs/ of the floating toolbars and the drag
// handle, each between its [START name] and [END name], as in
// doc_snippets.dart. doc_snippets_toolbar_test.dart renders every one.
//
// Examples that keep state show the body of a State class.

import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

class FloatingToolbarDemo extends StatefulWidget {
  const FloatingToolbarDemo({
    super.key,
    required this.onUndo,
    required this.onFormat,
    required this.onShare,
  });

  final VoidCallback onUndo;
  final VoidCallback onFormat;
  final VoidCallback onShare;

  @override
  State<FloatingToolbarDemo> createState() => _FloatingToolbarDemoState();
}

class _FloatingToolbarDemoState extends State<FloatingToolbarDemo> {
  // [START floating_toolbar]
  // Hides the toolbar as the list is pulled up, shows it as it is pulled
  // down.
  final scrollBehavior = M3EFloatingToolbarScrollBehavior.exitAlways(
    exitDirection: M3EFloatingToolbarExitDirection.bottom,
  );

  @override
  void dispose() {
    scrollBehavior.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: scrollBehavior.handleScrollNotification,
          child: ListView.builder(
            itemCount: 50,
            itemBuilder: (context, index) =>
                ListTile(title: Text('Paragraph ${index + 1}')),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.all(
              M3EFloatingToolbarDefaults.screenOffset,
            ),
            child: M3EHorizontalFloatingToolbar(
              expanded: true,
              scrollBehavior: scrollBehavior,
              leadingChildren: [
                IconButton(
                  onPressed: widget.onUndo,
                  icon: const Icon(Icons.undo),
                  tooltip: 'Undo',
                ),
              ],
              children: [
                IconButton(
                  onPressed: widget.onFormat,
                  icon: const Icon(Icons.format_bold),
                  tooltip: 'Bold',
                ),
                IconButton(
                  onPressed: widget.onShare,
                  icon: const Icon(Icons.share),
                  tooltip: 'Share',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // [END floating_toolbar]
}

class FloatingToolbarFabDemo extends StatefulWidget {
  const FloatingToolbarFabDemo({
    super.key,
    required this.onCompose,
    required this.onArchive,
  });

  final VoidCallback onCompose;
  final VoidCallback onArchive;

  @override
  State<FloatingToolbarFabDemo> createState() => _FloatingToolbarFabDemoState();
}

class _FloatingToolbarFabDemoState extends State<FloatingToolbarFabDemo> {
  // [START floating_toolbar_fab]
  bool expanded = true;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      children: [
        // Collapses the toolbar into its button as the list scrolls down,
        // and expands it again as the list scrolls back.
        M3EFloatingToolbarVerticalNestedScroll(
          expanded: expanded,
          onExpand: () => setState(() => expanded = true),
          onCollapse: () => setState(() => expanded = false),
          child: ListView.builder(
            itemCount: 50,
            itemBuilder: (context, index) =>
                ListTile(title: Text('Message ${index + 1}')),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.bottomEnd,
          child: Padding(
            padding: const EdgeInsets.all(
              M3EFloatingToolbarDefaults.screenOffset,
            ),
            child: M3EHorizontalFloatingToolbar.withFab(
              expanded: expanded,
              colors: M3EFloatingToolbarDefaults.vibrantFloatingToolbarColors(
                scheme,
              ),
              floatingActionButton: M3EFloatingToolbarFab.vibrant(
                onPressed: widget.onCompose,
                semanticLabel: 'Compose',
                child: const Icon(Icons.edit),
              ),
              children: [
                IconButton(
                  onPressed: widget.onArchive,
                  icon: const Icon(Icons.archive_outlined),
                  tooltip: 'Archive',
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.label_outline),
                  tooltip: 'Label',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // [END floating_toolbar_fab]
}

class DragHandleDemo extends StatefulWidget {
  const DragHandleDemo({super.key});

  @override
  State<DragHandleDemo> createState() => _DragHandleDemoState();
}

class _DragHandleDemoState extends State<DragHandleDemo> {
  // [START vertical_drag_handle]
  /// The list pane's share of the width.
  double split = 0.5;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return Row(
          children: [
            SizedBox(width: width * split, child: const Text('Inbox')),
            M3EVerticalDragHandle(
              semanticLabel: 'Resize panes',
              onDragUpdate: (details) => setState(() {
                split = (split + details.delta.dx / width).clamp(0.2, 0.8);
              }),
              // Screen reader users move the split by steps instead.
              onPressed: () =>
                  setState(() => split = split < 0.65 ? split + 0.15 : 0.35),
            ),
            const Expanded(child: Text('Message')),
          ],
        );
      },
    );
  }

  // [END vertical_drag_handle]
}
