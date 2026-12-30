import Accessibility
import Charts
import SwiftUI

/// A bar of ``M3ECapsuleBarChart``: the other kits' `M3EBarDatum`.
public struct M3EBarDatum: Hashable, Sendable {
    /// The text under the bar, and in the readout while the bar is selected;
    /// VoiceOver names the bar with it, and the audio graph's x axis.
    public var label: String

    /// The bar's height, relative to the chart's largest value: the bar of
    /// the largest finite value reaches the top. A bar is never drawn lower
    /// than 8% of the chart's height, nor lower than it is wide; when no
    /// value is above 0, every bar is that low. As in the other kits, a NaN
    /// value draws no bar (its track still shows) and leaves the others as
    /// they are; infinity draws a full bar, and minus infinity the least.
    public var value: Double

    /// The value as the readout shows it while the bar is selected, and as
    /// VoiceOver reads it.
    public var formattedValue: String

    /// A bar.
    ///
    /// - Parameters:
    ///   - label: the text under the bar, such as "Mon".
    ///   - value: the bar's height, relative to the chart's largest value.
    ///   - formattedValue: the value as shown, such as "$20.00".
    public init(label: String, value: Double, formattedValue: String) {
        self.label = label
        self.value = value
        self.formattedValue = formattedValue
    }
}

/// A bar chart of capsules in a card, one bar selected, with its label and
/// value above: the other kits' `M3ECapsuleBarChart`, drawn with Swift
/// Charts.
///
/// A full-width card washed with the tint: the selected bar's label and
/// value on top, then the bars, side by side and equally wide, each a
/// capsule in a full-height capsule track, its label under it. The selected
/// bar and its label are in the tint, the other bars in the tint at 72%.
/// A label is drawn whole, on one line, centred under its bar, and may
/// reach past the bar's slot. When the widest label does not fit in a slot
/// (the days of a month, or twelve months on a phone), only every few
/// labels are drawn, every as many as the widest label needs slots, counted
/// from the first, and always the selected bar's, which takes the place of
/// the others it would come near; this is the other kits' rule. A tap on or
/// near a bar, or on its label, selects it, with a selection haptic. A change of the data
/// animates the bars' heights over 420 milliseconds, or at once under
/// Reduce Motion; a change of the chart's width does not animate them.
///
/// VoiceOver reads each bar as Swift Charts does, by its label and its
/// formatted value, and offers the chart's audio graph: the bars' labels
/// along its x axis and their values up its y axis, read as their
/// formatted values. The readout is adjustable, and has no label of its
/// own: its value is the selected bar's label and formatted value
/// ("Tue, $20.00"), so that when a swipe up or down on it selects the next
/// or the previous bar, VoiceOver, which reads only the new value of an
/// adjustable element, reads the new bar's name and amount together. A bar
/// selected by a tap is announced the same way, as the other kits' live
/// region announces it; they make the bars radio buttons, which Swift
/// Charts' marks cannot be.
public struct M3ECapsuleBarChart: View {
    private let data: [M3EBarDatum]
    @Binding private var selection: Int
    private let chartHeight: CGFloat

    @Environment(\.m3eColors) private var colors
    @Environment(\.m3eTypography) private var type
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var plotWidth: CGFloat = 0

    /// A capsule bar chart.
    ///
    /// - Parameters:
    ///   - data: the bars, from leading to trailing. When empty, nothing is
    ///     drawn.
    ///   - selection: the index of the selected bar, clamped to `data`'s
    ///     indices when drawn; set when a bar is tapped.
    ///   - chartHeight: the height of the bars' tracks; the card is taller,
    ///     with the readout and the labels.
    public init(_ data: [M3EBarDatum], selection: Binding<Int>, chartHeight: CGFloat = 132) {
        self.data = data
        self._selection = selection
        self.chartHeight = chartHeight
    }

    public var body: some View {
        if !data.isEmpty {
            let selected = DisplayBarChart.clampedIndex(selection, count: data.count)
            VStack(alignment: .leading, spacing: 14) {
                readout(data[selected], selected: selected)
                VStack(spacing: 6) {
                    chart(selected: selected)
                    DisplayAxisLabels(
                        labels: data.map(\.label),
                        selected: selected,
                        font: type.chipLabel,
                        overhang: DisplayBarChart.cardPadding
                    ) { index in
                        select(index, current: selected, announces: true)
                    }
                }
            }
            .padding(DisplayBarChart.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(colors.tintedCardColor, in: M3ERadius.cardShape)
        }
    }

    private func readout(_ datum: M3EBarDatum, selected: Int) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(verbatim: datum.label)
                .font(type.supportingLabel)
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
            M3ECurrencyText(formatted: datum.formattedValue, dimsCents: false)
                .font(type.compactMetric)
                .foregroundStyle(.tint)
        }
        .accessibilityElement(children: .ignore)
        // No label: VoiceOver reads only the new value after a swipe, so
        // the value names the bar as well as its amount.
        .accessibilityValue(Text(verbatim: DisplayBarChart.readout(datum)))
        .accessibilityAdjustableAction { direction in
            let step = direction == .increment ? 1 : -1
            select(DisplayBarChart.adjusted(selected, by: step, count: data.count), current: selected)
        }
    }

    private func chart(selected: Int) -> some View {
        let layout = DisplayBarChart.Layout(plotWidth: plotWidth, count: data.count, chartHeight: chartHeight)
        let maxValue = DisplayBarChart.maxValue(of: data.map(\.value))
        let ratios = data.map { layout.heightRatio(value: $0.value, maxValue: maxValue) }
        return Chart {
            ForEach(Array(data.enumerated()), id: \.offset) { index, datum in
                BarMark(
                    x: .value(DisplayBarChart.unnamed, String(index)),
                    yStart: .value(DisplayBarChart.unnamed, 0),
                    yEnd: .value(DisplayBarChart.unnamed, 1),
                    width: layout.barWidth
                )
                .foregroundStyle(.fill.tertiary)
                .clipShape(Capsule(style: .continuous))
                .accessibilityHidden(true)

                BarMark(
                    x: .value(DisplayBarChart.unnamed, String(index)),
                    yStart: .value(DisplayBarChart.unnamed, 0),
                    yEnd: .value(DisplayBarChart.unnamed, ratios[index]),
                    width: layout.barWidth
                )
                .foregroundStyle(.tint.opacity(index == selected ? 1 : DisplayBarChart.unselectedOpacity))
                .clipShape(Capsule(style: .continuous))
                .accessibilityLabel(Text(verbatim: datum.label))
                .accessibilityValue(Text(verbatim: datum.formattedValue))
            }
        }
        .chartYScale(domain: 0...1)
        .chartYAxis(.hidden)
        // The labels are the row under the chart, drawn by the kit's own
        // rule: Swift Charts leaves out the label of a bar at either end
        // that reaches past the chart, the selected bar's too, on iOS 26.
        .chartXAxis(.hidden)
        .chartPlotStyle { $0.frame(height: chartHeight) }
        .chartOverlay { proxy in
            GeometryReader { geometry in
                Rectangle()
                    .fill(.clear)
                    .contentShape(Rectangle())
                    .onTapGesture { location in
                        guard let plotFrame = proxy.plotFrame else { return }
                        let x = location.x - geometry[plotFrame].minX
                        if let id: String = proxy.value(atX: x), let index = Int(id) {
                            select(index, current: selected, announces: true)
                        }
                    }
                    .accessibilityHidden(true)
            }
        }
        // The audio graph of the data, not of the capsules as drawn.
        .accessibilityChartDescriptor(DisplayBarChart.AudioGraph(data: data))
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
            withTransaction(DisplayBarChart.resize) { plotWidth = width }
        }
        .animation(reduceMotion ? nil : DisplayBarChart.growth, value: ratios)
    }

    /// Selects the bar at `index`, if it is another bar. A tap also has
    /// VoiceOver say the new readout, as the other kits' live region does;
    /// a swipe on the adjustable readout needs no announcement, since
    /// VoiceOver reads its new value, the bar's label and value, itself.
    private func select(_ index: Int?, current: Int, announces: Bool = false) {
        guard let next = DisplayBarChart.select(index, current: current, count: data.count, haptics: M3EHaptics.shared)
        else { return }
        selection = next
        if announces {
            AccessibilityNotification.Announcement(DisplayBarChart.readout(data[next])).post()
        }
    }
}

/// The layout and selection of ``M3ECapsuleBarChart``.
enum DisplayBarChart {
    /// The name of the chart's series and axes, in Swift Charts and in the
    /// audio graph: none, since each bar is named by its own label for
    /// VoiceOver, and the kit adds no words of its own outside `M3EString`.
    static let unnamed = String()

    /// The share of a bar's slot its capsule takes.
    static let barShareOfSlot: CGFloat = 0.62

    /// The narrowest a bar is drawn.
    static let minimumBarWidth: CGFloat = 10

    /// The widest a bar gets. A bar is never lower than it is wide, so wider
    /// ones, on an iPad or where there are few, would all look as high as
    /// each other.
    static let maximumBarWidth: CGFloat = 32

    /// The lowest a bar is drawn, as a share of the chart's height.
    static let minimumHeightRatio = 0.08

    /// The opacity of an unselected bar's tint, as in the other kits.
    static let unselectedOpacity = 0.72

    /// The least space between two axis labels, as in the other kits.
    static let labelSpacing: CGFloat = 4

    /// The card's padding around the readout, the bars and the labels; a
    /// label at either end may reach into it.
    static let cardPadding: CGFloat = 18

    /// Every how many of the `count` bars a label is drawn: 1 when the
    /// `widest` label and ``labelSpacing`` fit in a bar's `slot` (its
    /// share of the chart's width), otherwise the fewest slots they fit
    /// across, at most `count`, when only the selected bar's label is
    /// drawn, as it is when the slot has no width. The other kits'
    /// `capsuleLabelStep`.
    static func labelStep(slot: CGFloat, widest: CGFloat, count: Int) -> Int {
        let most = max(count, 1)
        guard slot > 0, slot.isFinite, widest.isFinite else { return most }
        let slots = ((widest + labelSpacing) / slot).rounded(.up)
        return slots < CGFloat(most) ? max(Int(slots), 1) : most
    }

    /// Whether the bar at `index` has its label drawn, one every `step`
    /// bars: the `selected` bar's always is; of the others, every
    /// `step`-th from the first is, unless it is fewer than `step` bars
    /// from the selected one, whose label it would come near. The other
    /// kits' `capsuleLabelShown`.
    static func labelShown(_ index: Int, selected: Int, step: Int) -> Bool {
        index == selected || (index % step == 0 && abs(index - selected) >= step)
    }

    /// The bar under `x`, in points from the leading edge of a row
    /// `width` points wide that the `count` bars share equally; `nil` off
    /// the row.
    static func index(atX x: CGFloat, width: CGFloat, count: Int) -> Int? {
        guard count > 0, width > 0, x >= 0, x < width else { return nil }
        return min(Int(x / (width / CGFloat(count))), count - 1)
    }

    /// A change of the bars' heights with the data: a smooth iOS spring,
    /// which never takes a bar past the top of the chart.
    static let growth = Animation.smooth(duration: 0.42)

    /// The transaction a new plot width is applied in: with animations
    /// disabled, so the bars take their heights for the width at once, when
    /// the chart first appears as when it is resized; only a change of the
    /// data animates them.
    static var resize: Transaction {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        return transaction
    }

    /// The bars' widths and heights for a plot `plotWidth` wide.
    struct Layout: Equatable {
        var plotWidth: CGFloat
        var count: Int
        var chartHeight: CGFloat

        /// Each bar's width: 62% of its slot, 10 to 32 points; until the
        /// plot's width is known, 62% of the slot as Swift Charts lays it out.
        var barWidth: MarkDimension {
            guard let width = barWidthPoints else { return .ratio(DisplayBarChart.barShareOfSlot) }
            return .fixed(width)
        }

        /// Each bar's width in points, once the plot's width is known.
        var barWidthPoints: CGFloat? {
            guard plotWidth > 0, count > 0 else { return nil }
            let share = plotWidth / CGFloat(count) * DisplayBarChart.barShareOfSlot
            return min(max(share, DisplayBarChart.minimumBarWidth), DisplayBarChart.maximumBarWidth)
        }

        /// A bar's height as a share of the chart's: its value's share of
        /// `maxValue`, from 8% to 100%, and never lower than the bar is wide.
        /// As in the other kits, a NaN value (a day with no data) draws no
        /// bar: 0. Infinity draws a full bar, and minus infinity, as any
        /// value under 8%, the least.
        func heightRatio(value: Double, maxValue: Double) -> Double {
            guard !value.isNaN else { return 0 }
            var ratio = min(max(value / maxValue, DisplayBarChart.minimumHeightRatio), 1)
            if let width = barWidthPoints, chartHeight > 0 {
                ratio = max(ratio, min(Double(width / chartHeight), 1))
            }
            return ratio
        }
    }

    /// The largest finite value, when it is above 0, so that its bar
    /// reaches the top however small it is; otherwise 1, so that every bar
    /// has its least height.
    static func maxValue(of values: [Double]) -> Double {
        let largest = values.filter(\.isFinite).max() ?? 0
        return largest > 0 ? largest : 1
    }

    /// What VoiceOver says of the readout: the bar's label and value, as
    /// the other kits' live region says them after a tap.
    static func readout(_ datum: M3EBarDatum) -> String {
        "\(datum.label), \(datum.formattedValue)"
    }

    /// The chart's audio graph: one series of the bars, their labels along
    /// a categorical x axis and their values up a numeric y axis from 0 (or
    /// the least value, when one is negative) to the largest, each value
    /// read as its bar's formatted value. A value that is not finite has no
    /// point on the y axis.
    struct AudioGraph: AXChartDescriptorRepresentable {
        let data: [M3EBarDatum]

        func makeChartDescriptor() -> AXChartDescriptor {
            AXChartDescriptor(title: nil, summary: nil, xAxis: xAxis, yAxis: yAxis, additionalAxes: [], series: [series])
        }

        func updateChartDescriptor(_ descriptor: AXChartDescriptor) {
            descriptor.xAxis = xAxis
            descriptor.yAxis = yAxis
            descriptor.series = [series]
        }

        private var xAxis: AXCategoricalDataAxisDescriptor {
            AXCategoricalDataAxisDescriptor(title: DisplayBarChart.unnamed, categoryOrder: data.map(\.label))
        }

        private var yAxis: AXNumericDataAxisDescriptor {
            let values = data.map(\.value).filter(\.isFinite)
            let lower = min(values.min() ?? 0, 0)
            let upper = max(values.max() ?? 0, 0)
            let data = data
            return AXNumericDataAxisDescriptor(
                title: DisplayBarChart.unnamed,
                range: lower...(upper > lower ? upper : lower + 1),
                gridlinePositions: []
            ) { value in
                data.first { $0.value == value }?.formattedValue ?? value.formatted()
            }
        }

        private var series: AXDataSeriesDescriptor {
            AXDataSeriesDescriptor(
                name: DisplayBarChart.unnamed,
                isContinuous: false,
                dataPoints: data.map {
                    AXDataPoint(x: $0.label, y: $0.value.isFinite ? $0.value : nil, label: $0.formattedValue)
                }
            )
        }
    }

    /// `index` within `0..<count`.
    static func clampedIndex(_ index: Int, count: Int) -> Int {
        min(max(index, 0), max(count - 1, 0))
    }

    /// The index `step` away from `current`, or nil past either end.
    static func adjusted(_ current: Int, by step: Int, count: Int) -> Int? {
        let next = current + step
        return (0..<count).contains(next) ? next : nil
    }

    /// A tap on the bar at `index`: when it is a bar and not the selected
    /// one, plays a selection haptic and returns it, to select; otherwise
    /// returns nil.
    @MainActor
    static func select(_ index: Int?, current: Int, count: Int, haptics: M3EHaptics) -> Int? {
        guard let index, (0..<count).contains(index), index != current else { return nil }
        haptics.selectionClick()
        return index
    }
}

#Preview {
    @Previewable @State var selection = 3
    let week = [
        M3EBarDatum(label: "Mon", value: 42, formattedValue: "$42.00"),
        M3EBarDatum(label: "Tue", value: 18.5, formattedValue: "$18.50"),
        M3EBarDatum(label: "Wed", value: 64, formattedValue: "$64.00"),
        M3EBarDatum(label: "Thu", value: 120, formattedValue: "$120.00"),
        M3EBarDatum(label: "Fri", value: 3, formattedValue: "$3.00"),
        M3EBarDatum(label: "Sat", value: 88, formattedValue: "$88.00"),
        M3EBarDatum(label: "Sun", value: 51, formattedValue: "$51.00"),
    ]
    M3ECapsuleBarChart(week, selection: $selection)
        .padding()
        .m3eTheme()
}

#Preview("Dark") {
    @Previewable @State var selection = 1
    M3ECapsuleBarChart(
        [
            M3EBarDatum(label: "Jan", value: 1_200, formattedValue: "$1,200"),
            M3EBarDatum(label: "Feb", value: 1_640, formattedValue: "$1,640"),
            M3EBarDatum(label: "Mar", value: 980, formattedValue: "$980"),
        ],
        selection: $selection
    )
    .padding()
    .m3eTheme(themeMode: .dark)
}

/// ``M3ECapsuleBarChart``'s labels, in a row as wide as its bars: each
/// whole, on one line, centred under its bar, in the chart's label font up
/// to the largest standard text size; the selected bar's in the tint, the
/// others secondary. Which are drawn is ``DisplayBarChart/labelShown(_:selected:step:)``'s
/// rule, from the widest label as drawn. A tap on the row selects the bar
/// above it. Hidden from VoiceOver, which reads each bar by its label.
struct DisplayAxisLabels: View {
    let labels: [String]
    let selected: Int
    let font: Font
    /// How far a label at either end may reach past the row: the card's
    /// padding.
    let overhang: CGFloat
    let onSelect: (Int) -> Void

    @Environment(\.layoutDirection) private var layoutDirection

    var body: some View {
        // The row is one line of the labels high.
        Text(verbatim: labels.joined(separator: " "))
            .lineLimit(1)
            .hidden()
            .frame(maxWidth: .infinity)
            .overlay {
                Canvas { context, size in
                    draw(in: &context, size: size)
                }
                .padding(.horizontal, -overhang)
            }
            .font(font)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .contentShape(Rectangle())
            .onTapGesture { location in
                if let index = DisplayBarChart.index(atX: location.x, width: rowWidth, count: labels.count) {
                    onSelect(layoutDirection == .rightToLeft ? labels.count - 1 - index : index)
                }
            }
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { rowWidth = $0 }
            .accessibilityHidden(true)
    }

    @State private var rowWidth: CGFloat = 0

    private func draw(in context: inout GraphicsContext, size: CGSize) {
        let width = size.width - 2 * overhang
        guard width > 0, !labels.isEmpty else { return }
        let texts = labels.indices.map { index in
            context.resolve(
                Text(verbatim: labels[index])
                    .font(font)
                    .foregroundStyle(index == selected ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
            )
        }
        let unbounded = CGSize(width: CGFloat.infinity, height: .infinity)
        let widest = texts.map { $0.measure(in: unbounded).width }.max() ?? 0
        let slot = width / CGFloat(labels.count)
        let step = DisplayBarChart.labelStep(slot: slot, widest: widest, count: labels.count)
        for index in texts.indices where DisplayBarChart.labelShown(index, selected: selected, step: step) {
            let leading = overhang + slot * (CGFloat(index) + 0.5)
            let x = layoutDirection == .rightToLeft ? size.width - leading : leading
            context.draw(texts[index], at: CGPoint(x: x, y: size.height / 2), anchor: .center)
        }
    }
}
