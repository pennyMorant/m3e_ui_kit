import 'dart:async';

import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'shared.dart';

/// The Kit tab, as the KMP sample's `ComponentsShowcaseTab`: the search
/// bar, a pill segmented control over three sub-tabs (forms, states,
/// skeleton), the standard navigation bar and the app loading screen.
class KitPage extends StatefulWidget {
  const KitPage({
    super.key,
    required this.onShowConfirm,
    required this.onShowDestructive,
    required this.onShowSheet,
    required this.onShowOptions,
    required this.onShowSnack,
  });

  final VoidCallback onShowConfirm;
  final VoidCallback onShowDestructive;
  final VoidCallback onShowSheet;
  final VoidCallback onShowOptions;
  final ValueChanged<String> onShowSnack;

  @override
  State<KitPage> createState() => _KitPageState();
}

class _KitPageState extends State<KitPage> {
  int _segment = 0;
  String _query = '';
  String _selectedChip = 'Q1';
  double _slider = 2500;
  bool _isSaving = false;
  int _standardIndex = 0;
  int _account = 0;
  String _period = 'Monthly';
  double _balance = 0;
  final _swipe = GlobalKey<M3ESwipeToDismissBoxState>();
  final _tooltip = GlobalKey<M3ERichTooltipState>();
  final MenuController _menu = MenuController();
  String _menuSort = 'Date';
  bool _menuTotals = true;

  /// Ends the loading demo: the button takes no presses while loading.
  Timer? _savingTimer;

  @override
  void dispose() {
    _savingTimer?.cancel();
    super.dispose();
  }

  String _place = '';
  bool _searching = false;
  static const _places = [
    'Amsterdam',
    'Berlin',
    'Bern',
    'Lisbon',
    'Paris',
    'Rome',
    'Vienna',
  ];

  void _startSaving() {
    setState(() => _isSaving = true);
    _savingTimer?.cancel();
    _savingTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _isSaving = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return M3EPullToRefreshBox.loadingIndicator(
      // Nothing to load here: a wait to show the indicator.
      onRefresh: () => Future.delayed(const Duration(milliseconds: 1500)),
      child: SampleTabList(
        spacing: 16,
        children: [
          M3ESearchBar(
            query: _query,
            onChanged: (value) => setState(() => _query = value),
            hintText: 'Search components...',
          ),
          M3EPillSegmentedControl<int>(
            value: _segment,
            items: const [
              M3EPillSegmentItem(value: 0, label: 'Forms'),
              M3EPillSegmentItem(value: 1, label: 'States'),
              M3EPillSegmentItem(value: 2, label: 'Skeleton'),
            ],
            onChanged: (value) => setState(() => _segment = value),
          ),
          _subTabSwitcher(context),
          M3ESearchView(
            query: _place,
            onChanged: (value) => setState(() => _place = value),
            expanded: _searching,
            onExpandedChanged: (open) => setState(() => _searching = open),
            hintText: 'Search places',
            child: ListView(
              children: [
                for (final place in _places)
                  if (place.toLowerCase().contains(_place.toLowerCase()))
                    ListTile(
                      title: Text(place),
                      onTap: () => setState(() {
                        _place = place;
                        _searching = false;
                      }),
                    ),
              ],
            ),
          ),
          SizedBox(
            height: 160,
            child: M3ECarousel.multiBrowse(
              preferredItemWidth: 186,
              itemSpacing: 8,
              itemCount: _places.length,
              semanticLabel: 'Places',
              itemBuilder: (context, index, info) => ColoredBox(
                color: index.isEven
                    ? cs.primaryContainer
                    : cs.tertiaryContainer,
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
                      child: Text(_places[index]),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SampleSection(
            title: 'Standard Nav Bar',
            gap: 10,
            // In a card here, not at the screen's bottom edge: take the
            // system insets away so the bar does not pad for them.
            child: Material(
              color: cs.surfaceContainer,
              shape: RoundedRectangleBorder(borderRadius: M3ERadius.cardBorder),
              clipBehavior: Clip.antiAlias,
              child: MediaQuery.removePadding(
                context: context,
                removeLeft: true,
                removeRight: true,
                removeBottom: true,
                child: M3ENavBar(
                  variant: M3ENavBarVariant.standard,
                  currentIndex: _standardIndex,
                  destinations: sampleDestinations,
                  onDestinationSelected: (index) =>
                      setState(() => _standardIndex = index),
                ),
              ),
            ),
          ),
          SampleSection(
            title: 'App Loading Screen',
            gap: 10,
            child: SizedBox(
              height: 260,
              child: Material(
                color: cs.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: M3ERadius.cardBorder,
                ),
                clipBehavior: Clip.antiAlias,
                child: const M3EAppLoadingScreen(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The sub-tab, switched as the KMP sample's `AnimatedContent`: the new
  /// one fades in and rises 1.8% of its height (190ms, EaseOutCubic) as the
  /// old one fades out (190ms, EaseInCubic); at once under reduced motion.
  Widget _subTabSwitcher(BuildContext context) {
    final reducedMotion = m3eReducedMotionOf(context);
    final currentKey = ValueKey<int>(_segment);
    return AnimatedSwitcher(
      duration: reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 190),
      switchInCurve: M3EEasing.easeOutCubic,
      // The outgoing child's animation runs back from 1 to 0, so its curve
      // applies mirrored: flipped, it gives fadeOut(EaseInCubic).
      switchOutCurve: M3EEasing.easeInCubic.flipped,
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: AlignmentDirectional.topStart,
        children: [...previousChildren, ?currentChild],
      ),
      transitionBuilder: (child, animation) {
        final fade = FadeTransition(opacity: animation, child: child);
        if (child.key != currentKey) return fade;
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.018),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(key: currentKey, child: _subTab(context)),
    );
  }

  Widget _subTab(BuildContext context) {
    switch (_segment) {
      case 0:
        return _forms(context);
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            M3EEmptyStateCard(
              title: 'No Records Yet',
              subtitle:
                  'Unified borderless empty state card using surfaceContainer.',
              actionLabel: 'Add First Item',
              onAction: widget.onShowSheet,
            ),
            M3EErrorStateCard(
              title: 'Sync Interrupted',
              message:
                  'Unified error retry card with errorContainer tonal badge.',
              retryLabel: 'Retry',
              onRetry: widget.onShowDestructive,
              retryIcon: Icons.refresh_rounded,
            ),
          ],
        );
      default:
        return const SizedBox(height: 420, child: M3EPageSkeleton());
    }
  }

  Widget _forms(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        M3EStepSliderCard(
          title: 'Extra Deduction Simulator',
          subtitle: 'Triggers selectionClick() per step',
          value: _slider,
          onChanged: (value) => setState(() => _slider = value),
          max: 10000,
          divisions: 20,
          valueFormatter: (value) => '\$${value.round()}',
        ),
        Text(
          'Selectable Pill Group',
          style: typography.cardTitle.copyWith(color: cs.onSurface),
        ),
        M3ESelectablePillGroup<String>(
          items: const ['Q1', 'Q2', 'Q3', 'Q4', 'Annual'],
          selectedValue: _selectedChip,
          valueBuilder: (item) => item,
          labelBuilder: (context, item) => item,
          onSelected: (item) => setState(() => _selectedChip = item),
        ),
        M3EConfirmButton(
          label: 'Show Loading State',
          state: _isSaving
              ? M3EConfirmButtonState.loading
              : M3EConfirmButtonState.idle,
          onPressed: _startSaving,
        ),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: FilledButton.tonal(
                onPressed: widget.onShowSheet,
                child: Text('Bottom Sheet', style: typography.actionLabel),
              ),
            ),
            Expanded(
              child: FilledButton.tonal(
                onPressed: widget.onShowConfirm,
                child: Text('Dialog', style: typography.actionLabel),
              ),
            ),
          ],
        ),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: FilledButton.tonal(
                onPressed: widget.onShowOptions,
                child: Text('Option Sheet', style: typography.actionLabel),
              ),
            ),
            Expanded(child: _menuButton(context)),
          ],
        ),
        FilledButton.tonal(
          onPressed: () =>
              widget.onShowSnack('Floating SnackBar clears NavBar!'),
          child: Text(
            'Preview Floating SnackBar',
            style: typography.actionLabel,
          ),
        ),
        Text(
          'List Items',
          style: typography.cardTitle.copyWith(color: cs.onSurface),
        ),
        _listItems(),
        Text('Tabs', style: typography.cardTitle.copyWith(color: cs.onSurface)),
        const DefaultTabController(
          length: 3,
          child: M3ETabRow(
            tabs: [
              M3ETab(text: Text('Expenses')),
              M3ETab(text: Text('Income')),
              M3ETab(text: Text('Transfers')),
            ],
          ),
        ),
        Text(
          'Radio Buttons',
          style: typography.cardTitle.copyWith(color: cs.onSurface),
        ),
        _radioButtons(),
        Text(
          'Swipe to Dismiss',
          style: typography.cardTitle.copyWith(color: cs.onSurface),
        ),
        _swipeItem(cs),
        Row(
          children: [
            Expanded(
              child: Text(
                'Centred Slider',
                style: typography.cardTitle.copyWith(color: cs.onSurface),
              ),
            ),
            _balanceTooltip(),
          ],
        ),
        M3ESlider(
          value: _balance,
          min: -1,
          centered: true,
          onChanged: (value) => setState(() => _balance = value),
        ),
        Text(
          'Bottom Sheet That Stays',
          style: typography.cardTitle.copyWith(color: cs.onSurface),
        ),
        _stayingSheet(context),
      ],
    );
  }

  /// Material's Expressive menu, in groups.
  Widget _menuButton(BuildContext context) => M3EDropdownMenu(
    controller: _menu,
    useRootOverlay: true,
    groups: [
      M3EDropdownMenuGroup(
        children: [
          const M3EDropdownMenuLabel(child: Text('Sort by')),
          for (final item in const ['Date', 'Amount', 'Category'])
            M3EDropdownMenuItem.selectable(
              selected: _menuSort == item,
              onPressed: () => setState(() => _menuSort = item),
              selectedLeadingIcon: const Icon(Icons.check_rounded),
              child: Text(item),
            ),
        ],
      ),
      M3EDropdownMenuGroup(
        children: [
          M3EDropdownMenuItem.checkable(
            checked: _menuTotals,
            onCheckedChange: (value) => setState(() => _menuTotals = value),
            checkedLeadingIcon: const Icon(Icons.check_rounded),
            child: const Text('Show totals'),
          ),
        ],
      ),
    ],
    child: FilledButton.tonal(
      onPressed: _menu.open,
      child: Text('Menu', style: context.m3eTypography.actionLabel),
    ),
  );

  /// Material's bottom sheet scaffold, in a box in place of a page.
  Widget _stayingSheet(BuildContext context) => SizedBox(
    height: 320,
    child: MediaQuery.removeViewPadding(
      context: context,
      removeTop: true,
      removeBottom: true,
      child: M3EBottomSheetScaffold(
        peekHeight: 104,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
        sheetBuilder: (context, scrollController) => ListView(
          controller: scrollController,
          padding: EdgeInsets.zero,
          children: [
            for (var i = 1; i <= 12; i++)
              M3EListItem(content: Text('Track $i')),
          ],
        ),
        body: const Center(child: Text('Drag the sheet up')),
      ),
    ),
  );

  /// Swiped to either side, and brought back, as nothing is deleted here.
  Widget _swipeItem(ColorScheme cs) => M3ESwipeToDismissBox(
    key: _swipe,
    onDismiss: (_) => _swipe.currentState?.reset(),
    backgroundBuilder: (context, direction, target) => ColoredBox(
      color: target == M3ESwipeToDismissValue.settled
          ? cs.surfaceContainerHighest
          : cs.tertiaryContainer,
      child: Align(
        alignment: direction == M3ESwipeToDismissValue.startToEnd
            ? AlignmentDirectional.centerStart
            : AlignmentDirectional.centerEnd,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Icon(Icons.archive_rounded),
        ),
      ),
    ),
    child: const M3EListItem(
      leading: Icon(Icons.swipe_rounded),
      content: Text('Swipe me'),
    ),
  );

  Widget _balanceTooltip() => M3ERichTooltip(
    key: _tooltip,
    title: const Text('Centred slider'),
    text: const Text('For a value that goes both ways from a neutral one.'),
    caret: true,
    persistent: true,
    child: IconButton(
      onPressed: () => _tooltip.currentState?.show(),
      icon: const Icon(
        Icons.info_outline_rounded,
        semanticLabel: 'About the slider',
      ),
    ),
  );

  /// Material's radio buttons, at Compose's size.
  Widget _radioButtons() => RadioGroup<String>(
    groupValue: _period,
    onChanged: (value) => setState(() => _period = value ?? _period),
    child: Row(
      children: [
        for (final item in const ['Weekly', 'Monthly', 'Yearly'])
          Expanded(
            child: MergeSemantics(
              child: InkWell(
                onTap: () => setState(() => _period = item),
                child: Row(
                  children: [
                    M3ERadioButton<String>(value: item),
                    Flexible(child: Text(item)),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );

  /// Material's segmented list items, one of which may be selected.
  Widget _listItems() {
    const accounts = ['Checking', 'Savings', 'Cash'];
    // The default fill is `surface`, as this page is.
    final cs = Theme.of(context).colorScheme;
    final defaults = M3EListItemDefaults.colors(cs);
    final colors = defaults.copyWith(
      enabled: defaults.enabled.copyWith(container: cs.surfaceContainer),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: M3EListItemDefaults.segmentedGap,
      children: [
        for (final (index, account) in accounts.indexed)
          M3ESegmentedListItem.selectable(
            shapes: M3EListItemDefaults.segmentedShapes(index, accounts.length),
            selected: _account == index,
            onPressed: () => setState(() => _account = index),
            colors: colors,
            leading: const Icon(Icons.savings_rounded),
            supporting: Text('Account ${index + 1}'),
            content: Text(account),
          ),
      ],
    );
  }
}
