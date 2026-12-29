import SwiftUI

// The parts the form components share: the kit's own inset grouped card,
// how a row learns it is in one, the rows' metrics, and the logic behind
// their haptics and the step slider, kept apart from the views so the
// tests can check it.
//
// Where a row is decides how it is drawn:
//
// - In a SwiftUI `List` or `Form`, the list insets each row, draws its
//   background and separators, and highlights a pressed button row. The
//   kit's rows draw only their content there, and mark where their text
//   starts (`listRowSeparatorLeading`) so the list's separator starts past
//   the icon, as iOS's own rows do.
// - In the kit's grouped card (`M3EFormCard`, `M3ESegmentedCardList`), the
//   card draws the background and the separators, and the kit's rows inset
//   and highlight themselves. The card tells them so through the
//   environment (`formsInGroupedCard`); they tell the card where their
//   separator starts through container values.
//
// A view cannot tell whether it is in a `List`, so the cards cannot become
// the list's own sections there. They stay the kit's cards: in a list each
// card is a section of its own whose one row is the card, edge to edge on
// a clear background (`formsListRowAsCard`).
//
// The card's context reaches all the way down its environment, so a sheet
// or popover attached to one of its rows inherits it too: the kit's rows in
// it would draw themselves as card rows (`formsInGroupedCard`), with
// borderless buttons. The cards' docs say to attach such a sheet to the
// card or the page, or to use `m3eBottomSheet`, which starts afresh.

extension EnvironmentValues {
    /// Whether the view is in the kit's grouped card: true for the rows of an
    /// `M3EFormCard` or `M3ESegmentedCardList`, false elsewhere (a `List`,
    /// a `Form`, a page).
    @Entry var formsInGroupedCard: Bool = false
}

extension ContainerValues {
    /// Set by a kit row that insets itself in the grouped card, so its press
    /// highlight fills the row; the card insets every other row.
    @Entry var formsRowInsetsItself: Bool = false

    /// Where the separator under a row starts, from the card's leading edge;
    /// nil for where a row's text starts when it has no icon.
    @Entry var formsSeparatorLeading: CGFloat? = nil
}

/// How the form components draw a part when disabled: in the tertiary
/// colour, where iOS draws the text of a disabled control, whatever its
/// colour enabled (a field's error red too, as the other kits' disabled
/// fields leave their error colour); a row's icon badge at half opacity, as
/// the kit's other disabled controls.
enum FormsDisabled {
    /// `style` while enabled; disabled, the tertiary colour.
    static func style(_ style: some ShapeStyle, isEnabled: Bool) -> AnyShapeStyle {
        isEnabled ? AnyShapeStyle(style) : AnyShapeStyle(.tertiary)
    }

    /// The opacity of a disabled row's icon badge.
    static let badgeOpacity: Double = 0.5
}

/// The metrics of a row, in a grouped card as in a list.
enum FormsRowMetrics {
    /// A row's leading and trailing inset: 16, as the other kits' rows and
    /// iOS's inset grouped cells.
    static let horizontalInset: CGFloat = 16

    /// A plain row's top and bottom inset: 11, which makes a line of body
    /// text iOS's 44-point row.
    static let verticalInset: CGFloat = 11

    /// The top and bottom inset of a setting row, as the other kits'.
    static let settingVerticalInset: CGFloat = 14

    /// The top and bottom inset of a toggle row, as the other kits'.
    static let toggleVerticalInset: CGFloat = 12

    /// A row's minimum height: iOS's 44 points.
    static let minimumHeight: CGFloat = 44

    /// The space between a row's icon badge and its text, as the other kits'.
    static let badgeSpacing: CGFloat = 14

    /// Where the separator under a row starts, from the card's edge: at the
    /// row's text, past its icon badge (`badgeSize` wide) when it has one.
    static func separatorLeading(badgeSize: CGFloat?) -> CGFloat {
        horizontalInset + (badgeSize.map { $0 + badgeSpacing } ?? 0)
    }
}

/// The haptics of the form components, played at the moments the KMP kit
/// plays them; the views pass ``M3EHaptics/shared``.
@MainActor
enum FormsFeedback {
    /// A setting row tapped: a selection haptic, then `action`.
    static func rowTapped(haptics: M3EHaptics, action: () -> Void) {
        haptics.selectionClick()
        action()
    }

    /// A toggle row's switch set to `newValue`: a selection haptic when that
    /// changes it, then `set`.
    static func toggled(from oldValue: Bool, to newValue: Bool, haptics: M3EHaptics, set: (Bool) -> Void) {
        if newValue != oldValue { haptics.selectionClick() }
        set(newValue)
    }

    /// The step slider moved to `newValue`: a selection haptic when that
    /// reaches another of its stops (never on a continuous slider), then
    /// `set`.
    static func slid(
        from oldValue: Double,
        to newValue: Double,
        in bounds: ClosedRange<Double>,
        step: Double?,
        haptics: M3EHaptics,
        set: (Double) -> Void
    ) {
        if FormsStepSliderMath.reachesAnotherStop(from: oldValue, to: newValue, in: bounds, step: step) {
            haptics.selectionClick()
        }
        set(newValue)
    }
}

/// The stops of ``M3EStepSliderCard``'s slider: the lower bound, every
/// `step` from it, and the upper bound, numbered from 0 at the lower bound.
///
/// Stops are told apart by their numbers, not their values. Steps rarely
/// add up exactly in binary (0 + 6 × 0.1 is 0.6000000000000001), so the
/// value a caller stores for a stop (0.6) and the one the slider sets for it
/// can differ in the last digit; both are the stop numbered 6. A stop's
/// value is worked out from its number, so a value on a stop stays there.
enum FormsStepSliderMath {
    /// The number of the stop nearest `value`, from 0 at the lower bound;
    /// halfway between two, the higher. A value outside the bounds is at the
    /// nearer end. Nil on a continuous slider (`step` nil or not positive),
    /// an empty range, or one with too many stops to number.
    static func stopIndex(_ value: Double, in bounds: ClosedRange<Double>, step: Double?) -> Int? {
        FormsSliderStops(bounds: bounds, step: step)?.nearest(to: value)
    }

    /// `value` moved to the nearest of the slider's stops (see
    /// ``stopIndex(_:in:step:)``). On a continuous slider or an empty range,
    /// `value` within the bounds, where the slider's thumb shows it.
    static func snap(_ value: Double, in bounds: ClosedRange<Double>, step: Double?) -> Double {
        guard let stops = FormsSliderStops(bounds: bounds, step: step) else {
            return FormsSliderStops.clamp(value, to: bounds)
        }
        return stops.value(at: stops.nearest(to: value))
    }

    /// The step to give SwiftUI's `Slider`, which stops the app when there
    /// is no room for one in `bounds`: the whole range when it is shorter
    /// than `step`, whose two ends are the only stops, or nil when it is
    /// empty or there is no step.
    static func sliderStep(in bounds: ClosedRange<Double>, step: Double?) -> Double? {
        let range = bounds.upperBound - bounds.lowerBound
        guard let step, step > 0, range > 0 else { return nil }
        return min(step, range)
    }

    /// Whether moving from `oldValue` to `newValue` lands on another stop: on
    /// a stepped slider, whether the two are nearest different stops; on a
    /// continuous one, never, as Material's slider in the other kits plays
    /// no haptic.
    static func reachesAnotherStop(from oldValue: Double, to newValue: Double, in bounds: ClosedRange<Double>, step: Double?) -> Bool {
        guard let stops = FormsSliderStops(bounds: bounds, step: step) else { return false }
        return stops.nearest(to: oldValue) != stops.nearest(to: newValue)
    }
}

/// A stepped slider's stops, numbered from 0 at the lower bound to `last`
/// at the upper bound.
private struct FormsSliderStops {
    let lower: Double
    let upper: Double
    let step: Double
    /// The upper bound's number.
    let last: Int

    /// The stops of a slider over `bounds` by `step`; nil when it has none to
    /// number (see ``FormsStepSliderMath/stopIndex(_:in:step:)``).
    init?(bounds: ClosedRange<Double>, step: Double?) {
        let lower = bounds.lowerBound, upper = bounds.upperBound
        guard let step, step > 0, upper > lower else { return nil }
        let steps = (upper - lower) / step
        // Past this, numbers no longer tell stops apart (and an infinite
        // range has no count at all): the slider is as good as continuous.
        guard steps < 1e12 else { return nil }
        let whole = steps.rounded()
        if abs(steps - whole) <= 1e-9 * max(1, steps) {
            // The step divides the range, but for rounding (3 × 0.3 is
            // 0.8999999999999999): the last step ends on the upper bound.
            last = max(1, Int(whole))
        } else {
            // It does not: the upper bound is one more stop, after the last
            // whole step.
            last = Int(steps.rounded(.down)) + 1
        }
        self.lower = lower
        self.upper = upper
        self.step = step
    }

    /// `value` within `bounds`; a value that is not a number, the lower
    /// bound.
    static func clamp(_ value: Double, to bounds: ClosedRange<Double>) -> Double {
        value.isNaN ? bounds.lowerBound : min(max(value, bounds.lowerBound), bounds.upperBound)
    }

    /// The value of the stop numbered `index`.
    func value(at index: Int) -> Double {
        if index <= 0 { return lower }
        return index >= last ? upper : lower + Double(index) * step
    }

    /// The number of the stop nearest `value`; halfway between two, the
    /// higher.
    func nearest(to value: Double) -> Int {
        let clamped = Self.clamp(value, to: lower...upper)
        // The stop at or below it, and the next; measured between their
        // values, as worked out from their numbers.
        let below = min(Int(((clamped - lower) / step).rounded(.down)), last - 1)
        let low = self.value(at: below), high = self.value(at: below + 1)
        return clamped - low < high - clamped ? below : below + 1
    }
}

/// The kit's inset grouped card: each child view a row on one rounded card
/// with continuous corners, separated by hairlines that start where the
/// row's text does, as an inset grouped list's section looks.
///
/// Its fill is the environment's `backgroundStyle` when one is set, the
/// kit's ``M3EExtendedColors/cardColor`` (iOS's secondary grouped
/// background) otherwise. With no rows it draws nothing.
struct FormsGroupedCard<Content: View>: View {
    private let cornerRadius: CGFloat
    private let content: Content

    @Environment(\.m3eColors) private var colors
    @Environment(\.backgroundStyle) private var backgroundStyle

    init(cornerRadius: CGFloat, @ViewBuilder content: () -> Content) {
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    var body: some View {
        let rowsContent = content
            .environment(\.formsInGroupedCard, true)
            // A button left in its automatic style acts alone, as on a page,
            // even when the card is a list's row: in a list an automatic
            // button would take taps on the whole card.
            .buttonStyle(.borderless)
        Group(subviews: rowsContent) { rows in
            if !rows.isEmpty {
                let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                VStack(spacing: 0) {
                    ForEach(rows) { row in
                        FormsCardRow(row: row, showsSeparator: row.id != rows.last?.id)
                    }
                }
                .frame(maxWidth: .infinity)
                .background(backgroundStyle ?? AnyShapeStyle(colors.cardColor), in: shape)
                .clipShape(shape)
            }
        }
    }
}

/// One row of ``FormsGroupedCard``: inset unless it insets itself, with the
/// separator under it unless it is the last.
private struct FormsCardRow: View {
    let row: Subview
    let showsSeparator: Bool

    @Environment(\.m3eColors) private var colors
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        let values = row.containerValues
        Group {
            if values.formsRowInsetsItself {
                row
            } else {
                row
                    .padding(.horizontal, FormsRowMetrics.horizontalInset)
                    .padding(.vertical, FormsRowMetrics.verticalInset)
                    .frame(maxWidth: .infinity, minHeight: FormsRowMetrics.minimumHeight, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) {
            if showsSeparator {
                Rectangle()
                    .fill(colors.subtleOutline)
                    .frame(height: 1 / displayScale)
                    .padding(.leading, values.formsSeparatorLeading ?? FormsRowMetrics.horizontalInset)
            }
        }
    }
}

/// A kit row's button in the grouped card: the whole row, highlighted with
/// iOS's fill while pressed, as a list's cell is.
struct FormsRowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background {
                if configuration.isPressed {
                    Rectangle().fill(.fill)
                }
            }
            .m3eHoverHighlight()
    }
}

/// Insets a kit row that insets itself in the grouped card, and fills the
/// card's width; elsewhere (a list insets its rows) leaves it as it is.
struct FormsRowInsets: ViewModifier {
    let isActive: Bool
    let verticalInset: CGFloat

    func body(content: Content) -> some View {
        if isActive {
            content
                .padding(.horizontal, FormsRowMetrics.horizontalInset)
                .padding(.vertical, verticalInset)
                .frame(maxWidth: .infinity, minHeight: FormsRowMetrics.minimumHeight, alignment: .leading)
        } else {
            content
        }
    }
}

extension View {
    /// In a `List` or `Form`, makes this kit card a row drawn as it is: edge
    /// to edge in its section, with no background or separator of the
    /// list's. Outside a list, does nothing.
    func formsListRowAsCard() -> some View {
        self
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
    }
}
