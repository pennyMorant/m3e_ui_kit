# Components

Every component of the three kits, with an example in each kit that has
it. Set up the theme first ([Theming](theming.md)): the components read
their colours, type and haptics from it.

The Compose and Flutter examples use Material's rounded icons. In Compose
they come from `androidx.compose.material:material-icons-extended`, which
the kit uses inside but does not pass on: declare it yourself to use them.
The SwiftUI examples use SF Symbols. The Flutter examples that keep state
show the body of a `State` class, and the SwiftUI ones the members of a
`View`.

- [Buttons and choices](components/buttons.md): [confirm button](components/buttons.md#confirm-button), [pill segmented control](components/buttons.md#pill-segmented-control), [selectable pills](components/buttons.md#selectable-pills), [expandable choice tile](components/buttons.md#expandable-choice-tile), [step slider card](components/buttons.md#step-slider-card), [slider](components/buttons.md#slider), [range slider](components/buttons.md#range-slider), [add button](components/buttons.md#add-button), [toggle buttons](components/buttons.md#toggle-buttons), [button groups](components/buttons.md#button-groups), [split button](components/buttons.md#split-button), [menu](components/buttons.md#menu), [radio button](components/buttons.md#radio-button)
- [Lists and forms](components/lists-and-forms.md): [segmented card list](components/lists-and-forms.md#segmented-card-list), [list items](components/lists-and-forms.md#list-items), [swipe to dismiss](components/lists-and-forms.md#swipe-to-dismiss), [text fields](components/lists-and-forms.md#text-fields), [search bar](components/lists-and-forms.md#search-bar), [search that opens](components/lists-and-forms.md#search-that-opens)
- [Navigation](components/navigation.md): [bottom navigation](components/navigation.md#bottom-navigation), [navigation for any window](components/navigation.md#navigation-for-any-window), [wide navigation rail](components/navigation.md#wide-navigation-rail), [drag handle](components/navigation.md#drag-handle), [tabs](components/navigation.md#tabs), [tab stack](components/navigation.md#tab-stack), [FAB menu](components/navigation.md#fab-menu), [floating toolbar](components/navigation.md#floating-toolbar), [app bars](components/navigation.md#app-bars), [Material's app bars](components/navigation.md#materials-app-bars)
- [Dialogs, sheets and messages](components/dialogs-and-messages.md): [confirm dialog](components/dialogs-and-messages.md#confirm-dialog), [bottom sheet](components/dialogs-and-messages.md#bottom-sheet), [bottom sheet that stays](components/dialogs-and-messages.md#bottom-sheet-that-stays), [option sheet](components/dialogs-and-messages.md#option-sheet), [floating snack bar](components/dialogs-and-messages.md#floating-snack-bar), [snack bar host](components/dialogs-and-messages.md#snack-bar-host), [rich tooltip](components/dialogs-and-messages.md#rich-tooltip)
- [Empty, error and loading states](components/states.md): [empty state](components/states.md#empty-state), [error state](components/states.md#error-state), [loading](components/states.md#loading), [pull to refresh](components/states.md#pull-to-refresh), [staggered entrance](components/states.md#staggered-entrance)
- [Figures and charts](components/figures.md): [currency text](components/figures.md#currency-text), [progress](components/figures.md#progress), [wavy progress](components/figures.md#wavy-progress), [stat card](components/figures.md#stat-card), [bar chart](components/figures.md#bar-chart), [pressable card](components/figures.md#pressable-card), [carousel](components/figures.md#carousel)
- [Badges and shapes](components/badges-and-shapes.md)

## Kits compared

The Flutter and KMP kits look and behave the same where both have a
component, under the same name. Where the two frameworks differ in idiom,
each kit follows its own: Compose's `onClick` is Flutter's `onPressed` or
`onTap`, a dialog is a composable in Compose and a `show…` function in
Flutter, and Compose's text fields are components where Flutter's are a
decoration for `TextField`.
Where Compose has a Material component that Flutter lacks, the Flutter kit
has a port of it, from Compose's source, and the KMP kit uses Compose's
own: the toggle buttons, button groups and split button, the floating
toolbar, Material's top app bars and their action rows, the wide
navigation rail and short navigation bar, the drag handle, the wavy
progress indicators, and `M3EFabMenu` and `M3EToggleFab` under the FAB
menu. The ports take Compose's names with the kit's `M3E`
prefix, and the guide's KMP examples use Compose's components themselves.

The SwiftUI kit (iOS 26 and later) has the same components under the same
names, with the same parts, states and moments, drawn in iOS's own style:
system controls, Liquid Glass and SF Symbols. Where iOS has its own answer,
the component is that: the bottom navigation is the system tab bar, the
confirm dialog an alert. Its parameters follow SwiftUI's idiom: a `Binding`
for what a component changes, an `action` for what it does, and a modifier,
as SwiftUI's alerts, sheets and navigation bars are, for the confirm
dialog, the bottom sheet, the snack bar and the app bars. It has none of
the Material ports, nor Material's shapes.

In the Compose and Flutter kits every tappable component is reached with
Tab and activated with Enter, and shows Compose's ripple state layer in
its content colour while a mouse hovers it (8%) or it has keyboard focus
(10%), as Material's own components do. The pressable card, whose press is
a scale and not a ripple, shows them too.

Each kit disables a component in its own idiom:

- Compose: pass `enabled = false`.
- Flutter: pass a null callback, as Flutter's buttons and switches do, or
  `enabled: false` where Flutter's own widget has that parameter (the text
  fields, the search bar, the setting row).
- SwiftUI: apply `disabled(_:)`.

A disabled component takes no input, plays no haptic and shows no hover
layer, and assistive tech reports it as disabled.

At large text sizes the Compose and Flutter kits grow alike: their buttons
keep Compose's padding (24 by 8dp, 12 by 8dp for a text button), and a
text field grows with its text, 16dp above and below it, once its line is
taller than 24dp. Flutter's own Material buttons narrow their side padding
and drop the top and bottom padding as the text grows, and `M3ETheme`
leaves them so, as a theme can't tell a button with an icon, padded 16dp
at its start, from one without. For a button of your own that grows as
Compose's, pass `padding: EdgeInsets.symmetric(horizontal: 24, vertical:
8)` in its style.

| Component | Compose (KMP) | Flutter | SwiftUI | NSH |
|---|---|---|---|---|
| Buttons | Compose's `Button`, `FilledTonalButton`, `ElevatedButton`, `OutlinedButton`, `TextButton` | Flutter's `FilledButton`, `FilledButton.tonal`, `ElevatedButton`, `OutlinedButton`, `TextButton` | — (iOS's `Button`) | `M3EButton` |
| Icon button | Compose's `IconButton`, `IconToggleButton` | Flutter's `IconButton` | — (iOS's `Button`) | `M3EIconButton` |
| Confirm button | `M3EConfirmButton` | `M3EConfirmButton` | `M3EConfirmButton` | `M3EConfirmButton` |
| Pill segmented control | `M3EPillSegmentedControl` | `M3EPillSegmentedControl` | `M3EPillSegmentedControl` | `M3EPillSegmentedControl` |
| Selectable pills | `M3ESelectablePillGroup`, `M3ESelectablePillChip` | `M3ESelectablePillGroup`, `M3ESelectablePillChip` | `M3ESelectablePillGroup`, `M3ESelectablePillChip` | `M3ESelectablePillGroup`, `M3ESelectablePillChip` |
| Expandable choice tile | `M3EExpandablePillTile` | `M3EExpandablePillTile` | `M3EExpandablePillTile` | `M3EExpandablePillTile` |
| Step slider card | `M3EStepSliderCard` | `M3EStepSliderCard` | `M3EStepSliderCard` | `M3EStepSliderCard` |
| Range slider | Compose's `RangeSlider` | Flutter's `RangeSlider` | `M3ERangeSlider` | `M3ERangeSlider` |
| Slider, centred or vertical | Compose's `CenteredTrack`, `VerticalSlider` | `M3ESlider` | — (iOS's `Slider`) | `M3ESlider` |
| Chips | Compose's `AssistChip`, `FilterChip`, `InputChip`, `SuggestionChip` | Flutter's `ActionChip`, `FilterChip`, `InputChip`, `ChoiceChip` | — | `M3EChip` |
| Cards | Compose's `Card`, `ElevatedCard`, `OutlinedCard` | Flutter's `Card`, `Card.outlined`, `Card.filled` | — | `M3ECard` |
| Carousel | Compose's `HorizontalMultiBrowseCarousel`, `HorizontalCenteredHeroCarousel`, `HorizontalUncontainedCarousel` | `M3ECarousel` | `M3ECarousel` | `M3ECarousel` |
| Date and time pickers | Compose's `DatePickerDialog`, `DateRangePicker`, `TimePickerDialog` | Flutter's `showDatePicker`, `showDateRangePicker`, `showTimePicker` | — (iOS's `DatePicker`) | `M3EDatePicker`, `M3EDatePickerDialog`, `M3EDateRangePickerDialog`, `M3ETimePickerDialog` |
| Floating action button | Compose's `FloatingActionButton`, its sizes and extended forms | Flutter's `FloatingActionButton` | — | `M3EFab` |
| Add button | `M3EAddFab` | `M3EAddFab` | `M3EAddFab` | `M3EAddFab` |
| Toggle buttons | Compose's `ToggleButton` (+ `ElevatedToggleButton`, `FilledTonalToggleButton`, `OutlinedToggleButton`) | `M3EToggleButton` (+ `M3EElevatedToggleButton`, `M3EFilledTonalToggleButton`, `M3EOutlinedToggleButton`) | — | `M3EToggleButton` |
| Button groups | Compose's `ButtonGroup` | `M3EButtonGroup` | — | `M3EButtonGroup` |
| Split button | Compose's `SplitButtonLayout` | `M3ESplitButtonLayout` | — | `M3ESplitButton` |
| Menu | Compose's `DropdownMenuPopup`, `DropdownMenuGroup` | `M3EDropdownMenu`, `M3EDropdownMenuGroup` | — (iOS's `Menu`) | `M3EDropdownMenu` |
| Checkbox | Compose's `Checkbox` | Flutter's `Checkbox` | — (iOS's `Toggle`) | `M3ECheckbox` |
| Switch, alone | Compose's `Switch` | Flutter's `Switch` | — (iOS's `Toggle`) | `M3ESwitch` |
| Radio button | Compose's `RadioButton` | `M3ERadioButton` | — (a `Picker`) | `M3ERadioGroup` |
| List items | Compose's `ListItem`, `SegmentedListItem` | `M3EListItem`, `M3ESegmentedListItem` | — (iOS's `List`) | `M3EListItem`, `M3ESegmentedList` |
| Swipe to dismiss | Compose's `SwipeToDismissBox` | `M3ESwipeToDismissBox` | — (iOS's `swipeActions`) | `M3ESwipeToDismissBox` |
| Segmented card list | `M3ESegmentedCardList` | `M3ESegmentedCardList` | `M3ESegmentedCardList` | `M3ESegmentedCardList` |
| Setting and switch rows | `M3ESettingRow`, `M3EToggleRow` | `M3ESettingRow`, `M3EToggleRow` | `M3ESettingRow`, `M3EToggleRow` | `M3ESettingRow`, `M3EToggleRow` |
| Text fields | `M3EInputField`, `M3EAmountField` | `M3EInputField`, `M3EAmountField` (or `M3EInputDecoration` on a `TextField`) | `M3EInputField`, `M3EAmountField` | `M3EInputField`, `M3EAmountField` |
| Form card | `M3EFormCard` | `M3EFormCard` | `M3EFormCard` | `M3EFormCard` |
| Search bar | `M3ESearchBar` | `M3ESearchBar` | `M3ESearchBar` | `M3ESearchBar` |
| Search that opens | `M3ESearchView` | `M3ESearchView` | — (iOS's `searchable`) | `M3ESearchView` |
| Bottom navigation | `M3ENavBar` | `M3ENavBar` | `M3ENavBar` (the system tab bar) | `M3ENavBar` |
| The kit's floating bar | `M3EShellNavBar` (+ `M3EShellNavBarStyle`) | `M3EShellNavBar` (+ `M3EShellNavBarStyle`) | `M3EShellNavBar` (the system tab bar) | `M3EShellNavBar` |
| Material's short bar | Compose's `ShortNavigationBar` | `M3EShortNavigationBar` (a port) | — | `M3EShortNavigationBar` |
| Navigation for any window | `M3ENavigationSuiteScaffold` | `M3ENavigationSuiteScaffold` | `M3ENavigationSuiteScaffold` (a tab bar that becomes a sidebar on iPad) | `M3ENavigationSuiteScaffold` |
| Wide navigation rail | Compose's `WideNavigationRail`, `ModalWideNavigationRail` | `M3EWideNavigationRail`, `M3EModalWideNavigationRail` | — | `M3EWideNavigationRail`, `M3EModalWideNavigationRail` |
| Floating toolbar | Compose's `HorizontalFloatingToolbar`, `VerticalFloatingToolbar` | `M3EHorizontalFloatingToolbar`, `M3EVerticalFloatingToolbar` | — | `M3EFloatingToolbar` |
| Drag handle | Compose's `VerticalDragHandle` | `M3EVerticalDragHandle` | — | `M3EVerticalDragHandle` |
| Tabs | Compose's `PrimaryTabRow`, `SecondaryTabRow` and scrollable forms | `M3ETabRow` | — (a segmented `Picker`) | `M3ETabRow` |
| Tab stack | `M3ESpringSlideTabStack` | `M3ESpringSlideTabStack` | `M3ESpringSlideTabStack` | `M3ESpringSlideTabStack` |
| FAB menu | `M3EExpandableFab` | `M3EExpandableFab` (on `M3EFabMenu`, `M3EToggleFab`) | `M3EExpandableFab` (its actions in a menu) | `M3EExpandableFab` |
| App bars | `M3EShellAppBar`, `M3ESecondaryAppBar` | `M3EShellAppBar`, `M3ESecondaryAppBar` | `m3eShellAppBar`, `m3eSecondaryAppBar` (the navigation bar) | `M3EShellAppBar`, `M3ESecondaryAppBar` |
| Material's app bars | Compose's `TopAppBar`, `MediumFlexibleTopAppBar`, `LargeFlexibleTopAppBar` | `M3ETopAppBar`, `M3EMediumFlexibleTopAppBar`, `M3ELargeFlexibleTopAppBar` | — | `M3ETopAppBar`, `M3EFlexibleAppBarPage` |
| App bar actions | Compose's `AppBarRow`, `AppBarColumn` | `M3EAppBarRow`, `M3EAppBarColumn` | — | `M3EAppBarActions` |
| Confirm dialog | `M3EConfirmDialog` | `showM3EConfirmDialog` | `m3eConfirmDialog` (an alert) | `M3EConfirmDialog` |
| Bottom sheet | `M3EBottomSheet` | `showM3EBottomSheet` | `m3eBottomSheet` | `M3EBottomSheet` |
| Bottom sheet that stays | Compose's `BottomSheetScaffold` | `M3EBottomSheetScaffold` | — (a `sheet` with `presentationDetents`) | `M3EBottomSheetScaffold` |
| Option sheet | `M3EOptionSheet` | `showM3EOptionSheet` | `m3eOptionSheet` | `M3EOptionSheet` |
| Floating snack bar | `M3EFloatingSnackBar` | `M3EFloatingSnackBar` | `m3eFloatingSnackBar` | `M3EFloatingSnackBar` |
| Snack bar host | `M3ESnackBarHost`, `showM3ESnackBar` | `M3ESnackBarHost`, `showM3ESnackBar` | `m3eFloatingSnackBar` (it times itself) | `M3ESnackBarHost`, `showM3ESnackBar` |
| Rich tooltip | Compose's `TooltipBox`, `RichTooltip` | `M3ERichTooltip` | — (a `popover`) | `M3ERichTooltip` |
| Empty state | `M3EEmptyStateCard` | `M3EEmptyStateCard` | `M3EEmptyStateCard` | `M3EEmptyStateCard` |
| Error state | `M3EErrorStateCard`, `M3EInlineErrorCard` | `M3EErrorStateCard`, `M3EInlineErrorCard` | `M3EErrorStateCard`, `M3EInlineErrorCard` | `M3EErrorStateCard`, `M3EInlineErrorCard` |
| Loading indicator | Compose's `LoadingIndicator` | Flutter's `LoadingIndicator` | — (iOS's `ProgressView`) | `M3ELoadingIndicator` |
| Page skeleton | `M3EPageSkeleton`, `M3EPulseBox` | `M3EPageSkeleton`, `M3EPulseBox` | `M3EPageSkeleton`, `M3EPulseBox` | `M3EPageSkeleton`, `M3EPulseBox` |
| App loading screen | `M3EAppLoadingScreen` | `M3EAppLoadingScreen` | `M3EAppLoadingScreen` | `M3EAppLoadingScreen` |
| Pull to refresh | Compose's `PullToRefreshBox` | `M3EPullToRefreshBox` | — (iOS's `refreshable`) | — (NSH's `Scroll` with `onRefresh`) |
| Staggered entrance | `M3EStaggeredEntrance` | `M3EStaggeredEntrance` | `M3EStaggeredEntrance` | `M3EStaggeredEntrance` |
| Currency text | `M3ECurrencyText` | `M3ECurrencyText` | `M3ECurrencyText` | `M3ECurrencyText` |
| Linear progress | `M3EGappedLinearProgress` | `M3EGappedLinearProgress` | `M3EGappedLinearProgress` | `M3ELinearProgress` |
| Ring progress | `M3EAnimatedRingProgress` | `M3EAnimatedRingProgress` | `M3EAnimatedRingProgress` | `M3ERingProgress` |
| Wavy progress | Compose's `LinearWavyProgressIndicator`, `CircularWavyProgressIndicator` | `M3ELinearWavyProgressIndicator`, `M3ECircularWavyProgressIndicator` | — | `M3ELinearWavyProgress`, `M3ECircularWavyProgress` |
| Stat card | `M3EStatBentoCard` | `M3EStatBentoCard` | `M3EStatBentoCard` | `M3EStatBentoCard` |
| Bar chart | `M3ECapsuleBarChart` | `M3ECapsuleBarChart` | `M3ECapsuleBarChart` | `M3ECapsuleBarChart` |
| Pressable card | `M3EPressableCard` | `M3EPressableCard` | `M3EPressableCard` | `M3EPressableCard` |
| Badges | `M3EIconBadge`, `M3EScallopedBadge` | `M3EIconBadge`, `M3EScallopedBadge` | `M3EIconBadge` | `M3EIconBadge`, `M3EExpressiveBadge` |
| Decorative shapes | `M3EExpressiveShapes`, `M3EExpressiveBadge`, `M3EDashedVerticalLine` and others | `M3EExpressiveShapes`, `M3EExpressiveBadge`, `M3EDashedVerticalLine` and others | `M3EDashedVerticalLine` only | `M3EShape`, `M3EExpressiveBadge`, `M3EDashedVerticalLine` |

The NSH kit's components are in [its README](../nsh/README.md), with their
examples in its [example app](../nsh/example/App.tsx); the pages above show
the other three kits.

Each component's own documentation (KDoc in the KMP kit, dartdoc in the
Flutter kit, doc comments in the SwiftUI kit) describes every parameter.
