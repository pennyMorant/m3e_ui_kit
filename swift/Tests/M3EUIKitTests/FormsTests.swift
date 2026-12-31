import Foundation
import SwiftUI
import Testing
@testable import M3EUIKit

@Suite("Step slider stops")
struct FormsStepSliderMathTests {
    @Test("A value moves to the nearest stop", arguments: [
        (30.0, 0.0...100.0, 25.0, 25.0),
        (40.0, 0.0...100.0, 25.0, 50.0),
        (37.5, 0.0...100.0, 25.0, 50.0), // halfway: the higher
        (14.0, 10.0...20.0, 5.0, 15.0),
        (-5.0, 0.0...100.0, 25.0, 0.0), // below the range: its lower bound
        (120.0, 0.0...100.0, 25.0, 100.0), // above: its upper bound
        (9.6, 0.0...10.0, 3.0, 10.0), // the upper bound is a stop
        (7.4, 0.0...10.0, 3.0, 6.0),
    ])
    func snap(value: Double, bounds: ClosedRange<Double>, step: Double, expected: Double) {
        #expect(FormsStepSliderMath.snap(value, in: bounds, step: step) == expected)
    }

    @Test("A continuous slider and an empty range leave a value within the bounds as it is")
    func noStops() {
        #expect(FormsStepSliderMath.snap(30, in: 0...100, step: nil) == 30)
        #expect(FormsStepSliderMath.snap(30, in: 0...100, step: 0) == 30)
        #expect(FormsStepSliderMath.snap(5, in: 5...5, step: 1) == 5)
    }

    @Test("A continuous slider keeps the value within its bounds, where its thumb is")
    func continuousClamps() {
        #expect(FormsStepSliderMath.snap(1.5, in: 0...1, step: nil) == 1)
        #expect(FormsStepSliderMath.snap(-0.5, in: 0...1, step: nil) == 0)
        #expect(FormsStepSliderMath.snap(1.5, in: 0...1, step: 0) == 1)
        #expect(FormsStepSliderMath.snap(0.25, in: 0...1, step: nil) == 0.25)
        #expect(FormsStepSliderMath.snap(9, in: 5...5, step: 1) == 5)
    }

    /// Bounds and steps whose stops do not add up exactly in binary.
    static let decimalSteps: [(ClosedRange<Double>, Double)] = [
        (0...1, 0.1), (0...1, 0.05), (0...10, 0.1), (0...1, 0.01), (0.5...3, 0.1),
        (1...2, 0.1), (0...100, 0.3), (-1...1, 0.1), (0...0.9, 0.3), (0...0.3, 0.1),
    ]

    @Test("A stop is the same stop, whether the caller wrote it or the slider added it up")
    func sameStopHoweverComputed() {
        for (bounds, step) in Self.decimalSteps {
            let count = Int(((bounds.upperBound - bounds.lowerBound) / step).rounded())
            for index in 0...count {
                // The slider's stop: the lower bound plus so many steps
                // (0 + 6 * 0.1 is 0.6000000000000001); the caller's: the
                // decimal it stores (0.6).
                let computed = min(bounds.lowerBound + Double(index) * step, bounds.upperBound)
                let written = (computed * 1e6).rounded() / 1e6
                #expect(
                    !FormsStepSliderMath.reachesAnotherStop(from: written, to: computed, in: bounds, step: step),
                    "\(bounds) by \(step): \(written) and \(computed)"
                )
                #expect(
                    FormsStepSliderMath.snap(written, in: bounds, step: step)
                        == FormsStepSliderMath.snap(computed, in: bounds, step: step),
                    "\(bounds) by \(step): \(written) and \(computed)"
                )
            }
        }
    }

    @Test("A value on a stop stays on it")
    func snapIsIdempotent() {
        for (bounds, step) in Self.decimalSteps + [(0...10, 3), (0...100, 25), (10...20, 5)] {
            let span = bounds.upperBound - bounds.lowerBound
            for tenth in -10...1010 {
                let value = bounds.lowerBound + span * Double(tenth) / 1000
                let stop = FormsStepSliderMath.snap(value, in: bounds, step: step)
                #expect(
                    FormsStepSliderMath.snap(stop, in: bounds, step: step) == stop,
                    "\(bounds) by \(step): \(value) snaps to \(stop)"
                )
                #expect(
                    !FormsStepSliderMath.reachesAnotherStop(from: value, to: stop, in: bounds, step: step),
                    "\(bounds) by \(step): \(value) and its stop \(stop)"
                )
            }
        }
    }

    @Test("The slider's own step is one there is room for")
    func sliderStep() {
        #expect(FormsStepSliderMath.sliderStep(in: 0...10, step: 3) == 3)
        #expect(FormsStepSliderMath.sliderStep(in: 0...1, step: 5) == 1)
        #expect(FormsStepSliderMath.sliderStep(in: 5...5, step: 1) == nil)
        #expect(FormsStepSliderMath.sliderStep(in: 0...1, step: 0) == nil)
        #expect(FormsStepSliderMath.sliderStep(in: 0...1, step: nil) == nil)
    }

    @Test("Stops are numbered from the lower bound to the upper")
    func stopNumbers() {
        #expect(FormsStepSliderMath.stopIndex(0.6, in: 0...1, step: 0.1) == 6)
        #expect(FormsStepSliderMath.stopIndex(6 * 0.1, in: 0...1, step: 0.1) == 6)
        #expect(FormsStepSliderMath.stopIndex(37.5, in: 0...100, step: 25) == 2, "halfway: the higher")
        #expect(FormsStepSliderMath.stopIndex(-5, in: 0...100, step: 25) == 0)
        #expect(FormsStepSliderMath.stopIndex(9.6, in: 0...10, step: 3) == 4, "the upper bound, which 3 does not divide")
        #expect(FormsStepSliderMath.stopIndex(0.4, in: 0...1, step: 5) == 0, "a step past the range: the bounds are the stops")
        #expect(FormsStepSliderMath.stopIndex(0.5, in: 0...1, step: 5) == 1)
        #expect(FormsStepSliderMath.stopIndex(30, in: 0...100, step: nil) == nil)
        #expect(FormsStepSliderMath.stopIndex(5, in: 5...5, step: 1) == nil)
    }

    @Test("Values and steps with no sensible stop do not trap")
    func edgeCases() {
        #expect(FormsStepSliderMath.snap(.nan, in: 0...1, step: 0.1) == 0)
        #expect(FormsStepSliderMath.snap(.infinity, in: 0...1, step: 0.1) == 1)
        #expect(FormsStepSliderMath.snap(0.25, in: 0...1, step: .infinity) == 0)
        // Too many stops to number: as good as continuous.
        #expect(FormsStepSliderMath.stopIndex(0.5, in: 0...1, step: 1e-300) == nil)
        #expect(FormsStepSliderMath.snap(0.5, in: 0...1, step: 1e-300) == 0.5)
        #expect(FormsStepSliderMath.snap(5, in: -Double.infinity...Double.infinity, step: 1) == 5)
    }

    @Test("The last stop is the upper bound, however the steps add up")
    func lastStopIsUpperBound() {
        // Three steps of 0.3 add up to 0.8999999999999999, not 0.9.
        #expect(FormsStepSliderMath.snap(3 * 0.3, in: 0...0.9, step: 0.3) == 0.9)
        #expect(FormsStepSliderMath.snap(0.88, in: 0...0.9, step: 0.3) == 0.9)
        #expect(!FormsStepSliderMath.reachesAnotherStop(from: 0.9, to: 3 * 0.3, in: 0...0.9, step: 0.3))
        // Three steps of 0.1 add up to 0.30000000000000004, past 0.3.
        #expect(FormsStepSliderMath.snap(3 * 0.1, in: 0...0.3, step: 0.1) == 0.3)
    }

    @Test("Another stop is reached only when the snapped value changes")
    func anotherStop() {
        // Stops at 0, 25, 50, 75 and 100. The caller's 40 is on none: the
        // slider shows it at the nearest, 50.
        #expect(!FormsStepSliderMath.reachesAnotherStop(from: 40, to: 50, in: 0...100, step: 25))
        #expect(FormsStepSliderMath.reachesAnotherStop(from: 50, to: 25, in: 0...100, step: 25))
        #expect(!FormsStepSliderMath.reachesAnotherStop(from: 26, to: 30, in: 0...100, step: 25))
        // A continuous slider has no stops to reach.
        #expect(!FormsStepSliderMath.reachesAnotherStop(from: 10, to: 90, in: 0...100, step: nil))
    }
}

/// Records the haptics a test's ``M3EHaptics`` plays, and what the
/// components did, in order. Its clock moves 100ms each time it is read,
/// so the 55ms throttle never drops a haptic here.
@MainActor
private final class FormsRecorder {
    private var instant = ContinuousClock().now
    var events: [String] = []

    var played: [M3EHapticStyle] {
        events.compactMap { event in M3EHapticStyle.allCases.first { "haptic \($0)" == event } }
    }

    func haptics() -> M3EHaptics {
        M3EHaptics(
            now: {
                self.instant = self.instant.advanced(by: .milliseconds(100))
                return self.instant
            },
            play: { self.events.append("haptic \($0)") }
        )
    }
}

@MainActor
@Suite("Form haptics")
struct FormsFeedbackTests {
    @Test("A setting row plays a selection haptic, then acts")
    func rowTap() {
        let recorder = FormsRecorder()
        FormsFeedback.rowTapped(haptics: recorder.haptics()) { recorder.events.append("action") }
        #expect(recorder.events == ["haptic selection", "action"])
    }

    @Test("A toggle row plays a selection haptic when its switch changes")
    func toggle() {
        let recorder = FormsRecorder()
        let haptics = recorder.haptics()
        FormsFeedback.toggled(from: false, to: true, haptics: haptics) { recorder.events.append("set \($0)") }
        FormsFeedback.toggled(from: true, to: true, haptics: haptics) { recorder.events.append("set \($0)") }
        FormsFeedback.toggled(from: true, to: false, haptics: haptics) { recorder.events.append("set \($0)") }
        #expect(recorder.events == ["haptic selection", "set true", "set true", "haptic selection", "set false"])
    }

    @Test("A continuous slider plays no haptics")
    func continuousSlider() {
        let recorder = FormsRecorder()
        let haptics = recorder.haptics()
        var value = 50.0
        for next in [10.0, 49, 51, 90] {
            FormsFeedback.slid(from: value, to: next, in: 0...100, step: nil, haptics: haptics) { value = $0 }
        }
        #expect(value == 90)
        #expect(recorder.played.isEmpty)
    }

    @Test("Staying on a stop plays no haptic, however its value was rounded")
    func sameStopNoHaptic() {
        let recorder = FormsRecorder()
        let haptics = recorder.haptics()
        // The caller stores 0.6; the slider's stop is 0 + 6 * 0.1, which is
        // 0.6000000000000001.
        var value = 0.6
        func move(to next: Double) {
            FormsFeedback.slid(from: value, to: next, in: 0...1, step: 0.1, haptics: haptics) { value = $0 }
        }
        move(to: 6 * 0.1)
        #expect(recorder.played.isEmpty, "the thumb did not leave 0.6")
        // An app that keeps its value to one decimal.
        for _ in 0..<3 {
            value = (value * 10).rounded() / 10
            move(to: 6 * 0.1)
        }
        #expect(recorder.played.isEmpty)
        move(to: 7 * 0.1)
        #expect(recorder.played == [.selection], "0.6 to 0.7")
    }

    @Test("A stepped slider plays one selection haptic for each stop reached")
    func steppedSlider() {
        let recorder = FormsRecorder()
        let haptics = recorder.haptics()
        var value = 40.0
        func move(to next: Double) {
            FormsFeedback.slid(from: value, to: next, in: 0...100, step: 25, haptics: haptics) { value = $0 }
        }
        move(to: 50)
        #expect(recorder.played.isEmpty, "the thumb was already at 50")
        move(to: 25)
        #expect(recorder.played.count == 1, "50 to 25")
        move(to: 25)
        #expect(recorder.played.count == 1, "no move")
        move(to: 100)
        #expect(recorder.played.count == 2, "25 to 100")
        value = 0 // the caller resets it; reaching 100 again is a stop reached
        move(to: 100)
        #expect(recorder.played == [.selection, .selection, .selection])
        #expect(value == 100)
    }
}

@Suite("Amount field")
struct FormsAmountFieldTests {
    @Test("The default prompt is a zero with two decimals, as the locale writes it", arguments: [
        ("en_US", "0.00"),
        ("ja_JP", "0.00"),
        ("de_DE", "0,00"),
        ("fr_FR", "0,00"),
        ("pt_BR", "0,00"),
    ])
    func defaultPrompt(locale: String, expected: String) {
        #expect(M3EAmountField.defaultPrompt(in: Locale(identifier: locale)) == expected)
    }
}

@Suite("Form row metrics")
struct FormsRowMetricsTests {
    @Test("A row's separator starts at its text, past its icon")
    func separatorLeading() {
        #expect(FormsRowMetrics.separatorLeading(badgeSize: nil) == 16)
        #expect(FormsRowMetrics.separatorLeading(badgeSize: 38) == CGFloat(16 + 38 + 14))
    }
}

@MainActor
@Suite("Form components render")
struct FormsRenderTests {
    /// The size `view` lays out at, `width` wide, in the kit's theme.
    private func size(
        _ view: some View,
        width: CGFloat? = 360,
        scheme: ColorScheme = .light,
        dynamicTypeSize: DynamicTypeSize = .large
    ) throws -> CGSize {
        let renderer = ImageRenderer(content: view
            .frame(width: width)
            .m3eTheme()
            .environment(\.colorScheme, scheme)
            .environment(\.dynamicTypeSize, dynamicTypeSize))
        return try #require(renderer.cgImage).size(scale: renderer.scale)
    }

    @Test("Every component lays out, light and dark", arguments: [ColorScheme.light, .dark])
    func everyComponent(scheme: ColorScheme) throws {
        let views: [(String, AnyView)] = [
            ("M3EFormCard", AnyView(M3EFormCard("Details", footer: Text(verbatim: "A note")) {
                Text(verbatim: "Row")
            } trailing: {
                Button("Edit") {}
            })),
            ("M3ESegmentedCardList", AnyView(M3ESegmentedCardList {
                Text(verbatim: "One")
                Text(verbatim: "Two")
            })),
            ("M3ESettingRow", AnyView(M3ESettingRow("Language", value: Text(verbatim: "English"), systemImage: "globe") {})),
            ("M3EToggleRow", AnyView(M3EToggleRow("Haptics", subtitle: Text(verbatim: "On taps"), isOn: .constant(true)))),
            ("M3EInputField", AnyView(M3EInputField("Name", text: .constant("Ann"), supportingText: Text(verbatim: "Shown")))),
            ("M3EAmountField", AnyView(M3EAmountField("Amount", text: .constant("12.50"), currencySymbol: "¥"))),
            ("M3EStepSliderCard", AnyView(M3EStepSliderCard("Days", value: .constant(3), in: 0...10, step: 1) { "\(Int($0))" })),
        ]
        for (name, view) in views {
            let size = try size(view, scheme: scheme)
            #expect(size.width == 360, "\(name)")
            #expect(size.height > 20 && size.height < 400, "\(name): \(size)")
        }
    }

    @Test("Each view in a grouped card is a row at least 44 points tall")
    func plainRows() throws {
        let list = M3ESegmentedCardList {
            Text(verbatim: "One")
            ForEach(["Two", "Three"], id: \.self) { Text(verbatim: $0) }
        }
        #expect(try size(list).height == 3 * 44)
    }

    @Test("A grouped card with no rows draws nothing")
    func emptyCard() {
        let renderer = ImageRenderer(content: M3ESegmentedCardList { EmptyView() }.m3eTheme())
        let image = renderer.cgImage
        #expect(image == nil || image!.width == 0 || image!.height == 0)
    }

    @Test("A setting row insets itself in a grouped card, and only there")
    func settingRowInsets() throws {
        let row = M3ESettingRow("Language", value: Text(verbatim: "English"), systemImage: "globe") {}
        // On its own, as in a list, which insets it: the badge's height.
        // (The Mac's automatic button is a bordered one; iOS's, borderless.)
        let alone = try size(row.buttonStyle(.borderless))
        #expect(alone.height == 38, "\(alone)")
        // In the card: 14 above and below, not the card's 11 as well.
        #expect(try size(M3ESegmentedCardList { row }).height == 38 + 2 * 14)
        #expect(try size(M3EFormCard { row }).height == 38 + 2 * 14)
        // One that only shows something is as tall as its neighbours.
        let shows = M3ESettingRow("Version", value: Text(verbatim: "1.0.0"), systemImage: "info.circle")
        #expect(try size(M3ESegmentedCardList { shows }).height == 38 + 2 * 14)
    }

    @Test("A toggle row insets itself in a grouped card")
    func toggleRowInsets() throws {
        let row = M3EToggleRow("Haptics", systemImage: "hand.tap.fill", isOn: .constant(true))
        #expect(try size(M3ESegmentedCardList { row }).height == 38 + 2 * 12)
    }

    @Test("A form card's header and footer sit outside its card")
    func formCardHeaderAndFooter() throws {
        let bare = try size(M3EFormCard { Text(verbatim: "Row") })
        let titled = try size(M3EFormCard("Details") { Text(verbatim: "Row") })
        let actionOnly = try size(M3EFormCard { Text(verbatim: "Row") } trailing: { Text(verbatim: "Edit") })
        let footed = try size(M3EFormCard(footer: Text(verbatim: "A note")) { Text(verbatim: "Row") })
        #expect(bare.height == 44)
        #expect(titled.height > bare.height + 12)
        #expect(actionOnly.height > bare.height + 12)
        #expect(footed.height > bare.height + 8)
    }

    @Test("A trailing view that draws nothing adds no header")
    func emptyTrailingAddsNoHeader() throws {
        func card(title: String?, editing: Bool) -> some View {
            Group {
                if let title {
                    M3EFormCard(title) { Text(verbatim: "Row") } trailing: {
                        if editing { Button("Done") {} }
                    }
                } else {
                    M3EFormCard { Text(verbatim: "Row") } trailing: {
                        if editing { Button("Done") {} }
                    }
                }
            }
        }
        let bare = try size(M3EFormCard { Text(verbatim: "Row") })
        let titled = try size(M3EFormCard("Details") { Text(verbatim: "Row") })
        #expect(try size(card(title: nil, editing: false)).height == bare.height, "no title, nothing at the end: no header")
        #expect(try size(card(title: "Details", editing: false)).height == titled.height)
        #expect(try size(card(title: nil, editing: true)).height > bare.height + 12, "the button's header")
    }

    @Test("A button at a form card's header end acts alone, as a borderless button")
    func formCardHeaderButtonIsBorderless() throws {
        // In a list an automatic button takes taps anywhere on its row, here
        // the whole card; a borderless one acts alone. That cannot be tapped
        // here, but the style shows in the button's size on the Mac, whose
        // automatic button is a bordered one.
        let borderless = try buttonSize { $0.buttonStyle(.borderless) }
        #expect(borderless != nil)
        #if os(macOS)
        let automatic = try buttonSize { $0 }
        #expect(automatic != borderless, "the Mac's automatic button is bordered")
        #endif
        let titled = try buttonSize { button in M3EFormCard("Details") { Text(verbatim: "Row") } trailing: { button } }
        #expect(titled == borderless)
        let untitled = try buttonSize { button in M3EFormCard { Text(verbatim: "Row") } trailing: { button } }
        #expect(untitled == borderless)
        // A style the caller gives the button stays.
        let bordered = try buttonSize { $0.buttonStyle(.bordered) }
        let ownStyle = try buttonSize { button in
            M3EFormCard("Details") { Text(verbatim: "Row") } trailing: { button.buttonStyle(.bordered) }
        }
        #expect(ownStyle == bordered)
    }

    @Test("A button at an input field's end acts alone, as a borderless button")
    func inputFieldTrailingButtonIsBorderless() throws {
        // As the form card's header: in a list an automatic button would
        // take taps anywhere on the field's row.
        let borderless = try buttonSize { $0.buttonStyle(.borderless) }
        let alone = try buttonSize { button in M3EInputField("Name", text: .constant("")) { button } }
        #expect(alone == borderless)
        let inCard = try buttonSize { button in
            M3ESegmentedCardList { M3EInputField("Name", text: .constant("")) { button } }
        }
        #expect(inCard == borderless)
    }

    /// The size a 60-by-10-point button is drawn at in the view `place`
    /// puts it in: as the button style there draws it.
    private func buttonSize(in place: (AnyView) -> some View) throws -> CGSize? {
        let probe = FormsButtonProbe()
        let button = Button {} label: { Color.clear.frame(width: 60, height: 10) }
            .background { GeometryReader { probe.record($0.size) } }
        _ = try size(place(AnyView(button)))
        return probe.size
    }

    @Test("A hidden label still leaves the field")
    func hiddenLabel() throws {
        let shown = try size(M3EInputField("Name", text: .constant("")))
        let hidden = try size(M3EInputField("Name", text: .constant("")).labelsHidden())
        #expect(hidden.height > 0)
        #expect(shown.height > hidden.height + 6)
        let amountShown = try size(M3EAmountField("Amount", text: .constant("")))
        let amountHidden = try size(M3EAmountField("Amount", text: .constant("")).labelsHidden())
        #expect(amountShown.height > amountHidden.height + 6)
    }

    @Test("The step slider card shows only stops, and is a plain row in a grouped card")
    func stepSliderCard() throws {
        let shown = FormsShownValues()
        let stepped = M3EStepSliderCard("Days", value: .constant(40), in: 0...100, step: 25) {
            shown.values.append($0)
            return "\($0)"
        }
        let standalone = try size(stepped)
        #expect(Set(shown.values) == [50])

        shown.values = []
        _ = try size(M3EStepSliderCard("Volume", value: .constant(40), in: 0...100) {
            shown.values.append($0)
            return "\($0)"
        })
        #expect(Set(shown.values) == [40], "a continuous slider shows the value as it is")

        shown.values = []
        _ = try size(M3EStepSliderCard("Volume", value: .constant(1.5), in: 0...1) {
            shown.values.append($0)
            return "\($0)"
        })
        #expect(Set(shown.values) == [1], "a value past the end shows as the end, where the thumb is")

        // Its own card is inset 16 above and below; as a card's row, 11.
        let row = try size(M3ESegmentedCardList { stepped })
        #expect(standalone.height - row.height == CGFloat(2 * 16 - 2 * 11))
    }

    @Test("At the accessibility sizes a setting row's value goes under its title")
    func settingRowRestacks() throws {
        let row = M3ESettingRow(
            "Currency", subtitle: Text(verbatim: "Shown on every amount"),
            value: Text(verbatim: "CNY"), systemImage: "dollarsign.circle.fill"
        ) {}
        let standard = try size(row)
        let large = try size(row, dynamicTypeSize: .accessibility3)
        #expect(large.height > standard.height)
        #if os(iOS)
        // The text grows too, on iOS.
        #expect(large.height > standard.height * 1.5)
        #endif
    }
}

/// The values a step slider card's `valueText` was given.
@MainActor
private final class FormsShownValues {
    var values: [Double] = []
}

/// The size a test's button was drawn at.
@MainActor
private final class FormsButtonProbe {
    var size: CGSize?

    func record(_ size: CGSize) -> Color {
        self.size = size
        return .clear
    }
}

#if canImport(AppKit)
// What VoiceOver reads of the fields, from SwiftUI's accessibility tree on
// the Mac (see AccessibilityHost).
@MainActor
@Suite("Forms with VoiceOver")
struct FormsAccessibilityTests {
    @Test("A field in error says so after its text, in the reader's language; one not in error does not", arguments: [
        ("en_US", "Invalid input"), ("zh-Hans", "输入无效"), ("zh_TW", "輸入內容無效"),
    ])
    func errorHint(identifier: String, words: String) throws {
        let host = AccessibilityHost(VStack {
            M3EInputField(
                "Email", text: .constant("ann@"), supportingText: Text(verbatim: "Enter a full address"), isError: true
            )
            M3EInputField("Name", text: .constant("Ann"), supportingText: Text(verbatim: "As on your card"))
            M3EAmountField("Amount", text: .constant("12"), isError: true)
            M3EAmountField("Limit", text: .constant("40"))
        }
        .environment(\.locale, Locale(identifier: identifier))
        .frame(width: 360))
        let fields = host.allElements.filter { $0.role == "AXTextField" }
        try #require(fields.count == 4)
        #expect(fields.map(\.value) == ["ann@", "Ann", "12", "40"])
        #expect(fields.map { $0.hint ?? "" } == [words, "", words, ""])
        // Each supporting line is still read, after its field.
        let read = host.elements.map { $0.role == "AXTextField" ? "field" : $0.value }
        #expect(read == ["field", "Enter a full address", "field", "As on your card", "field", "field"])
    }
}
#endif
