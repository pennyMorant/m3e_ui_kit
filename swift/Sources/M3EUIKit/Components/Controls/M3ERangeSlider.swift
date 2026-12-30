import SwiftUI

/// A slider with two knobs, for a range of values: iOS has none. It is drawn
/// and moved as iOS's own slider, a thin track in the tint between two white
/// capsules that turn to glass under the finger. The other kits have
/// Compose's and Flutter's `RangeSlider`.
///
/// The knobs never pass each other: one that reaches the other stops there.
/// With a `step` they stop on its stops, with a selection haptic at each.
///
/// VoiceOver finds the two knobs, "Range start" and "Range end" after the
/// title, each adjustable: swiping up or down moves it a stop, or a tenth of
/// the slider.
public struct M3ERangeSlider: View {
    private let title: Text
    private let range: Binding<ClosedRange<Double>>
    private let bounds: ClosedRange<Double>
    private let step: Double?
    private let valueText: (Double) -> String

    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.locale) private var locale
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var space
    @State private var width: CGFloat = 0
    /// The knob under the finger, and its value when the drag began.
    @State private var drag: (knob: Knob, from: Double)?
    /// Whether a finger is on a knob. It ends with the drag also when a page
    /// that scrolls takes the drag over, of which `onEnded` hears nothing.
    @GestureState private var isTouched = false
    /// The one last moved, which is on top.
    @State private var last = Knob.upper

    enum Knob: CaseIterable { case lower, upper }

    /// A range slider named with a localized key.
    ///
    /// - Parameters:
    ///   - titleKey: what it is a range of, for VoiceOver. It is not shown.
    ///   - range: the values between the knobs, both among them.
    ///   - bounds: the values the slider spans.
    ///   - step: the distance between two stops, from the lower bound; the
    ///     upper bound is a stop too. Nil for any value.
    ///   - valueText: a value as VoiceOver reads it; by default the number.
    public init(
        _ titleKey: LocalizedStringKey,
        range: Binding<ClosedRange<Double>>,
        in bounds: ClosedRange<Double>,
        step: Double? = nil,
        valueText: @escaping (Double) -> String = { $0.formatted() }
    ) {
        self.init(title: Text(titleKey), range: range, in: bounds, step: step, valueText: valueText)
    }

    /// A range slider named with a string, read as it is.
    ///
    /// - Parameters:
    ///   - title: what it is a range of, for VoiceOver. It is not shown.
    ///   - range: the values between the knobs, both among them.
    ///   - bounds: the values the slider spans.
    ///   - step: the distance between two stops, from the lower bound; the
    ///     upper bound is a stop too. Nil for any value.
    ///   - valueText: a value as VoiceOver reads it; by default the number.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        range: Binding<ClosedRange<Double>>,
        in bounds: ClosedRange<Double>,
        step: Double? = nil,
        valueText: @escaping (Double) -> String = { $0.formatted() }
    ) {
        self.init(title: Text(title), range: range, in: bounds, step: step, valueText: valueText)
    }

    private init(
        title: Text, range: Binding<ClosedRange<Double>>, in bounds: ClosedRange<Double>, step: Double?,
        valueText: @escaping (Double) -> String
    ) {
        self.title = title
        self.range = range
        self.bounds = bounds
        self.step = step
        self.valueText = valueText
    }

    public var body: some View {
        let shown = RangeSliderMath.shown(range.wrappedValue, in: bounds, step: step)
        let (low, high) = (x(shown.lowerBound), x(shown.upperBound))
        ZStack(alignment: .leading) {
            Capsule()
                .fill(.fill.secondary)
                .frame(height: RangeSliderMath.track)
            Capsule()
                .fill(isEnabled ? AnyShapeStyle(.tint) : AnyShapeStyle(.tertiary))
                .frame(width: max(0, high - low), height: RangeSliderMath.track)
                .offset(x: low)
            ForEach(Knob.allCases, id: \.self) { knob in
                handle(knob, shown)
                    // Taken a little beside it too. A drag from the track
                    // scrolls the page, as beside iOS's slider.
                    .frame(width: RangeSliderMath.grip, height: RangeSliderMath.height)
                    .contentShape(.rect)
                    .gesture(dragging(knob, shown, low: low, high: high), isEnabled: isEnabled)
                    .offset(x: (knob == .lower ? low : high) - RangeSliderMath.grip / 2)
                    .zIndex(knob == last ? 1 : 0)
            }
        }
        .frame(maxWidth: .infinity, minHeight: RangeSliderMath.height)
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { width = $0 }
        .onChange(of: isTouched) { if !isTouched { drag = nil } }
        // Of the drags: a knob's own moves with it.
        .coordinateSpace(.named(space))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }

    private func handle(_ knob: Knob, _ shown: ClosedRange<Double>) -> some View {
        let isHeld = drag?.knob == knob
        let size = isHeld && !reduceMotion ? RangeSliderMath.heldKnob : RangeSliderMath.knob
        return Capsule()
            .fill(isHeld ? AnyShapeStyle(.clear) : AnyShapeStyle(isEnabled ? Color.white : Color(white: 0.9)))
            .shadow(color: .black.opacity(isHeld ? 0 : 0.18), radius: 4, y: 2)
            .frame(width: size.width, height: size.height)
            .glassEffect(isHeld ? .clear : .identity, in: .capsule)
            .animation(reduceMotion ? nil : .snappy(duration: 0.22), value: isHeld)
            .accessibilityElement()
            .accessibilityLabel(Text(verbatim: RangeSliderMath.name(knob, in: locale)))
            .accessibilityValue(Text(verbatim: valueText(knob == .lower ? shown.lowerBound : shown.upperBound)))
            .accessibilityAdjustableAction { direction in
                guard isEnabled else { return }
                let by: Double = switch direction {
                case .increment: 1
                case .decrement: -1
                @unknown default: 0
                }
                set(RangeSliderMath.adjusted(shown, knob, by: by, in: bounds, step: step))
            }
    }

    private func dragging(_ held: Knob, _ shown: ClosedRange<Double>, low: CGFloat, high: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named(space))
            .updating($isTouched) { _, isTouched, _ in isTouched = true }
            .onChanged { event in
                // Towards the trailing edge: a drag's is to the right in
                // either direction.
                let moved = layoutDirection == .rightToLeft ? -event.translation.width : event.translation.width
                if drag == nil {
                    guard let knob = RangeSliderMath.knob(held, moved: moved, gap: high - low) else { return }
                    drag = (knob, knob == .lower ? shown.lowerBound : shown.upperBound)
                    last = knob
                }
                guard let drag else { return }
                let room = width - RangeSliderMath.knob.width
                guard room > 0 else { return }
                let span = bounds.upperBound - bounds.lowerBound
                let value = drag.from + Double(moved / room) * span
                set(RangeSliderMath.moved(shown, drag.knob, to: value, in: bounds, step: step))
            }
    }

    private func set(_ next: ClosedRange<Double>) {
        // A touch alone changes nothing, not even a value between two stops.
        guard next != RangeSliderMath.shown(range.wrappedValue, in: bounds, step: step) else { return }
        if step != nil { M3EHaptics.shared.selectionClick() }
        range.wrappedValue = next
    }

    /// The middle of a knob at `value`, from the leading edge.
    private func x(_ value: Double) -> CGFloat {
        let span = bounds.upperBound - bounds.lowerBound
        let along = span > 0 ? (value - bounds.lowerBound) / span : 0
        return RangeSliderMath.knob.width / 2 + max(0, width - RangeSliderMath.knob.width) * along
    }

}

/// What ``M3ERangeSlider`` works out.
enum RangeSliderMath {
    /// iOS 26's slider: its track and its knob.
    static let track: CGFloat = 6
    static let knob = CGSize(width: 38, height: 24)
    /// Its knob under the finger.
    static let heldKnob = CGSize(width: 58, height: 38)
    /// iOS's smallest target, and a knob's, a little wider than it.
    static let height: CGFloat = 44
    static let grip: CGFloat = 48

    /// The range as the slider shows it: within the bounds, on its stops.
    static func shown(_ range: ClosedRange<Double>, in bounds: ClosedRange<Double>, step: Double?) -> ClosedRange<Double> {
        let low = FormsStepSliderMath.snap(range.lowerBound, in: bounds, step: step)
        return low...max(low, FormsStepSliderMath.snap(range.upperBound, in: bounds, step: step))
    }

    /// The range with one knob moved to `value`, or as far as the other.
    static func moved(
        _ range: ClosedRange<Double>, _ knob: M3ERangeSlider.Knob, to value: Double,
        in bounds: ClosedRange<Double>, step: Double?
    ) -> ClosedRange<Double> {
        let next = FormsStepSliderMath.snap(value, in: bounds, step: step)
        return switch knob {
        case .lower: min(next, range.upperBound)...range.upperBound
        case .upper: range.lowerBound...max(next, range.lowerBound)
        }
    }

    /// The range with one knob moved by so many stops, or tenths of the
    /// slider.
    static func adjusted(
        _ range: ClosedRange<Double>, _ knob: M3ERangeSlider.Knob, by count: Double,
        in bounds: ClosedRange<Double>, step: Double?
    ) -> ClosedRange<Double> {
        let from = knob == .lower ? range.lowerBound : range.upperBound
        let stop = FormsStepSliderMath.sliderStep(in: bounds, step: step)
            ?? (bounds.upperBound - bounds.lowerBound) / 10
        return moved(range, knob, to: from + count * stop, in: bounds, step: step)
    }

    /// The knob a drag of `held` moves: of two in one place, the one that
    /// can go the way of the drag. Nil until that shows.
    static func knob(_ held: M3ERangeSlider.Knob, moved: CGFloat, gap: CGFloat) -> M3ERangeSlider.Knob? {
        guard gap < 1 else { return held }
        return moved == 0 ? nil : moved < 0 ? .lower : .upper
    }

    /// Compose's names of a range slider's thumbs.
    static func name(_ knob: M3ERangeSlider.Knob, in locale: Locale) -> String {
        switch knob {
        case .lower: M3EString.label("Range start", "范围起点", "範圍起點", in: locale)
        case .upper: M3EString.label("Range end", "范围终点", "範圍終點", in: locale)
        }
    }
}

#Preview("Range sliders") {
    @Previewable @State var price = 100.0...350.0
    @Previewable @State var hours = 9.0...17.0
    VStack(spacing: 32) {
        M3ERangeSlider("Price", range: $price, in: 0...500)
        M3ERangeSlider("Hours", range: $hours, in: 0...24, step: 1)
        M3ERangeSlider("Off", range: .constant(2...6), in: 0...10).disabled(true)
        Text(verbatim: "\(Int(price.lowerBound))–\(Int(price.upperBound)), \(Int(hours.lowerBound))–\(Int(hours.upperBound))")
    }
    .padding()
    .m3eTheme()
}
