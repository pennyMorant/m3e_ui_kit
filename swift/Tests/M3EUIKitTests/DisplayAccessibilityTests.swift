#if canImport(AppKit)
import Accessibility
import Foundation
import SwiftUI
import Testing
@testable import M3EUIKit

// What VoiceOver reads of the display primitives, from SwiftUI's
// accessibility tree on the Mac (see AccessibilityHost).

/// A chart whose selection a VoiceOver swipe can change.
private struct SelectableChart: View {
    let data: [M3EBarDatum]
    @State var selection: Int

    var body: some View {
        M3ECapsuleBarChart(data, selection: $selection).frame(width: 360)
    }
}

@MainActor
@Suite("Display primitives with VoiceOver")
struct DisplayAccessibilityTests {
    static let week = [
        M3EBarDatum(label: "Mon", value: 42, formattedValue: "$42.00"),
        M3EBarDatum(label: "Tue", value: 18.5, formattedValue: "$18.50"),
        M3EBarDatum(label: "Wed", value: 120, formattedValue: "$120.00"),
    ]

    @Test("A stat card reads its label, then its figure and its trend, as a plain card and as a button")
    func statCardOrder() throws {
        let host = AccessibilityHost(VStack {
            M3EStatBentoCard("Income", amount: 4820, currencyCode: "USD", systemImage: "arrow.down", trend: "+4%")
            M3EStatBentoCard(
                "Spent", amount: 120, currencyCode: "USD", systemImage: "cart",
                trend: "+12%", isNegativeTrend: true, action: {}
            )
            M3EStatBentoCard("Count", value: "36", systemImage: "list.bullet")
        }.frame(width: 360))
        let cards = host.elements
        try #require(cards.count == 3)

        #expect(cards[0].label == "Income")
        #expect(cards[0].value == "$4,820.00, +4%")

        #expect(cards[1].role == "AXButton")
        #expect(cards[1].label == "Spent")
        #expect(cards[1].value == "$120.00, +12%")

        // Without a trend, the figure alone.
        #expect(cards[2].label == "Count")
        #expect(cards[2].value == "36")
    }

    @Test("An expandable tile is one button that says its choice and whether it is open", arguments: [false, true])
    func expandableTile(isExpanded: Bool) throws {
        let host = AccessibilityHost(M3EExpandablePillTile(
            "Currency", systemImage: "banknote", items: ["USD", "EUR"], selection: .constant("USD"),
            selectedBadgeLabel: Text("USD"), isExpanded: .constant(isExpanded)
        ) { Text($0) })
        let row = try #require(host.allElements.first { $0.label?.hasPrefix("Currency") == true })
        #expect(row.role == "AXButton")
        #expect(row.label == "Currency, USD")
        #expect(row.value == (isExpanded ? "Expanded" : "Collapsed"))
    }

    @Test("A blank trend is no trend: the figure is read alone, as in the other kits")
    func statCardBlankTrend() throws {
        let host = AccessibilityHost(VStack {
            M3EStatBentoCard("Count", value: "36", systemImage: "list.bullet", trend: "")
            M3EStatBentoCard("Count", value: "36", systemImage: "list.bullet", trend: "   ")
            M3EStatBentoCard("Spent", amount: 120, currencyCode: "USD", systemImage: "cart", trend: " \n\t", action: {})
        }.frame(width: 360))
        let cards = host.elements
        try #require(cards.count == 3)
        #expect(cards[0].value == "36")
        #expect(cards[1].value == "36")
        #expect(cards[2].value == "$120.00")
    }

    @Test("A stat card takes a label and a trend made at run time, read as they are")
    func statCardStrings() throws {
        // A label from the app's data, and a trend formatted from a number:
        // read verbatim, not looked up as localization keys.
        let category = "Groceries %@"
        let change = 0.04.formatted(.percent.sign(strategy: .always()).locale(Locale(identifier: "en_US")))
        let host = AccessibilityHost(VStack {
            M3EStatBentoCard(category, amount: 86, currencyCode: "USD", systemImage: "cart", trend: change)
            M3EStatBentoCard(category, value: "12", systemImage: "list.bullet", trend: change, action: {})
        }.frame(width: 360))
        let cards = host.elements
        try #require(cards.count == 2)
        #expect(cards[0].label == "Groceries %@")
        #expect(cards[0].value == "$86.00, +4%")
        #expect(cards[1].label == "Groceries %@")
        #expect(cards[1].value == "12, +4%")
    }

    @Test("The bar and the ring are progress indicators, read as a whole percentage, their names kept")
    func progressIndicators() throws {
        let host = AccessibilityHost(VStack {
            M3EGappedLinearProgress(value: 0.62).accessibilityLabel(Text(verbatim: "Upload"))
            M3EAnimatedRingProgress(value: 0.62) {
                VStack {
                    Text(verbatim: "$620")
                    Text(verbatim: "of budget")
                }
            }
            M3EAnimatedRingProgress(value: 0.62, size: 72, lineWidth: 10)
        }.frame(width: 360))
        let elements = host.elements
        try #require(elements.count == 3)
        for element in elements {
            #expect(element.role == "AXProgressIndicator")
            #expect(element.number == 0.62)
            #expect(element.value == "62%")
        }
        #expect(elements[0].label == "Upload")
        // The ring's middle names it.
        #expect(elements[1].label == "$620, of budget")
        #expect(elements[2].label == nil)
    }

    @Test("The progress indicators' share is clamped as they draw it: NaN as 0, infinity as 1", arguments: [
        (Double.nan, 0.0, "0%"), (-0.5, 0, "0%"), (1.4, 1, "100%"), (.infinity, 1, "100%"), (-.infinity, 0, "0%"),
    ])
    func progressClamped(value: Double, number: Double, percent: String) throws {
        let host = AccessibilityHost(VStack {
            M3EGappedLinearProgress(value: value)
            M3EAnimatedRingProgress(value: value)
        }.frame(width: 360))
        let elements = host.elements
        try #require(elements.count == 2)
        for element in elements {
            #expect(element.role == "AXProgressIndicator")
            #expect(element.number == number)
            #expect(element.value == percent)
        }
    }

    @Test("The page skeleton is one busy indicator, In progress in the reader's language; a pulse box alone is skipped", arguments: [
        ("en_US", "In progress"), ("zh-Hans", "进行中"), ("zh_TW", "處理中"),
    ])
    func skeleton(identifier: String, label: String) throws {
        let host = AccessibilityHost(VStack(spacing: 0) {
            M3EPageSkeleton().frame(height: 400)
            M3EPulseBox(height: 44)
        }
        .environment(\.locale, Locale(identifier: identifier))
        .frame(width: 360))
        let elements = host.elements
        try #require(elements.count == 1)
        #expect(elements[0].role == "AXBusyIndicator")
        #expect(elements[0].label == label)
        #expect(elements[0].children.isEmpty)
    }

    @Test("A loading confirm button keeps its title and says it is in progress, in the reader's language, as the other kits'", arguments: [
        ("en_US", "In progress"), ("zh-Hans", "进行中"), ("zh_TW", "處理中"),
    ])
    func loadingConfirmButton(identifier: String, value: String) throws {
        let host = AccessibilityHost(VStack {
            M3EConfirmButton("Save", isLoading: true) {}
            M3EConfirmButton("Done") {}
        }
        .environment(\.locale, Locale(identifier: identifier))
        .frame(width: 360))
        let buttons = host.allElements.filter { $0.role == "AXButton" }
        try #require(buttons.count == 2)
        #expect(buttons[0].label == "Save")
        #expect(buttons[0].value == value)
        #expect(buttons[1].label == "Done")
        #expect((buttons[1].value ?? "").isEmpty)
    }

    @Test("The app's own name for the skeleton replaces the kit's")
    func skeletonNamed() throws {
        let host = AccessibilityHost(M3EPageSkeleton()
            .accessibilityLabel(Text(verbatim: "Loading transactions"))
            .frame(width: 360, height: 400))
        let elements = host.elements
        try #require(elements.count == 1)
        #expect(elements[0].role == "AXBusyIndicator")
        #expect(elements[0].label == "Loading transactions")
    }

    @Test("A swipe on the chart's readout keeps its label and reads the new bar's name and amount as its value")
    func readoutAdjusts() throws {
        let host = AccessibilityHost(SelectableChart(data: Self.week, selection: 0))
        let readout = try #require(host.elements.first)
        let label = readout.label
        #expect(readout.value == "Mon, $42.00")

        readout.increment()
        host.settle()
        #expect(readout.label == label)
        #expect(readout.value == "Tue, $18.50")

        readout.decrement()
        host.settle()
        #expect(readout.label == label)
        #expect(readout.value == "Mon, $42.00")
    }

    @Test("The chart's audio graph describes the bars' labels and values, in one series")
    func audioGraph() throws {
        let host = AccessibilityHost(SelectableChart(data: Self.week, selection: 1))
        let descriptors = host.allElements.compactMap(\.chartDescriptor)
        try #require(descriptors.count == 1)
        let descriptor = descriptors[0]

        let x = try #require(descriptor.xAxis as? AXCategoricalDataAxisDescriptor)
        #expect(x.categoryOrder == ["Mon", "Tue", "Wed"])

        let y = try #require(descriptor.yAxis)
        #expect(y.range == 0...120)
        #expect(y.valueDescriptionProvider(18.5) == "$18.50")
        #expect(y.valueDescriptionProvider(120) == "$120.00")

        try #require(descriptor.series.count == 1)
        let points = descriptor.series[0].dataPoints
        #expect(points.map { $0.xValue.category } == ["Mon", "Tue", "Wed"])
        #expect(points.map { $0.yValue?.number } == [42, 18.5, 120])
        #expect(points.map(\.label) == ["$42.00", "$18.50", "$120.00"])
    }
}

extension AXDataPointValue {
    /// The value of a point on a categorical axis.
    var category: String? { value(forKey: "category") as? String }

    /// The value of a point on a numeric axis.
    var number: Double? { (value(forKey: "number") as? NSNumber)?.doubleValue }
}
#endif
