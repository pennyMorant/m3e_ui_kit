import SwiftUI

/// Rows stacked on one rounded card: iOS's inset grouped rows, the
/// counterpart of the other kits' `M3ESegmentedCardList`.
///
/// Its content's views are its rows, top to bottom — write them out, or
/// use `ForEach` — on one card in iOS's secondary grouped background with
/// 28-point continuous corners, as the other kits' list. Where the other
/// kits part the rows with 3-point gaps on a tinted fill, iOS parts them
/// with hairline separators that start where the upper row's text does,
/// past its icon, as an inset grouped list does. The kit's rows
/// (``M3ESettingRow``, ``M3EToggleRow``) inset and highlight themselves;
/// any other view is inset 16 points at the sides and 11 at the top and
/// bottom, and is at least 44 points tall. With no rows it draws nothing.
///
/// As ``M3EFormCard`` (which adds a header and a footer), it is a card of
/// its own on a page, and in a `List` or `Form` a section of its own whose
/// one row is the card; its rows' buttons are borderless unless they set a
/// style of their own, so in a list each acts alone. Set its fill with
/// SwiftUI's `backgroundStyle(_:)`; the other kits' `segmentColor`.
///
/// A sheet or popover attached with SwiftUI's `sheet` or `popover` to one
/// of its rows inherits the row's environment, which tells the kit's rows
/// they are in the card: the kit's rows in the sheet would draw themselves
/// as the card's rows, and its buttons would be borderless. Attach such a
/// sheet to the card or to the page instead, or show it with the kit's
/// `m3eBottomSheet`, which starts afresh.
public struct M3ESegmentedCardList<Content: View>: View {
    private let cornerRadius: CGFloat
    private let content: Content

    /// Rows on one card.
    ///
    /// - Parameters:
    ///   - cornerRadius: the radius of the card's corners; 28 by default,
    ///     as the other kits'.
    ///   - content: the rows, top to bottom.
    public init(cornerRadius: CGFloat = M3ERadius.dialog, @ViewBuilder content: () -> Content) {
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    public var body: some View {
        Section {
            FormsGroupedCard(cornerRadius: cornerRadius) { content }
                .formsListRowAsCard()
        }
    }
}

#Preview("Segmented card list") {
    @Previewable @State var alerts = true
    ScrollView {
        VStack(spacing: 24) {
            M3ESegmentedCardList {
                M3ESettingRow("Accounts", value: Text(verbatim: "3"), systemImage: "creditcard.fill") {}
                M3ESettingRow("Budgets", systemImage: "chart.pie.fill", iconTint: .orange) {}
                M3EToggleRow("Alerts", systemImage: "bell.fill", iconTint: .red, isOn: $alerts)
            }
            M3ESegmentedCardList {
                ForEach(["Food", "Transport", "Rent"], id: \.self) { name in
                    Text(verbatim: name)
                }
            }
            .backgroundStyle(M3EExtendedColors(brand: M3ETheme.brandColor).tintedCardColor)
        }
        .padding()
    }
    .background(M3EExtendedColors(brand: M3ETheme.brandColor).scaffoldBg)
    .m3eTheme()
}

#Preview("Segmented card list, dark") {
    ScrollView {
        M3ESegmentedCardList {
            M3ESettingRow("Export", subtitle: Text("CSV or PDF"), systemImage: "square.and.arrow.up") {}
            M3ESettingRow("Delete all records", systemImage: "trash.fill", iconTint: .red, showsChevron: false) {}
        }
        .padding()
    }
    .background(M3EExtendedColors(brand: M3ETheme.brandColor).scaffoldBg)
    .m3eTheme(themeMode: .dark)
}
