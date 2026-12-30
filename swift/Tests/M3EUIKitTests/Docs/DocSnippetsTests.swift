#if canImport(AppKit)
import AppKit
#endif
import Foundation
import M3EUIKit
import SwiftUI
import Testing

// Renders each SwiftUI example of the guide in docs/ (DocSnippets*.swift),
// so the guide shows code that compiles and lays out; and checks that every
// example is rendered here and every SF Symbol it names exists.

@MainActor
@Suite("The guide's SwiftUI examples")
struct DocSnippetsTests {
    /// Every example that is a view, by the name of its region.
    static let examples: [(name: String, view: AnyView)] = [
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

    /// The examples that are not views, run by a test of their own.
    static let statements: Set<String> = ["haptics_setting"]

    @Test("Each example renders, light and dark", arguments: [ColorScheme.light, .dark])
    func render(scheme: ColorScheme) throws {
        for (name, view) in Self.examples {
            let renderer = ImageRenderer(content: view
                .m3eTheme(themeMode: scheme == .dark ? .dark : .light)
                .environment(\.colorScheme, scheme))
            // A phone's screen, for the examples that fill what they are given.
            renderer.proposedSize = ProposedViewSize(width: 390, height: 844)
            // On the Mac, ImageRenderer leaves out what AppKit draws, such as
            // glass buttons; what matters here is that each example builds
            // and lays out.
            let image = try #require(renderer.cgImage, "\(name)")
            #expect(image.width > 0 && image.height > 0, "\(name)")
        }
    }

    @Test("The haptics setting turns every haptic of the kit off, and on again")
    func hapticsSetting() {
        hapticsSettingExample(hapticsOn: false)
        #expect(!M3EHaptics.shared.isEnabled)
        hapticsSettingExample(hapticsOn: true)
        #expect(M3EHaptics.shared.isEnabled)
    }

    @Test("Every region of the snippet files is an example run here")
    func everyRegionRuns() throws {
        let regions = try Self.snippetSources().flatMap { source in
            source.split(separator: "\n").compactMap { line -> String? in
                let line = line.trimmingCharacters(in: .whitespaces)
                guard line.hasPrefix("// [START "), line.hasSuffix("]") else { return nil }
                return String(line.dropFirst("// [START ".count).dropLast())
            }
        }
        #expect(regions.count == Set(regions).count, "a region is defined twice")
        #expect(Set(regions) == Set(Self.examples.map(\.name)).union(Self.statements))
    }

    #if canImport(AppKit)
    @Test("Every SF Symbol the examples name exists")
    func symbolsExist() throws {
        let names = try Self.snippetSources().flatMap { source in
            ["systemImage: \"", "systemName: \""].flatMap { prefix in
                source.components(separatedBy: prefix).dropFirst().compactMap { $0.split(separator: "\"").first }
            }
        }
        #expect(!names.isEmpty)
        for name in Set(names) {
            #expect(NSImage(systemSymbolName: String(name), accessibilityDescription: nil) != nil, "\(name)")
        }
    }
    #endif

    /// The snippet files beside this one.
    static func snippetSources() throws -> [String] {
        let folder = URL(filePath: #filePath).deletingLastPathComponent()
        let thisFile = URL(filePath: #filePath).lastPathComponent
        let files = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "swift" && $0.lastPathComponent != thisFile }
        #expect(!files.isEmpty)
        return try files.map { try String(contentsOf: $0, encoding: .utf8) }
    }
}
