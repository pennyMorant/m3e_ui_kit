import Foundation
import SwiftUI
import Synchronization
import Testing
@testable import M3EUIKit

// The display primitives: M3ECurrencyText, M3EPressableCard,
// M3EStaggeredEntrance, M3EStatBentoCard, M3ECapsuleBarChart,
// M3EAnimatedRingProgress, M3EGappedLinearProgress, M3EPulseBox,
// M3EPageSkeleton, M3EAppLoadingScreen and M3EDashedVerticalLine.

@Suite("Currency text: where the cents are")
struct DisplayCurrencyTextTests {
    @Test("Foundation's currency format, cut at its fraction, in each locale")
    func currencyParts() {
        let usd = DisplayAmountParts.currency(1240.5, code: "USD", locale: Locale(identifier: "en_US"))
        #expect(usd == DisplayAmountParts(lead: "$1,240", fraction: ".50"))

        let cny = DisplayAmountParts.currency(1240.5, code: "CNY", locale: Locale(identifier: "zh_CN"))
        #expect(cny == DisplayAmountParts(lead: "¥1,240", fraction: ".50"))

        // The fraction is dimmed where the locale puts it: before the symbol.
        let eur = DisplayAmountParts.currency(1240.5, code: "EUR", locale: Locale(identifier: "de_DE"))
        #expect(eur.lead == "1.240")
        #expect(eur.fraction == ",50")
        #expect(eur.trail.hasSuffix("€"))
        #expect(eur.string == Decimal(1240.5).formatted(.currency(code: "EUR").locale(Locale(identifier: "de_DE"))))

        // A currency without minor units has nothing to dim.
        let jpy = DisplayAmountParts.currency(1240, code: "JPY", locale: Locale(identifier: "ja_JP"))
        #expect(jpy.fraction.isEmpty)
        #expect(jpy.trail.isEmpty)
        #expect(jpy.lead.hasSuffix("1,240"))

        let loss = DisplayAmountParts.currency(-3.25, code: "USD", locale: Locale(identifier: "en_US"))
        #expect(loss == DisplayAmountParts(lead: "-$3", fraction: ".25"))
    }

    @Test("Text formatted elsewhere: a two-digit fraction that ends it, as the other kits cut it", arguments: [
        ("$1,240.50", "$1,240", ".50"),
        ("1.240,50", "1.240", ",50"),
        ("12", "12", ""),
        ("$1.5", "$1.5", ""),
        ("1.240,50 €", "1.240,50 €", ""),
        ("", "", ""),
    ])
    func formattedParts(formatted: String, lead: String, fraction: String) {
        let parts = DisplayAmountParts(formatted: formatted)
        #expect(parts == DisplayAmountParts(lead: lead, fraction: fraction))
        #expect(parts.string == formatted)
    }

    @Test("The digits roll over the kit's currency-switch moment; a figure shrinks rather than being cut")
    func motionAndFit() {
        #expect(M3ETokens.motionCurrencySwitchMs == 220)
        #expect(DisplayAmountParts.minimumScaleFactor < 0.1)
    }
}

/// The size a view reports when it is offered `proposal`, as a stack
/// measuring it would see.
@MainActor
private func reportedSize(_ view: some View, for proposal: ProposedViewSize) -> CGSize {
    let measured = MeasuredSize()
    _ = ImageRenderer(content: MeasureLayout(proposal: proposal, measured: measured) { view }.m3eTheme()).cgImage
    return measured.size.withLock { $0 }
}

private final class MeasuredSize: Sendable {
    let size = Mutex(CGSize.zero)
}

/// Offers its one subview a fixed proposal and records the size it reports.
private struct MeasureLayout: Layout {
    let proposal: ProposedViewSize
    let measured: MeasuredSize

    func sizeThatFits(proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) -> CGSize {
        let size = subviews.first?.sizeThatFits(proposal) ?? .zero
        measured.size.withLock { $0 = size }
        return size
    }

    func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
        subviews.first?.place(at: bounds.origin, proposal: proposal)
    }
}

@MainActor
@Suite("Currency text: fitting")
struct DisplayCurrencyTextFitTests {
    @Test("Offered less height than a line, the figure keeps its height: it shrinks only to fit its width")
    func keepsItsHeight() {
        let figure = M3ECurrencyText(4820, currencyCode: "USD").font(.title3)
        let natural = reportedSize(figure, for: .unspecified)
        let squeezed = reportedSize(figure, for: ProposedViewSize(width: 300, height: 4))
        #expect(natural.height > 15)
        #expect(squeezed.height == natural.height)
        let narrow = reportedSize(figure, for: ProposedViewSize(width: 30, height: nil))
        #expect(narrow.width <= 30)
    }
}

@MainActor
@Suite("Pressable card")
struct DisplayPressableCardTests {
    @Test("Scales to the kit's press scale while pressed, not under Reduce Motion")
    func scale() {
        #expect(DisplayPress.scale(isPressed: true, reduceMotion: false) == 0.975)
        #expect(DisplayPress.scale(isPressed: false, reduceMotion: false) == 1)
        #expect(DisplayPress.scale(isPressed: true, reduceMotion: true) == 1)
    }

    @Test("A tap plays a selection haptic, then acts")
    func tap() {
        var events: [String] = []
        let haptics = M3EHaptics(now: { ContinuousClock().now }, play: { events.append("haptic \($0)") })
        DisplayPress.tap(haptics: haptics) { events.append("action") }
        #expect(events == ["haptic selection", "action"])
    }
}

@Suite("Staggered entrance")
struct DisplayStaggeredEntranceTests {
    @Test("Each item waits 30ms more than the one before, up to the eighth", arguments: [
        (0, 0.0), (1, 0.03), (3, 0.09), (8, 0.24), (20, 0.24), (-2, 0.0),
    ])
    func delay(index: Int, expected: Double) {
        #expect(abs(DisplayStagger.delay(index: index, perItem: DisplayStagger.defaultDelayPerItem) - expected) < 1e-9)
    }

    @Test("The default wait is the kit's stagger token")
    func defaultDelay() {
        #expect(DisplayStagger.defaultDelayPerItem == 0.03)
        #expect(DisplayStagger.delay(index: 4, perItem: -1) == 0)
    }
}

@Suite("Stat bento card")
struct DisplayStatBentoCardTests {
    @Test("The trend chip is green for a gain, red for a loss, washed lighter in light mode")
    func trend() {
        let colors = M3EExtendedColors(brand: M3ETheme.brandColor)
        #expect(DisplayTrend.color(isNegative: false, colors: colors) == colors.accent(.positive))
        #expect(DisplayTrend.color(isNegative: true, colors: colors) == colors.negativeAccent)
        #expect(DisplayTrend.washOpacity(.light) == 0.12)
        #expect(DisplayTrend.washOpacity(.dark) == 0.18)
    }
}

@MainActor
@Suite("Capsule bar chart")
struct DisplayCapsuleBarChartTests {
    final class Clock {
        var instant = ContinuousClock().now
        func advance() { instant = instant.advanced(by: .milliseconds(100)) }
    }

    @Test("The selection is clamped to the bars")
    func clamp() {
        #expect(DisplayBarChart.clampedIndex(-1, count: 3) == 0)
        #expect(DisplayBarChart.clampedIndex(1, count: 3) == 1)
        #expect(DisplayBarChart.clampedIndex(7, count: 3) == 2)
        #expect(DisplayBarChart.clampedIndex(4, count: 0) == 0)
    }

    @Test("A tap on another bar selects it with a selection haptic; on the selected one, nothing")
    func select() {
        let clock = Clock()
        var played: [M3EHapticStyle] = []
        let haptics = M3EHaptics(now: { clock.instant }, play: { played.append($0) })
        #expect(DisplayBarChart.select(1, current: 1, count: 3, haptics: haptics) == nil)
        #expect(played.isEmpty)
        #expect(DisplayBarChart.select(2, current: 1, count: 3, haptics: haptics) == 2)
        #expect(played == [.selection])
        clock.advance()
        #expect(DisplayBarChart.select(3, current: 1, count: 3, haptics: haptics) == nil)
        #expect(DisplayBarChart.select(nil, current: 1, count: 3, haptics: haptics) == nil)
        #expect(played == [.selection])
    }

    @Test("A tap's announcement says the bar's label and value, as the other kits' live region")
    func announcement() {
        #expect(DisplayBarChart.readout(M3EBarDatum(label: "Tue", value: 20, formattedValue: "$20.00")) == "Tue, $20.00")
    }

    @Test("VoiceOver's swipe up and down on the readout moves one bar, and stops at the ends")
    func adjust() {
        #expect(DisplayBarChart.adjusted(1, by: 1, count: 3) == 2)
        #expect(DisplayBarChart.adjusted(1, by: -1, count: 3) == 0)
        #expect(DisplayBarChart.adjusted(2, by: 1, count: 3) == nil)
        #expect(DisplayBarChart.adjusted(0, by: -1, count: 3) == nil)
    }

    @Test("Bars are 62% of their slot, at least 10 points wide")
    func barWidth() {
        let week = DisplayBarChart.Layout(plotWidth: 350, count: 7, chartHeight: 132)
        #expect(week.barWidthPoints == 31)
        let crowded = DisplayBarChart.Layout(plotWidth: 300, count: 100, chartHeight: 132)
        #expect(crowded.barWidthPoints == 10)
        let unmeasured = DisplayBarChart.Layout(plotWidth: 0, count: 7, chartHeight: 132)
        #expect(unmeasured.barWidthPoints == nil)
    }

    @Test("Heights are the value's share of the largest, never under 8% nor under the bar's width")
    func heights() {
        let unmeasured = DisplayBarChart.Layout(plotWidth: 0, count: 2, chartHeight: 132)
        #expect(unmeasured.heightRatio(value: 50, maxValue: 100) == 0.5)
        #expect(unmeasured.heightRatio(value: 0, maxValue: 100) == 0.08)
        #expect(unmeasured.heightRatio(value: 200, maxValue: 100) == 1)
        #expect(unmeasured.heightRatio(value: .nan, maxValue: 100) == 0.08)

        let week = DisplayBarChart.Layout(plotWidth: 350, count: 7, chartHeight: 132)
        #expect(abs(week.heightRatio(value: 10, maxValue: 100) - 31.0 / 132) < 1e-9)
        #expect(week.heightRatio(value: 80, maxValue: 100) == 0.8)

        #expect(DisplayBarChart.maxValue(of: [3, 9, 4]) == 9)
        #expect(DisplayBarChart.maxValue(of: [0, 0]) == 0.01)
        #expect(DisplayBarChart.maxValue(of: []) == 1)
    }
}

@Suite("Ring and linear progress")
struct DisplayProgressTests {
    @Test("The value is clamped to 0...1, NaN counting as 0", arguments: [
        (-0.5, 0.0), (0.0, 0.0), (0.42, 0.42), (1.0, 1.0), (3.0, 1.0), (Double.nan, 0.0),
    ])
    func clamp(value: Double, expected: Double) {
        #expect(DisplayProgress.clamped(value) == expected)
    }

    @Test("VoiceOver reads a whole percentage in the reader's locale")
    func percent() {
        #expect(DisplayProgress.percentText(0.456, locale: Locale(identifier: "en_US")) == "46%")
        #expect(DisplayProgress.percentText(1.7, locale: Locale(identifier: "en_US")) == "100%")
        let german = DisplayProgress.percentText(0.456, locale: Locale(identifier: "de_DE"))
        #expect(german.hasPrefix("46") && german.hasSuffix("%") && german != "46%")
    }

    @Test("The linear bar's filled part shows its round ends once anything is done")
    func linearWidth() {
        #expect(DisplayProgress.linearActiveWidth(progress: 0, totalWidth: 300, thickness: 8) == 0)
        #expect(DisplayProgress.linearActiveWidth(progress: 0.01, totalWidth: 300, thickness: 8) == 8)
        #expect(DisplayProgress.linearActiveWidth(progress: 0.5, totalWidth: 300, thickness: 8) == 150)
        #expect(DisplayProgress.linearActiveWidth(progress: 2, totalWidth: 300, thickness: 8) == 300)
        #expect(DisplayProgress.linearActiveWidth(progress: 0.5, totalWidth: 4, thickness: 8) == 4)
    }

    @Test("The ring grows with the text, up to half again as large")
    func ringScale() {
        #expect(DisplayProgress.ringScale(0.8) == 1)
        #expect(DisplayProgress.ringScale(1.2) == 1.2)
        #expect(DisplayProgress.ringScale(3.1) == 1.5)
        #expect(abs(DisplayProgress.ringInnerSquare(diameter: 158, lineWidth: 26) - 106 / 2.squareRoot()) < 1e-9)
    }
}

@Suite("Loading placeholders")
struct DisplayLoadingTests {
    @Test("The pulse runs from 55% to 100%, and holds at 85% under Reduce Motion")
    func pulse() {
        #expect(DisplayPulse.lowOpacity == 0.55)
        #expect(DisplayPulse.highOpacity == 1)
        #expect(DisplayPulse.stillOpacity == 0.85)
    }
}

@Suite("Dashed vertical line")
struct DisplayDashedLineTests {
    @Test("Dashes from 6 points below the top to 6 above the bottom")
    func dashes() {
        #expect(DisplayDashes.segments(height: 40, dashLength: 4, dashGap: 4) == [6...10, 14...18, 22...26, 30...34])
    }

    @Test("The last dash is cut short at the inset")
    func lastDash() {
        #expect(DisplayDashes.segments(height: 37, dashLength: 4, dashGap: 4).last == 30...31)
    }

    @Test("No dashes in a line too short for its insets, nor in an unbounded one")
    func none() {
        #expect(DisplayDashes.segments(height: 10, dashLength: 4, dashGap: 4).isEmpty)
        #expect(DisplayDashes.segments(height: 0, dashLength: 4, dashGap: 4).isEmpty)
        #expect(DisplayDashes.segments(height: .infinity, dashLength: 4, dashGap: 4).isEmpty)
    }

    @Test("With no gap the dashes join")
    func noGap() {
        #expect(DisplayDashes.segments(height: 24, dashLength: 4, dashGap: 0) == [6...10, 10...14, 14...18])
    }
}

/// `view` in the kit's theme, rendered in `colorScheme` at `dynamicTypeSize`:
/// its size in points.
@MainActor
private func renderedSize(
    _ view: some View,
    _ colorScheme: ColorScheme,
    dynamicTypeSize: DynamicTypeSize = .large
) throws -> CGSize {
    let renderer = ImageRenderer(content: view
        .m3eTheme()
        .environment(\.colorScheme, colorScheme)
        .environment(\.dynamicTypeSize, dynamicTypeSize))
    return try #require(renderer.cgImage).size(scale: renderer.scale)
}

@MainActor
@Suite("Display primitives render")
struct DisplayRenderTests {
    nonisolated static let schemes: [ColorScheme] = [.light, .dark]

    nonisolated static let week = [
        M3EBarDatum(label: "Mon", value: 42, formattedValue: "$42.00"),
        M3EBarDatum(label: "Tue", value: 18.5, formattedValue: "$18.50"),
        M3EBarDatum(label: "Wed", value: 120, formattedValue: "$120.00"),
    ]

    @Test("Currency text", arguments: schemes)
    func currencyText(scheme: ColorScheme) throws {
        let size = try renderedSize(M3ECurrencyText(1240.5, currencyCode: "USD").font(.title), scheme)
        #expect(size.width > 40 && size.height > 20)
        let narrow = try renderedSize(
            M3ECurrencyText(formatted: "$1,234,567,890.00").font(.largeTitle).frame(width: 80),
            scheme
        )
        #expect(narrow.width == 80)
    }

    @Test("Pressable card", arguments: schemes)
    func pressableCard(scheme: ColorScheme) throws {
        let size = try renderedSize(
            M3EPressableCard(action: {}) { Text("Budget").padding(20) }.frame(width: 300),
            scheme
        )
        #expect(size.width == 300 && size.height > 40)
    }

    @Test("Staggered entrance", arguments: schemes)
    func staggeredEntrance(scheme: ColorScheme) throws {
        let size = try renderedSize(M3EStaggeredEntrance(index: 2) { Text("Item").padding() }, scheme)
        #expect(size.width > 20 && size.height > 20)
    }

    @Test("Stat bento card, with and without an action", arguments: schemes)
    func statBentoCard(scheme: ColorScheme) throws {
        let plain = try renderedSize(
            M3EStatBentoCard("Income", amount: 4820, currencyCode: "USD", systemImage: "arrow.down", trend: "+4%")
                .frame(width: 180),
            scheme
        )
        // 16 + the 38-point badge + 14 + the label + 4 + the figure + 16.
        #expect(plain.width == 180 && plain.height > 100)
        let pressable = try renderedSize(
            M3EStatBentoCard("Count", value: "36", systemImage: "list.bullet", tone: .neutral, action: {})
                .frame(width: 180),
            scheme
        )
        #expect(pressable.width == 180 && pressable.height > 100)
    }

    @Test("Capsule bar chart", arguments: schemes)
    func capsuleBarChart(scheme: ColorScheme) throws {
        let size = try renderedSize(
            M3ECapsuleBarChart(Self.week, selection: .constant(1)).frame(width: 360),
            scheme
        )
        // The 132-point tracks, the readout and the labels, in 18 points of padding.
        #expect(size.width == 360 && size.height > 132 + 36)
    }

    @Test("Capsule bar chart with no bars draws nothing")
    func emptyChart() {
        let renderer = ImageRenderer(content: M3ECapsuleBarChart([], selection: .constant(0)).m3eTheme())
        #expect(renderer.cgImage == nil)
    }

    @Test("Ring progress", arguments: schemes)
    func ringProgress(scheme: ColorScheme) throws {
        let ring = try renderedSize(M3EAnimatedRingProgress(value: 0.62) { Text("62%") }, scheme)
        #expect(ring == CGSize(width: 158, height: 158))
        let small = try renderedSize(M3EAnimatedRingProgress(value: 0.3, size: 72, lineWidth: 10), scheme)
        #expect(small == CGSize(width: 72, height: 72))
    }

    @Test("Linear progress", arguments: schemes)
    func linearProgress(scheme: ColorScheme) throws {
        let size = try renderedSize(M3EGappedLinearProgress(value: 0.35).frame(width: 300), scheme)
        #expect(size == CGSize(width: 300, height: 8))
    }

    @Test("Pulse box and page skeleton", arguments: schemes)
    func placeholders(scheme: ColorScheme) throws {
        let box = try renderedSize(M3EPulseBox(height: 44).frame(width: 200), scheme)
        #expect(box == CGSize(width: 200, height: 44))
        let page = try renderedSize(M3EPageSkeleton().frame(width: 390, height: 700), scheme)
        #expect(page == CGSize(width: 390, height: 700))
    }

    @Test("App loading screen", arguments: schemes)
    func loadingScreen(scheme: ColorScheme) throws {
        let size = try renderedSize(M3EAppLoadingScreen().frame(width: 390, height: 844), scheme)
        #expect(size == CGSize(width: 390, height: 844))
    }

    @Test("Dashed vertical line", arguments: schemes)
    func dashedLine(scheme: ColorScheme) throws {
        let size = try renderedSize(M3EDashedVerticalLine().frame(height: 80), scheme)
        // 1.2 points wide, rounded out to the renderer's pixels.
        #expect(size.height == 80 && size.width > 0 && size.width <= 2)
    }

    #if os(iOS)
    // Dynamic Type scales only on iOS; the Mac has none.
    @Test("Larger text grows the ring, the card and the skeleton's blocks")
    func accessibilitySizes() throws {
        let ring = try renderedSize(M3EAnimatedRingProgress(value: 0.5), .light, dynamicTypeSize: .accessibility3)
        #expect(ring.width > 158 && ring.width <= 158 * 1.5)

        let card = M3EStatBentoCard("Income", value: "$4,820.00", systemImage: "arrow.down", trend: "+4%")
            .frame(width: 180)
        let standard = try renderedSize(card, .light)
        let large = try renderedSize(card, .light, dynamicTypeSize: .accessibility3)
        #expect(large.height > standard.height)

        let page = try renderedSize(M3EPageSkeleton().frame(width: 390), .light, dynamicTypeSize: .accessibility3)
        #expect(page.height > 12 + 148 + 14 + 92 + 14 + 68 + 14 + 68 + 12)
    }
    #endif
}

@MainActor
@Suite("Loading in a tab out of sight")
struct LoadingTabTests {
    @Test("The loading screen keeps its size without its spinner")
    func sameSize() throws {
        func size(active: Bool) throws -> CGSize {
            let renderer = ImageRenderer(content: M3EAppLoadingScreen()
                .environment(\.m3eTabActive, active)
                .frame(width: 320, height: 480))
            return try #require(renderer.cgImage).size(scale: renderer.scale)
        }
        #expect(try size(active: false) == size(active: true))
    }
}
