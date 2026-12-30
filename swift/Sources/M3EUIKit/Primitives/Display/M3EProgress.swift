import Foundation
import SwiftUI

/// A large ring that fills clockwise from the top as a share is done, with
/// content in its middle: the other kits' `M3EAnimatedRingProgress`.
///
/// On iOS it is drawn as iOS draws a progress ring (Fitness's rings, a
/// capacity gauge): an arc in the tint, with round ends, over a full ring of
/// the tint at 20%. The other kits draw Material's circular indicator.
/// Change the arc's colour with `.tint(_:)`.
///
/// A change of `value` animates with a critically damped iOS spring (the
/// other kits' progress spring), or jumps under Reduce Motion.
///
/// The ring is 158 points across, 26 thick, at the standard text size, and
/// grows with Dynamic Type up to half again as large, as the text in its
/// middle does; that text is offered the square inside the ring and shrinks
/// to fit it rather than spill out. VoiceOver reads the ring as one
/// progress indicator, as iOS's own: the middle's text as its name, then
/// the share as a whole percentage, clamped as the arc is.
public struct M3EAnimatedRingProgress<Center: View>: View {
    private let value: Double
    private let size: CGFloat
    private let lineWidth: CGFloat
    private let trackColor: Color?
    private let center: Center

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .body) private var textScale: CGFloat = 1

    /// A ring with content in its middle.
    ///
    /// - Parameters:
    ///   - value: the share done, from 0 to 1; values outside are clamped,
    ///     and NaN counts as 0.
    ///   - size: the ring's diameter at the standard text size.
    ///   - lineWidth: the ring's thickness at the standard text size.
    ///   - trackColor: the colour of the ring under the arc; the tint at 20%
    ///     by default.
    ///   - center: the content in the ring's middle, such as a figure and a
    ///     caption.
    public init(
        value: Double,
        size: CGFloat = 158,
        lineWidth: CGFloat = 26,
        trackColor: Color? = nil,
        @ViewBuilder center: () -> Center
    ) {
        self.value = value
        self.size = size
        self.lineWidth = lineWidth
        self.trackColor = trackColor
        self.center = center()
    }

    public var body: some View {
        let progress = DisplayProgress.clamped(value)
        let scale = DisplayProgress.ringScale(textScale)
        let diameter = size * scale
        let thickness = lineWidth * scale
        let inner = DisplayProgress.ringInnerSquare(diameter: diameter, lineWidth: thickness)
        ZStack {
            Circle()
                .inset(by: thickness / 2)
                .stroke(trackStyle, lineWidth: thickness)
            Circle()
                .inset(by: thickness / 2)
                .trim(from: 0, to: progress)
                .stroke(.tint, style: StrokeStyle(lineWidth: thickness, lineCap: .round))
                .rotationEffect(.degrees(-90))
                // From the top, clockwise, in every language: right to left
                // SwiftUI would mirror the rotation, to start at the bottom.
                .environment(\.layoutDirection, .leftToRight)
                .animation(reduceMotion ? nil : DisplayProgress.spring, value: progress)
            center
                .minimumScaleFactor(0.5)
                .frame(maxWidth: inner, maxHeight: inner)
        }
        .frame(width: diameter, height: diameter)
        // To VoiceOver, iOS's own progress indicator, named by the middle's
        // text, as the other kits' ring is a progress bar to TalkBack.
        .accessibilityRepresentation {
            ProgressView(value: progress, total: 1) { center }
        }
        .accessibilityValue(Text(progress, format: DisplayProgress.percentFormat))
    }

    private var trackStyle: AnyShapeStyle {
        trackColor.map(AnyShapeStyle.init) ?? AnyShapeStyle(.tint.opacity(DisplayProgress.trackOpacity))
    }
}

extension M3EAnimatedRingProgress where Center == EmptyView {
    /// A ring with nothing in its middle.
    ///
    /// - Parameters:
    ///   - value: the share done, from 0 to 1; values outside are clamped,
    ///     and NaN counts as 0.
    ///   - size: the ring's diameter at the standard text size.
    ///   - lineWidth: the ring's thickness at the standard text size.
    ///   - trackColor: the colour of the ring under the arc; the tint at 20%
    ///     by default.
    public init(value: Double, size: CGFloat = 158, lineWidth: CGFloat = 26, trackColor: Color? = nil) {
        self.init(value: value, size: size, lineWidth: lineWidth, trackColor: trackColor) { EmptyView() }
    }
}

/// A bar that fills from the leading edge as a share is done: the other
/// kits' `M3EGappedLinearProgress`.
///
/// On iOS it is drawn as iOS draws a progress bar: a capsule in the tint,
/// over a capsule track of the tint at 20%, as wide as it is given. The other
/// kits draw Material's Expressive bar, with a gap between the two parts and
/// a stop dot at the track's end, which give the component its name; iOS's
/// bar has neither. Change the bar's colour with `.tint(_:)`.
///
/// A change of `value` animates with a critically damped iOS spring (the
/// other kits' progress spring), or jumps under Reduce Motion. VoiceOver
/// reads the bar as a progress indicator, as iOS's own, and the share as a
/// whole percentage, clamped as the bar is; give the bar a name with
/// `.accessibilityLabel(_:)`.
public struct M3EGappedLinearProgress: View {
    private let value: Double
    private let height: CGFloat
    private let trackColor: Color?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// A progress bar.
    ///
    /// - Parameters:
    ///   - value: the share done, from 0 to 1; values outside are clamped,
    ///     and NaN counts as 0.
    ///   - height: the bar's thickness.
    ///   - trackColor: the colour of the part left; the tint at 20% by
    ///     default.
    public init(value: Double, height: CGFloat = 8, trackColor: Color? = nil) {
        self.value = value
        self.height = height
        self.trackColor = trackColor
    }

    public var body: some View {
        let progress = DisplayProgress.clamped(value)
        Capsule(style: .continuous)
            .fill(trackStyle)
            .overlay(alignment: .leading) {
                GeometryReader { geometry in
                    Capsule(style: .continuous)
                        .fill(.tint)
                        .frame(width: DisplayProgress.linearActiveWidth(
                            progress: progress,
                            totalWidth: geometry.size.width,
                            thickness: height
                        ))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .animation(reduceMotion ? nil : DisplayProgress.spring, value: progress)
            }
            .frame(height: height)
            .frame(maxWidth: .infinity)
            // To VoiceOver, iOS's own progress bar, as the other kits' bar is
            // a progress bar to TalkBack.
            .accessibilityRepresentation {
                ProgressView(value: progress, total: 1)
            }
            .accessibilityValue(Text(progress, format: DisplayProgress.percentFormat))
    }

    private var trackStyle: AnyShapeStyle {
        trackColor.map(AnyShapeStyle.init) ?? AnyShapeStyle(.tint.opacity(DisplayProgress.trackOpacity))
    }
}

/// The values, sizes and motion of ``M3EAnimatedRingProgress`` and
/// ``M3EGappedLinearProgress``.
enum DisplayProgress {
    /// The opacity of the tint in the default track.
    static let trackOpacity = 0.2

    /// The most the ring grows with Dynamic Type.
    static let maximumRingScale: CGFloat = 1.5

    /// The move to a new value: critically damped, as the other kits'
    /// progress spring (stiffness 50, damping ratio 1).
    static let spring = Animation.spring(response: 2 * .pi / 50.0.squareRoot(), dampingFraction: 1)

    /// A share as VoiceOver reads it: a whole percentage.
    static let percentFormat = FloatingPointFormatStyle<Double>.Percent.percent.precision(.fractionLength(0))

    /// `value` within 0...1; NaN is 0.
    static func clamped(_ value: Double) -> Double {
        value.isNaN ? 0 : min(max(value, 0), 1)
    }

    /// `value` as VoiceOver reads it, in `locale`.
    static func percentText(_ value: Double, locale: Locale) -> String {
        clamped(value).formatted(percentFormat.locale(locale))
    }

    /// How much larger than at the standard size the ring is drawn, given
    /// how much Dynamic Type scales body text: as much, up to
    /// ``maximumRingScale``, and never smaller.
    static func ringScale(_ textScale: CGFloat) -> CGFloat {
        min(max(textScale, 1), maximumRingScale)
    }

    /// The side of the square inside a ring `diameter` across and
    /// `lineWidth` thick.
    static func ringInnerSquare(diameter: CGFloat, lineWidth: CGFloat) -> CGFloat {
        max(diameter - 2 * lineWidth, 0) / 2.squareRoot()
    }

    /// The width of the bar's filled part: its share of `totalWidth`, and
    /// once anything is done at least `thickness`, so its round ends show.
    static func linearActiveWidth(progress: Double, totalWidth: CGFloat, thickness: CGFloat) -> CGFloat {
        let progress = clamped(progress)
        guard progress > 0, totalWidth > 0 else { return 0 }
        return min(max(totalWidth * progress, thickness), totalWidth)
    }
}

#Preview("Ring") {
    @Previewable @State var value = 0.62
    VStack(spacing: 24) {
        M3EAnimatedRingProgress(value: value) {
            VStack(spacing: 2) {
                Text(value, format: .percent.precision(.fractionLength(0)))
                    .font(M3ETypography.standard.featuredMetric)
                Text("of budget")
                    .font(M3ETypography.standard.supportingLabel)
                    .foregroundStyle(.secondary)
            }
        }
        M3EAnimatedRingProgress(value: 1.2, size: 72, lineWidth: 10, trackColor: .red.opacity(0.25))
            .tint(.red)
        Button("Change") { value = Double.random(in: 0...1) }
    }
    .padding()
    .m3eTheme()
}

#Preview("Bar") {
    @Previewable @State var value = 0.35
    VStack(spacing: 20) {
        M3EGappedLinearProgress(value: value)
        M3EGappedLinearProgress(value: 0.01)
        M3EGappedLinearProgress(value: 0.9, height: 4)
            .tint(.red)
        Button("Change") { value = Double.random(in: 0...1) }
    }
    .padding()
    .m3eTheme()
}

#Preview("Dark") {
    VStack(spacing: 24) {
        M3EAnimatedRingProgress(value: 0.62) {
            Text("62%").font(M3ETypography.standard.featuredMetric)
        }
        M3EGappedLinearProgress(value: 0.35)
    }
    .padding()
    .m3eTheme(themeMode: .dark)
}
