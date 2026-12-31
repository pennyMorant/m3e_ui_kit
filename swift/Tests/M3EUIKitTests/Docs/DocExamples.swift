import SwiftUI

// The guide's SwiftUI examples by name, for the tests that render them
// (DocSnippetsTests) and for the gallery app, which shows one alone with
// `-example NAME` (tools/guide_shots.py takes the guide's pictures so).

@MainActor
enum DocExamples {
    /// Every example that is a view, by the name of its region.
    static let all: [(name: String, view: AnyView)] = [
        // Theming
        ("theme_app", AnyView(ContentView())),
        ("theme_options", AnyView(ThemeOptionsExample())),
        ("extended_colors", AnyView(ExtendedColorsExample())),
        ("typography", AnyView(TypographyExample())),
        ("radius", AnyView(RadiusExample())),
        ("reduced_motion", AnyView(ReducedMotionExample())),
        ("haptics", AnyView(HapticsExample())),
        // Buttons and choices
        ("confirm_button", AnyView(ConfirmButtonExample())),
        ("pill_segmented_control", AnyView(PillSegmentedControlExample())),
        ("selectable_pill_group", AnyView(SelectablePillGroupExample())),
        ("selectable_pill_chip", AnyView(SelectablePillChipExample())),
        ("expandable_pill_tile", AnyView(ExpandablePillTileExample())),
        ("step_slider_card", AnyView(StepSliderCardExample())),
        ("range_slider", AnyView(RangeSliderExample())),
        ("carousel", AnyView(CarouselExample())),
        ("add_fab", AnyView(AddFabExample())),
        // Lists and forms
        ("segmented_card_list", AnyView(SegmentedCardListExample())),
        ("form", AnyView(FormExample())),
        ("password", AnyView(PasswordExample())),
        ("search_bar", AnyView(SearchBarExample())),
        // Navigation
        ("nav_bar", AnyView(NavBarExample())),
        ("navigation_suite", AnyView(NavigationSuiteExample())),
        ("tab_active", AnyView(TabActiveExample())),
        ("expandable_fab", AnyView(ExpandableFabExample())),
        ("app_bars", AnyView(AppBarsExample())),
        // Dialogs, sheets and messages
        ("confirm_dialog", AnyView(ConfirmDialogExample())),
        ("bottom_sheet", AnyView(BottomSheetExample())),
        ("option_sheet", AnyView(OptionSheetExample())),
        ("floating_snack_bar", AnyView(FloatingSnackBarExample())),
        // Empty, error and loading states
        ("empty_state", AnyView(EmptyStateExample())),
        ("error_state", AnyView(ErrorStateExample())),
        ("inline_error_card", AnyView(ErrorStateExample())),
        ("loading", AnyView(LoadingExample())),
        ("app_loading", AnyView(AppLoadingExample())),
        ("staggered_entrance", AnyView(StaggeredEntranceExample())),
        // Figures and charts
        ("currency_text", AnyView(CurrencyTextExample())),
        ("progress", AnyView(ProgressExample())),
        ("stat_bento", AnyView(StatBentoExample())),
        ("capsule_bar_chart", AnyView(CapsuleBarChartExample())),
        ("pressable_card", AnyView(PressableCardExample())),
        // Badges
        ("badges", AnyView(BadgesExample())),
    ]
}
