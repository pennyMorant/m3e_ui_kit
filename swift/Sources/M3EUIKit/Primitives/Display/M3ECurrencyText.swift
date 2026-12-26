import Foundation
import SwiftUI

/// An amount of money, one line, whose digits roll when it changes: the
/// other kits' `M3ECurrencyText`, drawn as iOS draws a changing figure.
///
/// Given an amount and a currency code, it formats the amount with
/// Foundation's currency format in the environment's locale (`$1,240.50`,
/// `1.240,50 €`, `¥1,240`); given text already formatted, it shows that text,
/// as the other kits' always do.
///
/// - Its digits are monospaced, so the figure keeps its width as it changes.
/// - When `dimsCents` is true, the decimal separator and the fraction are
///   drawn in the secondary level of the foreground style, wherever the
///   locale puts them (`1.240,50 €` dims `,50`). The other kits dim a
///   trailing two-digit fraction to 69% alpha.
/// - A figure too wide for its space shrinks to fit rather than being cut
///   off, as in the other kits: an ellipsized amount reads as another
///   number.
/// - When the value changes, its digits roll to the new ones
///   (`contentTransition(.numericText(value:))`) with a 220-millisecond
///   spring, the kit's currency-switch moment, where the other kits fade the
///   new value in as it rises. Under Reduce Motion the new value shows at
///   once.
///
/// It takes its font and colour from the environment, as `Text` does:
///
/// ```swift
/// M3ECurrencyText(1240.5, currencyCode: "USD")
///     .font(type.heroMetric)
///     .foregroundStyle(colors.onHeroSurface)
/// ```
///
/// VoiceOver reads the whole amount as one figure, currency symbol and all,
/// so it speaks it as money ("one thousand two hundred forty dollars and
/// fifty cents").
public struct M3ECurrencyText: View {
    private enum Source {
        case amount(Decimal, currencyCode: String)
        case formatted(String)
    }

    private let source: Source
    private let dimsCents: Bool

    @Environment(\.locale) private var locale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// An amount in a currency, formatted in the environment's locale.
    ///
    /// - Parameters:
    ///   - amount: the amount.
    ///   - currencyCode: the ISO 4217 code of its currency, such as `"USD"`
    ///     or `"CNY"`.
    ///   - dimsCents: whether to draw the decimal separator and the fraction
    ///     in the secondary level of the foreground style. Turn it off where
    ///     the dimmed digits would be too faint, as the capsule bar chart's
    ///     readout does.
    public init(_ amount: Decimal, currencyCode: String, dimsCents: Bool = true) {
        self.source = .amount(amount, currencyCode: currencyCode)
        self.dimsCents = dimsCents
    }

    /// Text already formatted, shown as it is, as the other kits'
    /// `M3ECurrencyText(formatted:)` shows it.
    ///
    /// - Parameters:
    ///   - formatted: the figure's text, such as `"$1,240.50"`.
    ///   - dimsCents: whether to dim a two-digit fraction that ends the text
    ///     (`.50` or `,50`), as the other kits do.
    public init(formatted: String, dimsCents: Bool = true) {
        self.source = .formatted(formatted)
        self.dimsCents = dimsCents
    }

    public var body: some View {
        let parts = parts(in: locale)
        parts.text(dimsFraction: dimsCents)
            .lineLimit(1)
            .minimumScaleFactor(DisplayAmountParts.minimumScaleFactor)
            // It shrinks to fit its width only: a stack that measures it
            // with less height than a line must not shrink the figure.
            .fixedSize(horizontal: false, vertical: true)
            .monospacedDigit()
            .accessibilityLabel(Text(verbatim: parts.string))
            .contentTransition(digitRoll)
            .animation(reduceMotion ? nil : DisplayAmountParts.switchAnimation, value: parts.string)
    }

    /// The digits' roll: up or down as the amount rises or falls, or as
    /// SwiftUI judges it for text formatted elsewhere.
    private var digitRoll: ContentTransition {
        switch source {
        case let .amount(amount, _): .numericText(value: NSDecimalNumber(decimal: amount).doubleValue)
        case .formatted: .numericText()
        }
    }

    /// The figure's text as it is shown in `locale`, and as VoiceOver
    /// reads it.
    func string(in locale: Locale) -> String {
        parts(in: locale).string
    }

    private func parts(in locale: Locale) -> DisplayAmountParts {
        switch source {
        case let .amount(amount, currencyCode):
            DisplayAmountParts.currency(amount, code: currencyCode, locale: locale)
        case let .formatted(formatted):
            DisplayAmountParts(formatted: formatted)
        }
    }
}

/// A formatted amount cut where ``M3ECurrencyText`` dims it: the text before
/// the fraction, the fraction with its decimal separator, and the text after
/// it (a currency symbol that follows the number, in some locales).
struct DisplayAmountParts: Equatable {
    var lead: String
    var fraction: String
    var trail: String

    /// The whole text.
    var string: String { lead + fraction + trail }

    /// How far a figure that does not fit may shrink: as far as it must, as
    /// the other kits' does.
    static let minimumScaleFactor: CGFloat = 0.05

    /// The digits' roll when the value changes: a spring over the kit's
    /// currency-switch moment (220 milliseconds).
    static let switchAnimation = Animation.snappy(duration: Double(M3ETokens.motionCurrencySwitchMs) / 1000)

    init(lead: String, fraction: String = "", trail: String = "") {
        self.lead = lead
        self.fraction = fraction
        self.trail = trail
    }

    /// Text formatted elsewhere, cut as the other kits cut it: a two-digit
    /// fraction (`.dd` or `,dd`) that ends the text, or no fraction at all.
    init(formatted: String) {
        let characters = Array(formatted)
        let count = characters.count
        if count >= 3,
           characters[count - 3] == "." || characters[count - 3] == ",",
           characters[count - 2].isASCIIDigit, characters[count - 1].isASCIIDigit {
            self.init(lead: String(characters[..<(count - 3)]), fraction: String(characters[(count - 3)...]))
        } else {
            self.init(lead: formatted)
        }
    }

    /// Text in Foundation's attributed number format, cut at its decimal
    /// separator and fraction, wherever the locale puts them.
    init(attributed: AttributedString) {
        typealias Part = AttributeScopes.FoundationAttributes.NumberFormatAttributes.NumberPartAttribute
        typealias Symbol = AttributeScopes.FoundationAttributes.NumberFormatAttributes.SymbolAttribute
        var lead = ""
        var fraction = ""
        var trail = ""
        for run in attributed.runs {
            let piece = String(attributed[run.range].characters)
            let isFraction = run[Part.self] == .fraction || run[Symbol.self] == .decimalSeparator
            if isFraction, trail.isEmpty {
                fraction += piece
            } else if fraction.isEmpty {
                lead += piece
            } else {
                trail += piece
            }
        }
        self.init(lead: lead, fraction: fraction, trail: trail)
    }

    /// `amount` in Foundation's currency format for `code`, in `locale`.
    static func currency(_ amount: Decimal, code: String, locale: Locale) -> DisplayAmountParts {
        DisplayAmountParts(attributed: amount.formatted(.currency(code: code).locale(locale).attributed))
    }

    /// The parts as one `Text`, the fraction in the secondary level of the
    /// foreground style when `dimsFraction` is true.
    func text(dimsFraction: Bool) -> Text {
        guard dimsFraction, !fraction.isEmpty else { return Text(verbatim: string) }
        return Text("\(Text(verbatim: lead))\(Text(verbatim: fraction).foregroundStyle(.secondary))\(Text(verbatim: trail))")
    }
}

extension Character {
    fileprivate var isASCIIDigit: Bool { isASCII && isNumber }
}

#Preview("Amounts") {
    @Previewable @State var amount: Decimal = 1240.5
    VStack(alignment: .leading, spacing: 12) {
        M3ECurrencyText(amount, currencyCode: "USD")
            .font(M3ETypography.standard.heroMetric)
        M3ECurrencyText(amount, currencyCode: "EUR")
            .font(M3ETypography.standard.featuredMetric)
            .environment(\.locale, Locale(identifier: "de_DE"))
        M3ECurrencyText(formatted: "¥8,600.00", dimsCents: false)
            .font(M3ETypography.standard.compactMetric)
            .foregroundStyle(.tint)
        Button("Add $95.25") { amount += 95.25 }
    }
    .padding()
    .m3eTheme()
}

#Preview("On the hero surface, dark") {
    M3ECurrencyText(98_765.43, currencyCode: "USD")
        .font(M3ETypography.standard.heroMetric)
        .foregroundStyle(.white)
        .padding(24)
        .background(.tint, in: M3ERadius.cardShape)
        .padding()
        .m3eTheme(themeMode: .dark)
}
