#if os(macOS)
import AppKit
import SwiftUI
import Testing
@testable import M3EUIKit

// The shell's views in a real window on the Mac, driven through their
// inputs: what only a live view graph shows, such as state kept across
// updates, `onChange`, and tasks that stop and start again as a page
// leaves the screen and comes back.

// MARK: - Helpers

/// A window showing `view`, laid out and drawn once things have settled.
@MainActor
private func host<V: View>(_ view: V) async -> NSWindow {
    let hosting = NSHostingView(rootView: view.frame(width: 300, height: 300))
    hosting.frame = CGRect(x: 0, y: 0, width: 300, height: 300)
    let window = NSWindow(
        contentRect: CGRect(x: 0, y: 0, width: 300, height: 300),
        styleMask: .borderless,
        backing: .buffered,
        defer: false
    )
    window.isReleasedWhenClosed = false
    window.contentView = hosting
    window.orderFrontRegardless()
    await pump(for: .milliseconds(200))
    return window
}

/// Lays out and draws the windows, and lets tasks run, for `duration`.
@MainActor
private func pump(for duration: Duration) async {
    await pump(until: ContinuousClock.now + duration)
}

/// Lays out and draws the windows, and lets tasks run, until `deadline`.
@MainActor
private func pump(until deadline: ContinuousClock.Instant) async {
    repeat {
        for window in NSApplication.shared.windows {
            window.contentView?.layoutSubtreeIfNeeded()
            window.displayIfNeeded()
        }
        try? await Task.sleep(for: .milliseconds(10))
    } while ContinuousClock.now < deadline
}

/// The tabs' inputs, and what each page has seen.
@MainActor
@Observable
private final class HostedTabs {
    var index: Int
    var count: Int
    var active: [Int: Bool] = [:]
    var ticks: [Int: Int] = [:]
    var appeared: [Int] = []

    init(index: Int, count: Int) {
        self.index = index
        self.count = count
    }
}

/// A page that reports whether it is shown and its activation tick.
private struct HostedTabProbe: View {
    let index: Int
    let tabs: HostedTabs

    @Environment(\.m3eTabActive) private var active
    @Environment(\.m3eTabActivationTick) private var tick

    var body: some View {
        Color.clear
            .onAppear { tabs.appeared.append(index) }
            .onChange(of: active, initial: true) { _, value in tabs.active[index] = value }
            .onChange(of: tick, initial: true) { _, value in tabs.ticks[index] = value }
    }
}

private struct HostedSlideStack: View {
    let tabs: HostedTabs

    var body: some View {
        M3ESpringSlideTabStack(currentIndex: tabs.index, tabCount: tabs.count) { index in
            HostedTabProbe(index: index, tabs: tabs)
        }
    }
}

private let hostedDestinations = [
    M3ENavDestination("Home", systemImage: "house"),
    M3ENavDestination("Ledger", systemImage: "list.bullet.rectangle"),
    M3ENavDestination("Settings", systemImage: "gearshape"),
]

private struct HostedNavBar: View {
    @Bindable var tabs: HostedTabs

    var body: some View {
        M3EShellNavBar(selection: $tabs.index, destinations: Array(hostedDestinations.prefix(tabs.count))) { index in
            HostedTabProbe(index: index, tabs: tabs)
        }
    }
}

@MainActor
@Observable
private final class HostedSnack {
    var tab = 0
    var isPresented = false
}

/// A snack bar on the first of two tabs.
private struct HostedSnackBar: View {
    @Bindable var snack: HostedSnack
    let duration: Duration

    var body: some View {
        M3EShellNavBar(selection: $snack.tab, destinations: Array(hostedDestinations.prefix(2))) { index in
            if index == 0 {
                Color.clear
                    .m3eFloatingSnackBar(isPresented: $snack.isPresented, message: "Entry deleted", duration: duration)
            } else {
                Color.clear
            }
        }
    }
}

// MARK: - Tests

/// One at a time: each puts a window on screen and waits on it.
@MainActor
@Suite("Shell: views in a window", .serialized)
struct ShellHostedTests {
    // MARK: Spring slide tab stack

    @Test("Tabs that arrive later show the page at currentIndex, and only it")
    func slideTabsArriveLater() async {
        let tabs = HostedTabs(index: 2, count: 0)
        let window = await host(HostedSlideStack(tabs: tabs))
        defer { window.close() }
        #expect(tabs.appeared.isEmpty)

        tabs.count = 3
        await pump(for: .milliseconds(300))
        #expect(tabs.active[2] == true)
        #expect(tabs.appeared == [2], "no other page is built, not even for a frame")
    }

    @Test("Tabs that go and come back start over at currentIndex")
    func slideTabsComeBack() async {
        let tabs = HostedTabs(index: 2, count: 3)
        let window = await host(HostedSlideStack(tabs: tabs))
        defer { window.close() }
        tabs.index = 0
        await pump(for: .milliseconds(300))
        tabs.index = 2
        await pump(for: .milliseconds(300))
        #expect(tabs.ticks[2] == 1)

        tabs.count = 0
        await pump(for: .milliseconds(100))
        tabs.index = 1
        await pump(for: .milliseconds(100))
        tabs.count = 3
        await pump(for: .milliseconds(300))
        #expect(tabs.active[1] == true)
        #expect(tabs.ticks[1] == 0, "counted from 0 again")
        #expect(tabs.appeared.last == 1)
    }

    // Whether the stack sees a second switch before its first slide starts
    // is up to SwiftUI: here the first slide starts a run-loop turn after
    // the switch, and macOS 26's SwiftUI may pass the second switch on a
    // turn later still. So these two check where the stack ends, on any
    // system; that switches made before a slide starts make one slide, to
    // the last, is ShellSlideState's to test.
    @Test("Switched there and back at once, the stack ends where it started")
    func slideThereAndBack() async {
        let tabs = HostedTabs(index: 0, count: 3)
        let window = await host(HostedSlideStack(tabs: tabs))
        defer { window.close() }
        tabs.index = 1
        window.contentView?.layoutSubtreeIfNeeded()
        tabs.index = 0
        window.contentView?.layoutSubtreeIfNeeded()
        await pump(for: .milliseconds(400))
        #expect(tabs.active[0] == true)
        #expect(tabs.active[1] != true)
    }

    @Test("Switched twice at once, the stack ends on the last, switched to once")
    func slideTwiceQuickly() async {
        let tabs = HostedTabs(index: 0, count: 3)
        let window = await host(HostedSlideStack(tabs: tabs))
        defer { window.close() }
        tabs.index = 1
        window.contentView?.layoutSubtreeIfNeeded()
        tabs.index = 2
        window.contentView?.layoutSubtreeIfNeeded()
        await pump(for: .milliseconds(400))
        #expect(tabs.active[2] == true)
        #expect(tabs.active[1] != true)
        #expect(tabs.ticks[2] == 1)
    }

    // MARK: Tab containers

    @Test("The nav bar's tabs that go and come back count their switches from 0 again")
    func navBarTabsComeBack() async {
        let tabs = HostedTabs(index: 0, count: 3)
        let window = await host(HostedNavBar(tabs: tabs))
        defer { window.close() }
        tabs.index = 1
        await pump(for: .milliseconds(150))
        tabs.index = 0
        await pump(for: .milliseconds(150))
        tabs.index = 1
        await pump(for: .milliseconds(150))
        #expect(tabs.ticks[1] == 2)

        tabs.count = 0
        await pump(for: .milliseconds(150))
        tabs.count = 3
        await pump(for: .milliseconds(200))
        #expect(tabs.active[1] == true)
        #expect(tabs.ticks[1] == 0, "counted from 0 again")

        tabs.index = 0
        await pump(for: .milliseconds(150))
        #expect(tabs.ticks[0] == 1)
    }

    // MARK: Floating snack bar

    @Test("Its page off screen past its duration, the snack bar has left when the page comes back")
    func snackBarExpiresOffScreen() async {
        let snack = HostedSnack()
        let window = await host(HostedSnackBar(snack: snack, duration: .milliseconds(400)))
        defer { window.close() }
        let shown = ContinuousClock.now
        snack.isPresented = true
        await pump(until: shown + .milliseconds(100))
        snack.tab = 1
        await pump(until: shown + .milliseconds(700))
        snack.tab = 0
        await pump(until: shown + .milliseconds(850))
        #expect(snack.isPresented == false, "a 0.4 s snack bar still showing 0.85 s after it appeared")
    }

    @Test("Its page back before its duration, the snack bar stays only for the time left")
    func snackBarTimeLeft() async {
        let snack = HostedSnack()
        let window = await host(HostedSnackBar(snack: snack, duration: .seconds(1)))
        defer { window.close() }
        let shown = ContinuousClock.now
        snack.isPresented = true
        await pump(until: shown + .milliseconds(100))
        snack.tab = 1
        await pump(until: shown + .milliseconds(600))
        snack.tab = 0
        await pump(until: shown + .milliseconds(750))
        #expect(snack.isPresented, "still within its second")
        await pump(until: shown + .milliseconds(1250))
        #expect(snack.isPresented == false, "a 1 s snack bar still showing 1.25 s after it appeared")
    }
}
#endif
