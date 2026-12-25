// Examples for the guide in docs/ of the flexible top app bars and the app
// bar rows and columns, each between its [START name] and [END name], as in
// doc_snippets.dart. doc_snippets_flexible_app_bars_test.dart renders every
// one.

import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

class TopAppBarSubtitleDemo extends StatelessWidget {
  const TopAppBarSubtitleDemo({
    super.key,
    required this.onBack,
    required this.onSearch,
  });

  final VoidCallback onBack;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    // [START top_app_bar_subtitle]
    return Scaffold(
      appBar: M3ETopAppBar(
        title: const Text('Inbox'),
        subtitle: const Text('3 unread'),
        titleHorizontalAlignment: CrossAxisAlignment.center,
        navigationIcon: IconButton(
          onPressed: onBack,
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          IconButton(
            onPressed: onSearch,
            tooltip: 'Search',
            icon: const Icon(Icons.search),
          ),
        ],
        // Turns surfaceContainer when the list scrolls under it.
        notificationPredicate: defaultScrollNotificationPredicate,
      ),
      body: ListView.builder(
        itemCount: 30,
        itemBuilder: (context, index) =>
            ListTile(title: Text('Message ${index + 1}')),
      ),
    );
    // [END top_app_bar_subtitle]
  }
}

class MediumFlexibleTopAppBarDemo extends StatelessWidget {
  const MediumFlexibleTopAppBarDemo({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    // [START medium_flexible_top_app_bar]
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // 136dp with its subtitle, collapsing to 64dp as the list scrolls.
          M3EMediumFlexibleTopAppBar(
            title: const Text('Inbox'),
            subtitle: const Text('3 unread'),
            navigationIcon: IconButton(
              onPressed: onBack,
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back),
            ),
          ),
          SliverList.builder(
            itemCount: 30,
            itemBuilder: (context, index) =>
                ListTile(title: Text('Message ${index + 1}')),
          ),
        ],
      ),
    );
    // [END medium_flexible_top_app_bar]
  }
}

class LargeFlexibleTopAppBarDemo extends StatelessWidget {
  const LargeFlexibleTopAppBarDemo({super.key});

  @override
  Widget build(BuildContext context) {
    // [START large_flexible_top_app_bar]
    return const Scaffold(
      body: CustomScrollView(
        slivers: [
          // Collapses as the list scrolls up, and comes back as soon as it
          // scrolls down.
          M3ELargeFlexibleTopAppBar(
            title: Text('Photos'),
            subtitle: Text('Shared with you'),
            titleHorizontalAlignment: CrossAxisAlignment.center,
            scrollBehavior: M3ETopAppBarScrollBehavior.enterAlways,
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: SizedBox(height: 2000),
          ),
        ],
      ),
    );
    // [END large_flexible_top_app_bar]
  }
}

class AppBarRowDemo extends StatefulWidget {
  const AppBarRowDemo({
    super.key,
    required this.onEdit,
    required this.onShare,
    required this.onDelete,
  });

  final VoidCallback onEdit;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  @override
  State<AppBarRowDemo> createState() => _AppBarRowDemoState();
}

class _AppBarRowDemoState extends State<AppBarRowDemo> {
  // [START app_bar_row]
  bool starred = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: M3ETopAppBar(
        title: const Text('Note'),
        actions: [
          // Two items and the overflow indicator: Share and Delete go
          // into its menu.
          M3EAppBarRow(
            maxItemCount: 3,
            items: [
              M3EAppBarItem.clickable(
                onPressed: widget.onEdit,
                icon: const Icon(Icons.edit),
                label: 'Edit',
              ),
              M3EAppBarItem.toggleable(
                selected: starred,
                onChanged: (value) => setState(() => starred = value),
                icon: Icon(starred ? Icons.star : Icons.star_border),
                label: 'Star',
              ),
              M3EAppBarItem.clickable(
                onPressed: widget.onShare,
                icon: const Icon(Icons.share),
                label: 'Share',
              ),
              M3EAppBarItem.clickable(
                onPressed: widget.onDelete,
                icon: const Icon(Icons.delete),
                label: 'Delete',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // [END app_bar_row]
}

class AppBarColumnDemo extends StatelessWidget {
  const AppBarColumnDemo({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onLayers,
  });

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onLayers;

  @override
  Widget build(BuildContext context) {
    // [START app_bar_column]
    // What does not fit in 120dp goes into the overflow menu.
    return SizedBox(
      height: 120,
      child: M3EAppBarColumn(
        items: [
          M3EAppBarItem.clickable(
            onPressed: onZoomIn,
            icon: const Icon(Icons.zoom_in),
            label: 'Zoom in',
          ),
          M3EAppBarItem.clickable(
            onPressed: onZoomOut,
            icon: const Icon(Icons.zoom_out),
            label: 'Zoom out',
          ),
          M3EAppBarItem.clickable(
            onPressed: onLayers,
            icon: const Icon(Icons.layers),
            label: 'Layers',
          ),
        ],
      ),
    );
    // [END app_bar_column]
  }
}
