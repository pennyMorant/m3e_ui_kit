#if canImport(AppKit)
import AppKit
#endif
import CoreGraphics
import SwiftUI
import Testing
@testable import M3EUIKit

/// Where ``M3ECarousel``'s items are, against Compose's carousels, and where
/// a drag of it ends.
@Suite("Carousel")
struct CarouselTests {
    /// What Compose's own code gives (material3 1.5.0): where it is scrolled
    /// to, the item, how much of it shows, and how far it is moved.
    struct Case: Sendable {
        let variant: String
        let space: CGFloat, spacing: CGFloat, padding: CGFloat, width: CGFloat
        let count: Int
        let size: CGFloat
        let at: [(CGFloat, Int, CGFloat, CGFloat)]

        var strategy: CarouselStrategy? {
            let lines = switch variant {
            case "multiBrowse":
                CarouselKeylines.multiBrowse(space: space, spacing: spacing, preferred: width, count: count)
            case "hero":
                CarouselKeylines.hero(space: space, spacing: spacing, preferred: width == 0 ? nil : width, count: count)
            default:
                CarouselKeylines.uncontained(space: space, spacing: spacing, size: width)
            }
            return CarouselStrategy(lines, space: space, spacing: spacing, padding: padding, count: count)
        }
    }

    @Test("An item's caption fades as it narrows, and stays where all are the same size")
    func shownFraction() throws {
        let browse = try #require(CarouselStrategy(
            CarouselKeylines.multiBrowse(space: 380, spacing: 8, preferred: 186, count: 10),
            space: 380, spacing: 8, padding: 0, count: 10
        ))
        #expect(browse.shownFraction(of: browse.itemSize) == 1)
        #expect(browse.shownFraction(of: browse.minItemSize) == 0)
        let same = try #require(CarouselStrategy(
            CarouselKeylines.uncontained(space: 380, spacing: 8, size: 186),
            space: 380, spacing: 8, padding: 0, count: 10
        ))
        #expect(same.shownFraction(of: 186) == 1)
    }

    static let compose = [
        Case(variant: "multiBrowse", space: 380, spacing: 8, padding: 0, width: 186, count: 10, size: 186.0, at: [
            (0.0, 3, 10.0, -282.0),
            (129.33, 0, 68.67, 58.67),
            (129.33, 7, 10.0, -864.0),
            (258.67, 4, 25.33, -231.0),
            (388.0, 1, 10.0, 88.0),
            (388.0, 8, 10.0, -805.8),
            (517.33, 5, 40.67, -180.0),
            (646.67, 2, 10.0, 146.2)
        ]),
        Case(variant: "multiBrowse", space: 412, spacing: 8, padding: 16, width: 186, count: 5, size: 178.0, at: [
            (0.0, 3, 4.67, -224.67),
            (85.0, 0, 101.23, 38.39),
            (127.5, 2, 134.6, -21.7),
            (170.0, 4, 10.0, -236.4),
            (255.0, 1, 115.68, 31.16),
            (297.5, 3, 122.73, -27.64),
            (382.5, 0, 9.59, 261.32),
            (425.0, 2, 122.95, 25.48)
        ]),
        Case(variant: "hero", space: 380, spacing: 8, padding: 0, width: 0, count: 5, size: 284.0, at: [
            (0.0, 3, 10.0, -625.0),
            (178.67, 0, 105.33, 89.33),
            (268.0, 2, 60.05, -111.97),
            (357.33, 4, 10.0, -541.8),
            (536.0, 1, 40.0, 122.0),
            (625.33, 3, 114.65, -84.68),
            (804.0, 0, 10.0, 622.2),
            (893.33, 2, 40.0, 187.33)
        ]),
        Case(variant: "hero", space: 600, spacing: 0, padding: 16, width: 250, count: 10, size: 250.0, at: [
            (0.0, 3, 46.0, -298.0),
            (158.33, 0, 90.83, 82.08),
            (158.33, 7, 9.17, -1030.27),
            (316.67, 4, 28.67, -217.33),
            (475.0, 1, 46.0, 122.0),
            (475.0, 8, 10.0, -972.5),
            (633.33, 5, 39.33, -158.67),
            (791.67, 2, 35.33, 180.67)
        ]),
        Case(variant: "uncontained", space: 361, spacing: 8, padding: 0, width: 186, count: 5, size: 194.0, at: [
            (0.0, 3, 10.0, -273.8),
            (106.83, 0, 142.7, 25.65),
            (160.25, 2, 155.97, -19.01),
            (213.67, 4, 10.0, -263.3),
            (320.5, 1, 137.1, 28.45),
            (373.92, 3, 166.6, -13.7),
            (480.75, 0, 97.0, 324.38),
            (534.17, 2, 131.49, 31.25)
        ]),
    ]

    @Test("The items are where Compose has them", arguments: compose)
    func matchesCompose(_ c: Case) throws {
        let strategy = try #require(c.strategy)
        #expect(abs(strategy.itemSize - c.size) < 0.05)
        for (scroll, index, size, shift) in c.at {
            let item = strategy.item(index, at: scroll)
            #expect(abs(item.size - size) < 0.1)
            #expect(abs(item.shift - shift) < 0.1)
        }
    }

    @Test("No room, and no items, are no carousel")
    func empty() {
        #expect(CarouselStrategy([], space: 0, spacing: 8, padding: 0, count: 5) == nil)
        let lines = CarouselKeylines.hero(space: 380, spacing: 8, preferred: nil, count: 0)
        #expect(CarouselStrategy(lines, space: 380, spacing: 8, padding: 0, count: 0) == nil)
        for count in 1...4 {
            let few = CarouselKeylines.multiBrowse(space: 60, spacing: 8, preferred: 186, count: count)
            #expect(CarouselStrategy(few, space: 60, spacing: 8, padding: 0, count: count) != nil)
        }
    }

    @Test("A drag ends one item on at most")
    func rests() throws {
        let lines = CarouselKeylines.hero(space: 380, spacing: 8, preferred: nil, count: 8)
        let strategy = try #require(CarouselStrategy(lines, space: 380, spacing: 8, padding: 0, count: 8))
        #expect(strategy.snap(0) == 0)
        #expect(strategy.snap(7) == strategy.maxScroll)
        let start = strategy.snap(2)
        #expect(strategy.rest(from: start, projected: start + 2000, velocity: 3000) == strategy.snap(3))
        #expect(strategy.rest(from: start, projected: start - 2000, velocity: -3000) == strategy.snap(1))
        // A flick that would not reach it goes there; a slow drag goes back.
        #expect(strategy.rest(from: start, projected: start + 40, velocity: 200) == strategy.snap(3))
        #expect(strategy.rest(from: start, projected: start + 40, velocity: 10) == start)
        #expect(strategy.rest(from: 0, projected: -300, velocity: -900) == 0)
    }
}

#if canImport(AppKit)
private struct Album: Identifiable {
    let id: Int
}

@MainActor @Observable
private final class CarouselModel {
    var album = 4
    var count = 8
    var width: CGFloat = 380
}

private struct CarouselHost: View {
    @Bindable var model: CarouselModel

    var body: some View {
        M3ECarousel((0..<model.count).map(Album.init), style: .hero, selection: $model.album) { _ in Color.blue }
            .frame(width: model.width, height: 100)
    }
}

@Suite("Carousel, live") @MainActor
struct CarouselLiveTests {
    @Test("It goes to the selection, and stays with it as it is laid out anew")
    func follows() throws {
        func snap(_ index: Int, _ width: CGFloat) throws -> CGFloat {
            let lines = CarouselKeylines.hero(space: width, spacing: 8, preferred: nil, count: 8)
            return try #require(CarouselStrategy(lines, space: width, spacing: 8, padding: 0, count: 8)).snap(index)
        }
        let model = CarouselModel()
        let window = ControlsWindow(CarouselHost(model: model), size: CGSize(width: 400, height: 120))
        #expect(try window.scrolls.first?.offset == snap(4, 380))
        model.width = 300
        window.settle()
        #expect(try window.scrolls.first?.offset == snap(4, 300))
        model.count = 0
        window.settle()
        model.count = 8
        window.settle()
        #expect(try window.scrolls.first?.offset == snap(4, 300))
        model.album = 6
        window.settle(1)
        #expect(try window.scrolls.first?.offset == snap(6, 300))
        #expect(model.album == 6)
    }
}
#endif

@Suite("Range slider")
struct RangeSliderTests {
    @Test("A knob stops at the other one, and on the stops")
    func moves() {
        let range = 100.0...300.0
        #expect(RangeSliderMath.moved(range, .lower, to: 154, in: 0...500, step: 10) == 150...300)
        #expect(RangeSliderMath.moved(range, .lower, to: 420, in: 0...500, step: 10) == 300...300)
        #expect(RangeSliderMath.moved(range, .upper, to: 20, in: 0...500, step: nil) == 100...100)
        #expect(RangeSliderMath.moved(range, .upper, to: 900, in: 0...500, step: nil) == 100...500)
    }

    @Test("A range out of the bounds shows within them")
    func shown() {
        #expect(RangeSliderMath.shown(-5...900, in: 0...500, step: 100) == 0...500)
        #expect(RangeSliderMath.shown(140...160, in: 0...500, step: 100) == 100...200)
        #expect(RangeSliderMath.shown(3...4, in: 7...7, step: 1) == 7...7)
    }

    @Test("VoiceOver moves a knob a stop, or a tenth")
    func adjusts() {
        #expect(RangeSliderMath.adjusted(2...8, .lower, by: 1, in: 0...10, step: 2) == 4...8)
        #expect(RangeSliderMath.adjusted(2...8, .upper, by: -1, in: 0...20, step: nil) == 2...6)
        #expect(RangeSliderMath.adjusted(7...7, .upper, by: 1, in: 7...7, step: 1) == 7...7)
    }

    @Test("Of two knobs in one place the one that can go is moved")
    func takes() {
        #expect(RangeSliderMath.knob(.lower, moved: 0, gap: 120) == .lower)
        #expect(RangeSliderMath.knob(.upper, moved: -9, gap: 120) == .upper)
        #expect(RangeSliderMath.knob(.upper, moved: 0, gap: 0) == nil)
        #expect(RangeSliderMath.knob(.upper, moved: -2, gap: 0) == .lower)
        #expect(RangeSliderMath.knob(.lower, moved: 2, gap: 0) == .upper)
    }

    @Test("The knobs are named in the app's language")
    func names() {
        #expect(RangeSliderMath.name(.lower, in: Locale(identifier: "en_US")) == "Range start")
        #expect(RangeSliderMath.name(.upper, in: Locale(identifier: "zh_CN")) == "范围终点")
        #expect(RangeSliderMath.name(.upper, in: Locale(identifier: "zh_TW")) == "範圍終點")
    }
}

#if canImport(AppKit)
@MainActor @Observable
private final class SliderModel {
    var range = 100.0...350.0
}

private struct SliderHost: View {
    @Bindable var model: SliderModel
    var direction = LayoutDirection.leftToRight

    var body: some View {
        M3ERangeSlider("Price", range: $model.range, in: 0...500, step: 10) { "$\(Int($0))" }
            .frame(width: 380)
            .environment(\.layoutDirection, direction)
    }
}

/// What only a live slider does: take the mouse, and VoiceOver.
@Suite("Range slider, live") @MainActor
struct RangeSliderLiveTests {
    /// Drags the slider's lower knob a tenth of its way to the right.
    private func drag(_ direction: LayoutDirection) -> ClosedRange<Double> {
        let model = SliderModel()
        let host = NSHostingView(rootView: SliderHost(model: model, direction: direction))
        host.frame = CGRect(x: 0, y: 0, width: 380, height: 60)
        let window = NSWindow(contentRect: host.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = host
        window.orderFrontRegardless()
        func settle(_ seconds: Double) { RunLoop.main.run(until: Date().addingTimeInterval(seconds)) }
        func mouse(_ type: NSEvent.EventType, _ x: CGFloat) {
            let event = NSEvent.mouseEvent(
                with: type, location: CGPoint(x: x, y: 30), modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                context: nil, eventNumber: 0, clickCount: 1, pressure: 1
            )
            event.map(window.sendEvent)
            settle(0.03)
        }
        settle(0.4)
        // The knobs are 38 wide: their middles go 342 of the 380.
        let knob: CGFloat = direction == .leftToRight ? 19 + 34.2 * 2 : 380 - 19 - 34.2 * 2
        mouse(.leftMouseDown, knob)
        for step in 1...10 { mouse(.leftMouseDragged, knob + 3.42 * CGFloat(step)) }
        mouse(.leftMouseUp, knob + 34.2)
        window.close()
        return model.range
    }

    @Test("A knob follows the finger, in either direction")
    func follows() {
        #expect(drag(.leftToRight) == 150...350)
        #expect(drag(.rightToLeft) == 50...350)
    }

    @Test("A touch alone changes nothing")
    func touches() {
        let model = SliderModel()
        model.range = 103...347
        let window = ControlsWindow(SliderHost(model: model), size: CGSize(width: 380, height: 60))
        window.click(at: CGPoint(x: 19 + 34.2 * 2, y: 30))
        #expect(model.range == 103...347)
    }

    @Test("VoiceOver finds two knobs with their values")
    func reads() {
        let host = AccessibilityHost(SliderHost(model: SliderModel()))
        let knobs = host.allElements.filter { $0.label == "Range start" || $0.label == "Range end" }
        #expect(knobs.count == 2)
        #expect(knobs.map(\.value) == ["$100", "$350"])
    }
}
#endif
