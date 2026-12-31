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

        events.removeAll()
        DisplayPress.tap(haptics: nil) { events.append("action") }
        #expect(events == ["action"])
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

@MainActor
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

    /// `color` resolved in `scheme`, with its opacity.
    static func resolved(_ color: Color, _ scheme: ColorScheme) -> Color.Resolved {
        var environment = EnvironmentValues()
        environment.colorScheme = scheme
        return color.resolve(in: environment)
    }

    /// `top`, at its opacity times `opacity`, over the opaque `bottom`, as
    /// Core Graphics composites in sRGB.
    static func composite(_ top: Color.Resolved, opacity: Double = 1, over bottom: Color.Resolved) -> Color.Resolved {
        let alpha = Float(opacity) * top.opacity
        func mix(_ a: Float, _ b: Float) -> Float { alpha * a + (1 - alpha) * b }
        return Color.Resolved(red: mix(top.red, bottom.red), green: mix(top.green, bottom.green), blue: mix(top.blue, bottom.blue))
    }

    @Test("In light mode the chip's text reads at 4.5:1 or more on the chip, over the card, over the page", arguments: [false, true])
    func chipContrast(isNegative: Bool) {
        let colors = M3EExtendedColors(brand: M3ETheme.brandColor)
        let pages = [
            Self.resolved(colors.scaffoldBg, .light),
            Color.Resolved(red: 0xF2 / 255, green: 0xF2 / 255, blue: 0xF7 / 255),  // iOS's grouped background
            Color.Resolved(red: 1, green: 1, blue: 1),
        ]
        let text = Self.resolved(DisplayTrend.textColor(isNegative: isNegative, colors: colors, colorScheme: .light), .light)
        let wash = Self.resolved(DisplayTrend.color(isNegative: isNegative, colors: colors), .light)
        for page in pages {
            let card = Self.composite(Self.resolved(colors.tintedCardColor, .light), over: page)
            let chip = Self.composite(wash, opacity: DisplayTrend.washOpacity(.light), over: card)
            let ratio = BrandColorTests.contrast(BrandColorTests.luminance(text), BrandColorTests.luminance(chip))
            #expect(ratio >= 4.5, "\(ratio):1 on \(page)")
        }
    }

    @Test("A nil, empty or blank trend is no chip; any other is shown as it is")
    func shownTrend() {
        #expect(DisplayTrend.shown(nil) == nil)
        #expect(DisplayTrend.shown("") == nil)
        #expect(DisplayTrend.shown(" \n\t\u{00A0}") == nil)
        #expect(DisplayTrend.shown("+4%") == "+4%")
        #expect(DisplayTrend.shown(" +4% ") == " +4% ")
    }

    @Test("In dark mode the chip's text is iOS's green or red itself")
    func darkChipText() {
        let colors = M3EExtendedColors(brand: M3ETheme.brandColor)
        for isNegative in [false, true] {
            #expect(DisplayTrend.textColor(isNegative: isNegative, colors: colors, colorScheme: .dark)
                == DisplayTrend.color(isNegative: isNegative, colors: colors))
        }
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

    @Test("Bars are 62% of their slot, 10 to 32 points wide")
    func barWidth() {
        let week = DisplayBarChart.Layout(plotWidth: 350, count: 7, chartHeight: 132)
        #expect(week.barWidthPoints == 31)
        let crowded = DisplayBarChart.Layout(plotWidth: 300, count: 100, chartHeight: 132)
        #expect(crowded.barWidthPoints == 10)
        let tablet = DisplayBarChart.Layout(plotWidth: 1100, count: 7, chartHeight: 132)
        #expect(tablet.barWidthPoints == 32)
        #expect(tablet.heightRatio(value: 37, maxValue: 100) == 0.37)
        let unmeasured = DisplayBarChart.Layout(plotWidth: 0, count: 7, chartHeight: 132)
        #expect(unmeasured.barWidthPoints == nil)
    }

    @Test("Heights are the value's share of the largest, never under 8% nor under the bar's width")
    func heights() {
        let unmeasured = DisplayBarChart.Layout(plotWidth: 0, count: 2, chartHeight: 132)
        #expect(unmeasured.heightRatio(value: 50, maxValue: 100) == 0.5)
        #expect(unmeasured.heightRatio(value: 0, maxValue: 100) == 0.08)
        #expect(unmeasured.heightRatio(value: 200, maxValue: 100) == 1)
        #expect(unmeasured.heightRatio(value: -5, maxValue: 100) == 0.08)

        let week = DisplayBarChart.Layout(plotWidth: 350, count: 7, chartHeight: 132)
        #expect(abs(week.heightRatio(value: 10, maxValue: 100) - 31.0 / 132) < 1e-9)
        #expect(week.heightRatio(value: 80, maxValue: 100) == 0.8)

        #expect(DisplayBarChart.maxValue(of: [3, 9, 4]) == 9)
    }

    @Test("Not a number draws no bar; infinity a full one, minus infinity the least, as in the other kits")
    func nonFiniteHeights() {
        for layout in [
            DisplayBarChart.Layout(plotWidth: 0, count: 2, chartHeight: 132),
            DisplayBarChart.Layout(plotWidth: 350, count: 7, chartHeight: 132),
        ] {
            #expect(layout.heightRatio(value: .nan, maxValue: 100) == 0, "\(layout)")
            #expect(layout.heightRatio(value: .infinity, maxValue: 100) == 1, "\(layout)")
            #expect(
                layout.heightRatio(value: -.infinity, maxValue: 100) == layout.heightRatio(value: 0, maxValue: 100),
                "\(layout)"
            )
        }
        // The largest value leaves them out, as it does in the other kits.
        let values: [Double] = [.nan, 40, .infinity, -.infinity, 80]
        let maxValue = DisplayBarChart.maxValue(of: values)
        #expect(maxValue == 80)
        let unmeasured = DisplayBarChart.Layout(plotWidth: 0, count: values.count, chartHeight: 132)
        #expect(values.map { unmeasured.heightRatio(value: $0, maxValue: maxValue) } == [0, 0.5, 1, 0.08, 1])
    }

    @Test("The largest value is the largest finite one; with none above 0, 1")
    func maxValue() {
        // Values all under 0.01: the largest still reaches the top.
        #expect(DisplayBarChart.maxValue(of: [0.004, 0.002, 0.001]) == 0.004)
        let tiny = DisplayBarChart.Layout(plotWidth: 0, count: 2, chartHeight: 132)
        #expect(tiny.heightRatio(value: 0.004, maxValue: DisplayBarChart.maxValue(of: [0.004, 0.002])) == 1)
        #expect(DisplayBarChart.maxValue(of: [.nan, 2, .infinity, -.infinity]) == 2)
        #expect(DisplayBarChart.maxValue(of: [0, 0]) == 1)
        #expect(DisplayBarChart.maxValue(of: [-3, -1]) == 1)
        #expect(DisplayBarChart.maxValue(of: [.nan]) == 1)
        #expect(DisplayBarChart.maxValue(of: []) == 1)
    }

    @Test("A new plot width applies at once: only a change of the data animates the bars")
    func resizeIsNotAnimated() {
        #expect(DisplayBarChart.resize.disablesAnimations)
        #expect(DisplayBarChart.resize.animation == nil)
    }
}

/// An image's pixels, in sRGB, top row first.
private struct Pixels {
    let width: Int
    let height: Int
    let scale: CGFloat
    private var bytes: [UInt8]

    init(_ image: CGImage, scale: CGFloat) throws {
        width = image.width
        height = image.height
        self.scale = scale
        bytes = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = bytes.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress, width: image.width, height: image.height,
                bitsPerComponent: 8, bytesPerRow: image.width * 4,
                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            return true
        }
        try #require(drawn)
    }

    /// The red, green and blue of the pixel at `x`, `y`, from 0 to 1.
    func rgb(_ x: Int, _ y: Int) -> SIMD3<Double> {
        let i = (y * width + x) * 4
        return SIMD3(Double(bytes[i]), Double(bytes[i + 1]), Double(bytes[i + 2])) / 255
    }
}

/// Where a capsule bar chart draws its axis labels: the runs of ink, in
/// points from the chart's left edge, across the labels' row, with the
/// centre of the ink in the tint (the selected bar's label), the centre of
/// the selected bar (the darkest tint above the row), and the row's
/// middle, in points from the chart's top.
@MainActor
private func axisLabelInk(
    _ chart: some View, width: CGFloat, direction: LayoutDirection = .leftToRight
) throws -> (runs: [ClosedRange<CGFloat>], tintCenter: CGFloat?, barCenter: CGFloat?, rowY: CGFloat) {
    let renderer = ImageRenderer(
        content: chart.frame(width: width).background(.white).environment(\.layoutDirection, direction)
    )
    renderer.scale = 2
    let pixels = try Pixels(try #require(renderer.cgImage), scale: renderer.scale)
    let px = { (points: CGFloat) in Int(points * pixels.scale) }
    // The card's own colour, in its bottom padding.
    let card = pixels.rgb(pixels.width / 2, pixels.height - px(6))
    func isInk(_ x: Int, _ y: Int) -> Bool {
        let difference = pixels.rgb(x, y) - card
        return max(abs(difference.x), abs(difference.y), abs(difference.z)) > 0.15
    }
    func rowHasInk(_ y: Int) -> Bool {
        (px(18)..<(pixels.width - px(18))).contains { isInk($0, y) }
    }
    // Up from the card's bottom padding: past the space under the labels,
    // then across the labels, to the space between them and the bars.
    var y = pixels.height - px(18)
    while y > 0, !rowHasInk(y) { y -= 1 }
    let bottom = y
    while y > 0, rowHasInk(y) { y -= 1 }
    let band = (y + 1)...bottom
    try #require(band.count > px(6))

    var runs: [ClosedRange<CGFloat>] = []
    var tinted: [Int] = []
    var runStart: Int?
    var lastInk = -1
    // Ink less than 3 points apart is one run: labels that close collide,
    // and read as one.
    let joins = px(3)
    for x in 0..<pixels.width {
        let column = band.filter { isInk(x, $0) }
        guard !column.isEmpty else { continue }
        if column.contains(where: { let c = pixels.rgb(x, $0); return c.y - c.x > 0.15 && c.z - c.x > 0.15 }) {
            tinted.append(x)
        }
        if let start = runStart, x - lastInk > joins {
            runs.append(CGFloat(start) / pixels.scale...CGFloat(lastInk + 1) / pixels.scale)
            runStart = x
        } else if runStart == nil {
            runStart = x
        }
        lastInk = x
    }
    if let start = runStart {
        runs.append(CGFloat(start) / pixels.scale...CGFloat(lastInk + 1) / pixels.scale)
    }
    let tintCenter = tinted.isEmpty ? nil : CGFloat(tinted.reduce(0, +)) / CGFloat(tinted.count) / pixels.scale

    // The selected bar is the tint itself; the others are lighter, at 72%.
    // Its columns, a third of the way up from the labels to the readout.
    let barRow = band.lowerBound - px(30)
    let darkness = (0..<pixels.width).map { x in
        let c = pixels.rgb(x, barRow)
        return 3 - c.x - c.y - c.z
    }
    let darkest = darkness.max() ?? 0
    let barColumns = darkness.indices.filter { darkness[$0] > darkest - 0.05 && darkness[$0] > 0.3 }
    let barCenter = barColumns.isEmpty
        ? nil : CGFloat(barColumns.reduce(0, +)) / CGFloat(barColumns.count) / pixels.scale
    let rowY = CGFloat(band.lowerBound + band.upperBound) / 2 / pixels.scale
    return (runs, tintCenter, barCenter, rowY)
}

@MainActor
@Suite("Capsule bar chart: axis labels")
struct DisplayBarChartLabelTests {
    nonisolated static let month = (1...31).map {
        M3EBarDatum(label: "\($0)", value: Double(($0 * 37) % 50), formattedValue: "$\($0).00")
    }

    nonisolated static let year = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
        .enumerated()
        .map { M3EBarDatum(label: $1, value: Double($0 + 3), formattedValue: "$\($0 + 3).00") }

    // The labels' font at iOS's standard size (15 points; the Mac's is 11)
    // and at the largest size they grow to (21), on a 358- or 390-point card.
    @Test("Labels never overlap, and the selected bar's is always shown", arguments: [
        (31, 0, 358.0, 15.0), (31, 16, 390.0, 15.0), (31, 30, 358.0, 21.0),
        (12, 5, 358.0, 15.0), (12, 11, 390.0, 21.0), (12, 0, 358.0, 21.0),
    ])
    func labelsDoNotOverlap(count: Int, selected: Int, width: Double, textSize: Double) throws {
        let data = count == 31 ? Self.month : Self.year
        let font = Font.system(size: textSize, weight: .medium)
        let chart = M3ECapsuleBarChart(data, selection: .constant(selected))
            .m3eTheme(typography: M3ETypography(chipLabel: font))
            .environment(\.colorScheme, .light)
        let (runs, tintCenter, barCenter, _) = try axisLabelInk(chart, width: width)

        // No run of ink is wider than the widest label alone: labels that
        // touched or overlapped would run together.
        let widest = try data.map { datum in
            let renderer = ImageRenderer(content: Text(verbatim: datum.label).font(font))
            return try #require(renderer.cgImage).size(scale: renderer.scale).width
        }.max() ?? 0
        try #require(runs.count >= 3)
        for run in runs {
            #expect(run.upperBound - run.lowerBound <= widest + 1, "\(run) is wider than a label (\(widest))")
        }

        // The selected bar's label, in the tint, under its bar, at either
        // end too, where it reaches past the bars (Swift Charts' own labels
        // left it out there on iOS 26).
        let slot = (width - 36) / Double(count)
        let center = 18 + slot * (Double(selected) + 0.5)
        let tint = try #require(tintCenter)
        #expect(abs(tint - center) < 2.5, "the label is centred under its bar")
        let bar = try #require(barCenter)
        #expect(abs(bar - center) < 1.5, "the bar is where the label's rule takes it to be")
    }

    @Test("Right to left, the labels are mirrored with the bars", arguments: [0, 2, 6])
    func rightToLeft(selected: Int) throws {
        let week = Array(Self.year.prefix(7))
        let chart = M3ECapsuleBarChart(week, selection: .constant(selected))
            .environment(\.colorScheme, .light)
        let (_, tintCenter, barCenter, _) = try axisLabelInk(chart, width: 358, direction: .rightToLeft)
        let slot = (358 - 36) / 7.0
        let center = 358 - 18 - slot * (Double(selected) + 0.5)
        let bar = try #require(barCenter)
        #expect(abs(bar - center) < 1.5, "the selected bar is mirrored")
        let tint = try #require(tintCenter)
        #expect(abs(tint - bar) < 2.5, "its label is under it")
    }

    @Test("A label is drawn every as many slots as the widest needs, as in the other kits")
    func labelStep() {
        #expect(DisplayBarChart.labelStep(slot: 30, widest: 26, count: 12) == 1)
        #expect(DisplayBarChart.labelStep(slot: 30, widest: 10, count: 12) == 1)
        // 31 days on a 360-point card: 10.4-point slots, "31" 12 wide.
        #expect(DisplayBarChart.labelStep(slot: 10.4, widest: 12, count: 31) == 2)
        #expect(DisplayBarChart.labelStep(slot: 15, widest: 26, count: 12) == 2)
        #expect(DisplayBarChart.labelStep(slot: 10, widest: 26, count: 12) == 3)
        // At most every bar, when only the selected bar's label is drawn.
        #expect(DisplayBarChart.labelStep(slot: 1, widest: 26, count: 12) == 12)
        #expect(DisplayBarChart.labelStep(slot: 0, widest: 12, count: 12) == 12)
        #expect(DisplayBarChart.labelStep(slot: 1, widest: 26, count: 1) == 1)
        #expect(DisplayBarChart.labelStep(slot: .nan, widest: 26, count: 12) == 12)
        #expect(DisplayBarChart.labelStep(slot: 30, widest: .infinity, count: 12) == 12)
    }

    @Test("The selected bar's label is drawn in place of the ones it would come near")
    func labelShown() {
        func shown(_ count: Int, selected: Int, step: Int) -> [Int] {
            (0..<count).filter { DisplayBarChart.labelShown($0, selected: selected, step: step) }
        }
        #expect(shown(12, selected: 5, step: 1) == Array(0..<12))
        #expect(shown(12, selected: 7, step: 3) == [0, 3, 7])
        #expect(shown(12, selected: 6, step: 3) == [0, 3, 6, 9])
        #expect(shown(12, selected: 11, step: 2) == [0, 2, 4, 6, 8, 11])
        #expect(shown(12, selected: 5, step: 12) == [5])
        for count in 1...40 {
            for step in 1...count {
                for selected in 0..<count {
                    let drawn = shown(count, selected: selected, step: step)
                    #expect(drawn.contains(selected))
                    #expect(zip(drawn, drawn.dropFirst()).allSatisfy { $1 - $0 >= step })
                }
            }
        }
    }

    @Test("A tap on the labels' row picks the bar above it")
    func indexAtX() {
        #expect(DisplayBarChart.index(atX: 0, width: 70, count: 7) == 0)
        #expect(DisplayBarChart.index(atX: 9.9, width: 70, count: 7) == 0)
        #expect(DisplayBarChart.index(atX: 10, width: 70, count: 7) == 1)
        #expect(DisplayBarChart.index(atX: 69.9, width: 70, count: 7) == 6)
        #expect(DisplayBarChart.index(atX: 70, width: 70, count: 7) == nil)
        #expect(DisplayBarChart.index(atX: -1, width: 70, count: 7) == nil)
        #expect(DisplayBarChart.index(atX: 5, width: 0, count: 7) == nil)
        #expect(DisplayBarChart.index(atX: 5, width: 70, count: 0) == nil)
    }

    #if canImport(AppKit)
    @Test("A click on a label selects its bar, right to left too", arguments: [
        (LayoutDirection.leftToRight, 5), (.leftToRight, 0), (.rightToLeft, 5), (.rightToLeft, 1),
    ])
    func clickOnLabel(direction: LayoutDirection, target: Int) throws {
        let selection = ControlsWindowSelection()
        let chart = DisplayLabelClickHost(data: Self.year, selection: selection)
            .environment(\.layoutDirection, direction)
        let (_, _, _, rowY) = try axisLabelInk(
            M3ECapsuleBarChart(Self.year, selection: .constant(0)).environment(\.colorScheme, .light),
            width: 358
        )
        let window = ControlsWindow(chart, size: CGSize(width: 358, height: 400))
        defer { window.close() }
        let slot = (358 - 36) / 12.0
        let leading = 18 + slot * (Double(target) + 0.5)
        window.click(at: CGPoint(x: direction == .rightToLeft ? 358 - leading : leading, y: rowY))
        #expect(selection.value == target)
    }
    #endif
}

#if canImport(AppKit)
@MainActor
@Observable
private final class ControlsWindowSelection {
    var value = 3
}

/// The chart at the top of a window, its selection kept by the test.
private struct DisplayLabelClickHost: View {
    let data: [M3EBarDatum]
    @Bindable var selection: ControlsWindowSelection

    var body: some View {
        VStack(spacing: 0) {
            M3ECapsuleBarChart(data, selection: $selection.value)
            Spacer(minLength: 0)
        }
        .frame(width: 358, height: 400, alignment: .top)
    }
}
#endif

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

    @Test("Pressable card: its padding is part of the card", arguments: schemes)
    func pressableCardPadding(scheme: ColorScheme) throws {
        let padding = EdgeInsets(top: 20, leading: 10, bottom: 40, trailing: 30)
        let content = Color.red.frame(width: 50, height: 30)
        let plain = try renderedSize(M3EPressableCard(action: {}) { content }, scheme)
        #expect(plain.width == 50 && plain.height == 30)
        let padded = try renderedSize(M3EPressableCard(padding: padding, action: {}) { content }, scheme)
        #expect(padded.width == 90 && padded.height == 90)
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

    @Test("A stat card with a blank trend draws no chip, as one without a trend", arguments: schemes)
    func statBentoCardBlankTrend(scheme: ColorScheme) throws {
        func pixels(trend: String?) throws -> Data {
            let renderer = ImageRenderer(content: M3EStatBentoCard(
                "Count", value: "36", systemImage: "list.bullet", trend: trend
            )
            .frame(width: 180)
            .m3eTheme(themeMode: scheme == .dark ? .dark : .light))
            let image = try #require(renderer.cgImage)
            return try #require(image.dataProvider?.data as Data?)
        }
        // A first render, with other suites rendering beside it, may draw
        // before the card's symbol has loaded: take one that a second
        // render repeats.
        var none = try pixels(trend: nil)
        for _ in 0..<5 {
            let again = try pixels(trend: nil)
            if again == none { break }
            none = again
        }
        #expect(try pixels(trend: "") == none)
        #expect(try pixels(trend: "   ") == none)
        #expect(try pixels(trend: "+4%") != none)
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
