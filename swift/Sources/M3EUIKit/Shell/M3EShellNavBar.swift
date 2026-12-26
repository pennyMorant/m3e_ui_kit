import SwiftUI

/// A destination of ``M3EShellNavBar``, ``M3ENavBar`` and
/// ``M3ENavigationSuiteScaffold``: a tab of the system tab bar, and a row
/// of the iPad sidebar.
///
/// The other kits' destination of the same name takes Material icons and a
/// long-press tooltip. On iOS the icon is an SF Symbol, and there is no
/// tooltip: iOS's tab bar shows a tab's label in the large content viewer
/// when it is long-pressed at accessibility text sizes, as its counterpart.
public struct M3ENavDestination: Equatable, Sendable {
    /// The destination's name: under its icon in the tab bar, beside it in
    /// the sidebar, and its name for VoiceOver.
    public var label: Text

    /// The SF Symbol shown while the destination is not selected. iOS's tab
    /// bar draws a symbol's filled variant by itself where it has one.
    public var systemImage: String

    /// The SF Symbol shown while the destination is selected, or nil to
    /// show ``systemImage`` then too.
    public var selectedSystemImage: String?

    /// A destination named by a localized string key.
    ///
    /// - Parameters:
    ///   - titleKey: the destination's name, looked up in the app's strings.
    ///   - systemImage: the SF Symbol shown while it is not selected.
    ///   - selectedSystemImage: the SF Symbol shown while it is selected, or
    ///     nil for `systemImage`.
    public init(_ titleKey: LocalizedStringKey, systemImage: String, selectedSystemImage: String? = nil) {
        self.label = Text(titleKey)
        self.systemImage = systemImage
        self.selectedSystemImage = selectedSystemImage
    }

    /// A destination named by a string shown as it is, not localized.
    ///
    /// - Parameters:
    ///   - title: the destination's name.
    ///   - systemImage: the SF Symbol shown while it is not selected.
    ///   - selectedSystemImage: the SF Symbol shown while it is selected, or
    ///     nil for `systemImage`.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, systemImage: String, selectedSystemImage: String? = nil) {
        self.label = Text(title)
        self.systemImage = systemImage
        self.selectedSystemImage = selectedSystemImage
    }

    /// The symbol the destination shows while it is selected or not.
    func systemImage(isSelected: Bool) -> String {
        isSelected ? (selectedSystemImage ?? systemImage) : systemImage
    }
}

/// The app's tab navigation: on iOS, the system tab bar (`TabView`), with
/// one page for each destination.
///
/// The other kits' `M3EShellNavBar` is the kit's own floating capsule with
/// an indicator pill that can be dragged across the destinations. Its iOS
/// counterpart is the system's: the tab bar floats over the content in
/// Liquid Glass, and its selection can be dragged from one tab to another
/// as the other kits' pill can. So this is a container that holds the pages too, as
/// `TabView` is, where the other kits' bar sits beside a page stack of the
/// app's (often ``M3ESpringSlideTabStack``). The pages keep their state
/// while another tab is shown.
///
/// Not ported: the other kits' `M3EShellNavBarStyle` (the bar's colours,
/// sizes, label and drag switches) tunes Material's look; the system tab
/// bar takes the theme's tint for its selection and nothing else. The drag
/// preview callback has no counterpart either: the system bar does not
/// report the tab under a drag before it is released.
///
/// - A selection haptic plays when the reader picks another tab, as the
///   other kits' floating bar plays one; a change the app makes through
///   `selection` plays none.
/// - Each page reads ``SwiftUICore/EnvironmentValues/m3eTabActive`` (true
///   while its tab is shown) and
///   ``SwiftUICore/EnvironmentValues/m3eTabActivationTick``, as a page of
///   ``M3ESpringSlideTabStack`` does.
/// - VoiceOver hears each tab as a tab, its label as its name, and which one
///   is selected, as for any tab bar.
public struct M3EShellNavBar<Content: View>: View {
    @Binding private var selection: Int
    private let destinations: [M3ENavDestination]
    private let content: (Int) -> Content

    /// A tab bar over the pages of `destinations`.
    ///
    /// - Parameters:
    ///   - selection: the index of the selected destination, whose page is
    ///     shown. The bar sets it when the reader picks a tab; an index out
    ///     of range shows the nearest one.
    ///   - destinations: the tabs, from leading to trailing. When empty,
    ///     nothing is drawn.
    ///   - content: the page of the destination at the given index.
    public init(
        selection: Binding<Int>,
        destinations: [M3ENavDestination],
        @ViewBuilder content: @escaping (Int) -> Content
    ) {
        self._selection = selection
        self.destinations = destinations
        self.content = content
    }

    public var body: some View { tabView }

    /// The tab view the bar is.
    var tabView: ShellTabView<Content> {
        ShellTabView(
            selection: $selection, destinations: destinations, adaptsToSidebar: false,
            playsSelectionHaptic: true, content: content
        )
    }
}

/// Which bottom navigation ``M3ENavBar`` shows: the same two as the other
/// kits'.
public enum M3ENavBarVariant: Sendable, CaseIterable {
    /// The kit's floating bar (``M3EShellNavBar``). On iOS, the system tab
    /// bar, which floats in Liquid Glass; picking another tab plays a
    /// selection haptic, as the floating bar does in the other kits.
    case floating

    /// Material's standard bar in the other kits. On iOS, the system tab
    /// bar too: iOS has one tab bar. Picking another tab plays no haptic,
    /// as Material's bar plays none in the other kits.
    case standard
}

/// The app's tab navigation, as the other kits' `M3ENavBar`: there it shows
/// either the kit's floating bar or Material's standard bar for the same
/// destinations.
///
/// On iOS both variants are the system tab bar (see ``M3EShellNavBar``):
/// iOS has one tab bar, which floats in Liquid Glass.
/// The variant is kept so code shared in spirit with the other kits reads
/// the same; it does not change the look, only the haptic, as in the other
/// kits: with ``M3ENavBarVariant/floating`` a selection haptic plays when
/// the reader picks another tab, as the kit's floating bar plays one; with
/// ``M3ENavBarVariant/standard`` none plays, as Material's bar plays none.
public struct M3ENavBar<Content: View>: View {
    @Binding private var selection: Int
    private let destinations: [M3ENavDestination]
    private let variant: M3ENavBarVariant
    private let content: (Int) -> Content

    /// A tab bar over the pages of `destinations`.
    ///
    /// - Parameters:
    ///   - selection: the index of the selected destination, whose page is
    ///     shown; the bar sets it when the reader picks a tab.
    ///   - destinations: the tabs, from leading to trailing. When empty,
    ///     nothing is drawn.
    ///   - variant: the other kits' choice of bar; both are the system tab
    ///     bar on iOS. Picking another tab plays a selection haptic with
    ///     `.floating`, and none with `.standard`.
    ///   - content: the page of the destination at the given index.
    public init(
        selection: Binding<Int>,
        destinations: [M3ENavDestination],
        variant: M3ENavBarVariant = .floating,
        @ViewBuilder content: @escaping (Int) -> Content
    ) {
        self._selection = selection
        self.destinations = destinations
        self.variant = variant
        self.content = content
    }

    public var body: some View { tabView }

    /// The tab view the bar is: with the floating bar's selection haptic
    /// for ``M3ENavBarVariant/floating``, silent for
    /// ``M3ENavBarVariant/standard``, as Material's bar is in the other
    /// kits.
    var tabView: ShellTabView<Content> {
        ShellTabView(
            selection: $selection, destinations: destinations, adaptsToSidebar: false,
            playsSelectionHaptic: variant == .floating, content: content
        )
    }
}

// MARK: - Shared by the tab containers

/// The tab view behind ``M3EShellNavBar``, ``M3ENavBar`` and
/// ``M3ENavigationSuiteScaffold``.
struct ShellTabView<Content: View>: View {
    @Binding var selection: Int
    let destinations: [M3ENavDestination]
    let adaptsToSidebar: Bool
    /// Whether picking another tab plays the selection haptic.
    let playsSelectionHaptic: Bool
    let content: (Int) -> Content

    @State private var activation = ShellTabActivation()

    var body: some View {
        let current = ShellTabs.clamped(selection, count: destinations.count)
        let position = ShellTabPosition(count: destinations.count, current: current)
        // Counts kept for another number of tabs are not shown, even in the
        // update that brings the new number, before the change below.
        let activation = self.activation.forTabCount(destinations.count)
        // The handler sits on a container that stays while there are no
        // destinations, so destinations that come back count from 0 too.
        ZStack {
            if !destinations.isEmpty {
                let picked = Binding<Int>(
                    get: { current },
                    set: { index in
                        if ShellTabs.commit(
                            index, current: current, playsHaptic: playsSelectionHaptic, haptics: .shared
                        ) {
                            selection = index
                        }
                    }
                )
                let tabs = TabView(selection: picked) {
                    ForEach(Array(destinations.indices), id: \.self) { index in
                        Tab(value: index) {
                            content(index)
                                .environment(\.m3eTabActive, index == current)
                                .environment(\.m3eTabActivationTick, activation.tick(for: index))
                        } label: {
                            Label {
                                destinations[index].label
                            } icon: {
                                Image(systemName: destinations[index].systemImage(isSelected: index == current))
                            }
                        }
                    }
                }

                if adaptsToSidebar {
                    tabs.tabViewStyle(.sidebarAdaptable)
                } else {
                    tabs
                }
            }
        }
        .onChange(of: position) { old, new in self.activation.follow(from: old, to: new) }
    }
}

/// The tab containers' selection rules.
enum ShellTabs {
    /// `index` within `0..<count`; 0 when there are no tabs.
    static func clamped(_ index: Int, count: Int) -> Int {
        guard count > 0 else { return 0 }
        return min(max(index, 0), count - 1)
    }

    /// The reader picked the tab at `index` while `current` was shown:
    /// returns true when it is another tab, after the selection haptic when
    /// `playsHaptic`; returns false for the current one, silently.
    @MainActor
    static func commit(_ index: Int, current: Int, playsHaptic: Bool, haptics: M3EHaptics) -> Bool {
        guard index != current else { return false }
        if playsHaptic { haptics.selectionClick() }
        return true
    }
}

/// A tab container's number of tabs and the tab shown, whose changes it
/// follows.
struct ShellTabPosition: Equatable {
    /// The number of tabs.
    let count: Int
    /// The index of the tab shown, within the tabs (0 when there are none).
    let current: Int
}

/// How many times each tab has been switched to: the value of
/// ``SwiftUICore/EnvironmentValues/m3eTabActivationTick`` in its page.
/// The counts are for one number of tabs, as the other kits keep them.
struct ShellTabActivation: Equatable {
    /// The number of tabs the counts are for.
    let tabCount: Int
    private var ticks: [Int: Int] = [:]

    /// No switch counted yet, for `tabCount` tabs.
    init(tabCount: Int = 0) {
        self.tabCount = tabCount
    }

    /// The count of the tab at `index`: 0 until it is first switched to.
    func tick(for index: Int) -> Int { ticks[index, default: 0] }

    /// Counts a switch to the tab at `index`.
    mutating func activate(_ index: Int) { ticks[index, default: 0] += 1 }

    /// The counts for `tabCount` tabs: these, or none counted yet when they
    /// were kept for another number of tabs.
    func forTabCount(_ tabCount: Int) -> ShellTabActivation {
        tabCount == self.tabCount ? self : ShellTabActivation(tabCount: tabCount)
    }

    /// Follows the tabs from `old` to `new`: a change in the number of tabs
    /// starts the counts over (the tab shown then is not counted, as it was
    /// not switched to); a switch to another tab counts it.
    mutating func follow(from old: ShellTabPosition, to new: ShellTabPosition) {
        self = forTabCount(new.count)
        if old.count == new.count, old.current != new.current { activate(new.current) }
    }
}

private let previewDestinations = [
    M3ENavDestination("Home", systemImage: "house"),
    M3ENavDestination("Ledger", systemImage: "list.bullet.rectangle"),
    M3ENavDestination("Stats", systemImage: "chart.bar"),
    M3ENavDestination("Settings", systemImage: "gearshape"),
]

private struct ShellNavBarPreview: View {
    @State private var selection = 0

    var body: some View {
        M3EShellNavBar(selection: $selection, destinations: previewDestinations) { index in
            NavigationStack {
                List(0..<30, id: \.self) { row in Text("Row \(row)") }
                    .navigationTitle(Text(verbatim: "Tab \(index + 1)"))
            }
        }
    }
}

#Preview("Shell nav bar") {
    ShellNavBarPreview()
        .m3eTheme()
}

#Preview("Shell nav bar, dark") {
    ShellNavBarPreview()
        .m3eTheme(themeMode: .dark)
}

#Preview("Nav bar, standard") {
    @Previewable @State var selection = 1
    M3ENavBar(selection: $selection, destinations: previewDestinations, variant: .standard) { index in
        Text(verbatim: "Page \(index + 1)")
    }
    .m3eTheme()
}
