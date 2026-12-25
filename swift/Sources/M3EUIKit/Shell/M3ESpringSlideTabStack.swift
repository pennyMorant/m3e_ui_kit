import SwiftUI

extension EnvironmentValues {
    /// False in a page of ``M3ESpringSlideTabStack`` (or of the tab
    /// containers, ``M3EShellNavBar`` and the others) that is not the one
    /// shown, true everywhere else: the other kits' `LocalM3ETabActive`.
    /// Hidden pages stay alive; read it to pause their continuous
    /// animations.
    @Entry public var m3eTabActive: Bool = true

    /// In a page of ``M3ESpringSlideTabStack`` (or of the tab containers),
    /// the number of times its tab has been switched to: 0 in the tab shown
    /// first until it is switched back to, and outside a tab stack. It is
    /// counted again from 0 when the number of tabs changes. The other
    /// kits' `LocalM3ETabActivationTick`: a page can replay an entrance or a
    /// badge's pop when it changes.
    @Entry public var m3eTabActivationTick: Int = 0
}

/// Pages that slide in from the side with a spring as the current one
/// changes, each kept alive once it has been shown: the other kits'
/// `M3ESpringSlideTabStack`, with the same spring.
///
/// - Motion: a later page comes in from the trailing edge (the left in a
///   right-to-left layout), an earlier one from the leading edge, on a
///   spring of stiffness 340 and damping 30 (a damping ratio of about 0.81)
///   that overshoots a few points and settles. The page going out slides
///   the other way, fading to 55%, without bouncing back into view. Under
///   Reduce Motion a switch is immediate.
/// - Keep-alive: a page is built the first time it is shown and then kept,
///   with its state and scroll position, while other pages are shown. A
///   change in the number of tabs starts over: only the current page is
///   kept.
/// - Only the current page takes touches and is read by VoiceOver.
/// - Each page reads ``SwiftUICore/EnvironmentValues/m3eTabActive`` and
///   ``SwiftUICore/EnvironmentValues/m3eTabActivationTick`` for its tab.
///
/// The system tab bar (``M3EShellNavBar``) holds its own pages and switches
/// them at once, as iOS's tab bars do; this stack is for pages switched by
/// a control of the app's, such as a segmented control.
public struct M3ESpringSlideTabStack<TabContent: View>: View {
    private let currentIndex: Int
    private let tabCount: Int
    private let tabContent: (Int) -> TabContent

    @State private var state: ShellSlideState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// A stack of `tabCount` pages showing the one at `currentIndex`.
    ///
    /// - Parameters:
    ///   - currentIndex: the index of the page to show, clamped to
    ///     `0..<tabCount`. A change slides the new page in.
    ///   - tabCount: the number of pages. When 0 or less, nothing is drawn.
    ///   - tabContent: the page at the given index, filling the stack. It is
    ///     first called when the page is first shown.
    public init(
        currentIndex: Int,
        tabCount: Int,
        @ViewBuilder tabContent: @escaping (Int) -> TabContent
    ) {
        self.currentIndex = currentIndex
        self.tabCount = tabCount
        self.tabContent = tabContent
        self._state = State(initialValue: ShellSlideState(current: ShellTabs.clamped(currentIndex, count: tabCount)))
    }

    public var body: some View {
        if tabCount > 0 {
            let target = ShellTabs.clamped(currentIndex, count: tabCount)
            GeometryReader { proxy in
                ZStack {
                    ForEach(Array(0..<tabCount), id: \.self) { index in
                        if state.isBuilt(index) {
                            let isCurrent = index == state.current
                            tabContent(index)
                                .frame(width: proxy.size.width, height: proxy.size.height)
                                .modifier(ShellSlideEffect(
                                    phase: Double(state.switches),
                                    target: Double(state.switches),
                                    role: state.role(of: index),
                                    direction: state.direction,
                                    width: proxy.size.width
                                ))
                                .zIndex(isCurrent ? 1 : 0)
                                .allowsHitTesting(isCurrent)
                                .accessibilityHidden(!isCurrent)
                                .environment(\.m3eTabActive, isCurrent)
                                .environment(\.m3eTabActivationTick, state.activation.tick(for: index))
                        }
                    }
                }
            }
            .clipped()
            .onChange(of: target) { _, index in switchTo(index) }
            .onChange(of: tabCount) { _, count in
                state.reset(current: ShellTabs.clamped(currentIndex, count: count))
            }
        }
    }

    private func switchTo(_ index: Int) {
        if reduceMotion {
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) { _ = state.switchTo(index, animated: false) }
            return
        }
        // The new page is built first, hidden, and slides in from the next
        // update, so a page shown for the first time slides in too, as the
        // other kits' first frame of a switch is drawn from the old page.
        state.build(index)
        Task { @MainActor in
            guard state.current != index else { return }
            let switches = state.switches + 1
            withAnimation(ShellSlideState.spring, completionCriteria: .removed) {
                _ = state.switchTo(index, animated: true)
            } completion: {
                state.finishSwitch(switches)
            }
        }
    }
}

/// What a page of the stack is doing.
enum ShellSlideRole: Equatable {
    /// The current page, at rest.
    case current
    /// The current page, sliding in.
    case entering
    /// The previous page, sliding out.
    case exiting
    /// A page kept alive but not shown.
    case hidden
}

/// The stack's state: which page is shown, which is leaving, and which have
/// been built.
struct ShellSlideState: Equatable {
    /// The tab spring: the shared tokens' stiffness 340, damping 30, mass 1,
    /// starting at 0.4 of the way per second.
    static let spring = Animation.interpolatingSpring(
        mass: M3ETokens.motionTabSpringMass,
        stiffness: M3ETokens.motionTabSpringStiffness,
        damping: M3ETokens.motionTabSpringDamping,
        initialVelocity: M3ETokens.motionTabSpringInitialVelocity
    )

    /// The page shown.
    private(set) var current: Int
    /// The page sliding out, while a switch animates.
    private(set) var exiting: Int?
    /// 1 when the current page came from a later index, -1 from an earlier.
    private(set) var direction = 1
    /// The number of switches so far: the phase the slide animates.
    private(set) var switches = 0
    /// The pages built so far.
    private(set) var built: Set<Int>
    /// How many times each page has been switched to.
    private(set) var activation = ShellTabActivation()

    init(current: Int) {
        self.current = current
        self.built = [current]
    }

    func isBuilt(_ index: Int) -> Bool { built.contains(index) }

    func role(of index: Int) -> ShellSlideRole {
        if index == current { return exiting == nil ? .current : .entering }
        return index == exiting ? .exiting : .hidden
    }

    /// Builds the page at `index` without showing it.
    mutating func build(_ index: Int) { built.insert(index) }

    /// Shows the page at `index`, sliding when `animated`. Returns false
    /// when it is already shown.
    mutating func switchTo(_ index: Int, animated: Bool) -> Bool {
        guard index != current else { return false }
        built.insert(index)
        activation.activate(index)
        direction = index > current ? 1 : -1
        exiting = animated ? current : nil
        current = index
        switches += 1
        return true
    }

    /// Ends the slide of switch number `switches`, unless another has
    /// started since.
    mutating func finishSwitch(_ switches: Int) {
        if switches == self.switches { exiting = nil }
    }

    /// Starts over with the page at `current` alone, as when the number of
    /// tabs changes.
    mutating func reset(current: Int) {
        self.current = current
        exiting = nil
        built = [current]
        activation = ShellTabActivation()
    }
}

/// Where a page of the stack is drawn at each moment of a switch.
enum ShellSlideMath {
    /// The horizontal offset and opacity of a page in `role`, `progress` of
    /// the way through a switch (it passes 1 as the spring overshoots),
    /// with the new page coming from `direction` (1: the trailing side) in a
    /// stack `width` wide. The entering page is not clamped, so it
    /// overshoots and settles; the exiting page is, so it never comes back
    /// into view, and fades to 55%.
    static func frame(
        role: ShellSlideRole,
        progress: Double,
        direction: Int,
        width: CGFloat
    ) -> (offset: CGFloat, opacity: Double) {
        let sign = CGFloat(direction)
        switch role {
        case .current:
            return (0, 1)
        case .entering:
            return (sign * CGFloat(1 - progress) * width, 1)
        case .exiting:
            let exit = min(max(progress, 0), 1)
            let opacity = min(max(1 - exit * M3ETokens.motionTabSpringExitFadeFactor, 0), 1)
            return (-sign * CGFloat(exit) * width, opacity)
        case .hidden:
            return (0, 0)
        }
    }
}

/// Draws a page at the slide's animated phase. `phase` runs from the last
/// switch's count to `target` as the spring plays, so the progress is
/// `1 - (target - phase)`.
private struct ShellSlideEffect: ViewModifier, Animatable {
    var phase: Double
    let target: Double
    let role: ShellSlideRole
    let direction: Int
    let width: CGFloat

    nonisolated var animatableData: Double {
        get { phase }
        set { phase = newValue }
    }

    func body(content: Content) -> some View {
        let frame = ShellSlideMath.frame(role: role, progress: 1 - (target - phase), direction: direction, width: width)
        // Offset and opacity follow the phase frame by frame. The switch that
        // changes the page's role must not animate them a second time; other
        // updates (the page's own animations) keep their transactions.
        content
            .offset(x: frame.offset)
            .opacity(frame.opacity)
            .transaction(value: role) { $0.animation = nil }
    }
}

private struct SlideTabStackPreview: View {
    @State private var index = 0
    private let colors: [Color] = [.blue, .green, .orange]

    var body: some View {
        VStack(spacing: 16) {
            Picker(selection: $index) {
                ForEach(0..<3) { Text(verbatim: "Tab \($0 + 1)").tag($0) }
            } label: {
                Text(verbatim: "Tab")
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            M3ESpringSlideTabStack(currentIndex: index, tabCount: 3) { tab in
                List(0..<20, id: \.self) { row in
                    Text(verbatim: "Tab \(tab + 1), row \(row)")
                }
                .tint(colors[tab])
            }
        }
    }
}

#Preview("Spring slide tab stack") {
    SlideTabStackPreview()
        .m3eTheme()
}

#Preview("Spring slide tab stack, dark") {
    SlideTabStackPreview()
        .m3eTheme(themeMode: .dark)
}
