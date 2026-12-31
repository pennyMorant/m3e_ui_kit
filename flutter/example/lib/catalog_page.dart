import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'shared.dart';

/// The Catalog tab: every component the other tabs have no place for, a page
/// for each family, as the KMP sample's. What Material's own library already
/// has (chips, date pickers) is not here.
class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) => SampleTabList(
    spacing: 16,
    children: [
      for (final (title, entries) in catalog)
        SampleSection(
          title: title,
          gap: 10,
          child: M3ESegmentedCardList(
            children: [
              for (final entry in entries)
                M3ESettingRow(
                  title: entry.title,
                  subtitle: entry.subtitle,
                  icon: entry.icon,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => entry.isWholePage
                          ? entry.builder(context)
                          : _DemoPage(entry: entry),
                    ),
                  ),
                ),
            ],
          ),
        ),
    ],
  );
}

/// One of the catalog's pages.
class CatalogEntry {
  const CatalogEntry(
    this.title,
    this.subtitle,
    this.icon,
    this.builder, {
    this.isWholePage = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final WidgetBuilder builder;

  /// Whether it brings its own app bar.
  final bool isWholePage;
}

/// The catalog, by family.
final List<(String, List<CatalogEntry>)> catalog = [
  (
    'Actions',
    [
      CatalogEntry(
        'Buttons',
        'Toggle, group, split and add buttons',
        Icons.smart_button_rounded,
        (_) => const _ButtonsDemo(),
      ),
      CatalogEntry(
        'Floating toolbar',
        'Leaves as the page scrolls',
        Icons.space_bar_rounded,
        (_) =>
            FloatingToolbarDemo(onUndo: () {}, onFormat: () {}, onShare: () {}),
      ),
      CatalogEntry(
        'Toolbar with a button',
        'Folds into its button',
        Icons.edit_rounded,
        (_) => FloatingToolbarFabDemo(onCompose: () {}, onArchive: () {}),
      ),
    ],
  ),
  (
    'Navigation',
    [
      CatalogEntry(
        'Medium app bar',
        'Two lines that fold into one',
        Icons.web_asset_rounded,
        (context) => MediumFlexibleTopAppBarDemo(
          onBack: () => Navigator.of(context).pop(),
        ),
        isWholePage: true,
      ),
      CatalogEntry(
        'Large app bar',
        'Comes back as you scroll down',
        Icons.web_rounded,
        (context) => LargeFlexibleTopAppBarDemo(
          onBack: () => Navigator.of(context).pop(),
        ),
        isWholePage: true,
      ),
      CatalogEntry(
        'App bar actions',
        'What does not fit goes into a menu',
        Icons.more_horiz_rounded,
        (context) => AppBarRowDemo(
          onBack: () => Navigator.of(context).pop(),
          onEdit: () {},
          onShare: () {},
          onDelete: () {},
        ),
        isWholePage: true,
      ),
      CatalogEntry(
        'Navigation rail',
        'Opens to show its labels beside',
        Icons.view_sidebar_rounded,
        (_) => const WideNavigationRailDemo(),
      ),
      CatalogEntry(
        'Modal navigation rail',
        'Opens over the page',
        Icons.menu_open_rounded,
        (_) => const ModalWideNavigationRailDemo(),
      ),
      CatalogEntry(
        'Navigation for any window',
        'A bar on a phone, a rail on a tablet',
        Icons.devices_rounded,
        (_) => const NavigationSuiteDemo(destinations: sampleDestinations),
      ),
    ],
  ),
  (
    'Content',
    [
      CatalogEntry(
        'Progress',
        'Wavy, ring and loading',
        Icons.waves_rounded,
        (_) => const _ProgressDemo(),
      ),
      CatalogEntry(
        'Carousels',
        'Multi-browse, hero and uncontained',
        Icons.view_carousel_rounded,
        (_) => const _CarouselsDemo(),
      ),
      CatalogEntry(
        'Cards and forms',
        'Form card, pressable card, choices',
        Icons.credit_card_rounded,
        (_) => const _CardsDemo(),
      ),
      CatalogEntry(
        'Shapes and badges',
        'The kit\u2019s and Material\u2019s',
        Icons.interests_rounded,
        (_) => const _ShapesDemo(),
      ),
      CatalogEntry(
        'Resizable panes',
        'A handle between two',
        Icons.vertical_split_rounded,
        (_) => const DragHandleDemo(),
      ),
    ],
  ),
];

class _DemoPage extends StatelessWidget {
  const _DemoPage({required this.entry});

  final CatalogEntry entry;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: M3ESecondaryAppBar(
      title: entry.title,
      onBack: () => Navigator.of(context).pop(),
    ),
    body: SafeArea(top: false, child: entry.builder(context)),
  );
}

/// A page of demos under each other.
class _Demos extends StatelessWidget {
  const _Demos({required this.children});

  final List<(String, Widget)> children;

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    itemCount: children.length,
    separatorBuilder: (_, _) => const SizedBox(height: 24),
    itemBuilder: (context, index) => SampleSection(
      title: children[index].$1,
      gap: 12,
      child: children[index].$2,
    ),
  );
}

class _ButtonsDemo extends StatefulWidget {
  const _ButtonsDemo();

  @override
  State<_ButtonsDemo> createState() => _ButtonsDemoState();
}

class _ButtonsDemoState extends State<_ButtonsDemo> {
  final Set<int> _on = {0};

  Widget _toggle(int index, String label) {
    final value = _on.contains(index);
    void change(bool on) =>
        setState(() => on ? _on.add(index) : _on.remove(index));
    final child = Text(label);
    return switch (index) {
      0 => M3EToggleButton(value: value, onChanged: change, child: child),
      1 => M3EFilledTonalToggleButton(
        value: value,
        onChanged: change,
        child: child,
      ),
      2 => M3EElevatedToggleButton(
        value: value,
        onChanged: change,
        child: child,
      ),
      _ => M3EOutlinedToggleButton(
        value: value,
        onChanged: change,
        child: child,
      ),
    };
  }

  @override
  Widget build(BuildContext context) => _Demos(
    children: [
      (
        'Toggle buttons',
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (index, label) in const [
              'Filled',
              'Tonal',
              'Elevated',
              'Outlined',
            ].indexed)
              _toggle(index, label),
          ],
        ),
      ),
      (
        'Button group',
        M3EButtonGroup(
          items: [
            for (final (label, icon) in const [
              ('Copy', Icons.copy_rounded),
              ('Paste', Icons.content_paste_rounded),
              ('Share', Icons.share_rounded),
              ('Delete', Icons.delete_rounded),
            ])
              M3EButtonGroupItem.clickable(
                onPressed: () {},
                label: label,
                icon: Icon(icon),
              ),
          ],
        ),
      ),
      ('Connected button group', const ConnectedButtonGroupDemo()),
      (
        'Split button',
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SplitButtonDemo(
            onSend: () {},
            onSchedule: () {},
            onSaveDraft: () {},
          ),
        ),
      ),
      (
        'Split button, medium',
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SplitButtonSizesDemo(onShare: () {}),
        ),
      ),
      (
        'Add button',
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: M3EAddFab(onPressed: () {}, tooltip: 'Add entry'),
        ),
      ),
    ],
  );
}

class _ProgressDemo extends StatefulWidget {
  const _ProgressDemo();

  @override
  State<_ProgressDemo> createState() => _ProgressDemoState();
}

class _ProgressDemoState extends State<_ProgressDemo> {
  double _value = 0.4;

  @override
  Widget build(BuildContext context) => _Demos(
    children: [
      (
        'Wavy, of a known length',
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(end: _value),
              duration: m3eReducedMotionOf(context)
                  ? Duration.zero
                  : M3EWavyProgressIndicatorDefaults.progressAnimationDuration,
              builder: (context, value, _) => Row(
                spacing: 24,
                children: [
                  Expanded(
                    child: M3ELinearWavyProgressIndicator(
                      value: value,
                      semanticLabel: 'Downloading',
                    ),
                  ),
                  M3ECircularWavyProgressIndicator(
                    value: value,
                    semanticLabel: 'Syncing',
                  ),
                ],
              ),
            ),
            FilledButton.tonal(
              onPressed: () =>
                  setState(() => _value = _value >= 1 ? 0 : _value + 0.2),
              child: const Text('Go on'),
            ),
          ],
        ),
      ),
      (
        'Wavy, of an unknown length',
        const Row(
          spacing: 24,
          children: [
            Expanded(
              child: M3ELinearWavyProgressIndicator.indeterminate(
                semanticLabel: 'Downloading',
              ),
            ),
            M3ECircularWavyProgressIndicator.indeterminate(
              semanticLabel: 'Syncing',
            ),
          ],
        ),
      ),
      (
        'Ring and bar',
        Row(
          spacing: 24,
          children: [
            M3EAnimatedRingProgress(
              value: _value.clamp(0, 1),
              child: Text(
                '${(_value * 100).round()}%',
                style: context.m3eTypography.featuredMetric,
              ),
            ),
            Expanded(child: M3EGappedLinearProgress(value: _value.clamp(0, 1))),
          ],
        ),
      ),
      ('Placeholder', const M3EPulseBox(height: 72)),
    ],
  );
}

class _CarouselsDemo extends StatelessWidget {
  const _CarouselsDemo();

  static const _albums = [
    'Coast',
    'Forest',
    'Desert',
    'Glacier',
    'Canyon',
    'Meadow',
    'Harbour',
    'Dunes',
  ];

  Widget _item(BuildContext context, int index, M3ECarouselItemInfo info) {
    final cs = Theme.of(context).colorScheme;
    final (color, onColor) = [
      (cs.primaryContainer, cs.onPrimaryContainer),
      (cs.tertiaryContainer, cs.onTertiaryContainer),
      (cs.secondaryContainer, cs.onSecondaryContainer),
      (cs.surfaceContainerHighest, cs.onSurface),
    ][index % 4];
    return ColoredBox(
      color: color,
      child: ListenableBuilder(
        listenable: info,
        builder: (context, caption) => Transform.translate(
          offset: Offset(info.inset, 0),
          child: Opacity(
            opacity: info.shownFraction,
            alwaysIncludeSemantics: true,
            child: caption,
          ),
        ),
        child: Align(
          alignment: AlignmentDirectional.bottomStart,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _albums[index],
              style: context.m3eTypography.cardTitle.copyWith(color: onColor),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _Demos(
    children: [
      (
        'Multi-browse',
        SizedBox(
          height: 180,
          child: M3ECarousel.multiBrowse(
            preferredItemWidth: 186,
            itemSpacing: 8,
            itemCount: _albums.length,
            itemBuilder: _item,
          ),
        ),
      ),
      (
        'Hero',
        SizedBox(
          height: 220,
          child: M3ECarousel.centeredHero(
            itemSpacing: 8,
            itemCount: _albums.length,
            itemBuilder: _item,
          ),
        ),
      ),
      (
        'Uncontained',
        SizedBox(
          height: 180,
          child: M3ECarousel.uncontained(
            itemWidth: 186,
            itemSpacing: 8,
            itemCount: _albums.length,
            itemBuilder: _item,
          ),
        ),
      ),
    ],
  );
}

class _CardsDemo extends StatefulWidget {
  const _CardsDemo();

  @override
  State<_CardsDemo> createState() => _CardsDemoState();
}

class _CardsDemoState extends State<_CardsDemo> {
  String _amount = '';
  String _note = '';
  String _pin = '1234';
  bool _pinShown = false;
  String _currency = 'USD';
  String _period = 'Month';
  int _taps = 0;

  @override
  Widget build(BuildContext context) => _Demos(
    children: [
      (
        'Form card',
        M3EFormCard(
          title: 'New expense',
          child: Column(
            children: [
              M3EAmountField(
                value: _amount,
                onChanged: (text) => setState(() => _amount = text),
                labelText: 'Amount',
                currencySymbol: '\u20ac',
              ),
              const SizedBox(height: 12),
              M3EInputField(
                value: _note,
                onChanged: (text) => setState(() => _note = text),
                labelText: 'Note',
                hintText: 'What was it for?',
              ),
              const SizedBox(height: 12),
              M3EInputField(
                value: _pin,
                onChanged: (text) => setState(() => _pin = text),
                labelText: 'PIN',
                obscureText: !_pinShown,
                keyboardType: TextInputType.number,
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _pinShown = !_pinShown),
                  tooltip: _pinShown ? 'Hide PIN' : 'Show PIN',
                  icon: Icon(
                    _pinShown
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      (
        'Expandable choice',
        M3EExpandablePillTile<String>(
          icon: Icons.payments_rounded,
          title: 'Currency',
          items: const ['USD', 'EUR', 'JPY'],
          selectedValue: _currency,
          valueBuilder: (item) => item,
          labelBuilder: (context, item) => item,
          selectedBadgeLabel: _currency,
          onChanged: (item) => setState(() => _currency = item),
        ),
      ),
      (
        'Pills by themselves',
        Row(
          spacing: 8,
          children: [
            for (final period in const ['Week', 'Month', 'Year'])
              M3ESelectablePillChip(
                item: period,
                selected: _period == period,
                onSelected: () => setState(() => _period = period),
                label: period,
              ),
          ],
        ),
      ),
      (
        'Pressable card',
        M3EPressableCard(
          onPressed: () => setState(() => _taps++),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Budget', style: context.m3eTypography.cardTitle),
                Text(
                  'Pressed $_taps times',
                  style: context.m3eTypography.supporting,
                ),
              ],
            ),
          ),
        ),
      ),
      (
        'Inline error',
        M3EInlineErrorCard(
          message: 'Couldn\u2019t load this week\u2019s chart.',
          onRetry: () {},
        ),
      ),
    ],
  );
}

class _ShapesDemo extends StatelessWidget {
  const _ShapesDemo();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return _Demos(
      children: [
        (
          'Expressive badges',
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              for (final shape in [
                M3EExpressiveShapes.scallopedCookie,
                M3EExpressiveShapes.clover,
                M3EExpressiveShapes.softHexagon,
                M3EExpressiveShapes.scallopedStamp,
                M3EExpressiveShapes.beveledOctagon,
                M3EExpressiveShapes.flatBaseArch,
              ])
                M3EExpressiveBadge(
                  size: 64,
                  color: cs.primaryContainer,
                  shape: shape,
                  child: Icon(Icons.eco_rounded, color: cs.onPrimaryContainer),
                ),
            ],
          ),
        ),
        (
          'Icon badges',
          const Row(
            spacing: 16,
            children: [
              M3EIconBadge(Icons.restaurant_rounded),
              M3EScallopedBadge(child: Icon(Icons.star_rounded)),
            ],
          ),
        ),
        (
          'Ticket and divider',
          Material(
            shape: const M3ETicketNotchBorder(),
            color: cs.tertiaryContainer,
            child: SizedBox(
              height: 72,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text(
                    'Ticket',
                    style: TextStyle(color: cs.onTertiaryContainer),
                  ),
                  M3EDashedVerticalLine(color: cs.onTertiaryContainer),
                  Text(
                    'Gate 7',
                    style: TextStyle(color: cs.onTertiaryContainer),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// What follows is the guide's, one widget for each example of it.

final List<(IconData, IconData, String)> destinations = [
  for (final destination in sampleDestinations)
    (destination.icon, destination.selectedIcon, destination.label),
];

class ConnectedButtonGroupDemo extends StatefulWidget {
  const ConnectedButtonGroupDemo({super.key});

  @override
  State<ConnectedButtonGroupDemo> createState() =>
      _ConnectedButtonGroupDemoState();
}

class _ConnectedButtonGroupDemoState extends State<ConnectedButtonGroupDemo> {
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
}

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
}

class SplitButtonSizesDemo extends StatefulWidget {
  const SplitButtonSizesDemo({super.key, required this.onShare});

  final VoidCallback onShare;

  @override
  State<SplitButtonSizesDemo> createState() => _SplitButtonSizesDemoState();
}

class _SplitButtonSizesDemoState extends State<SplitButtonSizesDemo> {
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
}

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
}

class _Pane extends StatelessWidget {
  const _Pane(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(8),
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(borderRadius: M3ERadius.cardBorder),
      ),
      child: SizedBox.expand(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.m3eTypography.cardTitle,
          ),
        ),
      ),
    ),
  );
}

class DragHandleDemo extends StatefulWidget {
  const DragHandleDemo({super.key});

  @override
  State<DragHandleDemo> createState() => _DragHandleDemoState();
}

class _DragHandleDemoState extends State<DragHandleDemo> {
  /// The list pane's share of the width.
  double split = 0.5;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return Row(
          children: [
            SizedBox(width: width * split, child: const _Pane('Inbox')),
            M3EVerticalDragHandle(
              semanticLabel: 'Resize panes',
              onDragUpdate: (details) => setState(() {
                split = (split + details.delta.dx / width).clamp(0.2, 0.8);
              }),
              // Screen reader users move the split by steps instead.
              onPressed: () =>
                  setState(() => split = split < 0.65 ? split + 0.15 : 0.35),
            ),
            const Expanded(child: _Pane('Message')),
          ],
        );
      },
    );
  }
}

class MediumFlexibleTopAppBarDemo extends StatelessWidget {
  const MediumFlexibleTopAppBarDemo({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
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
  }
}

class LargeFlexibleTopAppBarDemo extends StatelessWidget {
  const LargeFlexibleTopAppBarDemo({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final colors = [
      cs.primaryContainer,
      cs.tertiaryContainer,
      cs.surfaceContainerHighest,
    ];
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Collapses as the list scrolls up, and comes back as soon as it
          // scrolls down.
          M3ELargeFlexibleTopAppBar(
            title: const Text('Photos'),
            subtitle: const Text('Shared with you'),
            navigationIcon: IconButton(
              onPressed: onBack,
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back),
            ),
            titleHorizontalAlignment: CrossAxisAlignment.center,
            scrollBehavior: M3ETopAppBarScrollBehavior.enterAlways,
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              16 + MediaQuery.paddingOf(context).bottom,
            ),
            sliver: SliverList.separated(
              itemCount: 9,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) => DecoratedBox(
                decoration: ShapeDecoration(
                  color: colors[index % 3],
                  shape: RoundedRectangleBorder(
                    borderRadius: M3ERadius.tileBorder,
                  ),
                ),
                child: const SizedBox(height: 180),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AppBarRowDemo extends StatefulWidget {
  const AppBarRowDemo({
    super.key,
    required this.onBack,
    required this.onEdit,
    required this.onShare,
    required this.onDelete,
  });

  final VoidCallback onBack;
  final VoidCallback onEdit;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  @override
  State<AppBarRowDemo> createState() => _AppBarRowDemoState();
}

class _AppBarRowDemoState extends State<AppBarRowDemo> {
  bool starred = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: M3ETopAppBar(
        title: const Text('Note'),
        navigationIcon: IconButton(
          onPressed: widget.onBack,
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
        ),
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
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Two actions show; the rest are in the menu at the end, by name.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}

class WideNavigationRailDemo extends StatefulWidget {
  const WideNavigationRailDemo({super.key});

  @override
  State<WideNavigationRailDemo> createState() => _WideNavigationRailDemoState();
}

class _WideNavigationRailDemoState extends State<WideNavigationRailDemo> {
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
}

class ModalWideNavigationRailDemo extends StatefulWidget {
  const ModalWideNavigationRailDemo({super.key});

  @override
  State<ModalWideNavigationRailDemo> createState() =>
      _ModalWideNavigationRailDemoState();
}

class _ModalWideNavigationRailDemoState
    extends State<ModalWideNavigationRailDemo> {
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
}

class NavigationSuiteDemo extends StatefulWidget {
  const NavigationSuiteDemo({super.key, required this.destinations});

  final List<M3ENavDestination> destinations;

  @override
  State<NavigationSuiteDemo> createState() => _NavigationSuiteDemoState();
}

class _NavigationSuiteDemoState extends State<NavigationSuiteDemo> {
  List<M3ENavDestination> get destinations => widget.destinations;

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
}
