import Charts
import SwiftUI

/// A bar of ``M3ECapsuleBarChart``: the other kits' `M3EBarDatum`.
public struct M3EBarDatum: Hashable, Sendable {
    /// The text under the bar, and in the readout while the bar is selected;
    /// VoiceOver names the bar with it.
    public var label: String

    /// The bar's height, relative to the chart's largest value. A bar is
    /// never drawn lower than 8% of the chart's height, nor lower than it is
    /// wide.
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
/// A tap on or near a bar selects it, with a selection haptic. A change of
/// a bar's height animates over 420 milliseconds, or is immediate under
/// Reduce Motion.
///
/// VoiceOver reads each bar as Swift Charts does, by its label and its
/// formatted value, and offers the chart's audio graph. The readout is
/// adjustable: swiping up or down on it selects the next or the previous
/// bar, and VoiceOver reads the new label and value. A bar selected by a
/// tap is announced ("Tue, $20.00"), as the other kits' live region
/// announces it; they make the bars radio buttons, which Swift Charts' marks
/// cannot be.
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
                chart(selected: selected)
            }
            .padding(18)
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
        .accessibilityLabel(Text(verbatim: datum.label))
        .accessibilityValue(Text(verbatim: datum.formattedValue))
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
        .chartXAxis {
            AxisMarks { value in
                AxisValueLabel(centered: true) {
                    if let id = value.as(String.self), let index = Int(id), data.indices.contains(index) {
                        // The labels share the chart's width: they stop
                        // growing at the largest standard text size, where
                        // they still fit side by side. The readout above
                        // grows on, and VoiceOver reads every bar.
                        Text(verbatim: data[index].label)
                            .font(type.chipLabel)
                            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                            .foregroundStyle(index == selected ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
                    }
                }
            }
        }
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
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { plotWidth = $0 }
        .animation(reduceMotion ? nil : DisplayBarChart.growth, value: ratios)
    }

    /// Selects the bar at `index`, if it is another bar. A tap also has
    /// VoiceOver say the new readout, as the other kits' live region does;
    /// a swipe on the adjustable readout needs no announcement, since
    /// VoiceOver reads the new value itself.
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
    /// The name of the chart's series and axes, which nothing shows: each
    /// bar is named by its own label for VoiceOver, and the kit adds no
    /// words of its own outside `M3EString`.
    static let unnamed = String()

    /// The share of a bar's slot its capsule takes.
    static let barShareOfSlot: CGFloat = 0.62

    /// The narrowest a bar is drawn.
    static let minimumBarWidth: CGFloat = 10

    /// The lowest a bar is drawn, as a share of the chart's height.
    static let minimumHeightRatio = 0.08

    /// The opacity of an unselected bar's tint, as in the other kits.
    static let unselectedOpacity = 0.72

    /// A change of the bars' heights: 420 milliseconds, easing out, as in the
    /// other kits.
    static let growth = Animation.timingCurve(M3ETokens.easingEaseOutCubic, duration: 0.42)

    /// The bars' widths and heights for a plot `plotWidth` wide.
    struct Layout: Equatable {
        var plotWidth: CGFloat
        var count: Int
        var chartHeight: CGFloat

        /// Each bar's width: 62% of its slot, at least 10 points; until the
        /// plot's width is known, 62% of the slot as Swift Charts lays it out.
        var barWidth: MarkDimension {
            guard let width = barWidthPoints else { return .ratio(DisplayBarChart.barShareOfSlot) }
            return .fixed(width)
        }

        /// Each bar's width in points, once the plot's width is known.
        var barWidthPoints: CGFloat? {
            guard plotWidth > 0, count > 0 else { return nil }
            return max(plotWidth / CGFloat(count) * DisplayBarChart.barShareOfSlot, DisplayBarChart.minimumBarWidth)
        }

        /// A bar's height as a share of the chart's: its value's share of
        /// `maxValue`, from 8% to 100%, and never lower than the bar is wide.
        func heightRatio(value: Double, maxValue: Double) -> Double {
            let share = value.isFinite ? value / maxValue : 0
            var ratio = min(max(share, DisplayBarChart.minimumHeightRatio), 1)
            if let width = barWidthPoints, chartHeight > 0 {
                ratio = max(ratio, min(Double(width / chartHeight), 1))
            }
            return ratio
        }
    }

    /// The largest value, and at least 0.01, so every bar has a share of it.
    static func maxValue(of values: [Double]) -> Double {
        max(values.filter(\.isFinite).max() ?? 1, 0.01)
    }

    /// What VoiceOver says of the readout after a tap: the bar's label and
    /// value, as the other kits' live region says them.
    static func readout(_ datum: M3EBarDatum) -> String {
        "\(datum.label), \(datum.formattedValue)"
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
