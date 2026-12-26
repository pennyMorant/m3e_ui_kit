import SwiftUI
import Testing
@testable import M3EUIKit

/// The pixels of a view, rendered `width` points wide at 1x in the kit's
/// light theme on white, read in sRGB. (On the Mac the renderer draws an
/// AppKit view, a text field or a switch, as a placeholder: a red sign in a
/// yellow frame.)
private struct FormsPixels: CustomTestStringConvertible {
    let width: Int
    let height: Int
    private let bytes: [UInt8]

    @MainActor
    init(_ view: some View, width: CGFloat = 360) throws {
        let renderer = ImageRenderer(content: view
            .frame(width: width)
            .background(Color.white)
            .m3eTheme(themeMode: .light)
            .environment(\.colorScheme, .light))
        renderer.scale = 1
        // An SF Symbol may not be drawn yet on a first render: render until
        // two renders, a moment apart, agree.
        var last: [UInt8]?
        var size = (0, 0)
        for attempt in 0..<5 {
            if attempt > 0 { RunLoop.main.run(until: Date().addingTimeInterval(0.05)) }
            let image = try #require(renderer.cgImage)
            size = (image.width, image.height)
            var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
            let context = try #require(CGContext(
                data: &bytes, width: image.width, height: image.height, bitsPerComponent: 8,
                bytesPerRow: image.width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ))
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            if bytes == last { break }
            last = bytes
        }
        (self.width, self.height) = size
        bytes = last ?? []
    }

    var testDescription: String { "\(width)x\(height) pixels" }

    func color(_ x: Int, _ y: Int) -> Color.Resolved {
        let i = (y * width + x) * 4
        return Color.Resolved(
            red: Float(bytes[i]) / 255, green: Float(bytes[i + 1]) / 255, blue: Float(bytes[i + 2]) / 255
        )
    }

    /// The darkest pixel in the columns `xs` of the rows `ys` that is
    /// `included`, or nil when every pixel there is the white page or the
    /// card's fill.
    func darkest(
        xs: Range<Int>, ys: Range<Int>, where included: (Color.Resolved) -> Bool = { _ in true }
    ) -> Color.Resolved? {
        var best: Color.Resolved?
        for y in ys.clamped(to: 0..<height) {
            for x in xs.clamped(to: 0..<width) {
                let c = color(x, y)
                guard included(c) else { continue }
                if c.red + c.green + c.blue < 2.9, c.red + c.green + c.blue < (best.map { $0.red + $0.green + $0.blue } ?? 3) {
                    best = c
                }
            }
        }
        return best
    }

    /// The bands of rows with something drawn in them, top to bottom.
    func inkBands() -> [Range<Int>] {
        var bands: [Range<Int>] = []
        var start: Int?
        for y in 0..<height {
            let ink = darkest(xs: 0..<width, ys: y..<(y + 1)) != nil
            if ink, start == nil { start = y }
            if !ink, let s = start { bands.append(s..<y); start = nil }
        }
        if let s = start { bands.append(s..<height) }
        return bands
    }
}

private func isNear(_ a: Color.Resolved, _ b: Color.Resolved, _ tolerance: Float = 0.02) -> Bool {
    abs(a.red - b.red) <= tolerance && abs(a.green - b.green) <= tolerance && abs(a.blue - b.blue) <= tolerance
}

/// Whether `c` is a grey: no channel stands out, as no tint or red does.
private func isGrey(_ c: Color.Resolved) -> Bool {
    max(c.red, c.green, c.blue) - min(c.red, c.green, c.blue) < 0.03
}

private let blue = Color(red: 0, green: 0, blue: 1)

@MainActor
@Suite("Form components disabled")
struct FormsDisabledTests {
    /// The tertiary colour on a grouped card: what a disabled part is drawn in.
    private func tertiary() throws -> Color.Resolved {
        let pixels = try FormsPixels(M3ESegmentedCardList {
            Text(verbatim: "█").foregroundStyle(.tertiary)
        })
        return try #require(pixels.darkest(xs: 0..<pixels.width, ys: 0..<pixels.height))
    }

    @Test("A disabled setting row's texts are in the tertiary colour, its badge at half opacity")
    func settingRow() throws {
        let tertiary = try tertiary()
        let pixels = try FormsPixels(M3ESegmentedCardList {
            M3ESettingRow(
                "█", subtitle: Text(verbatim: "█"), value: Text(verbatim: "█"),
                systemImage: "globe", iconTint: blue, showsChevron: false
            ) {}
            .disabled(true)
        })
        // Past the badge (16 + 38 + 14): the title, subtitle and value.
        let texts = try #require(pixels.darkest(xs: 68..<pixels.width, ys: 0..<pixels.height))
        #expect(isNear(texts, tertiary), "texts \(texts), tertiary \(tertiary)")
        // The badge's square, 3 points in from its leading edge, halfway
        // between its tint and the card.
        let y = pixels.height / 2
        let badge = pixels.color(16 + 3, y)
        let card = pixels.color(pixels.width - 4, y)
        let half = Color.Resolved(red: card.red / 2, green: card.green / 2, blue: (card.blue + 1) / 2)
        #expect(isNear(badge, half), "badge \(badge), half its tint on \(card): \(half)")
    }

    @Test("A disabled toggle row's texts and badge are drawn as a disabled setting row's")
    func toggleRow() throws {
        let tertiary = try tertiary()
        let pixels = try FormsPixels(M3ESegmentedCardList {
            M3EToggleRow("█", subtitle: Text(verbatim: "█"), systemImage: "globe", iconTint: blue, isOn: .constant(true))
                .disabled(true)
        })
        // The texts' greys, before the switch: the Mac's renderer draws the
        // switch as a placeholder.
        let texts = try #require(pixels.darkest(xs: 68..<200, ys: 0..<pixels.height, where: isGrey))
        #expect(isNear(texts, tertiary), "texts \(texts), tertiary \(tertiary)")
        let y = pixels.height / 2
        let badge = pixels.color(16 + 3, y)
        #expect(badge.red > 0.3 && badge.red < 0.7 && badge.blue > 0.95, "badge \(badge)")
    }

    @Test("A disabled field's label and supporting line are in the tertiary colour, in error too")
    func inputField() throws {
        let tertiary = try tertiary()
        let pixels = try FormsPixels(M3ESegmentedCardList {
            M3EInputField("█", text: .constant("Ann"), supportingText: Text(verbatim: "█"), isError: true)
                .disabled(true)
        })
        let bands = pixels.inkBands()
        try #require(bands.count >= 3, "bands \(bands)")
        let label = try #require(pixels.darkest(xs: 0..<pixels.width, ys: bands[0]))
        let supporting = try #require(pixels.darkest(xs: 0..<pixels.width, ys: bands[bands.count - 1]))
        #expect(isNear(label, tertiary), "label \(label), tertiary \(tertiary)")
        #expect(isNear(supporting, tertiary), "supporting line \(supporting), tertiary \(tertiary)")
    }

    @Test("A disabled field's error mark is in the tertiary colour, not red")
    func errorMark() throws {
        let tertiary = try tertiary()
        func mark(disabled: Bool) throws -> Color.Resolved {
            let pixels = try FormsPixels(M3ESegmentedCardList { FormsErrorMark().disabled(disabled) }, width: 120)
            return try #require(pixels.darkest(xs: 0..<pixels.width, ys: 0..<pixels.height))
        }
        let enabled = try mark(disabled: false)
        #expect(enabled.red > enabled.green + 0.3, "enabled \(enabled)")
        let disabled = try mark(disabled: true)
        #expect(isGrey(disabled) && isNear(disabled, tertiary), "disabled \(disabled), tertiary \(tertiary)")
    }

    @Test("A disabled amount field's label and currency symbol are in the tertiary colour, not the tint")
    func amountField() throws {
        let tertiary = try tertiary()
        let pixels = try FormsPixels(M3ESegmentedCardList {
            M3EAmountField("█", text: .constant("12"), currencySymbol: "█")
                .disabled(true)
        }.tint(blue))
        let bands = pixels.inkBands()
        try #require(bands.count >= 2, "bands \(bands)")
        let label = try #require(pixels.darkest(xs: 0..<pixels.width, ys: bands[0]))
        #expect(isNear(label, tertiary), "label \(label), tertiary \(tertiary)")
        let symbol = try #require(pixels.darkest(xs: 16..<36, ys: bands[1].lowerBound..<pixels.height))
        #expect(isGrey(symbol) && isNear(symbol, tertiary), "symbol \(symbol), tertiary \(tertiary)")
    }

    @Test("A disabled search bar's magnifying glass is in the tertiary colour")
    func searchBar() throws {
        // On the glass, which the Mac's renderer draws only while it does
        // not answer touches, as a disabled bar's does not, and not on every
        // render: a grey about the tertiary colour on white, the glass a
        // little darker (the secondary colour of an enabled bar's is far
        // darker, about #8A8A8A).
        let onWhite = try FormsPixels(Text(verbatim: "█").foregroundStyle(.tertiary))
        let tertiary = try #require(onWhite.darkest(xs: 0..<onWhite.width, ys: 0..<onWhite.height))
        var glass: Color.Resolved?
        for _ in 0..<10 where glass == nil {
            let pixels = try FormsPixels(M3ESearchBar(text: .constant("rent")).disabled(true))
            glass = pixels.darkest(xs: 8..<34, ys: 0..<pixels.height)
            if glass == nil { RunLoop.main.run(until: Date().addingTimeInterval(0.1)) }
        }
        let icon = try #require(glass)
        let sum = { (c: Color.Resolved) in c.red + c.green + c.blue }
        #expect(isGrey(icon) && sum(icon) >= sum(tertiary) - 0.2, "glass \(icon), tertiary \(tertiary)")
    }
}

#if canImport(AppKit)
@MainActor
@Suite("Form components disabled, with VoiceOver")
struct FormsDisabledAccessibilityTests {
    @Test("Disabled rows, fields and the search field are dimmed for VoiceOver; enabled ones are not",
          arguments: [true, false])
    func dimmed(disabled: Bool) throws {
        let host = AccessibilityHost(VStack {
            M3ESegmentedCardList {
                M3ESettingRow("Currency", value: Text(verbatim: "CNY")) {}
                M3EToggleRow("Sync", isOn: .constant(true))
            }
            M3EInputField("Note", text: .constant("Lunch"))
            M3EAmountField("Amount", text: .constant("12"))
            M3ESearchBar(text: .constant("rent"))
        }
        .disabled(disabled))
        let elements = host.allElements
        let row = try #require(elements.first { $0.role == "AXButton" && ($0.label ?? "").contains("Currency") })
        let toggle = try #require(elements.first { $0.role == "AXCheckBox" || $0.role == "AXSwitch" })
        let fields = elements.filter { $0.role == "AXTextField" }
        try #require(fields.count == 3, "fields \(fields.map(\.label))")
        let clear = try #require(elements.first { $0.role == "AXButton" && $0.label == "Clear" })
        for element in [row, toggle, clear] + fields {
            #expect(element.isEnabled == !disabled, "\(element.role ?? "?") \(element.label ?? "")")
        }
    }
}
#endif
