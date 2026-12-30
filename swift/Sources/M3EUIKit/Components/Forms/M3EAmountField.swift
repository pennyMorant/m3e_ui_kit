import SwiftUI

/// An amount being typed, in a large figure: the counterpart of the other
/// kits' `M3EAmountField`.
///
/// The label, as ``M3EInputField``'s, over the currency symbol, in the
/// kit's `featuredMetric` role in the tint, and the field, in the kit's
/// `amountInput` role: a large rounded figure whose digits keep one width,
/// as iOS's own figures do. The prompt shows in iOS's placeholder colour
/// while the field is empty. By default it is a zero with two decimals as
/// the environment's locale writes it: "0.00", or "0,00" where the decimal
/// separator is a comma, the only one the decimal keyboard then offers. The
/// Kotlin and Flutter kits default to the same zero, as their own locale
/// writes it. On iOS it opens the decimal keyboard. In error the label turns red and a red
/// exclamation mark ends the field. VoiceOver names the field by its label
/// and the currency symbol, as the other kits do, and in error hears
/// "Invalid input" (输入无效, 輸入內容無效) in the reader's language after
/// the amount, as TalkBack hears Compose's words for a field in error.
///
/// It does not check or format what is typed: the app does that as the
/// text changes. It is a row's content: put it in a `List` or `Form`
/// section, or an ``M3EFormCard``. Hide the label above it with SwiftUI's
/// `labelsHidden()`; it still names the field. Where the other kits draw
/// the field on an inset surface with an outline, iOS draws a grouped
/// row's field, with no surface or outline.
///
/// Disable it with SwiftUI's `disabled(_:)`, the other kits' `enabled`: it
/// is then drawn as a disabled ``M3EInputField``, its currency symbol in
/// the tertiary colour too.
public struct M3EAmountField: View {
    private let title: Text
    @Binding private var text: String
    private let currencySymbol: String
    private let prompt: Text?
    private let isError: Bool

    @Environment(\.m3eTypography) private var type
    @Environment(\.m3eColors) private var colors
    @Environment(\.labelsVisibility) private var labelsVisibility
    @Environment(\.locale) private var locale
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.layoutDirection) private var layoutDirection

    /// An amount field labelled with a localized key.
    ///
    /// - Parameters:
    ///   - titleKey: the label above the field, and the field's name.
    ///   - text: the amount as typed, set on each edit.
    ///   - currencySymbol: the symbol before the amount.
    ///   - prompt: the hint shown while the field is empty, or nil for a
    ///     zero with two decimals as the environment's locale writes it
    ///     ("0.00", or "0,00" where the decimal separator is a comma).
    ///   - isError: whether the amount is in error: the label turns red, a
    ///     red mark ends the field, and VoiceOver hears "Invalid input"
    ///     after the amount.
    public init(
        _ titleKey: LocalizedStringKey,
        text: Binding<String>,
        currencySymbol: String = "$",
        prompt: Text? = nil,
        isError: Bool = false
    ) {
        self.init(title: Text(titleKey), text: text, currencySymbol: currencySymbol, prompt: prompt, isError: isError)
    }

    /// An amount field labelled with a string, shown as it is.
    ///
    /// - Parameters:
    ///   - title: the label above the field, and the field's name.
    ///   - text: the amount as typed, set on each edit.
    ///   - currencySymbol: the symbol before the amount.
    ///   - prompt: the hint shown while the field is empty, or nil for a
    ///     zero with two decimals as the environment's locale writes it
    ///     ("0.00", or "0,00" where the decimal separator is a comma).
    ///   - isError: whether the amount is in error: the label turns red, a
    ///     red mark ends the field, and VoiceOver hears "Invalid input"
    ///     after the amount.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        text: Binding<String>,
        currencySymbol: String = "$",
        prompt: Text? = nil,
        isError: Bool = false
    ) {
        self.init(title: Text(title), text: text, currencySymbol: currencySymbol, prompt: prompt, isError: isError)
    }

    private init(title: Text, text: Binding<String>, currencySymbol: String, prompt: Text?, isError: Bool) {
        self.title = title
        self._text = text
        self.currencySymbol = currencySymbol
        self.prompt = prompt
        self.isError = isError
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if labelsVisibility != .hidden {
                title
                    .font(type.supportingLabel)
                    .foregroundStyle(FormsDisabled.style(
                        isError ? AnyShapeStyle(colors.negativeAccent) : AnyShapeStyle(.secondary), isEnabled: isEnabled
                    ))
                    // The field says it, as its name.
                    .accessibilityHidden(true)
                    .padding(.bottom, 6)
            }
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(verbatim: currencySymbol)
                    .font(type.featuredMetric)
                    .foregroundStyle(FormsDisabled.style(.tint, isEnabled: isEnabled))
                    .accessibilityHidden(true)
                field
                if isError {
                    FormsErrorMark()
                        .font(type.featuredMetric)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The prompt by default: a zero with two decimals, as `locale` writes
    /// it ("0.00" in English, "0,00" in German). For a field of the app's
    /// own that should show the same zero, with the environment's `locale`;
    /// the other kits' `M3EAmountFieldDefaults.placeholder()` (KMP) and
    /// `M3EInputDecoration.defaultAmountHint` (Flutter).
    ///
    /// - Parameter locale: the locale whose decimal separator and digits
    ///   the zero is written in.
    public nonisolated static func defaultPrompt(in locale: Locale) -> String {
        0.0.formatted(.number.precision(.fractionLength(2)).locale(locale))
    }

    private var field: some View {
        let currencySymbol = self.currencySymbol
        let prompt = self.prompt ?? Text(verbatim: Self.defaultPrompt(in: locale))
        return TextField(text: $text, prompt: prompt) { title }
            .textFieldStyle(.plain)
            .font(type.amountInput)
            .foregroundStyle(FormsDisabled.style(.primary, isEnabled: isEnabled))
            #if os(iOS)
            .keyboardType(.decimalPad)
            #endif
            // A figure is written left to right in every language, which iOS
            // aligns to the left: right to left, away from its symbol.
            .multilineTextAlignment(layoutDirection == .rightToLeft ? .trailing : .leading)
            .environment(\.layoutDirection, .leftToRight)
            // iOS drops a field's name for its prompt.
            .accessibilityLabel(title)
            .accessibilityLabel { label in
                label
                Text(verbatim: currencySymbol)
            }
            .formsErrorHint(isError, locale: locale)
    }
}

#Preview("Amount fields") {
    @Previewable @State var amount = ""
    @Previewable @State var limit = "1234567.89"
    ScrollView {
        M3EFormCard("New expense") {
            M3EAmountField("Amount", text: $amount)
            M3EAmountField("Monthly limit", text: $limit, currencySymbol: "¥", isError: true)
        }
        .padding()
    }
    .background(M3EExtendedColors(brand: M3ETheme.brandColor).scaffoldBg)
    .m3eTheme()
}

#Preview("Amount field, dark") {
    @Previewable @State var amount = "42.50"
    ScrollView {
        M3EFormCard {
            M3EAmountField("Amount", text: $amount, currencySymbol: "€").labelsHidden()
        }
        .padding()
    }
    .background(M3EExtendedColors(brand: M3ETheme.brandColor).scaffoldBg)
    .m3eTheme(themeMode: .dark)
}
