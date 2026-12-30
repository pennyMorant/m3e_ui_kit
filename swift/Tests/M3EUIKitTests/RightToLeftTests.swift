import SwiftUI
import Testing
@testable import M3EUIKit

/// What SwiftUI mirrors by itself right to left, rotations included, as the
/// kit's own drawings come out of it.
@MainActor
@Suite("Right to left")
struct RightToLeftTests {
    nonisolated static let directions: [LayoutDirection] = [.leftToRight, .rightToLeft]

    @Test("A ring starts at the top and goes clockwise, either way round", arguments: directions)
    func ring(direction: LayoutDirection) throws {
        let pixels = try FormsPixels(
            M3EAnimatedRingProgress(value: 0.25, size: 100, lineWidth: 20, trackColor: .white)
                .environment(\.layoutDirection, direction),
            width: 100
        )
        #expect(pixels.darkest(xs: 70..<100, ys: 0..<30) != nil)
        #expect(pixels.darkest(xs: 0..<30, ys: 0..<100) == nil)
        #expect(pixels.darkest(xs: 0..<100, ys: 70..<100) == nil)
    }

    @Test("An open tile's chevron points down, either way round", arguments: directions)
    func chevron(direction: LayoutDirection) throws {
        let pixels = try FormsPixels(
            M3EExpandablePillTile(
                "Currency", systemImage: "banknote", items: ["USD"], selection: .constant("USD"),
                selectedBadgeLabel: Text(verbatim: ""), isExpanded: .constant(true)
            ) { Text($0) }
                .environment(\.layoutDirection, direction)
        )
        // The chevron alone is at the row's end.
        let ends = direction == .leftToRight ? 330..<360 : 0..<30
        let rows = (0..<44).compactMap { y -> Int? in
            let ink = ends.filter { pixels.darkest(xs: $0..<($0 + 1), ys: y..<(y + 1)) != nil }
            return ink.isEmpty ? nil : ink.last! - ink.first!
        }
        try #require(rows.count > 3)
        #expect(rows.first! > rows.last!, "\(rows)")
    }
}
