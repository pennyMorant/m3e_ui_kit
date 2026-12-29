import SwiftUI

/// A slider that stops on its steps, on a card with its value: the
/// counterpart of the other kits' `M3EStepSliderCard`.
///
/// The title over an optional subtitle at the leading edge, the value at
/// the trailing edge, in the kit's `compactMetric` role in the tint, and
/// iOS's slider in the tint 8 points below. As the slider is moved, a
/// selection haptic plays each time it reaches another stop; a continuous
/// slider (no `step`) plays none. Stops are told apart by their place on
/// the slider, so a value the caller rounds (0.6 for the slider's
/// 0.6000000000000001) is still the stop it was, with no haptic. When the
/// value changes its digits roll to the new one, as iOS's figures do, where
/// the other kits count through the stops between; with Reduce Motion they
/// change at once. At the accessibility text sizes the value goes under the
/// title.
///
/// VoiceOver reads it as one adjustable slider: the title, the value as
/// shown, and the subtitle as its hint; swiping up or down moves it a
/// stop.
///
/// On a page it is a card of its own: the brand-tinted card
/// (``M3EExtendedColors/tintedCardColor``, or SwiftUI's
/// `backgroundStyle(_:)`) with the kit's 24-point continuous corners, inset
/// 18 points at the sides and 16 at the top and bottom. In an
/// ``M3EFormCard`` or ``M3ESegmentedCardList`` it is one of the card's
/// rows, with no card of its own. In a `List` or `Form`, it keeps its card,
/// edge to edge on a clear row: give it a section of its own.
public struct M3EStepSliderCard: View {
    private let title: Text
    private let subtitle: Text?
    private let value: Binding<Double>
    private let bounds: ClosedRange<Double>
    private let step: Double?
    private let valueText: (Double) -> String

    @Environment(\.formsInGroupedCard) private var inGroupedCard
    @Environment(\.m3eTypography) private var type
    @Environment(\.m3eColors) private var colors
    @Environment(\.backgroundStyle) private var backgroundStyle
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// A step slider card titled with a localized key.
    ///
    /// - Parameters:
    ///   - titleKey: the card's title, and the slider's name.
    ///   - value: the slider's value; the slider always shows this one, and
    ///     sets it as it is dragged or adjusted.
    ///   - bounds: the values the slider spans.
    ///   - step: the distance between two stops, from the lower bound; the
    ///     upper bound is a stop too. Nil for a continuous slider.
    ///   - subtitle: a line under the title, or nil for none.
    ///   - valueText: the shown value's text. It is given only values on the
    ///     slider's stops: the caller's value, moved to the nearest stop.
    ///     On a continuous slider, the caller's value within `bounds`, where
    ///     the thumb shows it.
    public init(
        _ titleKey: LocalizedStringKey,
        value: Binding<Double>,
        in bounds: ClosedRange<Double>,
        step: Double? = nil,
        subtitle: Text? = nil,
        valueText: @escaping (Double) -> String
    ) {
        self.init(
            title: Text(titleKey), value: value, bounds: bounds, step: step,
            subtitle: subtitle, valueText: valueText
        )
    }

    /// A step slider card titled with a string, shown as it is.
    ///
    /// - Parameters:
    ///   - title: the card's title, and the slider's name.
    ///   - value: the slider's value; the slider always shows this one, and
    ///     sets it as it is dragged or adjusted.
    ///   - bounds: the values the slider spans.
    ///   - step: the distance between two stops, from the lower bound; the
    ///     upper bound is a stop too. Nil for a continuous slider.
    ///   - subtitle: a line under the title, or nil for none.
    ///   - valueText: the shown value's text. It is given only values on the
    ///     slider's stops: the caller's value, moved to the nearest stop.
    ///     On a continuous slider, the caller's value within `bounds`, where
    ///     the thumb shows it.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        value: Binding<Double>,
        in bounds: ClosedRange<Double>,
        step: Double? = nil,
        subtitle: Text? = nil,
        valueText: @escaping (Double) -> String
    ) {
        self.init(
            title: Text(title), value: value, bounds: bounds, step: step,
            subtitle: subtitle, valueText: valueText
        )
    }

    private init(
        title: Text, value: Binding<Double>, bounds: ClosedRange<Double>, step: Double?,
        subtitle: Text?, valueText: @escaping (Double) -> String
    ) {
        self.title = title
        self.subtitle = subtitle
        self.value = value
        self.bounds = bounds
        self.step = step
        self.valueText = valueText
    }

    public var body: some View {
        let shown = FormsStepSliderMath.snap(value.wrappedValue, in: bounds, step: step)
        let readout = valueText(shown)
        let content = VStack(alignment: .leading, spacing: 8) {
            header(readout: readout, shown: shown)
                // The slider says all of it.
                .accessibilityHidden(true)
            slider(readout: readout)
        }
        .frame(maxWidth: .infinity, alignment: .leading)

        if inGroupedCard {
            content
        } else {
            content
                .padding(.horizontal, 18)
                .padding(.vertical, 16)
                .background(backgroundStyle ?? AnyShapeStyle(colors.tintedCardColor), in: M3ERadius.cardShape)
                .formsListRowAsCard()
        }
    }

    private func header(readout: String, shown: Double) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 8))
        return layout {
            VStack(alignment: .leading, spacing: 2) {
                title
                    .font(type.cardTitle)
                    .foregroundStyle(.primary)
                if let subtitle {
                    subtitle
                        .font(type.supporting)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(verbatim: readout)
                .font(type.compactMetric)
                .foregroundStyle(.tint)
                .contentTransition(reduceMotion ? .identity : .numericText(value: shown))
                .animation(reduceMotion ? nil : .snappy(duration: 0.16), value: shown)
        }
    }

    @ViewBuilder
    private func slider(readout: String) -> some View {
        let value = self.value
        let bounds = self.bounds
        let step = self.step
        let position = Binding<Double>(
            get: { value.wrappedValue },
            set: { newValue, transaction in
                FormsFeedback.slid(
                    from: value.wrappedValue, to: newValue, in: bounds, step: step, haptics: .shared
                ) {
                    value.transaction(transaction).wrappedValue = $0
                }
            }
        )
        Group {
            if let step = FormsStepSliderMath.sliderStep(in: bounds, step: step) {
                Slider(value: position, in: bounds, step: step) { title }
            } else {
                Slider(value: position, in: bounds) { title }
            }
        }
        .accessibilityValue(Text(verbatim: readout))
        .modifier(FormsOptionalHint(hint: subtitle))
    }
}

/// A hint for VoiceOver when there is one.
private struct FormsOptionalHint: ViewModifier {
    let hint: Text?

    func body(content: Content) -> some View {
        if let hint {
            content.accessibilityHint(hint)
        } else {
            content
        }
    }
}

#Preview("Step slider cards") {
    @Previewable @State var days = 3.0
    @Previewable @State var volume = 0.4
    ScrollView {
        VStack(spacing: 24) {
            M3EStepSliderCard(
                "Reminder", value: $days, in: 0...10, step: 1,
                subtitle: Text("Days before a bill is due")
            ) { "\(Int($0)) days" }
            M3EFormCard("Sound") {
                M3EStepSliderCard("Volume", value: $volume, in: 0...1) {
                    $0.formatted(.percent.precision(.fractionLength(0)))
                }
            }
        }
        .padding()
    }
    .background(M3EExtendedColors(brand: M3ETheme.brandColor).scaffoldBg)
    .m3eTheme()
}

#Preview("Step slider card, dark") {
    @Previewable @State var days = 7.0
    ScrollView {
        M3EStepSliderCard("Reminder", value: $days, in: 0...30, step: 5) { "\(Int($0)) days" }
            .padding()
    }
    .background(M3EExtendedColors(brand: M3ETheme.brandColor).scaffoldBg)
    .m3eTheme(themeMode: .dark)
}
