#if canImport(AppKit)
import AppKit
import SwiftUI
import Testing
@testable import M3EUIKit

/// A view live in a window on the Mac, for what only a live view does:
/// scroll, and take clicks. (`ImageRenderer` draws no scroll view.)
@MainActor
final class ControlsWindow {
    private let window: NSWindow

    init(_ view: some View, size: CGSize) {
        let host = NSHostingView(rootView: view.m3eTheme(themeMode: .light))
        host.frame = CGRect(origin: .zero, size: size)
        window = NSWindow(contentRect: host.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = host
        window.orderFrontRegardless()
        host.layoutSubtreeIfNeeded()
        settle()
    }

    /// Runs the main run loop a while, for the view to update, scroll and
    /// finish animating.
    func settle(_ seconds: Double = 0.4) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    /// How far each scroll view in the window is scrolled from its leading
    /// edge, and the furthest it can be.
    var scrolls: [(offset: CGFloat, end: CGFloat)] {
        var found: [(CGFloat, CGFloat)] = []
        func look(in view: NSView) {
            if let scrollView = view as? NSScrollView {
                let visible = scrollView.contentView.bounds
                let content = scrollView.documentView?.frame.width ?? visible.width
                found.append((visible.minX, max(0, content - visible.width)))
            }
            view.subviews.forEach(look)
        }
        window.contentView.map(look)
        return found
    }

    /// A click at `point`, from the window's top left.
    ///
    /// An AppKit button (behind some of SwiftUI's button styles on the Mac)
    /// tracks a press in a loop of its own, which runs the run loop in its
    /// event-tracking mode until the mouse comes up: a timer in that mode
    /// alone hands it the mouse-up, or the loop would wait for it for ever.
    /// A view that tracks no press gets the mouse-up as it got the
    /// mouse-down.
    func click(at point: CGPoint) {
        let height = window.contentView?.bounds.height ?? 0
        let location = CGPoint(x: point.x, y: height - point.y)
        let windowNumber = window.windowNumber
        @Sendable func event(_ type: NSEvent.EventType) -> NSEvent? {
            NSEvent.mouseEvent(
                with: type, location: location, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: windowNumber,
                context: nil, eventNumber: 0, clickCount: 1, pressure: 1
            )
        }
        guard let down = event(.leftMouseDown), let up = event(.leftMouseUp) else { return }
        let tracked = ControlsTapCount()
        let release = Timer(timeInterval: 0.05, repeats: false) { _ in
            MainActor.assumeIsolated {
                tracked.value += 1
                if let up = event(.leftMouseUp) {
                    NSApplication.shared.postEvent(up, atStart: false)
                }
            }
        }
        RunLoop.main.add(release, forMode: .eventTracking)
        window.sendEvent(down)
        release.invalidate()
        settle(0.05)
        if tracked.value == 0 {
            window.sendEvent(up)
        }
        settle(0.2)
    }

    func close() { window.close() }
}

/// What a test changes in a live view.
@MainActor
@Observable
private final class ControlsWindowState {
    var selection: Int
    var width: CGFloat
    init(selection: Int, width: CGFloat) {
        self.selection = selection
        self.width = width
    }
}

/// How many times a test's view was tapped.
@MainActor
final class ControlsTapCount {
    var value = 0
}

/// The segmented control on `state`, as wide as it says.
private struct ControlsLiveSegments: View {
    @Bindable var state: ControlsWindowState
    var items = Self.periods
    var scrollable = false

    /// Six segments, too many for 220 points side by side.
    static let periods = [
        M3EPillSegmentItem("Day", value: 1), M3EPillSegmentItem("Week", value: 2),
        M3EPillSegmentItem("Month", value: 3), M3EPillSegmentItem("Quarter", value: 4),
        M3EPillSegmentItem("Year", value: 5), M3EPillSegmentItem("All time", value: 6),
    ]

    var body: some View {
        M3EPillSegmentedControl(selection: $state.selection, items: items, scrollable: scrollable)
            .frame(width: state.width)
    }
}

@MainActor
@Suite("Controls: live in a window", .serialized)
struct ControlsWindowTests {
    /// The one scroll view's offset and end in `window`.
    private func scroll(_ window: ControlsWindow) throws -> (offset: CGFloat, end: CGFloat) {
        let scrolls = window.scrolls
        try #require(scrolls.count == 1, "\(scrolls.count) scroll views")
        return scrolls[0]
    }

    @Test("Segments that scroll open on the selection, centred where they can be")
    func opensOnSelection() throws {
        for (selection, place) in [(1, "start"), (4, "middle"), (6, "end")] {
            let state = ControlsWindowState(selection: selection, width: 220)
            let window = ControlsWindow(ControlsLiveSegments(state: state), size: CGSize(width: 240, height: 60))
            defer { window.close() }
            let scroll = try scroll(window)
            #expect(scroll.end > 0)
            switch place {
            case "start": #expect(scroll.offset == 0)
            case "middle": #expect(scroll.offset > 0 && scroll.offset < scroll.end, "\(scroll)")
            default: #expect(scroll.offset == scroll.end, "\(scroll)")
            }
        }
    }

    @Test("Segments that scroll follow the selection")
    func followsSelection() throws {
        let state = ControlsWindowState(selection: 1, width: 220)
        let window = ControlsWindow(ControlsLiveSegments(state: state), size: CGSize(width: 240, height: 60))
        defer { window.close() }
        #expect(try scroll(window).offset == 0)
        state.selection = 6
        window.settle()
        let scroll = try scroll(window)
        #expect(scroll.offset == scroll.end && scroll.end > 0, "\(scroll)")
    }

    @Test("A scrollable control opens on the selection too")
    func scrollableOpensOnSelection() throws {
        let state = ControlsWindowState(selection: 6, width: 220)
        let window = ControlsWindow(
            ControlsLiveSegments(state: state, scrollable: true), size: CGSize(width: 240, height: 60)
        )
        defer { window.close() }
        let scroll = try scroll(window)
        #expect(scroll.offset == scroll.end && scroll.end > 0, "\(scroll)")
    }

    @Test("Narrowed until its segments scroll, the control shows the selection")
    func narrowedOntoSelection() throws {
        let state = ControlsWindowState(selection: 6, width: 700)
        let window = ControlsWindow(ControlsLiveSegments(state: state), size: CGSize(width: 720, height: 60))
        defer { window.close() }
        state.width = 220
        window.settle()
        let scroll = try scroll(window)
        #expect(scroll.offset == scroll.end && scroll.end > 0, "\(scroll)")
    }

    /// The taps `view`, centred in a 300-by-200 window, takes at each of
    /// `points`, one window each: what `count` reads after the click.
    private func taps(
        on view: (ControlsTapCount) -> some View,
        at points: [CGPoint]
    ) -> [Int] {
        points.map { point in
            let count = ControlsTapCount()
            let window = ControlsWindow(view(count).frame(width: 300, height: 200), size: CGSize(width: 300, height: 200))
            defer { window.close() }
            window.click(at: point)
            return count.value
        }
    }

    /// The size `view` is drawn at, in points, in the kit's theme.
    private func drawnSize(_ view: some View) throws -> CGSize {
        let renderer = ImageRenderer(content: view.m3eTheme(themeMode: .light))
        return try #require(renderer.cgImage).size(scale: renderer.scale)
    }

    @Test("A state card's button takes taps 44 points high around its capsule, once each, and moves nothing")
    func cardButtonTarget() throws {
        // The capsule is drawn at its own size, and takes only that in the
        // layout: under 44 points high (24 on the Mac). It is in the middle
        // of the window.
        let height = try drawnSize(ControlsCardButton(title: Text(verbatim: "Retry")) {}).height
        #expect(height < 44)
        let half = height / 2
        let counts = taps(on: { count in ControlsCardButton(title: Text(verbatim: "Retry")) { count.value += 1 } }, at: [
            CGPoint(x: 150, y: 100),            // on the capsule
            CGPoint(x: 150, y: 100 + half + 3), // under it, within 22 points
            CGPoint(x: 150, y: 100 - half - 3), // over it
            CGPoint(x: 150, y: 100 + 24),       // past 22 points
        ])
        #expect(counts == [1, 1, 1, 0])

        // Disabled, around the capsule too.
        let disabled = taps(on: { count in
            ControlsCardButton(title: Text(verbatim: "Retry")) { count.value += 1 }.disabled(true)
        }, at: [CGPoint(x: 150, y: 100), CGPoint(x: 150, y: 100 + half + 3)])
        #expect(disabled == [0, 0])

        // To VoiceOver, still the one button.
        let host = AccessibilityHost(M3EErrorStateCard("Couldn't load", description: Text(verbatim: "Try again.")) {})
        #expect(host.allElements.filter { $0.role == "AXButton" }.map(\.label) == ["Retry"])
    }

    @Test("The inline error card's retry button takes taps 44 points high, without the card growing")
    func inlineCardTarget() throws {
        let card = { (count: ControlsTapCount) in
            M3EInlineErrorCard("Rates couldn't refresh.", retryTitle: "Retry") { count.value += 1 }
        }
        // 16 points of padding round the row, as high as its button's
        // capsule: the tap target takes no room.
        let height = try drawnSize(card(ControlsTapCount()).frame(width: 300)).height
        #expect(height < 16 + 44 + 16)
        let half = height / 2 - 16
        let counts = taps(on: card, at: [
            CGPoint(x: 300 - 16 - 10, y: 100),
            CGPoint(x: 300 - 16 - 10, y: 100 + half + 3),
            CGPoint(x: 300 - 16 - 10, y: 100 - half - 3),
        ])
        #expect(counts == [1, 1, 1])
    }

    @Test("Each segment takes taps across the track's whole height, its inset too, at least 44 points")
    func segmentTarget() throws {
        // The track is drawn 46 points high (a 40-point segment, 3 points
        // in), as before, in the middle of the window: from 77 to 123.
        let drawn = try drawnSize(M3EPillSegmentedControl(selection: .constant(1), items: [
            M3EPillSegmentItem("One", value: 1), M3EPillSegmentItem("Two", value: 2),
        ]).frame(width: 300))
        #expect(drawn.height == 46)
        for y: CGFloat in [77.5, 100, 122.5] {
            let state = ControlsWindowState(selection: 1, width: 300)
            let control = ControlsLiveSegments(state: state, items: [
                M3EPillSegmentItem("One", value: 1), M3EPillSegmentItem("Two", value: 2),
            ])
            let window = ControlsWindow(control.frame(width: 300, height: 200), size: CGSize(width: 300, height: 200))
            defer { window.close() }
            window.click(at: CGPoint(x: 225, y: y))
            #expect(state.selection == 2, "a click \(y - 77) points down the track")
        }
    }

    @Test("A loading confirm button takes taps, and passes none to what is beneath it")
    func loadingTakesTaps() {
        for isLoading in [false, true] {
            var beneath = 0
            var confirmed = 0
            let view = ZStack {
                Color.white.onTapGesture { beneath += 1 }
                M3EConfirmButton("Save", isLoading: isLoading) { confirmed += 1 }
                    .padding()
            }
            let window = ControlsWindow(view, size: CGSize(width: 300, height: 100))
            defer { window.close() }
            window.click(at: CGPoint(x: 150, y: 50))
            #expect(beneath == 0, "loading: \(isLoading)")
            #expect(confirmed == (isLoading ? 0 : 1), "loading: \(isLoading)")
        }
    }
}
#endif
