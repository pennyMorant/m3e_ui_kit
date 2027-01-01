import SwiftUI

/// A labelled text field: iOS's text field in a grouped row, the
/// counterpart of the other kits' `M3EInputField`.
///
/// Top to bottom: the label, in the kit's `supportingLabel` role in the
/// secondary colour, as Contacts and Passwords label a field; the field, in
/// body text with iOS's placeholder colour for the prompt, after an
/// optional SF Symbol and before an optional trailing view; and an optional
/// supporting line. In error the label and the supporting line turn red
/// and a red exclamation mark ends the field. The label names the field
/// for VoiceOver, which reads it once, with the field; the supporting line
/// is read after it. In error VoiceOver also hears "Invalid input" (输入无效,
/// 輸入內容無效) in the reader's language after the field's text, as
/// TalkBack hears Compose's words for a field in error.
///
/// It is a row's content: put it in a `List` or `Form` section, or an
/// ``M3EFormCard``, which inset it as a row. Buttons in the trailing view
/// are borderless unless they set a style of their own, so in a list each
/// acts alone, where a button in the automatic style would take taps
/// anywhere on the row. Hide the label above it with SwiftUI's
/// `labelsHidden()`; it still names the field. Set the keyboard with
/// SwiftUI's own modifiers (`keyboardType(_:)`, `textContentType(_:)`,
/// `submitLabel(_:)`), the other kits' `keyboardOptions`, and act on its
/// return key with `onSubmit(of:_:)`.
///
/// Where the other kits draw the field on an inset surface with an outline
/// that thickens on focus and turns red in error, iOS draws a grouped
/// row's field: no surface or outline, a red mark in error.
///
/// Disable it with SwiftUI's `disabled(_:)`, the other kits' `enabled`: it
/// then cannot be edited, VoiceOver hears it as dimmed, and its label,
/// icon, text, supporting line and mark are in the tertiary colour, in
/// error too, as the other kits' disabled fields leave their error colour.
public struct M3EInputField<Trailing: View>: View {
    private let title: Text
    @Binding private var text: String
    private let prompt: Text?
    private let supportingText: Text?
    private let isError: Bool
    private let axis: Axis
    private let isSecure: Bool
    private let systemImage: String?
    private let trailing: Trailing

    @Environment(\.m3eTypography) private var type
    @Environment(\.m3eColors) private var colors
    @Environment(\.labelsVisibility) private var labelsVisibility
    @Environment(\.locale) private var locale
    @Environment(\.isEnabled) private var isEnabled
    /// Which of the two fields has the keyboard: true for the hidden one.
    @FocusState private var focus: Bool?

    /// A field labelled with a localized key, with a view at its end.
    ///
    /// - Parameters:
    ///   - titleKey: the label above the field, and the field's name.
    ///   - text: the field's text, set on each edit.
    ///   - prompt: the hint shown while the field is empty, or nil for none
    ///     (with the label hidden, nil shows the field's name, as iOS does).
    ///   - supportingText: a line under the field, or nil for none.
    ///   - isError: whether the text is in error: the label and the
    ///     supporting line turn red, a red mark ends the field, and
    ///     VoiceOver hears "Invalid input" after the field's text.
    ///   - axis: `.horizontal` to keep the text on one line, scrolling;
    ///     `.vertical` to wrap it onto more lines as it grows.
    ///   - isSecure: whether the field hides its text, for a password. It
    ///     is then on one line, whatever `axis` says.
    ///   - systemImage: an SF Symbol before the field, or nil for none.
    ///   - trailing: a view at the field's end, such as a button; its
    ///     buttons are borderless.
    public init(
        _ titleKey: LocalizedStringKey,
        text: Binding<String>,
        prompt: Text? = nil,
        supportingText: Text? = nil,
        isError: Bool = false,
        axis: Axis = .horizontal,
        isSecure: Bool = false,
        systemImage: String? = nil,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(
            title: Text(titleKey), text: text, prompt: prompt, supportingText: supportingText,
            isError: isError, axis: axis, isSecure: isSecure, systemImage: systemImage, trailing: trailing()
        )
    }

    /// A field labelled with a string, shown as it is, with a view at its
    /// end.
    ///
    /// - Parameters:
    ///   - title: the label above the field, and the field's name.
    ///   - text: the field's text, set on each edit.
    ///   - prompt: the hint shown while the field is empty, or nil for none
    ///     (with the label hidden, nil shows the field's name, as iOS does).
    ///   - supportingText: a line under the field, or nil for none.
    ///   - isError: whether the text is in error: the label and the
    ///     supporting line turn red, a red mark ends the field, and
    ///     VoiceOver hears "Invalid input" after the field's text.
    ///   - axis: `.horizontal` to keep the text on one line, scrolling;
    ///     `.vertical` to wrap it onto more lines as it grows.
    ///   - isSecure: whether the field hides its text, for a password. It
    ///     is then on one line, whatever `axis` says.
    ///   - systemImage: an SF Symbol before the field, or nil for none.
    ///   - trailing: a view at the field's end, such as a button; its
    ///     buttons are borderless.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        text: Binding<String>,
        prompt: Text? = nil,
        supportingText: Text? = nil,
        isError: Bool = false,
        axis: Axis = .horizontal,
        isSecure: Bool = false,
        systemImage: String? = nil,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(
            title: Text(title), text: text, prompt: prompt, supportingText: supportingText,
            isError: isError, axis: axis, isSecure: isSecure, systemImage: systemImage, trailing: trailing()
        )
    }

    private init(
        title: Text, text: Binding<String>, prompt: Text?, supportingText: Text?,
        isError: Bool, axis: Axis, isSecure: Bool, systemImage: String?, trailing: Trailing
    ) {
        self.title = title
        self._text = text
        self.prompt = prompt
        self.supportingText = supportingText
        self.isError = isError
        self.axis = axis
        self.isSecure = isSecure
        self.systemImage = systemImage
        self.trailing = trailing
    }

    public var body: some View {
        let accent = FormsDisabled.style(
            isError ? AnyShapeStyle(colors.negativeAccent) : AnyShapeStyle(.secondary), isEnabled: isEnabled
        )
        VStack(alignment: .leading, spacing: 0) {
            if labelsVisibility != .hidden {
                title
                    .font(type.supportingLabel)
                    .foregroundStyle(accent)
                    // The field says it, as its name.
                    .accessibilityHidden(true)
                    .padding(.bottom, 6)
            }
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .foregroundStyle(FormsDisabled.style(.secondary, isEnabled: isEnabled))
                        .accessibilityHidden(true)
                }
                field
                    // iOS drops a field's name for its prompt, and an empty
                    // prompt leaves it none.
                    .accessibilityLabel(title)
                    .textFieldStyle(.plain)
                    // iOS aligns a text by its own language: an address in Latin letters
                    // would sit across the field from its label, right to left.
                    .multilineTextAlignment(strategy: .layoutBased)
                    .font(type.body)
                    .foregroundStyle(FormsDisabled.style(.primary, isEnabled: isEnabled))
                    .formsErrorHint(isError, locale: locale)
                trailing
                    // In a list an automatic button would take taps anywhere
                    // on the row; a borderless one acts alone.
                    .buttonStyle(.borderless)
                if isError {
                    FormsErrorMark()
                }
            }
            if let supportingText {
                supportingText
                    .font(type.supporting)
                    .foregroundStyle(accent)
                    .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // Showing or hiding the text swaps the field: keep the keyboard up.
        .onChange(of: isSecure) { if focus != nil { focus = isSecure } }
    }

    @ViewBuilder private var field: some View {
        if isSecure {
            SecureField(text: $text, prompt: fieldPrompt) { title }
                .focused($focus, equals: true)
        } else {
            TextField(text: $text, prompt: fieldPrompt, axis: axis) { title }
                .focused($focus, equals: false)
        }
    }

    /// The field's prompt. With none, iOS shows the field's name in it; the
    /// label above already does, unless it is hidden.
    private var fieldPrompt: Text? {
        prompt ?? (labelsVisibility == .hidden ? nil : Text(verbatim: ""))
    }
}

extension M3EInputField where Trailing == EmptyView {
    /// A field labelled with a localized key.
    ///
    /// - Parameters:
    ///   - titleKey: the label above the field, and the field's name.
    ///   - text: the field's text, set on each edit.
    ///   - prompt: the hint shown while the field is empty, or nil for none
    ///     (with the label hidden, nil shows the field's name, as iOS does).
    ///   - supportingText: a line under the field, or nil for none.
    ///   - isError: whether the text is in error: the label and the
    ///     supporting line turn red, a red mark ends the field, and
    ///     VoiceOver hears "Invalid input" after the field's text.
    ///   - axis: `.horizontal` to keep the text on one line, scrolling;
    ///     `.vertical` to wrap it onto more lines as it grows.
    ///   - isSecure: whether the field hides its text, for a password. It
    ///     is then on one line, whatever `axis` says.
    ///   - systemImage: an SF Symbol before the field, or nil for none.
    public init(
        _ titleKey: LocalizedStringKey,
        text: Binding<String>,
        prompt: Text? = nil,
        supportingText: Text? = nil,
        isError: Bool = false,
        axis: Axis = .horizontal,
        isSecure: Bool = false,
        systemImage: String? = nil
    ) {
        self.init(
            titleKey, text: text, prompt: prompt, supportingText: supportingText,
            isError: isError, axis: axis, isSecure: isSecure, systemImage: systemImage, trailing: { EmptyView() }
        )
    }

    /// A field labelled with a string, shown as it is.
    ///
    /// - Parameters:
    ///   - title: the label above the field, and the field's name.
    ///   - text: the field's text, set on each edit.
    ///   - prompt: the hint shown while the field is empty, or nil for none
    ///     (with the label hidden, nil shows the field's name, as iOS does).
    ///   - supportingText: a line under the field, or nil for none.
    ///   - isError: whether the text is in error: the label and the
    ///     supporting line turn red, a red mark ends the field, and
    ///     VoiceOver hears "Invalid input" after the field's text.
    ///   - axis: `.horizontal` to keep the text on one line, scrolling;
    ///     `.vertical` to wrap it onto more lines as it grows.
    ///   - isSecure: whether the field hides its text, for a password. It
    ///     is then on one line, whatever `axis` says.
    ///   - systemImage: an SF Symbol before the field, or nil for none.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        text: Binding<String>,
        prompt: Text? = nil,
        supportingText: Text? = nil,
        isError: Bool = false,
        axis: Axis = .horizontal,
        isSecure: Bool = false,
        systemImage: String? = nil
    ) {
        self.init(
            title, text: text, prompt: prompt, supportingText: supportingText,
            isError: isError, axis: axis, isSecure: isSecure, systemImage: systemImage, trailing: { EmptyView() }
        )
    }
}

extension View {
    /// Tells VoiceOver whether the field this modifies is in error: when it
    /// is, its hint is the kit's "Invalid input" (输入无效, 輸入內容無效) in
    /// `locale`'s language, which VoiceOver reads after the field's name, its
    /// text and its kind, where TalkBack says Compose's own words
    /// (`default_error_message`) for a field in error. The supporting line,
    /// a view of its own, is still read after it. The hint is set either
    /// way, empty when not in error, so the field stays the same view as it
    /// turns to error and back, and keeps its focus while the reader types.
    func formsErrorHint(_ isError: Bool, locale: Locale) -> some View {
        accessibilityHint(isError ? Text(M3EString.invalidInput.forLocale(locale)) : Text(verbatim: ""))
    }
}

/// The red mark that ends a field in error; the label and supporting line
/// say why, so VoiceOver skips it.
struct FormsErrorMark: View {
    @Environment(\.m3eColors) private var colors
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Image(systemName: "exclamationmark.circle.fill")
            .foregroundStyle(FormsDisabled.style(colors.negativeAccent, isEnabled: isEnabled))
            .accessibilityHidden(true)
    }
}

#Preview("Input fields") {
    @Previewable @State var name = ""
    @Previewable @State var note = "Weekly shop"
    @Previewable @State var email = "ann@"
    ScrollView {
        M3EFormCard("Details") {
            M3EInputField("Name", text: $name, prompt: Text("Required"), systemImage: "person")
            M3EInputField("Note", text: $note, supportingText: Text("Shown on the receipt"), axis: .vertical) {
                Button("Clear", systemImage: "xmark.circle.fill") { note = "" }
                    .labelStyle(.iconOnly)
                    .foregroundStyle(.tertiary)
            }
            M3EInputField("Email", text: $email, supportingText: Text("Enter a full address"), isError: true)
        }
        .padding()
    }
    .background(M3EExtendedColors(brand: M3ETheme.brandColor).scaffoldBg)
    .m3eTheme()
}

#Preview("Input fields in a form, dark") {
    @Previewable @State var name = "Ann"
    Form {
        Section {
            M3EInputField("Name", text: $name)
            M3EInputField("Hidden label", text: $name, prompt: Text("Name")).labelsHidden()
        }
    }
    .m3eTheme(themeMode: .dark)
}
