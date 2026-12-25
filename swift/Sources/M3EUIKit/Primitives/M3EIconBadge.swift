import SwiftUI

/// A row's or card's icon on a rounded square, as iOS's Settings draws its
/// icons: a white SF Symbol on a square in the tint. The other kits' badge
/// of the same name is the same size, a tonal square in Material's style.
///
/// It is 38 points at the standard text size, with 12-point continuous
/// corners, and grows and shrinks with Dynamic Type as the text beside it
/// does. It is decorative unless given a `label`.
public struct M3EIconBadge: View {
    private let systemImage: String
    private let tint: Color?
    private let label: Text?

    @ScaledMetric(relativeTo: .body) private var size: CGFloat = 38
    @ScaledMetric(relativeTo: .body) private var symbolSize: CGFloat = 20

    /// A badge for an SF Symbol.
    ///
    /// - Parameters:
    ///   - systemImage: the SF Symbol's name.
    ///   - tint: the square's colour; the environment's tint by default.
    ///   - label: what the icon means, for VoiceOver; nil when it only
    ///     decorates a label beside it.
    public init(systemImage: String, tint: Color? = nil, label: Text? = nil) {
        self.systemImage = systemImage
        self.tint = tint
        self.label = label
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 12 / 38, style: .continuous)
        Image(systemName: systemImage)
            .font(.system(size: symbolSize, weight: .medium))
            .symbolRenderingMode(.monochrome)
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(tint.map(AnyShapeStyle.init) ?? AnyShapeStyle(.tint), in: shape)
            .accessibilityHidden(label == nil)
            .modifier(BadgeLabel(label: label))
    }
}

private struct BadgeLabel: ViewModifier {
    let label: Text?

    func body(content: Content) -> some View {
        if let label {
            content.accessibilityLabel(label)
        } else {
            content
        }
    }
}

#Preview {
    HStack(spacing: 12) {
        M3EIconBadge(systemImage: "bell.fill")
        M3EIconBadge(systemImage: "dollarsign.circle.fill", tint: .green)
        M3EIconBadge(systemImage: "lock.fill", tint: .gray, label: Text("Locked"))
    }
    .padding()
    .m3eTheme()
}
