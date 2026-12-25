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

    @Test("Picking another tab plays a selection haptic; the current one plays none")
    func pickHaptic() {
        let log = ShellLog()
        let haptics = log.haptics()
        #expect(ShellTabs.commit(1, current: 1, haptics: haptics) == false)
        #expect(log.events.isEmpty)
        #expect(ShellTabs.commit(2, current: 1, haptics: haptics))
        #expect(log.events == ["haptic selection"])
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
        let state = ShellSlideState(current: 1)
        #expect(state.built == [1])
        #expect(state.role(of: 1) == .current)
        #expect(state.role(of: 0) == .hidden)
        #expect(state.activation.tick(for: 1) == 0)
    }

    @Test("A switch builds the new page, slides it in, and slides the old one out")
    func animatedSwitch() {
        var state = ShellSlideState(current: 0)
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
        var state = ShellSlideState(current: 0)
        let switched = state.switchTo(1, animated: false)
        #expect(switched)
        #expect(state.exiting == nil)
        #expect(state.role(of: 1) == .current)
        #expect(state.role(of: 0) == .hidden)
    }

    @Test("Switching to the current page does nothing")
    func sameIndex() {
        var state = ShellSlideState(current: 1)
        let switched = state.switchTo(1, animated: true)
        #expect(!switched)
        #expect(state.switches == 0)
    }

    @Test("A page can be built before it is shown")
    func build() {
        var state = ShellSlideState(current: 0)
        state.build(2)
        #expect(state.isBuilt(2))
        #expect(state.role(of: 2) == .hidden)
    }

    @Test("A change in the number of tabs starts over with the current page")
    func reset() {
        var state = ShellSlideState(current: 0)
        _ = state.switchTo(2, animated: true)
        state.reset(current: 1)
        #expect(state.current == 1)
        #expect(state.exiting == nil)
        #expect(state.built == [1])
        #expect(state.activation.tick(for: 2) == 0)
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
