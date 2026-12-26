#if canImport(AppKit)
import AppKit
import SwiftUI
import Testing
@testable import M3EUIKit

/// A view live in a window on the Mac, for what only a live view does:
/// scroll, and take clicks. (`ImageRenderer` draws no scroll view.)
@MainActor
private final class ControlsWindow {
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
    func click(at point: CGPoint) {
        let height = window.contentView?.bounds.height ?? 0
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            let event = NSEvent.mouseEvent(
                with: type, location: CGPoint(x: point.x, y: height - point.y), modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                context: nil, eventNumber: 0, clickCount: 1, pressure: 1
            )
            event.map(window.sendEvent)
            settle(0.05)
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

/// The segmented control on `state`, as wide as it says.
private struct ControlsLiveSegments: View {
    @Bindable var state: ControlsWindowState
    var scrollable = false

    /// Six segments, too many for 220 points side by side.
    static let periods = [
        M3EPillSegmentItem("Day", value: 1), M3EPillSegmentItem("Week", value: 2),
        M3EPillSegmentItem("Month", value: 3), M3EPillSegmentItem("Quarter", value: 4),
        M3EPillSegmentItem("Year", value: 5), M3EPillSegmentItem("All time", value: 6),
    ]

    var body: some View {
        M3EPillSegmentedControl(selection: $state.selection, items: Self.periods, scrollable: scrollable)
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
