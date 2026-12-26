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
/// is read after it.
///
/// It is a row's content: put it in a `List` or `Form` section, or an
/// ``M3EFormCard``, which inset it as a row. Buttons in the trailing view
/// are borderless unless they set a style of their own, so in a list each
/// acts alone, where a button in the automatic style would take taps
/// anywhere on the row. Hide the label above it with SwiftUI's
/// `labelsHidden()`; it still names the field. Set the keyboard with
/// SwiftUI's own modifiers (`keyboardType(_:)`, `textContentType(_:)`,
/// `submitLabel(_:)`), the other kits' `keyboardOptions`.
///
/// Where the other kits draw the field on an inset surface with an outline
/// that thickens on focus and turns red in error, iOS draws a grouped
/// row's field: no surface or outline, a red mark in error.
public struct M3EInputField<Trailing: View>: View {
    private let title: Text
    @Binding private var text: String
    private let prompt: Text?
    private let supportingText: Text?
    private let isError: Bool
    private let axis: Axis
    private let systemImage: String?
    private let trailing: Trailing

    @Environment(\.m3eTypography) private var type
    @Environment(\.m3eColors) private var colors
    @Environment(\.labelsVisibility) private var labelsVisibility

    /// A field labelled with a localized key, with a view at its end.
    ///
    /// - Parameters:
    ///   - titleKey: the label above the field, and the field's name.
    ///   - text: the field's text, set on each edit.
    ///   - prompt: the hint shown while the field is empty, or nil for none
    ///     (with the label hidden, nil shows the field's name, as iOS does).
    ///   - supportingText: a line under the field, or nil for none.
    ///   - isError: whether the text is in error: the label and the
    ///     supporting line turn red, and a red mark ends the field.
    ///   - axis: `.horizontal` to keep the text on one line, scrolling;
    ///     `.vertical` to wrap it onto more lines as it grows.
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
        systemImage: String? = nil,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(
            title: Text(titleKey), text: text, prompt: prompt, supportingText: supportingText,
            isError: isError, axis: axis, systemImage: systemImage, trailing: trailing()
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
    ///     supporting line turn red, and a red mark ends the field.
    ///   - axis: `.horizontal` to keep the text on one line, scrolling;
    ///     `.vertical` to wrap it onto more lines as it grows.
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
        systemImage: String? = nil,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(
            title: Text(title), text: text, prompt: prompt, supportingText: supportingText,
            isError: isError, axis: axis, systemImage: systemImage, trailing: trailing()
        )
    }

    private init(
        title: Text, text: Binding<String>, prompt: Text?, supportingText: Text?,
        isError: Bool, axis: Axis, systemImage: String?, trailing: Trailing
    ) {
        self.title = title
        self._text = text
        self.prompt = prompt
        self.supportingText = supportingText
        self.isError = isError
        self.axis = axis
        self.systemImage = systemImage
        self.trailing = trailing
    }

    public var body: some View {
        let accent = isError ? AnyShapeStyle(colors.negativeAccent) : AnyShapeStyle(.secondary)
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
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                }
                TextField(text: $text, prompt: fieldPrompt, axis: axis) { title }
                    .textFieldStyle(.plain)
                    .font(type.body)
                    .foregroundStyle(.primary)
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
    ///     supporting line turn red, and a red mark ends the field.
    ///   - axis: `.horizontal` to keep the text on one line, scrolling;
    ///     `.vertical` to wrap it onto more lines as it grows.
    ///   - systemImage: an SF Symbol before the field, or nil for none.
    public init(
        _ titleKey: LocalizedStringKey,
        text: Binding<String>,
        prompt: Text? = nil,
        supportingText: Text? = nil,
        isError: Bool = false,
        axis: Axis = .horizontal,
        systemImage: String? = nil
    ) {
        self.init(
            titleKey, text: text, prompt: prompt, supportingText: supportingText,
            isError: isError, axis: axis, systemImage: systemImage, trailing: { EmptyView() }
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
    ///     supporting line turn red, and a red mark ends the field.
    ///   - axis: `.horizontal` to keep the text on one line, scrolling;
    ///     `.vertical` to wrap it onto more lines as it grows.
    ///   - systemImage: an SF Symbol before the field, or nil for none.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        text: Binding<String>,
        prompt: Text? = nil,
        supportingText: Text? = nil,
        isError: Bool = false,
        axis: Axis = .horizontal,
        systemImage: String? = nil
    ) {
        self.init(
            title, text: text, prompt: prompt, supportingText: supportingText,
            isError: isError, axis: axis, systemImage: systemImage, trailing: { EmptyView() }
        )
    }
}

/// The red mark that ends a field in error; the label and supporting line
/// say why, so VoiceOver skips it.
struct FormsErrorMark: View {
    @Environment(\.m3eColors) private var colors

    var body: some View {
        Image(systemName: "exclamationmark.circle.fill")
            .foregroundStyle(colors.negativeAccent)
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
