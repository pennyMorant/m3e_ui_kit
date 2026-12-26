import SwiftUI

/// A card for one figure in a bento grid: the other kits'
/// `M3EStatBentoCard`.
///
/// From top to bottom: an ``M3EIconBadge`` in the accent of `tone`, with an
/// optional trend chip (such as "+4%") at the other end of its row; the
/// card's label; and the figure, in an ``M3ECurrencyText`` that dims its
/// cents and shrinks to fit.
///
/// On iOS the card is a continuous rounded rectangle washed with the tint
/// (``M3EExtendedColors/tintedCardColor``); the badge is a white SF Symbol
/// on a square in the tone's accent (``M3EExtendedColors/accent(_:)``), as
/// iOS's Settings draws its icons; the label is secondary text; the figure
/// takes the ``M3ETypography/supportingMetric`` role. The trend chip is a
/// capsule washed with iOS's green, or red for a bad trend. In dark mode its
/// text is in the same colour; in light mode, where iOS's green and red are
/// too light to read on their wash, it is in a darker shade of the same hue,
/// which reads at 4.5:1 or more on the chip, as the other kits' chip text
/// does. With Increase Contrast on, iOS darkens its own green and red. At
/// accessibility text sizes, when the chip no longer fits beside the badge,
/// it moves under it.
///
/// Given an `action` the card is an ``M3EPressableCard``: it presses down,
/// plays a selection haptic, and VoiceOver reads it as a button. Without one
/// it is a plain card. Either way VoiceOver reads the card as one element,
/// in the order the other kits read theirs: the card's label, then the
/// figure and the trend ("Income, $4,820.00, +4%"), though the trend chip is
/// drawn above them.
public struct M3EStatBentoCard: View {
    private let label: Text
    private let value: M3ECurrencyText
    private let systemImage: String
    private let tone: M3EMetricTone
    private let trend: String?
    private let isNegativeTrend: Bool
    private let action: (() -> Void)?

    @Environment(\.m3eColors) private var colors
    @Environment(\.m3eTypography) private var type
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.locale) private var locale

    /// A card for an amount of money, formatted in the environment's locale.
    ///
    /// - Parameters:
    ///   - label: the caption above the figure, such as "Income".
    ///   - amount: the amount.
    ///   - currencyCode: the ISO 4217 code of its currency, such as `"USD"`.
    ///   - systemImage: the badge's SF Symbol; decorative.
    ///   - tone: the badge's accent; the tint by default.
    ///   - trend: the trend chip's text, such as "+4%", shown as it is (a
    ///     formatted figure, not a localization key), or nil for no chip;
    ///     an empty or blank one is none too, as in the other kits.
    ///   - isNegativeTrend: whether the trend is bad: the chip is then red
    ///     instead of green.
    ///   - action: what a tap does, after a selection haptic, or nil for a
    ///     card that does not react to taps.
    public init(
        _ label: LocalizedStringKey,
        amount: Decimal,
        currencyCode: String,
        systemImage: String,
        tone: M3EMetricTone = .primary,
        trend: String? = nil,
        isNegativeTrend: Bool = false,
        action: (() -> Void)? = nil
    ) {
        self.init(
            Text(label),
            figure: M3ECurrencyText(amount, currencyCode: currencyCode),
            systemImage: systemImage,
            tone: tone,
            trend: trend,
            isNegativeTrend: isNegativeTrend,
            action: action
        )
    }

    /// A card for an amount of money, its label a string of the app's
    /// own, such as a category's name, shown as it is.
    ///
    /// - Parameters:
    ///   - label: the caption above the figure.
    ///   - amount: the amount.
    ///   - currencyCode: the ISO 4217 code of its currency, such as `"USD"`.
    ///   - systemImage: the badge's SF Symbol; decorative.
    ///   - tone: the badge's accent; the tint by default.
    ///   - trend: the trend chip's text, such as "+4%", shown as it is, or
    ///     nil for no chip; an empty or blank one is none too, as in the
    ///     other kits.
    ///   - isNegativeTrend: whether the trend is bad: the chip is then red
    ///     instead of green.
    ///   - action: what a tap does, after a selection haptic, or nil for a
    ///     card that does not react to taps.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ label: S,
        amount: Decimal,
        currencyCode: String,
        systemImage: String,
        tone: M3EMetricTone = .primary,
        trend: String? = nil,
        isNegativeTrend: Bool = false,
        action: (() -> Void)? = nil
    ) {
        self.init(
            Text(label),
            figure: M3ECurrencyText(amount, currencyCode: currencyCode),
            systemImage: systemImage,
            tone: tone,
            trend: trend,
            isNegativeTrend: isNegativeTrend,
            action: action
        )
    }

    /// A card for a figure already formatted, as the other kits' card takes
    /// it.
    ///
    /// - Parameters:
    ///   - label: the caption above the figure, such as "Income".
    ///   - value: the figure's text, such as `"$1,240.50"` or `"12"`; a
    ///     two-digit fraction that ends it is dimmed.
    ///   - systemImage: the badge's SF Symbol; decorative.
    ///   - tone: the badge's accent; the tint by default.
    ///   - trend: the trend chip's text, such as "+4%", shown as it is (a
    ///     formatted figure, not a localization key), or nil for no chip;
    ///     an empty or blank one is none too, as in the other kits.
    ///   - isNegativeTrend: whether the trend is bad: the chip is then red
    ///     instead of green.
    ///   - action: what a tap does, after a selection haptic, or nil for a
    ///     card that does not react to taps.
    public init(
        _ label: LocalizedStringKey,
        value: String,
        systemImage: String,
        tone: M3EMetricTone = .primary,
        trend: String? = nil,
        isNegativeTrend: Bool = false,
        action: (() -> Void)? = nil
    ) {
        self.init(
            Text(label),
            figure: M3ECurrencyText(formatted: value),
            systemImage: systemImage,
            tone: tone,
            trend: trend,
            isNegativeTrend: isNegativeTrend,
            action: action
        )
    }

    /// A card for a figure already formatted, its label a string of the
    /// app's own, shown as it is.
    ///
    /// - Parameters:
    ///   - label: the caption above the figure.
    ///   - value: the figure's text, such as `"$1,240.50"` or `"12"`; a
    ///     two-digit fraction that ends it is dimmed.
    ///   - systemImage: the badge's SF Symbol; decorative.
    ///   - tone: the badge's accent; the tint by default.
    ///   - trend: the trend chip's text, such as "+4%", shown as it is, or
    ///     nil for no chip; an empty or blank one is none too, as in the
    ///     other kits.
    ///   - isNegativeTrend: whether the trend is bad: the chip is then red
    ///     instead of green.
    ///   - action: what a tap does, after a selection haptic, or nil for a
    ///     card that does not react to taps.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ label: S,
        value: String,
        systemImage: String,
        tone: M3EMetricTone = .primary,
        trend: String? = nil,
        isNegativeTrend: Bool = false,
        action: (() -> Void)? = nil
    ) {
        self.init(
            Text(label),
            figure: M3ECurrencyText(formatted: value),
            systemImage: systemImage,
            tone: tone,
            trend: trend,
            isNegativeTrend: isNegativeTrend,
            action: action
        )
    }

    private init(
        _ label: Text,
        figure: M3ECurrencyText,
        systemImage: String,
        tone: M3EMetricTone,
        trend: String?,
        isNegativeTrend: Bool,
        action: (() -> Void)?
    ) {
        self.label = label
        self.value = figure
        self.systemImage = systemImage
        self.tone = tone
        self.trend = DisplayTrend.shown(trend)
        self.isNegativeTrend = isNegativeTrend
        self.action = action
    }

    public var body: some View {
        if let action {
            M3EPressableCard(action: action) { card }
                .accessibilityLabel(label)
                .accessibilityValue(spokenValue)
        } else {
            card
                .background(colors.tintedCardColor, in: M3ERadius.cardShape)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(label)
                .accessibilityValue(spokenValue)
        }
    }

    /// What VoiceOver reads after the card's label: the figure, then the
    /// trend. Built here rather than combined from the card's children,
    /// which VoiceOver would read in the order they are drawn, the trend
    /// first.
    private var spokenValue: Text {
        let figure = value.string(in: locale)
        guard let trend else { return Text(verbatim: figure) }
        return Text("\(Text(verbatim: figure)), \(Text(verbatim: trend))")
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 0) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    badge
                    Spacer(minLength: 0)
                    trendChip
                }
                VStack(alignment: .leading, spacing: 8) {
                    badge
                    trendChip
                }
            }
            label
                .font(type.supportingLabel)
                .foregroundStyle(.secondary)
                .padding(.top, 14)
            value
                .font(type.supportingMetric)
                .foregroundStyle(.primary)
                .padding(.top, 4)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var badge: some View {
        M3EIconBadge(systemImage: systemImage, tint: colors.accent(tone))
    }

    @ViewBuilder
    private var trendChip: some View {
        if let trend {
            let color = DisplayTrend.color(isNegative: isNegativeTrend, colors: colors)
            Text(verbatim: trend)
                .font(type.chipLabel)
                .foregroundStyle(DisplayTrend.textColor(isNegative: isNegativeTrend, colors: colors, colorScheme: colorScheme))
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(color.opacity(DisplayTrend.washOpacity(colorScheme)), in: Capsule())
        }
    }
}

/// ``M3EStatBentoCard``'s trend chip: whether it shows, and its colours.
enum DisplayTrend {
    /// The chip's text, or nil for no chip: none for a nil, empty or blank
    /// (whitespace only) trend, which the other kits hide too. The card
    /// then neither draws an empty capsule nor reads a trailing comma after
    /// its figure.
    static func shown(_ trend: String?) -> String? {
        guard let trend, !trend.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        return trend
    }

    /// The chip's colour: the red of a loss for a bad trend, else the green
    /// of a gain, where the other kits use their negative accent and
    /// tertiary.
    static func color(isNegative: Bool, colors: M3EExtendedColors) -> Color {
        isNegative ? colors.negativeAccent : colors.accent(.positive)
    }

    /// The chip's text colour. In dark mode, the chip's colour itself. In
    /// light mode, a darker shade of its hue (``lightPositiveText``,
    /// ``lightNegativeText``): iOS's green and red, even their Increase
    /// Contrast shades, read at under 4.5:1 on their own wash over the
    /// card, where these read at 4.5:1 or more.
    static func textColor(isNegative: Bool, colors: M3EExtendedColors, colorScheme: ColorScheme) -> Color {
        if colorScheme == .dark {
            color(isNegative: isNegative, colors: colors)
        } else {
            isNegative ? lightNegativeText : lightPositiveText
        }
    }

    /// A gain's text in light mode: `#185E29`, the hue of iOS's green
    /// (`#248A3D` with Increase Contrast), darker.
    static let lightPositiveText = Color(.sRGB, red: 0x18 / 255, green: 0x5E / 255, blue: 0x29 / 255)

    /// A loss's text in light mode: `#A10010`, the hue of iOS's red
    /// (`#D70015` with Increase Contrast), darker.
    static let lightNegativeText = Color(.sRGB, red: 0xA1 / 255, green: 0x00 / 255, blue: 0x10 / 255)

    /// How strongly the chip's colour washes its capsule: 12% in light mode
    /// and 18% in dark, as in the other kits. The wash alone does not keep
    /// the text readable in light mode; ``textColor(isNegative:colors:colorScheme:)``
    /// does.
    static func washOpacity(_ colorScheme: ColorScheme) -> Double {
        colorScheme == .dark ? 0.18 : 0.12
    }
}

#Preview {
    ScrollView {
        Grid(horizontalSpacing: 12, verticalSpacing: 12) {
            GridRow {
                M3EStatBentoCard(
                    "Income", amount: 4_820, currencyCode: "USD",
                    systemImage: "arrow.down.circle.fill", tone: .positive, trend: "+4%"
                )
                M3EStatBentoCard(
                    "Spent", amount: 1_240.5, currencyCode: "USD",
                    systemImage: "cart.fill", trend: "+12%", isNegativeTrend: true, action: {}
                )
            }
            GridRow {
                M3EStatBentoCard("Transactions", value: "36", systemImage: "list.bullet", tone: .secondary)
                M3EStatBentoCard("Average", value: "$34.46", systemImage: "equal.circle.fill", tone: .neutral)
            }
        }
        .padding()
    }
    .m3eTheme()
}

#Preview("Dark") {
    HStack(spacing: 12) {
        M3EStatBentoCard(
            "Income", amount: 4_820, currencyCode: "USD",
            systemImage: "arrow.down.circle.fill", tone: .positive, trend: "+4%"
        )
        M3EStatBentoCard(
            "Spent", amount: 1_240.5, currencyCode: "USD",
            systemImage: "cart.fill", trend: "+12%", isNegativeTrend: true, action: {}
        )
    }
    .padding()
    .m3eTheme(themeMode: .dark)
}
