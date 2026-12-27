import Foundation
import SwiftUI
import Testing
@testable import M3EUIKit

// MARK: - Helpers

/// What happened, in order: haptics played and actions run.
@MainActor
private final class ShellLog {
    var events: [String] = []
    private var instant = ContinuousClock().now

    /// Haptics that record each play, a second apart, so none is throttled.
    func haptics() -> M3EHaptics {
        M3EHaptics(
            now: { [unowned self] in
                instant = instant.advanced(by: .seconds(1))
                return instant
            },
            play: { [unowned self] style in events.append("haptic \(style)") }
        )
    }
}

/// The size `view` lays out at, in points, rendered in the kit's theme in
/// `scheme`.
@MainActor
private func shellRenderedSize<V: View>(
    _ view: V,
    scheme: ColorScheme,
    proposal: ProposedViewSize = .unspecified,
    dynamicTypeSize: DynamicTypeSize = .large
) throws -> CGSize {
    let renderer = ImageRenderer(content: view
        .m3eTheme(themeMode: scheme == .dark ? .dark : .light)
        .environment(\.colorScheme, scheme)
        .environment(\.dynamicTypeSize, dynamicTypeSize))
    renderer.proposedSize = proposal
    let image = try #require(renderer.cgImage)
    return CGSize(width: CGFloat(image.width) / renderer.scale, height: CGFloat(image.height) / renderer.scale)
}

/// What the views inside a sheet saw.
@MainActor
private final class SheetContextLog {
    var inGroupedCard: [Bool] = []
    var styledButtons = 0
}

/// Records whether it is told it is in the kit's grouped card.
private struct SheetContextProbe: View {
    let log: SheetContextLog
    @Environment(\.formsInGroupedCard) private var inGroupedCard

    var body: some View {
        let _ = log.inGroupedCard.append(inGroupedCard)
        Color.clear.frame(height: 20)
    }
}

/// Counts the buttons it draws, as the kit card's `.borderless` would draw
/// them. (A primitive style: the Mac's image renderer draws those.)
private struct SheetRecordingButtonStyle: PrimitiveButtonStyle {
    let log: SheetContextLog

    func makeBody(configuration: Configuration) -> some View {
        log.styledButtons += 1
        return Button(configuration)
    }
}

private let shellDestinations = [
    M3ENavDestination("Home", systemImage: "house", selectedSystemImage: "house.fill"),
    M3ENavDestination("Ledger", systemImage: "list.bullet.rectangle"),
    M3ENavDestination("Settings", systemImage: "gearshape"),
]

private let phone = ProposedViewSize(width: 390, height: 844)

// MARK: - Navigation

@MainActor
@Suite("Shell: tab navigation")
struct ShellNavigationTests {
    @Test("A destination shows its selected symbol while selected, its own otherwise")
    func destinationSymbols() {
        let home = shellDestinations[0]
        #expect(home.systemImage(isSelected: false) == "house")
        #expect(home.systemImage(isSelected: true) == "house.fill")
        let ledger = shellDestinations[1]
        #expect(ledger.systemImage(isSelected: true) == "list.bullet.rectangle")
    }

    @Test("A literal title is localized; a string is shown as it is")
    func destinationLabels() {
        #expect(M3ENavDestination("Home", systemImage: "house").label == Text(LocalizedStringKey("Home")))
        let title = "Home"
        #expect(M3ENavDestination(title, systemImage: "house").label == Text(verbatim: "Home"))
    }

    @Test("The selection is clamped to the tabs", arguments: [
        (-1, 3, 0), (0, 3, 0), (2, 3, 2), (5, 3, 2), (4, 0, 0),
    ])
    func clamped(index: Int, count: Int, expected: Int) {
        #expect(ShellTabs.clamped(index, count: count) == expected)
    }

    @Test("Picking another tab plays a selection haptic where the bar plays one; the current one plays none")
    func pickHaptic() {
        let log = ShellLog()
        let haptics = log.haptics()
        #expect(ShellTabs.commit(1, current: 1, playsHaptic: true, haptics: haptics) == false)
        #expect(log.events.isEmpty)
        #expect(ShellTabs.commit(2, current: 1, playsHaptic: true, haptics: haptics))
        #expect(log.events == ["haptic selection"])
        // A bar without the haptic still switches, silently.
        #expect(ShellTabs.commit(0, current: 2, playsHaptic: false, haptics: haptics))
        #expect(ShellTabs.commit(0, current: 0, playsHaptic: false, haptics: haptics) == false)
        #expect(log.events == ["haptic selection"])
    }

    @Test("Only the kit's floating bar plays the tick, as in the other kits; Material's standard bar and the suite do not")
    func hapticPerContainer() {
        let page = { (index: Int) in Text(verbatim: "Page \(index)") }
        let selection = Binding.constant(0)
        let shell = M3EShellNavBar(selection: selection, destinations: shellDestinations, content: page)
        let byDefault = M3ENavBar(selection: selection, destinations: shellDestinations, content: page)
        let floating = M3ENavBar(selection: selection, destinations: shellDestinations, variant: .floating, content: page)
        let standard = M3ENavBar(selection: selection, destinations: shellDestinations, variant: .standard, content: page)
        let suite = M3ENavigationSuiteScaffold(selection: selection, destinations: shellDestinations, content: page)
        #expect(shell.tabView.playsSelectionHaptic)
        #expect(byDefault.tabView.playsSelectionHaptic)
        #expect(floating.tabView.playsSelectionHaptic)
        #expect(!standard.tabView.playsSelectionHaptic)
        #expect(!suite.tabView.playsSelectionHaptic)
    }

    @Test("Each tab counts the times it is switched to")
    func activationTicks() {
        var activation = ShellTabActivation()
        #expect(activation.tick(for: 0) == 0)
        activation.activate(1)
        activation.activate(0)
        activation.activate(1)
        #expect(activation.tick(for: 0) == 1)
        #expect(activation.tick(for: 1) == 2)
        #expect(activation.tick(for: 2) == 0)
    }

    @Test("A switch counts the tab; a change in the number of tabs counts from 0 again")
    func activationFollowsTheTabs() {
        var activation = ShellTabActivation(tabCount: 3)
        activation.follow(from: ShellTabPosition(count: 3, current: 0), to: ShellTabPosition(count: 3, current: 1))
        activation.follow(from: ShellTabPosition(count: 3, current: 1), to: ShellTabPosition(count: 3, current: 2))
        #expect(activation.tick(for: 1) == 1)
        #expect(activation.tick(for: 2) == 1)

        // Three tabs, none, three again: the selection is clamped on the way,
        // and the tab shown when they come back is not counted.
        activation.follow(from: ShellTabPosition(count: 3, current: 2), to: ShellTabPosition(count: 0, current: 0))
        activation.follow(from: ShellTabPosition(count: 0, current: 0), to: ShellTabPosition(count: 3, current: 2))
        #expect(activation.tabCount == 3)
        #expect(activation.tick(for: 1) == 0)
        #expect(activation.tick(for: 2) == 0)

        activation.follow(from: ShellTabPosition(count: 3, current: 2), to: ShellTabPosition(count: 3, current: 0))
        #expect(activation.tick(for: 0) == 1)
    }

    @Test("Counts kept for another number of tabs are not shown")
    func activationForTabCount() {
        var activation = ShellTabActivation(tabCount: 3)
        activation.activate(1)
        #expect(activation.forTabCount(3).tick(for: 1) == 1)
        #expect(activation.forTabCount(2).tick(for: 1) == 0)
        #expect(activation.forTabCount(2).tabCount == 2)
    }

    @Test("Both variants are there, as in the other kits")
    func variants() {
        #expect(M3ENavBarVariant.allCases == [.floating, .standard])
    }

    @Test("The tab containers lay out at the size given", arguments: [ColorScheme.light, .dark])
    func render(scheme: ColorScheme) throws {
        let selection = Binding.constant(0)
        let page = { (index: Int) in Text(verbatim: "Page \(index)") }
        let shell = M3EShellNavBar(selection: selection, destinations: shellDestinations, content: page)
        let standard = M3ENavBar(selection: selection, destinations: shellDestinations, variant: .standard, content: page)
        let suite = M3ENavigationSuiteScaffold(selection: selection, destinations: shellDestinations, content: page)
        #expect(try shellRenderedSize(shell, scheme: scheme, proposal: phone) == CGSize(width: 390, height: 844))
        #expect(try shellRenderedSize(standard, scheme: scheme, proposal: phone) == CGSize(width: 390, height: 844))
        #expect(try shellRenderedSize(suite, scheme: scheme, proposal: phone) == CGSize(width: 390, height: 844))
    }
}

// MARK: - Spring slide tab stack

@Suite("Shell: spring slide tab stack")
struct ShellSlideTests {
    @Test("It starts with the current page alone, at rest")
    func initial() {
        let state = ShellSlideState(current: 1, count: 3)
        #expect(state.count == 3)
        #expect(state.built == [1])
        #expect(state.role(of: 1) == .current)
        #expect(state.role(of: 0) == .hidden)
        #expect(state.activation.tick(for: 1) == 0)
    }

    @Test("A switch builds the new page, slides it in, and slides the old one out")
    func animatedSwitch() {
        var state = ShellSlideState(current: 0, count: 3)
        let switched = state.switchTo(2, animated: true)
        #expect(switched)
        #expect(state.current == 2)
        #expect(state.exiting == 0)
        #expect(state.direction == 1)
        #expect(state.switches == 1)
        #expect(state.built == [0, 2])
        #expect(state.role(of: 2) == .entering)
        #expect(state.role(of: 0) == .exiting)
        #expect(state.activation.tick(for: 2) == 1)

        let switchedBack = state.switchTo(1, animated: true)
        #expect(switchedBack)
        #expect(state.direction == -1)
        #expect(state.exiting == 2)
        #expect(state.built == [0, 1, 2])

        // The first switch's end comes after the second began: it changes nothing.
        state.finishSwitch(1)
        #expect(state.exiting == 2)
        state.finishSwitch(2)
        #expect(state.exiting == nil)
        #expect(state.role(of: 1) == .current)
        #expect(state.role(of: 2) == .hidden)
    }

    @Test("Under Reduce Motion a switch is immediate")
    func immediateSwitch() {
        var state = ShellSlideState(current: 0, count: 3)
        let switched = state.switchTo(1, animated: false)
        #expect(switched)
        #expect(state.exiting == nil)
        #expect(state.role(of: 1) == .current)
        #expect(state.role(of: 0) == .hidden)
    }

    @Test("Switching to the current page does nothing")
    func sameIndex() {
        var state = ShellSlideState(current: 1, count: 3)
        let switched = state.switchTo(1, animated: true)
        #expect(!switched)
        #expect(state.switches == 0)
    }

    @Test("A page asked for is built before it is shown, and slid to")
    func request() {
        var state = ShellSlideState(current: 0, count: 3)
        state.request(2)
        #expect(state.isBuilt(2))
        #expect(state.role(of: 2) == .hidden)
        #expect(state.target == 2)
        #expect(state.shouldSlide(to: 2))
    }

    @Test("A slide queued for a page runs only while it is the page last asked for")
    func latestRequest() {
        // There and back before the slide starts: neither slide runs.
        var state = ShellSlideState(current: 0, count: 3)
        state.request(1)
        state.request(0)
        #expect(!state.shouldSlide(to: 1))
        #expect(!state.shouldSlide(to: 0), "already shown")

        // Twice: only the last runs.
        state.request(1)
        state.request(2)
        #expect(!state.shouldSlide(to: 1))
        #expect(state.shouldSlide(to: 2))
        _ = state.switchTo(2, animated: true)
        #expect(!state.shouldSlide(to: 2), "done")
    }

    @Test("An immediate switch, under Reduce Motion, is the page last asked for too")
    func immediateSwitchIsLatest() {
        var state = ShellSlideState(current: 0, count: 3)
        state.request(1)
        _ = state.switchTo(2, animated: false)
        #expect(!state.shouldSlide(to: 1))

        state.request(1)
        // Back to the page shown: nothing to switch, but the slide is dropped.
        let switched = state.switchTo(2, animated: false)
        #expect(!switched)
        #expect(!state.shouldSlide(to: 1))
    }

    @Test("A change in the number of tabs starts over with the current page")
    func startOver() {
        var state = ShellSlideState(current: 0, count: 3)
        _ = state.switchTo(2, animated: true)
        state.request(0)
        #expect(state.forTabCount(3, current: 2) == state, "the same number of tabs keeps it")

        let fresh = state.forTabCount(4, current: 1)
        #expect(fresh.count == 4)
        #expect(fresh.current == 1)
        #expect(fresh.exiting == nil)
        #expect(fresh.built == [1])
        #expect(fresh.activation.tick(for: 2) == 0)
        #expect(!fresh.shouldSlide(to: 0), "a slide queued before is dropped")
        #expect(fresh.switches == state.switches, "the slide's phase keeps counting")
    }

    @Test("The entering page slides in from its side and overshoots")
    func entering() {
        let start = ShellSlideMath.frame(role: .entering, progress: 0, direction: 1, width: 400)
        #expect(start.offset == 400)
        #expect(start.opacity == 1)
        let fromLeading = ShellSlideMath.frame(role: .entering, progress: 0.25, direction: -1, width: 400)
        #expect(fromLeading.offset == -300)
        let end = ShellSlideMath.frame(role: .entering, progress: 1, direction: 1, width: 400)
        #expect(end.offset == 0)
        let overshoot = ShellSlideMath.frame(role: .entering, progress: 1.02, direction: 1, width: 400)
        #expect(overshoot.offset < 0)
    }

    @Test("The exiting page slides out, fades to 55%, and never comes back")
    func exiting() {
        let start = ShellSlideMath.frame(role: .exiting, progress: 0, direction: 1, width: 400)
        #expect(start.offset == 0)
        #expect(start.opacity == 1)
        let end = ShellSlideMath.frame(role: .exiting, progress: 1, direction: 1, width: 400)
        #expect(end.offset == -400)
        #expect(abs(end.opacity - 0.55) < 1e-9)
        let overshoot = ShellSlideMath.frame(role: .exiting, progress: 1.1, direction: 1, width: 400)
        #expect(overshoot.offset == -400)
        #expect(abs(overshoot.opacity - 0.55) < 1e-9)
        let earlier = ShellSlideMath.frame(role: .exiting, progress: 1, direction: -1, width: 400)
        #expect(earlier.offset == 400)
    }

    @Test("The current page rests; hidden pages are not drawn")
    func restingAndHidden() {
        #expect(ShellSlideMath.frame(role: .current, progress: 0.3, direction: 1, width: 400) == (0, 1))
        #expect(ShellSlideMath.frame(role: .hidden, progress: 0.3, direction: 1, width: 400).opacity == 0)
    }

    @MainActor
    @Test("The stack fills the size it is given", arguments: [ColorScheme.light, .dark])
    func render(scheme: ColorScheme) throws {
        let stack = M3ESpringSlideTabStack(currentIndex: 1, tabCount: 3) { index in
            Color.blue.overlay { Text(verbatim: "Tab \(index)") }
        }
        let size = try shellRenderedSize(stack, scheme: scheme, proposal: ProposedViewSize(width: 390, height: 400))
        #expect(size == CGSize(width: 390, height: 400))
    }

    @MainActor
    @Test("With no tabs it draws nothing")
    func empty() {
        let renderer = ImageRenderer(content: M3ESpringSlideTabStack(currentIndex: 0, tabCount: 0) { _ in Color.blue })
        renderer.proposedSize = ProposedViewSize(width: 390, height: 400)
        #expect(renderer.cgImage == nil)
    }
}

// MARK: - App bars

@MainActor
@Suite("Shell: app bars")
struct ShellAppBarTests {
    @Test("The system's back button, none, or the kit's chevron")
    func backButton() {
        let system = ShellBackButton(isShown: true, action: nil, label: nil)
        #expect(!system.hidesSystemButton)
        #expect(!system.drawsOwnButton)
        let none = ShellBackButton(isShown: false, action: {}, label: nil)
        #expect(none.hidesSystemButton)
        #expect(!none.drawsOwnButton)
        let own = ShellBackButton(isShown: true, action: {}, label: nil)
        #expect(own.hidesSystemButton)
        #expect(own.drawsOwnButton)
    }

    @Test("The kit's back chevron plays a selection haptic, then goes back")
    func backTap() {
        let log = ShellLog()
        let back = ShellBackButton(isShown: true, action: { log.events.append("back") }, label: nil)
        back.tap(haptics: log.haptics())
        #expect(log.events == ["haptic selection", "back"])
    }

    @Test("The back chevron's name is the kit's Back in the reader's language", arguments: [
        ("en_US", "Back"), ("zh_CN", "返回"), ("zh_TW", "返回"),
    ])
    func backLabel(identifier: String, expected: String) {
        #expect(M3EString.back.forLocale(Locale(identifier: identifier)) == expected)
    }

    @Test("Pages with either bar lay out at the size given", arguments: [ColorScheme.light, .dark])
    func render(scheme: ColorScheme) throws {
        // The page fills the stack, whose bar the Mac does not render.
        let shell = NavigationStack {
            Color.clear.m3eShellAppBar("Ledger") {
                Button("Add", systemImage: "plus") {}
            }
        }
        let secondary = NavigationStack {
            Color.clear.m3eSecondaryAppBar("Details", onBack: {})
        }
        let shellSize = try shellRenderedSize(shell, scheme: scheme, proposal: phone)
        let secondarySize = try shellRenderedSize(secondary, scheme: scheme, proposal: phone)
        #expect(shellSize == CGSize(width: 390, height: 844))
        #expect(secondarySize == CGSize(width: 390, height: 844))
    }
}

// MARK: - FABs

@MainActor
@Suite("Shell: FABs")
struct ShellFabTests {
    @Test("A tap plays a light haptic, then the action")
    func tap() {
        let log = ShellLog()
        ShellFab.tap(haptics: log.haptics()) { log.events.append("action") }
        #expect(log.events == ["haptic light", "action"])
    }

    @Test("Picking a menu action plays a selection haptic, then the action")
    func pick() {
        let log = ShellLog()
        let item = M3EFabAction("Income", systemImage: "plus.circle") { log.events.append("income") }
        ShellFab.pick(item, haptics: log.haptics())
        #expect(log.events == ["haptic selection", "income"])
    }

    @Test("Expanded, the symbol turns 45 degrees")
    func turn() {
        #expect(ShellFab.turn(isExpanded: false) == 0)
        #expect(ShellFab.turn(isExpanded: true) == 45)
    }

    @Test("The FAB is 64 points with a 24-point symbol; it pops from 93%")
    func sizes() {
        #expect(ShellFab.size == 64)
        #expect(ShellFab.symbolSize(for: 64) == 24)
        #expect(ShellFab.popScale == 0.93)
    }

    @Test("The expandable FAB's name is Quick actions in the reader's language", arguments: [
        ("en_US", "Quick actions"), ("zh_CN", "快捷操作"), ("zh_HK", "快捷操作"),
    ])
    func quickActionsLabel(identifier: String, expected: String) {
        #expect(M3EString.quickActions.forLocale(Locale(identifier: identifier)) == expected)
    }

    @Test("The add FAB is 64 points across, enabled or not", arguments: [ColorScheme.light, .dark])
    func renderAdd(scheme: ColorScheme) throws {
        let fab = M3EAddFab("New entry") {}
        #expect(try shellRenderedSize(fab, scheme: scheme) == CGSize(width: 64, height: 64))
        let expanded = M3EAddFab("New entry", isExpanded: true) {}
        #expect(try shellRenderedSize(expanded, scheme: scheme) == CGSize(width: 64, height: 64))
        let disabled = M3EAddFab("New entry") {}.disabled(true)
        #expect(try shellRenderedSize(disabled, scheme: scheme) == CGSize(width: 64, height: 64))
    }

    @Test("The expandable FAB keeps 16-point margins around its button", arguments: [ColorScheme.light, .dark])
    func renderExpandable(scheme: ColorScheme) throws {
        let fab = M3EExpandableFab(actions: [
            M3EFabAction("Expense", systemImage: "minus.circle") {},
            M3EFabAction("Income", systemImage: "plus.circle") {},
        ])
        let size = try shellRenderedSize(fab, scheme: scheme)
        #expect(size.width >= 64 + 32)
        #expect(size.height >= 64 + 32)
    }
}

// MARK: - Overlays

@MainActor
@Suite("Shell: sheet, snack bar, search bar")
struct ShellOverlayTests {
    @Test("The sheet opens to its content's height once measured")
    func sheetDetents() {
        #expect(ShellSheet.detents(forContentHeight: 0) == [.medium])
        #expect(ShellSheet.detents(forContentHeight: 320) == [.height(320)])
    }

    @Test("The sheet's body lays out at the size given", arguments: [ColorScheme.light, .dark])
    func renderSheet(scheme: ColorScheme) throws {
        let body = ShellSheetBody(title: Text(verbatim: "Filter"), subtitle: Text(verbatim: "What the ledger shows")) {
            Toggle(isOn: .constant(true)) { Text(verbatim: "Income") }
        }
        let size = try shellRenderedSize(body, scheme: scheme, proposal: ProposedViewSize(width: 390, height: 500))
        #expect(size == CGSize(width: 390, height: 500))
    }

    @Test("A literal title and subtitle are both looked up")
    func sheetLiteralTitles() throws {
        let sheet = try sheetHeader(Color.clear.m3eBottomSheet("Filter", isPresented: .constant(false), subtitle: "Pick what to show") {
            EmptyView()
        })
        #expect(sheet.title == Text(LocalizedStringKey("Filter")))
        #expect(sheet.title != Text(verbatim: "Filter"))
        #expect(sheet.subtitle == Text(LocalizedStringKey("Pick what to show")))
        #expect(sheet.subtitle != Text(verbatim: "Pick what to show"))
    }

    @Test("A literal title with a Text subtitle of a string: the title is looked up, the string shown as it is")
    func sheetLiteralTitleTextSubtitle() throws {
        let name = "Coffee"
        // `subtitle: name` itself does not compile: no overload takes a
        // String subtitle, so it cannot take the one for a string title.
        let mixed = try sheetHeader(Color.clear.m3eBottomSheet("Filter", isPresented: .constant(false), subtitle: Text(name)) {
            EmptyView()
        })
        #expect(mixed.title == Text(LocalizedStringKey("Filter")))
        #expect(mixed.subtitle == Text(verbatim: "Coffee"))

        let note: Text? = Text(name)
        let optional = try sheetHeader(Color.clear.m3eBottomSheet("Filter", isPresented: .constant(false), subtitle: note) {
            EmptyView()
        })
        #expect(optional.title == Text(LocalizedStringKey("Filter")))

        let key: LocalizedStringKey = "Filter"
        let keyed = try sheetHeader(Color.clear.m3eBottomSheet(key, isPresented: .constant(false), subtitle: Text(name)) {
            EmptyView()
        })
        #expect(keyed.title == Text(LocalizedStringKey("Filter")))
    }

    @Test("A literal title alone is looked up; a string title is shown as it is")
    func sheetTitleAlone() throws {
        let literal = try sheetHeader(Color.clear.m3eBottomSheet("Filter", isPresented: .constant(false)) { EmptyView() })
        #expect(literal.title == Text(LocalizedStringKey("Filter")))
        #expect(literal.subtitle == nil)

        let name = "Coffee"
        let string = try sheetHeader(Color.clear.m3eBottomSheet(name, isPresented: .constant(false)) { EmptyView() })
        #expect(string.title == Text(verbatim: "Coffee"))
        #expect(string.title != Text(LocalizedStringKey("Coffee")))
        let withSubtitle = try sheetHeader(Color.clear.m3eBottomSheet(name, isPresented: .constant(false), subtitle: Text("Details")) {
            EmptyView()
        })
        #expect(withSubtitle.title == Text(verbatim: "Coffee"))
        #expect(withSubtitle.subtitle == Text(LocalizedStringKey("Details")))
    }

    @Test("Choosing an option sets the selection and closes the sheet, the selected one too")
    func optionSheetChooses() {
        var order = "Date"
        var isPresented = true
        let list = ShellOptionList(
            isPresented: Binding { isPresented } set: { isPresented = $0 },
            items: ["Date", "Amount"],
            selection: Binding { order } set: { order = $0 },
            subtitle: { _ in nil }, systemImage: { _ in nil }, label: { Text(verbatim: $0) }
        )
        list.choose("Amount")
        #expect(order == "Amount")
        #expect(!isPresented)
        isPresented = true
        list.choose("Amount")
        #expect(order == "Amount")
        #expect(!isPresented)
    }

    @Test("The option list lays out, light and dark", arguments: [ColorScheme.light, .dark])
    func renderOptionList(scheme: ColorScheme) throws {
        let list = ShellOptionList(
            isPresented: .constant(true), items: ["Date", "Amount"], selection: .constant("Date"),
            subtitle: { $0 == "Date" ? Text(verbatim: "Newest first") : nil },
            systemImage: { _ in "calendar" }, label: { Text(verbatim: $0) }
        )
        let size = try shellRenderedSize(list, scheme: scheme, proposal: ProposedViewSize(width: 350, height: nil))
        #expect(size.width == 350)
        #expect(size.height >= 2 * FormsRowMetrics.minimumHeight)
    }

    @Test("The sheet starts afresh: its rows and buttons are not drawn as in the kit's card it was opened from")
    func sheetFreshContext() throws {
        let log = SheetContextLog()
        let body = ShellSheetBody(title: Text(verbatim: "Filter"), subtitle: nil) {
            VStack {
                SheetContextProbe(log: log)
                Button {} label: { Text(verbatim: "Apply") }
            }
        }
        // What a kit card gives its rows, and a sheet opened from one inherits.
        .environment(\.formsInGroupedCard, true)
        .buttonStyle(SheetRecordingButtonStyle(log: log))
        _ = try shellRenderedSize(body, scheme: .light, proposal: ProposedViewSize(width: 390, height: 500))
        #expect(!log.inGroupedCard.isEmpty)
        #expect(!log.inGroupedCard.contains(true))
        #expect(log.styledButtons == 0)
    }

    @Test("The snack bar leaves after its duration, unless VoiceOver must reach its action")
    func snackBarDelay() {
        let four = Duration.seconds(4)
        #expect(ShellSnackBar.autoDismissDelay(duration: four, hasAction: false, voiceOverRunning: false) == four)
        #expect(ShellSnackBar.autoDismissDelay(duration: four, hasAction: true, voiceOverRunning: false) == four)
        #expect(ShellSnackBar.autoDismissDelay(duration: four, hasAction: false, voiceOverRunning: true) == four)
        #expect(ShellSnackBar.autoDismissDelay(duration: four, hasAction: true, voiceOverRunning: true) == nil)
        #expect(ShellSnackBar.autoDismissDelay(duration: nil, hasAction: false, voiceOverRunning: false) == nil)
    }

    @Test("The action shows only with a label and an action; a tap plays a selection haptic, acts, and closes")
    func snackBarAction() {
        let log = ShellLog()
        let labelOnly = shellSnack(actionLabel: Text(verbatim: "Undo"), action: nil)
        #expect(!labelOnly.showsAction)
        let snack = shellSnack(actionLabel: Text(verbatim: "Undo"), action: { log.events.append("undo") })
        #expect(snack.showsAction)
        snack.performAction(haptics: log.haptics()) { log.events.append("dismiss") }
        #expect(log.events == ["haptic selection", "undo", "dismiss"])
    }

    @Test("VoiceOver announces the message")
    func announcement() {
        let english = Locale(identifier: "en_US")
        #expect(ShellSnackBar.Message.verbatim("Saved").announcement(in: english) == "Saved")
        // Not in the test bundle's strings: the key itself.
        #expect(ShellSnackBar.Message.resource("Entry deleted").announcement(in: english) == "Entry deleted")
    }

    @Test("The snack bar lays out across the width given", arguments: [ColorScheme.light, .dark])
    func renderSnackBar(scheme: ColorScheme) throws {
        let snack = shellSnack(actionLabel: Text(verbatim: "Undo"), action: {})
        let size = try shellRenderedSize(
            ShellSnackBarView(snack: snack) {},
            scheme: scheme,
            proposal: ProposedViewSize(width: 358, height: nil)
        )
        #expect(size.width == 358)
        #expect(size.height >= 44)
        let page = Color.clear.m3eFloatingSnackBar(isPresented: .constant(true), message: "Saved", duration: nil)
        #expect(try shellRenderedSize(page, scheme: scheme, proposal: phone) == CGSize(width: 390, height: 844))
    }

    #if os(iOS)
    @Test("At accessibility sizes the snack bar's action moves under the message")
    func snackBarAccessibilitySize() throws {
        let snack = shellSnack(actionLabel: Text(verbatim: "Undo"), action: {})
        let proposal = ProposedViewSize(width: 358, height: nil)
        let standard = try shellRenderedSize(ShellSnackBarView(snack: snack) {}, scheme: .light, proposal: proposal)
        let large = try shellRenderedSize(
            ShellSnackBarView(snack: snack) {},
            scheme: .light,
            proposal: proposal,
            dynamicTypeSize: .accessibility3
        )
        #expect(large.height > standard.height)
    }
    #endif

    @Test("The clear button shows while there is text, and empties the field after a selection haptic")
    func searchClear() {
        #expect(!ShellSearch.showsClearButton(for: ""))
        #expect(ShellSearch.showsClearButton(for: "rent"))
        let log = ShellLog()
        var text = "rent"
        ShellSearch.clear(&text, haptics: log.haptics())
        #expect(text.isEmpty)
        #expect(log.events == ["haptic selection"])
    }

    @Test("The keyboard's search key hands onSearch the query as it is; without onSearch it does nothing")
    func searchSubmit() {
        var query = "  rent "
        let text = Binding(get: { query }, set: { query = $0 })
        var searched: [String] = []
        let bar = M3ESearchBar(text: text) { searched.append($0) }
        bar.submit()
        query = ""
        bar.submit()
        #expect(searched == ["  rent ", ""])
        #expect(query == "")

        // Every earlier way to make one still compiles, and submits nothing.
        M3ESearchBar(text: text).submit()
        M3ESearchBar(text: text, prompt: Text(verbatim: "Find"), clearLabel: Text(verbatim: "Empty")).submit()
        let labelled = M3ESearchBar(text: text, prompt: Text(verbatim: "Find"), onSearch: { searched.append("labelled " + $0) })
        query = "tea"
        labelled.submit()
        #expect(searched == ["  rent ", "", "labelled tea"])
    }

    @Test("The search bar's own labels in the reader's language", arguments: [
        ("en_US", "Search...", "Clear"), ("zh_CN", "搜索", "清除"), ("zh_TW", "搜尋", "清除"),
    ])
    func searchLabels(identifier: String, search: String, clear: String) {
        let locale = Locale(identifier: identifier)
        #expect(M3EString.search.forLocale(locale) == search)
        #expect(M3EString.clear.forLocale(locale) == clear)
    }

    @Test("The search bar is at least its field height, empty or not", arguments: [ColorScheme.light, .dark])
    func renderSearchBar(scheme: ColorScheme) throws {
        let proposal = ProposedViewSize(width: 358, height: nil)
        let empty = try shellRenderedSize(M3ESearchBar(text: .constant("")), scheme: scheme, proposal: proposal)
        let filled = try shellRenderedSize(M3ESearchBar(text: .constant("rent")), scheme: scheme, proposal: proposal)
        #expect(empty.width == 358)
        #expect(empty.height >= ShellSearch.minHeight)
        #expect(filled.height >= ShellSearch.minHeight)
    }

    /// The title and subtitle `view`, a `Color.clear` given the kit's sheet,
    /// shows: what tells which `m3eBottomSheet` a call took.
    private func sheetHeader<V: View>(_ view: V) throws -> (title: Text, subtitle: Text?) {
        let sheet = try #require(view as Any as? ModifiedContent<Color, ShellSheetModifier<EmptyView>>)
        return (sheet.modifier.title, sheet.modifier.subtitle)
    }

    private func shellSnack(actionLabel: Text?, action: (() -> Void)?) -> ShellSnackBar {
        ShellSnackBar(
            message: .verbatim("Entry deleted"),
            systemImage: "trash",
            actionLabel: actionLabel,
            action: action,
            duration: .seconds(4),
            bottomClearance: 16
        )
    }
}

// MARK: - Snack bar timer

@Suite("Shell: snack bar timer")
struct ShellSnackBarTimerTests {
    private let start = ContinuousClock.now

    private func key(_ isPresented: Bool = true, _ message: String = "Saved", delay: Duration? = .seconds(4)) -> ShellSnackBarKey {
        ShellSnackBarKey(isPresented: isPresented, announcement: message, delay: delay)
    }

    @Test("A showing is announced, and leaves its delay after it appeared")
    func firstShowing() {
        var timer = ShellSnackBarTimer()
        let plan = timer.plan(for: key(), at: start)
        #expect(plan.announces)
        #expect(plan.deadline == start + .seconds(4))
    }

    @Test("Its page back on screen: not announced again, and the same deadline")
    func pageComesBack() {
        var timer = ShellSnackBarTimer()
        _ = timer.plan(for: key(), at: start)
        let back = timer.plan(for: key(), at: start + .seconds(3))
        #expect(!back.announces)
        #expect(back.deadline == start + .seconds(4), "1 second left")
        let late = timer.plan(for: key(), at: start + .seconds(9))
        #expect(late.deadline == start + .seconds(4), "past: it leaves at once")
    }

    @Test("A new message is announced, and its countdown starts then")
    func newMessage() {
        var timer = ShellSnackBarTimer()
        _ = timer.plan(for: key(), at: start)
        let plan = timer.plan(for: key(true, "Deleted"), at: start + .seconds(1))
        #expect(plan.announces)
        #expect(plan.deadline == start + .seconds(5))
    }

    @Test("VoiceOver turned on stops the countdown; turned off, it starts then, without a second announcement")
    func delayChanges() {
        var timer = ShellSnackBarTimer()
        _ = timer.plan(for: key(), at: start)
        // VoiceOver on, with an action: it stays.
        let stays = timer.plan(for: key(delay: nil), at: start + .seconds(1))
        #expect(!stays.announces)
        #expect(stays.deadline == nil)
        // VoiceOver off again: a whole delay from now.
        let restarts = timer.plan(for: key(), at: start + .seconds(10))
        #expect(!restarts.announces)
        #expect(restarts.deadline == start + .seconds(14))
        // Another duration: from now too.
        let longer = timer.plan(for: key(delay: .seconds(8)), at: start + .seconds(11))
        #expect(longer.deadline == start + .seconds(19))
    }

    @Test("Hidden, the showing is forgotten: the next is announced and counts afresh")
    func hidden() {
        var timer = ShellSnackBarTimer()
        _ = timer.plan(for: key(), at: start)
        let hidden = timer.plan(for: key(false), at: start + .seconds(1))
        #expect(!hidden.announces)
        #expect(hidden.deadline == nil)
        #expect(timer == ShellSnackBarTimer())
        let again = timer.plan(for: key(), at: start + .seconds(2))
        #expect(again.announces)
        #expect(again.deadline == start + .seconds(6))
    }
}
