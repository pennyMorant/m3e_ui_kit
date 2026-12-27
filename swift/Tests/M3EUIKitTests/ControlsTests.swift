import Foundation
import SwiftUI
import Testing
@testable import M3EUIKit

/// Haptics that record what they play, on a clock the test moves on past
/// the 55 ms spacing between two haptics.
@MainActor
private final class ControlsHapticsRecorder {
    var instant = ContinuousClock().now
    var played: [M3EHapticStyle] = []
    lazy var haptics = M3EHaptics(now: { [unowned self] in instant }, play: { [unowned self] in played.append($0) })

    /// Moves the clock past the spacing, so the next haptic plays.
    func wait() { instant = instant.advanced(by: .milliseconds(100)) }
}

/// A value a `Binding` reads and writes, as a view's state would be.
@MainActor
private final class ControlsBox<Value> {
    var value: Value
    init(_ value: Value) { self.value = value }
    var binding: Binding<Value> { Binding(get: { self.value }, set: { self.value = $0 }) }
}

@MainActor
@Suite("Controls: taps and haptics")
struct ControlsInteractionTests {
    @Test("The confirm button plays a light impact, then acts; nothing while loading")
    func confirmButton() {
        let recorder = ControlsHapticsRecorder()
        var taps = 0
        ControlsInteraction.confirm(isLoading: true, haptics: recorder.haptics) { taps += 1 }
        #expect(taps == 0)
        #expect(recorder.played.isEmpty)
        ControlsInteraction.confirm(isLoading: false, haptics: recorder.haptics) { taps += 1 }
        #expect(taps == 1)
        #expect(recorder.played == [.light])
    }

    @Test("A state card's button plays a light impact, then acts")
    func cardAction() {
        let recorder = ControlsHapticsRecorder()
        var taps = 0
        ControlsInteraction.cardAction(haptics: recorder.haptics) { taps += 1 }
        #expect(taps == 1)
        #expect(recorder.played == [.light])
    }

    @Test("Confirming plays medium when destructive, light otherwise; cancelling a selection tick")
    func dialog() {
        let recorder = ControlsHapticsRecorder()
        var confirmed = 0
        var cancelled = 0
        ControlsInteraction.dialogConfirm(isDestructive: true, haptics: recorder.haptics) { confirmed += 1 }
        recorder.wait()
        ControlsInteraction.dialogConfirm(isDestructive: false, haptics: recorder.haptics) { confirmed += 1 }
        recorder.wait()
        ControlsInteraction.dialogCancel(haptics: recorder.haptics) { cancelled += 1 }
        recorder.wait()
        ControlsInteraction.dialogCancel(haptics: recorder.haptics, action: nil)
        #expect(confirmed == 2)
        #expect(cancelled == 1)
        #expect(recorder.played == [.medium, .light, .selection, .selection])
    }

    @Test("The confirming button is destructive when asked, else the confirm role")
    func confirmRole() {
        #expect(ControlsConfirmDialog.confirmRole(isDestructive: true) == .destructive)
        #expect(ControlsConfirmDialog.confirmRole(isDestructive: false) == .confirm)
    }

    @Test("A new segment ticks and becomes the selection; the selected one does nothing")
    func segment() {
        let recorder = ControlsHapticsRecorder()
        var selection = "week"
        #expect(ControlsInteraction.segmentTap("week", selection: &selection, haptics: recorder.haptics) == false)
        #expect(selection == "week")
        #expect(recorder.played.isEmpty)
        #expect(ControlsInteraction.segmentTap("month", selection: &selection, haptics: recorder.haptics))
        #expect(selection == "month")
        #expect(recorder.played == [.selection])
    }

    @Test("Tapping the selected segment leaves the app's binding alone; another sets it once")
    func segmentBinding() {
        let recorder = ControlsHapticsRecorder()
        var value = "week"
        var writes = 0
        let selection = Binding(get: { value }, set: { value = $0; writes += 1 })
        let control = M3EPillSegmentedControl(selection: selection, items: [
            M3EPillSegmentItem("Week", value: "week"), M3EPillSegmentItem("Month", value: "month"),
        ])
        control.select("week", haptics: recorder.haptics)
        #expect(writes == 0)
        #expect(recorder.played.isEmpty)
        control.select("month", haptics: recorder.haptics)
        #expect(writes == 1)
        #expect(value == "month")
        #expect(recorder.played == [.selection])
    }

    @Test("A chip not selected ticks and selects; selected, it reselects silently")
    func pill() {
        let recorder = ControlsHapticsRecorder()
        var selects = 0
        var reselects = 0
        ControlsInteraction.pillTap(
            isSelected: false, enableHaptics: true, haptics: recorder.haptics,
            select: { selects += 1 }, reselect: { reselects += 1 }
        )
        recorder.wait()
        ControlsInteraction.pillTap(
            isSelected: true, enableHaptics: true, haptics: recorder.haptics,
            select: { selects += 1 }, reselect: { reselects += 1 }
        )
        recorder.wait()
        ControlsInteraction.pillTap(
            isSelected: true, enableHaptics: true, haptics: recorder.haptics,
            select: { selects += 1 }, reselect: nil
        )
        #expect(selects == 1)
        #expect(reselects == 1)
        #expect(recorder.played == [.selection])
    }

    @Test("A chip without its haptics selects silently")
    func pillWithoutHaptics() {
        let recorder = ControlsHapticsRecorder()
        var selects = 0
        ControlsInteraction.pillTap(
            isSelected: false, enableHaptics: false, haptics: recorder.haptics,
            select: { selects += 1 }, reselect: nil
        )
        #expect(selects == 1)
        #expect(recorder.played.isEmpty)
    }

    @Test("The tile's row ticks and opens, then closes; without its haptics, silently")
    func tileToggle() {
        let recorder = ControlsHapticsRecorder()
        var isExpanded = false
        ControlsInteraction.tileToggle(isExpanded: &isExpanded, enableHaptics: true, haptics: recorder.haptics)
        #expect(isExpanded)
        recorder.wait()
        ControlsInteraction.tileToggle(isExpanded: &isExpanded, enableHaptics: true, haptics: recorder.haptics)
        #expect(!isExpanded)
        recorder.wait()
        ControlsInteraction.tileToggle(isExpanded: &isExpanded, enableHaptics: false, haptics: recorder.haptics)
        #expect(isExpanded)
        #expect(recorder.played == [.selection, .selection])
    }

    @Test("Picking a choice in the open tile sets it and closes the tile")
    func tilePick() {
        let recorder = ControlsHapticsRecorder()
        let selection = ControlsBox("English")
        let isExpanded = ControlsBox(true)
        let choice = ControlsInteraction.tileChoice(selection: selection.binding, isExpanded: isExpanded.binding)
        #expect(choice.wrappedValue == "English")
        // As the tile's pill group plays a tap on "French".
        ControlsInteraction.pillTap(
            isSelected: choice.wrappedValue == "French", enableHaptics: true, haptics: recorder.haptics,
            select: { choice.wrappedValue = "French" }, reselect: { isExpanded.value = false }
        )
        #expect(selection.value == "French")
        #expect(!isExpanded.value)
        #expect(recorder.played == [.selection])
    }

    @Test("Tapping the tile's current choice only closes it, silently")
    func tileReselect() {
        let recorder = ControlsHapticsRecorder()
        let selection = ControlsBox("English")
        let isExpanded = ControlsBox(true)
        let choice = ControlsInteraction.tileChoice(selection: selection.binding, isExpanded: isExpanded.binding)
        ControlsInteraction.pillTap(
            isSelected: choice.wrappedValue == "English", enableHaptics: true, haptics: recorder.haptics,
            select: { choice.wrappedValue = "English" }, reselect: { isExpanded.value = false }
        )
        #expect(selection.value == "English")
        #expect(!isExpanded.value)
        #expect(recorder.played.isEmpty)
    }
}

@Suite("Controls: labels and rules")
struct ControlsRulesTests {
    @Test("Retry and Cancel come from the kit's table, in the locale's language", arguments: [
        ("en_US", "Retry", "Cancel"), ("fr_FR", "Retry", "Cancel"),
        ("zh-Hans", "重试", "取消"), ("zh_TW", "重試", "取消"),
    ])
    func labels(identifier: String, retry: String, cancel: String) {
        let locale = Locale(identifier: identifier)
        #expect(ControlsLabels.retry(locale) == retry)
        #expect(ControlsLabels.cancel(locale) == cancel)
    }

    @Test("A nil or blank subtitle is none")
    func subtitle() {
        #expect(M3EExpandablePillTile<String>.visibleSubtitle(nil) == nil)
        #expect(M3EExpandablePillTile<String>.visibleSubtitle("") == nil)
        #expect(M3EExpandablePillTile<String>.visibleSubtitle(" \n ") == nil)
        #expect(M3EExpandablePillTile<String>.visibleSubtitle("For the whole app") == "For the whole app")
    }

    @Test("The chevron turns down when open, either way round")
    func chevron() {
        #expect(M3EExpandablePillTile<String>.chevronDegrees(isExpanded: false, layoutDirection: .leftToRight) == 0)
        #expect(M3EExpandablePillTile<String>.chevronDegrees(isExpanded: true, layoutDirection: .leftToRight) == 90)
        #expect(M3EExpandablePillTile<String>.chevronDegrees(isExpanded: false, layoutDirection: .rightToLeft) == 0)
        #expect(M3EExpandablePillTile<String>.chevronDegrees(isExpanded: true, layoutDirection: .rightToLeft) == -90)
    }

    @Test("Reduce Motion takes the animation away")
    func reducedMotion() {
        #expect(ControlsMotion.animation(ControlsMotion.segment, reduceMotion: true) == nil)
        #expect(ControlsMotion.animation(ControlsMotion.segment, reduceMotion: false) == ControlsMotion.segment)
    }

    @Test("Segments are 3 points apart and in from the track")
    func segmentGap() {
        #expect(M3EPillSegmentedControl<String>.gap == 3)
    }

    @Test("A destructive alert always has its cancel button; another, as asked", arguments: [
        (true, false, true), (false, false, false), (true, true, true), (false, true, true),
    ])
    func cancelButton(requested: Bool, isDestructive: Bool, shows: Bool) {
        #expect(ControlsConfirmDialog.showsCancelButton(requested, isDestructive: isDestructive) == shows)
    }

    @Test("Segments of a Sendable value are Sendable, so a static can keep them")
    func sendableSegments() {
        #expect(ControlsStaticSegments.periods.map(\.value) == [1, 2])
        #expect(ControlsStaticSegments.periods.map(\.systemImage) == [nil, "calendar"])
    }
}

/// Segments in a static, as an app keeps a fixed set: Swift 6 allows a
/// static only of a Sendable type.
private enum ControlsStaticSegments {
    static let periods = [
        M3EPillSegmentItem("Week", value: 1),
        M3EPillSegmentItem("Month", value: 2, systemImage: "calendar"),
    ]
}

@Suite("Controls: flow layout")
struct ControlsFlowLayoutTests {
    private func arrange(_ widths: [CGFloat], in width: CGFloat?) -> (frames: [CGRect], size: CGSize) {
        ControlsFlowLayout.arrange(
            widths.map { CGSize(width: $0, height: 36) }, maxWidth: width, spacing: 8, lineSpacing: 8
        )
    }

    @Test("Views run along a line, 8 apart, and wrap where the next would not fit")
    func wraps() {
        let result = arrange([60, 80, 100], in: 160)
        #expect(result.frames == [
            CGRect(x: 0, y: 0, width: 60, height: 36),
            CGRect(x: 68, y: 0, width: 80, height: 36),
            CGRect(x: 0, y: 44, width: 100, height: 36),
        ])
        #expect(result.size == CGSize(width: 148, height: 80))
    }

    @Test("A view that just fits stays on the line")
    func exactFit() {
        let result = arrange([76, 76], in: 160)
        #expect(result.frames.map(\.minY) == [0, 0])
        #expect(result.size.width == 160)
    }

    @Test("With no width limit, one line")
    func unlimited() {
        let result = arrange([60, 80, 100], in: nil)
        #expect(result.frames.map(\.minY) == [0, 0, 0])
        #expect(result.size == CGSize(width: 256, height: 36))
    }

    @Test("A view wider than the line is narrowed to it, on a line of its own")
    func narrowed() {
        let result = arrange([40, 300, 40], in: 200)
        #expect(result.frames.map(\.width) == [40, 200, 40])
        #expect(result.frames.map(\.minY) == [0, 44, 88])
    }

    @Test("No views take no space")
    func empty() {
        #expect(arrange([], in: 200).size == .zero)
    }
}

@Suite("Controls: segment layout")
struct ControlsSegmentLayoutTests {
    private let own: [CGFloat] = [40, 50, 100]

    private func widths(in width: CGFloat?, equal: Bool, fills: Bool) -> [CGFloat] {
        ControlsSegmentLayout.widths(own, in: width, equalWidths: equal, fills: fills, spacing: 3)
    }

    @Test("Equal widths want the widest segment's width each, so ViewThatFits sees what they need")
    func equalOwnWidth() {
        #expect(widths(in: nil, equal: true, fills: true) == [100, 100, 100])
        #expect(widths(in: .infinity, equal: true, fills: true) == [100, 100, 100])
    }

    @Test("Given more, equal widths share the row equally")
    func equalShares() {
        #expect(widths(in: 366, equal: true, fills: true) == [120, 120, 120])
    }

    @Test("Title widths want each title's own")
    func titlesOwnWidth() {
        #expect(widths(in: nil, equal: false, fills: true) == own)
        #expect(widths(in: nil, equal: false, fills: false) == own)
    }

    @Test("Given more, title widths that fill share what is over; others keep their own")
    func titlesShareWhatIsOver() {
        #expect(widths(in: 286, equal: false, fills: true) == [70, 80, 130])
        #expect(widths(in: 286, equal: false, fills: false) == own)
    }

    @Test("Given less, each segment gives up its share")
    func narrowed() {
        #expect(widths(in: 101, equal: false, fills: true) == [20, 25, 50])
        #expect(widths(in: 156, equal: true, fills: true) == [50, 50, 50])
    }

    @Test("No segments, no widths")
    func noSegments() {
        #expect(ControlsSegmentLayout.widths([], in: 200, equalWidths: true, fills: true, spacing: 3).isEmpty)
    }
}

@MainActor
@Suite("Controls: rendering")
struct ControlsRenderingTests {
    enum Language: String, CaseIterable { case english = "English", french = "French", german = "German" }

    /// The size `view` renders at, offered `width`, in the kit's theme.
    private func rendered(
        _ view: some View,
        width: CGFloat = 390,
        scheme: ColorScheme = .light,
        textSize: DynamicTypeSize = .large
    ) throws -> CGSize {
        let renderer = ImageRenderer(content: view
            .m3eTheme()
            .environment(\.colorScheme, scheme)
            .environment(\.dynamicTypeSize, textSize))
        renderer.proposedSize = ProposedViewSize(width: width, height: nil)
        return try #require(renderer.cgImage).size(scale: renderer.scale)
    }

    private func components() -> [(String, AnyView)] {
        let segments = [
            M3EPillSegmentItem("Week", value: "week"),
            M3EPillSegmentItem("Month", value: "month", systemImage: "calendar"),
        ]
        return [
            ("confirm button", AnyView(M3EConfirmButton("Save") {})),
            ("loading confirm button", AnyView(M3EConfirmButton("Save", isLoading: true) {})),
            ("empty state card", AnyView(M3EEmptyStateCard(
                "No transactions", description: Text("Transactions you add appear here."), actionTitle: "Add"
            ) {})),
            ("error state card", AnyView(M3EErrorStateCard("Couldn't load", description: Text("Try again.")) {})),
            ("error state card, icon", AnyView(M3EErrorStateCard("Couldn't load", description: Text("Try again."), retrySystemImage: "arrow.clockwise") {})),
            ("inline error card", AnyView(M3EInlineErrorCard("Rates couldn't refresh.") {})),
            ("confirm dialog's host", AnyView(Text("Budget").padding().m3eConfirmDialog(
                "Delete?", isPresented: .constant(false), confirmTitle: "Delete", isDestructive: true
            ) {} message: { Text("Its history goes too.") })),
            ("segmented control", AnyView(M3EPillSegmentedControl(selection: .constant("week"), items: segments))),
            ("content-width segmented control", AnyView(M3EPillSegmentedControl(
                selection: .constant("month"), items: segments, equalWidth: false
            ))),
            ("chip", AnyView(M3ESelectablePillChip("Food", systemImage: "fork.knife", isSelected: true) {})),
            ("outlined chip", AnyView(M3ESelectablePillChip(
                "Food", isSelected: false, style: .filledSelectedOutlineRest
            ) {})),
            ("pill group", AnyView(M3ESelectablePillGroup(
                Language.allCases, selection: .constant(.english)
            ) { Text($0.rawValue) })),
            ("expandable pill tile", AnyView(M3EExpandablePillTile(
                "Language", subtitle: "For the whole app", systemImage: "globe",
                items: Language.allCases, selection: .constant(.english), selectedBadgeLabel: Text("EN")
            ) { Text($0.rawValue) })),
        ]
    }

    @Test("Every component lays out at a sensible size, light and dark")
    func everyComponent() throws {
        for scheme in [ColorScheme.light, .dark] {
            for (name, view) in components() {
                let size = try rendered(view, scheme: scheme)
                #expect(size.width > 0 && size.width <= 390, "\(name) in \(scheme): \(size)")
                #expect(size.height >= 20 && size.height < 400, "\(name) in \(scheme): \(size)")
            }
        }
    }

    @Test("Full-width components take the width they are offered")
    func fullWidth() throws {
        let views: [AnyView] = [
            AnyView(M3EConfirmButton("Save") {}),
            AnyView(M3EEmptyStateCard("Empty", description: Text("Nothing yet."))),
            AnyView(M3EErrorStateCard("Couldn't load", description: Text("Try again.")) {}),
            AnyView(M3EInlineErrorCard("Couldn't refresh.") {}),
            AnyView(M3EPillSegmentedControl(selection: .constant(1), items: [
                M3EPillSegmentItem("One", value: 1), M3EPillSegmentItem("Two", value: 2),
            ])),
            AnyView(M3ESelectablePillGroup([1, 2], selection: .constant(1)) { Text("\($0)") }),
        ]
        for view in views {
            #expect(try rendered(view, width: 320).width == 320)
        }
    }

    @Test("A chip takes at least iOS's 44-point tap target")
    func chipTarget() throws {
        let size = try rendered(M3ESelectablePillChip("A", isSelected: false) {}.fixedSize())
        #expect(size.width >= 44)
        #expect(size.height >= 44)
    }

    @Test("Chips that do not fit on a line wrap onto the next")
    func groupWraps() throws {
        let items = (1...12).map { "Choice \($0)" }
        let group = M3ESelectablePillGroup(items, selection: .constant("Choice 1")) { Text($0) }
        let wide = try rendered(group, width: 2000)
        let narrow = try rendered(group, width: 240)
        #expect(narrow.height > wide.height * 2)
    }

    @Test("The open tile shows its choices beneath the row")
    func tileOpens() throws {
        func tile(isExpanded: Bool) -> some View {
            M3EExpandablePillTile(
                "Language", systemImage: "globe", items: Language.allCases, selection: .constant(.english),
                selectedBadgeLabel: Text("EN"), isExpanded: .constant(isExpanded)
            ) { Text($0.rawValue) }
        }
        let closed = try rendered(tile(isExpanded: false))
        let open = try rendered(tile(isExpanded: true))
        #expect(closed.height >= 58)
        #expect(open.height > closed.height + 40)
    }

    /// The columns of `view`, rendered `width` wide at 1x in a pure blue
    /// tint, that are that blue on the middle row: where a selected
    /// segment's capsule is, as nothing else is drawn in the tint.
    private func tintColumns(_ view: some View, width: CGFloat) throws -> [Int] {
        let renderer = ImageRenderer(content: view.m3eTheme(themeMode: .light, tint: Color(red: 0, green: 0, blue: 1)))
        renderer.proposedSize = ProposedViewSize(width: width, height: nil)
        renderer.scale = 1
        let image = try #require(renderer.cgImage)
        var pixels = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let context = try #require(CGContext(
            data: &pixels, width: image.width, height: image.height, bitsPerComponent: 8,
            bytesPerRow: image.width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        let row = image.height / 2
        return (0..<image.width).filter { x in
            let i = (row * image.width + x) * 4
            return pixels[i] < 60 && pixels[i + 1] < 60 && pixels[i + 2] > 200 && pixels[i + 3] > 200
        }
    }

    /// The contrast of a title in `view` against the fill behind it, in
    /// `scheme`, over the page's white (black in dark mode). The title is a
    /// solid block (█), whose middle is at `titleX` points across `view`,
    /// rendered `width` wide, on its middle row; the fill is sampled on that
    /// row 6 points in from the end of what is drawn, at the side `fromEnd`
    /// says.
    private func titleContrast(
        _ view: some View, width: CGFloat, scheme: ColorScheme, titleX: CGFloat, fromEnd: Bool
    ) throws -> Double {
        let page = scheme == .dark ? Color.Resolved(red: 0, green: 0, blue: 0) : Color.Resolved(red: 1, green: 1, blue: 1)
        let renderer = ImageRenderer(content: view
            .frame(width: width)
            .background(Color(page))
            .m3eTheme(themeMode: scheme == .dark ? .dark : .light)
            .environment(\.colorScheme, scheme))
        renderer.scale = 2
        let image = try #require(renderer.cgImage)
        var pixels = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let context = try #require(CGContext(
            data: &pixels, width: image.width, height: image.height, bitsPerComponent: 8,
            bytesPerRow: image.width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        let row = image.height / 2
        func color(_ x: Int) -> Color.Resolved {
            let i = (row * image.width + x) * 4
            return Color.Resolved(
                red: Float(pixels[i]) / 255, green: Float(pixels[i + 1]) / 255, blue: Float(pixels[i + 2]) / 255
            )
        }
        func isPage(_ x: Int) -> Bool {
            let c = color(x)
            return abs(c.red - page.red) + abs(c.green - page.green) + abs(c.blue - page.blue) < 0.02
        }
        let drawn = (0..<image.width).filter { !isPage($0) }
        let edge = try #require(fromEnd ? drawn.last : drawn.first)
        let fill = color(edge + (fromEnd ? -12 : 12))
        let title = color(Int(titleX * 2))
        return BrandColorTests.contrast(BrandColorTests.luminance(title), BrandColorTests.luminance(fill))
    }

    @Test("An unselected chip's and segment's titles read at 4.5:1 or more on their fill, light and dark", arguments: [
        ColorScheme.light, .dark,
    ])
    func unselectedTitleContrast(scheme: ColorScheme) throws {
        // As iOS's segmented control draws an unselected title, in the
        // label colour: iOS's secondary label colour reads at about 3:1 on
        // the tertiary fill in light mode (#3C3C43 at 60% on #767680 at 12%
        // over white), short of the 4.5:1 text needs.
        let chip = try titleContrast(
            M3ESelectablePillChip("███", isSelected: false) {}.fixedSize(),
            width: 120, scheme: scheme, titleX: 60, fromEnd: false
        )
        #expect(chip >= 4.5, "the chip's title at \(chip):1")
        // The second of two segments, 300 points wide: its title's middle
        // is half a segment past the first and the gaps.
        let segments = try titleContrast(
            M3EPillSegmentedControl(selection: .constant(1), items: [
                M3EPillSegmentItem("A", value: 1), M3EPillSegmentItem("███", value: 2),
            ]),
            width: 300, scheme: scheme, titleX: 3 + (300 - 9) / 2 + 3 + (300 - 9) / 4, fromEnd: true
        )
        #expect(segments >= 4.5, "the segment's title at \(segments):1")
    }

    @Test("In iOS's own colours, the label colour reads at 4.5:1 or more on the tertiary fill; the secondary does not in light mode")
    func iOSLabelOnFill() {
        typealias Card = DisplayStatBentoCardTests
        func rgb(_ hex: Int) -> Color.Resolved {
            Color.Resolved(
                red: Float((hex >> 16) & 0xFF) / 255, green: Float((hex >> 8) & 0xFF) / 255, blue: Float(hex & 0xFF) / 255
            )
        }
        func contrast(_ a: Color.Resolved, _ b: Color.Resolved) -> Double {
            BrandColorTests.contrast(BrandColorTests.luminance(a), BrandColorTests.luminance(b))
        }
        // tertiarySystemFill over the system background; label and
        // secondaryLabel over that.
        let lightFill = Card.composite(rgb(0x767680), opacity: 0.12, over: rgb(0xFFFFFF))
        let darkFill = Card.composite(rgb(0x767680), opacity: 0.24, over: rgb(0x000000))
        #expect(contrast(rgb(0x000000), lightFill) >= 4.5)
        #expect(contrast(rgb(0xFFFFFF), darkFill) >= 4.5)
        #expect(contrast(Card.composite(rgb(0x3C3C43), opacity: 0.6, over: lightFill), lightFill) < 4.5)
    }

    /// The width of the selected segment's capsule in `view`.
    private func capsuleWidth(_ view: some View, width: CGFloat) throws -> CGFloat {
        let columns = try tintColumns(view, width: width)
        let first = try #require(columns.first)
        let last = try #require(columns.last)
        return CGFloat(last - first + 1)
    }

    @Test("Equal widths that fit share the row equally")
    func equalSegments() throws {
        let control = M3EPillSegmentedControl(selection: .constant(1), items: [
            M3EPillSegmentItem("One", value: 1), M3EPillSegmentItem("Two", value: 2),
        ])
        // (320 - 3 - 3 - 3) / 2, give or take the capsule's soft edge.
        #expect(abs(try capsuleWidth(control, width: 320) - 155.5) <= 2)
    }

    @Test("Where equal widths would cut a title short, each segment is as wide as its title, still filling the row")
    func titleWidthSegments() throws {
        let long = M3EPillSegmentItem("Transfers between accounts", value: 4)
        let alone = try capsuleWidth(
            M3EPillSegmentedControl(selection: .constant(4), items: [long], equalWidth: false), width: 358
        )
        let control = M3EPillSegmentedControl(selection: .constant(4), items: [
            M3EPillSegmentItem("All", value: 1), M3EPillSegmentItem("Out", value: 2),
            M3EPillSegmentItem("In", value: 3), long,
        ])
        #expect(try capsuleWidth(control, width: 358) >= alone)
        #expect(try rendered(control, width: 358).width == 358)
        // Where equal widths fit, they are kept.
        #expect(abs(try capsuleWidth(control, width: 900) - (900 - 6 - 9) / 4) <= 2)
    }

    @Test("Right to left, the first segment is on the right")
    func rightToLeftSegments() throws {
        let control = M3EPillSegmentedControl(selection: .constant(1), items: [
            M3EPillSegmentItem("One", value: 1), M3EPillSegmentItem("Two", value: 2),
        ])
        let columns = try tintColumns(control.environment(\.layoutDirection, .rightToLeft), width: 300)
        #expect(!columns.isEmpty)
        #expect(columns.allSatisfy { $0 > 150 })
    }

    @Test("Of two segments with one value, only the first is selected")
    func duplicateValues() throws {
        let control = M3EPillSegmentedControl(selection: .constant(1), items: [
            M3EPillSegmentItem("One", value: 1), M3EPillSegmentItem("Also one", value: 1),
        ])
        let columns = try tintColumns(control, width: 300)
        #expect(!columns.isEmpty)
        #expect(columns.allSatisfy { $0 < 150 }, "the capsule is under the second segment")
    }

    @Test("A segmented control without segments draws nothing")
    func emptySegments() {
        let renderer = ImageRenderer(content: M3EPillSegmentedControl<Int>(selection: .constant(0), items: [])
            .m3eTheme())
        let image = renderer.cgImage
        #expect(image == nil || image?.width == 0)
    }

    #if os(iOS)
    // Dynamic Type scales only on iOS; the Mac has none.
    @Test("At accessibility text sizes the cards grow and the inline card restacks")
    func accessibilitySizes() throws {
        let inline = M3EInlineErrorCard("Rates couldn't refresh.") {}
        #expect(try rendered(inline, textSize: .accessibility3).height > rendered(inline).height)
        let segments = M3EPillSegmentedControl(selection: .constant(1), items: [
            M3EPillSegmentItem("Weekly", value: 1), M3EPillSegmentItem("Monthly", value: 2),
        ])
        #expect(try rendered(segments, textSize: .accessibility3).height > rendered(segments).height)
        let tile = M3EExpandablePillTile(
            "Language", systemImage: "globe", items: Language.allCases, selection: .constant(.english),
            selectedBadgeLabel: Text("EN")
        ) { Text($0.rawValue) }
        #expect(try rendered(tile, textSize: .accessibility3).height > rendered(tile).height)
    }
    #endif
}
