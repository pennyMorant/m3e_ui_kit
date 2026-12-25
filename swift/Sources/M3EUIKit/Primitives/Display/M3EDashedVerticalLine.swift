import SwiftUI

/// A vertical perforated tear line, for ticket-stub cards: the other kits'
/// `M3EDashedVerticalLine`.
///
/// It is `lineWidth` wide and as tall as it is given, as a vertical
/// `Divider` is. Its dashes have round ends and stop 6 points short of the
/// top and the bottom. On iOS it is drawn in iOS's separator colour unless
/// given another. VoiceOver skips it.
public struct M3EDashedVerticalLine: View {
    private let color: Color?
    private let dashLength: CGFloat
    private let dashGap: CGFloat
    private let lineWidth: CGFloat

    /// A dashed vertical line.
    ///
    /// - Parameters:
    ///   - color: the dashes' colour; iOS's separator colour by default.
    ///   - dashLength: the length of each dash, above 0. Defaults to 4.
    ///   - dashGap: the space from one dash to the next, 0 or more. Defaults
    ///     to 4.
    ///   - lineWidth: the line's thickness. Defaults to 1.2.
    /// - Precondition: `dashLength` is above 0 and `dashGap` is not below 0,
    ///   as the other kits require.
    public init(color: Color? = nil, dashLength: CGFloat = 4, dashGap: CGFloat = 4, lineWidth: CGFloat = 1.2) {
        precondition(dashLength > 0, "dashLength must be above 0, was \(dashLength)")
        precondition(dashGap >= 0, "dashGap must not be below 0, was \(dashGap)")
        self.color = color
        self.dashLength = dashLength
        self.dashGap = dashGap
        self.lineWidth = lineWidth
    }

    public var body: some View {
        DashedLine(dashLength: dashLength, dashGap: dashGap)
            .stroke(
                color.map(AnyShapeStyle.init) ?? AnyShapeStyle(.separator),
                style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
            )
            .frame(width: lineWidth)
            .frame(maxHeight: .infinity)
            .accessibilityHidden(true)
    }
}

/// The dashes of ``M3EDashedVerticalLine``, down the middle of its rect.
private struct DashedLine: Shape {
    let dashLength: CGFloat
    let dashGap: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for dash in DisplayDashes.segments(height: rect.height, dashLength: dashLength, dashGap: dashGap) {
            path.move(to: CGPoint(x: rect.midX, y: rect.minY + dash.lowerBound))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.minY + dash.upperBound))
        }
        return path
    }
}

/// Where ``M3EDashedVerticalLine``'s dashes go.
enum DisplayDashes {
    /// How far short of the top and the bottom the dashes stop.
    static let inset: CGFloat = 6

    /// The dashes, from the top, in a line `height` tall: each `dashLength`
    /// long and `dashGap` after the one before, from ``inset`` below the top
    /// to ``inset`` above the bottom, the last one cut short there.
    static func segments(height: CGFloat, dashLength: CGFloat, dashGap: CGFloat) -> [ClosedRange<CGFloat>] {
        guard dashLength > 0, dashGap >= 0, height.isFinite else { return [] }
        let end = height - inset
        var segments: [ClosedRange<CGFloat>] = []
        var y = inset
        while y < end {
            segments.append(y...min(y + dashLength, end))
            y += dashLength + dashGap
        }
        return segments
    }
}

#Preview {
    HStack(spacing: 0) {
        Text("Coffee")
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
        M3EDashedVerticalLine()
        Text("$4.50")
            .padding()
    }
    .frame(height: 72)
    .background(.background, in: M3ERadius.cardShape)
    .padding()
    .background(Color.secondary.opacity(0.15))
    .m3eTheme()
}
