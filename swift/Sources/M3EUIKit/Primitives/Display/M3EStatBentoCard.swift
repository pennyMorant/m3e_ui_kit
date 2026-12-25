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
/// capsule washed with iOS's green, or red for a bad trend, its text in the
/// same colour; with Increase Contrast on, iOS darkens both colours. At
/// accessibility text sizes, when the chip no longer fits beside the badge,
/// it moves under it.
///
/// Given an `action` the card is an ``M3EPressableCard``: it presses down,
/// plays a selection haptic, and VoiceOver reads it as a button. Without one
/// it is a plain card, and VoiceOver reads it as one element: the label,
/// the figure and the trend.
public struct M3EStatBentoCard: View {
    private let label: LocalizedStringKey
    private let value: M3ECurrencyText
    private let systemImage: String
    private let tone: M3EMetricTone
    private let trend: LocalizedStringKey?
    private let isNegativeTrend: Bool
    private let action: (() -> Void)?

    @Environment(\.m3eColors) private var colors
    @Environment(\.m3eTypography) private var type
    @Environment(\.colorScheme) private var colorScheme

    /// A card for an amount of money, formatted in the environment's locale.
    ///
    /// - Parameters:
    ///   - label: the caption above the figure, such as "Income".
    ///   - amount: the amount.
    ///   - currencyCode: the ISO 4217 code of its currency, such as `"USD"`.
    ///   - systemImage: the badge's SF Symbol; decorative.
    ///   - tone: the badge's accent; the tint by default.
    ///   - trend: the trend chip's text, such as "+4%", or nil for no chip.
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
        trend: LocalizedStringKey? = nil,
        isNegativeTrend: Bool = false,
        action: (() -> Void)? = nil
    ) {
        self.init(
            label,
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
    ///   - trend: the trend chip's text, such as "+4%", or nil for no chip.
    ///   - isNegativeTrend: whether the trend is bad: the chip is then red
    ///     instead of green.
    ///   - action: what a tap does, after a selection haptic, or nil for a
    ///     card that does not react to taps.
    public init(
        _ label: LocalizedStringKey,
        value: String,
        systemImage: String,
        tone: M3EMetricTone = .primary,
        trend: LocalizedStringKey? = nil,
        isNegativeTrend: Bool = false,
        action: (() -> Void)? = nil
    ) {
        self.init(
            label,
            figure: M3ECurrencyText(formatted: value),
            systemImage: systemImage,
            tone: tone,
            trend: trend,
            isNegativeTrend: isNegativeTrend,
            action: action
        )
    }

    private init(
        _ label: LocalizedStringKey,
        figure: M3ECurrencyText,
        systemImage: String,
        tone: M3EMetricTone,
        trend: LocalizedStringKey?,
        isNegativeTrend: Bool,
        action: (() -> Void)?
    ) {
        self.label = label
        self.value = figure
        self.systemImage = systemImage
        self.tone = tone
        self.trend = trend
        self.isNegativeTrend = isNegativeTrend
        self.action = action
    }

    public var body: some View {
        if let action {
            M3EPressableCard(action: action) { card }
        } else {
            card
                .background(colors.tintedCardColor, in: M3ERadius.cardShape)
                .accessibilityElement(children: .combine)
        }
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
            Text(label)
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
            Text(trend)
                .font(type.chipLabel)
                .foregroundStyle(color)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(color.opacity(DisplayTrend.washOpacity(colorScheme)), in: Capsule())
        }
    }
}

/// The colours of ``M3EStatBentoCard``'s trend chip.
enum DisplayTrend {
    /// The chip's colour: the red of a loss for a bad trend, else the green
    /// of a gain, where the other kits use their negative accent and
    /// tertiary.
    static func color(isNegative: Bool, colors: M3EExtendedColors) -> Color {
        isNegative ? colors.negativeAccent : colors.accent(.positive)
    }

    /// How strongly the chip's colour washes its capsule: lighter in light
    /// mode, so the chip's text keeps its contrast, as in the other kits.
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
