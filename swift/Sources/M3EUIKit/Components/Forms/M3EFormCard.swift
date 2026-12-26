import SwiftUI

/// A group of form rows: iOS's inset grouped section, the counterpart of
/// the other kits' `M3EFormCard`.
///
/// Its content's views are its rows, top to bottom, on one card in iOS's
/// secondary grouped background with the kit's 24-point continuous
/// corners. Between two rows runs a hairline separator that starts where
/// the upper row's text does, past its icon, as in an inset grouped list.
/// The kit's rows (``M3ESettingRow``, ``M3EToggleRow``) inset and
/// highlight themselves; any other view is inset 16 points at the sides and
/// 11 at the top and bottom, and is at least 44 points tall, as a list's
/// row. Over the card is a header, when there is a title or the trailing
/// view draws something (a trailing `if` that is false adds none): the
/// title in the kit's `cardTitle` role, a header for VoiceOver, with the
/// trailing view (an action, say) at its end, 12 points above the card.
/// Under the card is the footer, in the footnote style in the secondary
/// colour, as a section's footer.
///
/// It is drawn the same on a page and in a list. On a page — a `VStack` in
/// a `ScrollView`, on ``M3EExtendedColors/scaffoldBg`` — it is a card of
/// its own. In a `List` or `Form` it is a section of its own whose one row
/// is the card, edge to edge on a clear background, so the list's own
/// background and separators do not show; put it in the list directly, not
/// in a `Section`. For a list's own section, with its corner radius, swipe
/// actions and selection, put the kit's rows in SwiftUI's `Section`
/// instead: they are made for it. Buttons in the card, its rows' and its
/// header's, are borderless unless they set a style of their own, so in a
/// list each acts alone, where a button in the automatic style would take
/// taps anywhere on the card.
///
/// A sheet or popover attached with SwiftUI's `sheet` or `popover` to one
/// of the card's rows inherits the row's environment, which tells the kit's
/// rows they are in the card: the kit's rows in the sheet would draw
/// themselves as the card's rows, and its buttons would be borderless.
/// Attach such a sheet to the card or to the page instead, or show it with
/// the kit's `m3eBottomSheet`, which starts afresh.
///
/// Set its fill with SwiftUI's `backgroundStyle(_:)`; the other kits'
/// `containerColor`. Where the other kits draw the title inside the card
/// and the content in a padded column, iOS draws the header over the card,
/// the content as rows, and adds a footer.
public struct M3EFormCard<Content: View, Trailing: View>: View {
    private let title: Text?
    private let footer: Text?
    private let content: Content
    private let trailing: Trailing

    @Environment(\.m3eTypography) private var type
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// A card titled with a localized key, with a view at the header's end.
    ///
    /// - Parameters:
    ///   - titleKey: the header's title.
    ///   - footer: a note under the card, or nil for none.
    ///   - content: the card's rows, top to bottom.
    ///   - trailing: a view at the header's end, after the title, such as
    ///     an action; its buttons are borderless.
    public init(
        _ titleKey: LocalizedStringKey,
        footer: Text? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(title: Text(titleKey), footer: footer, content: content(), trailing: trailing())
    }

    /// A card titled with a string, shown as it is, with a view at the
    /// header's end.
    ///
    /// - Parameters:
    ///   - title: the header's title.
    ///   - footer: a note under the card, or nil for none.
    ///   - content: the card's rows, top to bottom.
    ///   - trailing: a view at the header's end, after the title, such as
    ///     an action; its buttons are borderless.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        footer: Text? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(title: Text(title), footer: footer, content: content(), trailing: trailing())
    }

    /// A card with no title, whose header has only a view at its end.
    ///
    /// - Parameters:
    ///   - footer: a note under the card, or nil for none.
    ///   - content: the card's rows, top to bottom.
    ///   - trailing: a view at the header's end, such as an action; its
    ///     buttons are borderless. When it draws nothing, there is no
    ///     header.
    public init(
        footer: Text? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(title: nil, footer: footer, content: content(), trailing: trailing())
    }

    private init(title: Text?, footer: Text?, content: Content, trailing: Trailing) {
        self.title = title
        self.footer = footer
        self.content = content
        self.trailing = trailing
    }

    public var body: some View {
        Section {
            VStack(alignment: .leading, spacing: 0) {
                // The trailing view's buttons are borderless, as the rows'
                // are (FormsGroupedCard): in a list an automatic button
                // would take taps on the whole card.
                Group(subviews: trailing.buttonStyle(.borderless)) { trailingViews in
                    // A header only when it has something to show: a
                    // trailing `if` that is false adds none.
                    if title != nil || !trailingViews.isEmpty {
                        header(trailing: trailingViews)
                            .padding(.horizontal, FormsRowMetrics.horizontalInset)
                            .padding(.bottom, 12)
                    }
                }
                FormsGroupedCard(cornerRadius: M3ERadius.card) { content }
                if let footer {
                    footer
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, FormsRowMetrics.horizontalInset)
                        .padding(.top, 8)
                }
            }
            .formsListRowAsCard()
        }
    }

    private func header(trailing: SubviewsCollection) -> some View {
        // At the accessibility sizes the trailing view goes under the title,
        // which keeps the width to wrap in.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 8))
        return layout {
            if let title {
                title
                    .font(type.cardTitle)
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
            }
            trailing
        }
        // With no title, the trailing view still ends the header.
        .frame(maxWidth: .infinity, alignment: title == nil ? .trailing : .leading)
    }
}

extension M3EFormCard where Trailing == EmptyView {
    /// A card titled with a localized key.
    ///
    /// - Parameters:
    ///   - titleKey: the header's title.
    ///   - footer: a note under the card, or nil for none.
    ///   - content: the card's rows, top to bottom.
    public init(_ titleKey: LocalizedStringKey, footer: Text? = nil, @ViewBuilder content: () -> Content) {
        self.init(titleKey, footer: footer, content: content, trailing: { EmptyView() })
    }

    /// A card titled with a string, shown as it is.
    ///
    /// - Parameters:
    ///   - title: the header's title.
    ///   - footer: a note under the card, or nil for none.
    ///   - content: the card's rows, top to bottom.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, footer: Text? = nil, @ViewBuilder content: () -> Content) {
        self.init(title, footer: footer, content: content, trailing: { EmptyView() })
    }

    /// A card with no header.
    ///
    /// - Parameters:
    ///   - footer: a note under the card, or nil for none.
    ///   - content: the card's rows, top to bottom.
    public init(footer: Text? = nil, @ViewBuilder content: () -> Content) {
        self.init(footer: footer, content: content, trailing: { EmptyView() })
    }
}

#Preview("Form cards on a page") {
    @Previewable @State var name = "Groceries"
    @Previewable @State var recurring = true
    ScrollView {
        VStack(spacing: 24) {
            M3EFormCard("Details", footer: Text("The name shows on the receipt.")) {
                M3EInputField("Name", text: $name, prompt: Text("Required"))
                M3EToggleRow("Repeats monthly", systemImage: "repeat", isOn: $recurring)
                M3ESettingRow("Category", value: Text(verbatim: "Food"), systemImage: "cart.fill", iconTint: .orange) {}
            } trailing: {
                Button("Edit") {}
            }
            M3EFormCard {
                Text(verbatim: "A plain row")
                Button("Delete", role: .destructive) {}
            }
        }
        .padding()
    }
    .background(M3EExtendedColors(brand: M3ETheme.brandColor).scaffoldBg)
    .m3eTheme()
}

#Preview("Form cards in a list, dark") {
    @Previewable @State var recurring = true
    List {
        M3EFormCard("Details", footer: Text("Each card is a section of its own.")) {
            M3EToggleRow("Repeats monthly", systemImage: "repeat", isOn: $recurring)
            M3ESettingRow("Category", value: Text(verbatim: "Food"), systemImage: "cart.fill", iconTint: .orange) {}
        }
        M3EFormCard("More") {
            M3ESettingRow("About") {}
        }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .m3eTheme(themeMode: .dark)
}
