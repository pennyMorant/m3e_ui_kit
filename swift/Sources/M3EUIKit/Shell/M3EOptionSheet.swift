import SwiftUI

extension View {
    /// Presents the kit's bottom sheet with a list to choose one of `items`
    /// from, while `isPresented` is true: the other kits' option sheet, on
    /// iOS rows on one card with a checkmark in the tint after the selected
    /// one, as iOS's own pickers show a choice.
    ///
    /// Tapping a row plays a selection haptic, sets `selection` and closes
    /// the sheet, also when the row is the selected one. The sheet is
    /// `m3eBottomSheet`: it opens to its rows' height and scrolls when they
    /// are taller than the screen. VoiceOver says which row is selected.
    ///
    /// - Parameters:
    ///   - titleKey: the sheet's title, looked up in the app's strings.
    ///   - isPresented: whether the sheet is shown; set to false when a row
    ///     is tapped or the reader closes it.
    ///   - items: the options, top to bottom.
    ///   - selection: the selected option.
    ///   - subtitle: a line under the title, or nil for none.
    ///   - itemSubtitle: the line under an option's label, or nil for none.
    ///   - systemImage: the SF Symbol of an option's leading
    ///     ``M3EIconBadge``, or nil for none.
    ///   - label: an option's label.
    public func m3eOptionSheet<Item: Hashable>(
        _ titleKey: LocalizedStringKey,
        isPresented: Binding<Bool>,
        items: [Item],
        selection: Binding<Item>,
        subtitle: Text? = nil,
        itemSubtitle: @escaping (Item) -> Text? = { _ in nil },
        systemImage: @escaping (Item) -> String? = { _ in nil },
        label: @escaping (Item) -> Text
    ) -> some View {
        m3eBottomSheet(titleKey, isPresented: isPresented, subtitle: subtitle) {
            ShellOptionList(
                isPresented: isPresented, items: items, selection: selection,
                subtitle: itemSubtitle, systemImage: systemImage, label: label
            )
        }
    }

    /// Presents the kit's option sheet while `isPresented` is true, its title
    /// a string shown as it is, as
    /// `m3eOptionSheet(_:isPresented:items:selection:subtitle:itemSubtitle:systemImage:label:)`
    /// draws it.
    ///
    /// - Parameters:
    ///   - title: the sheet's title, not localized.
    ///   - isPresented: whether the sheet is shown; set to false when a row
    ///     is tapped or the reader closes it.
    ///   - items: the options, top to bottom.
    ///   - selection: the selected option.
    ///   - subtitle: a line under the title, or nil for none.
    ///   - itemSubtitle: the line under an option's label, or nil for none.
    ///   - systemImage: the SF Symbol of an option's leading
    ///     ``M3EIconBadge``, or nil for none.
    ///   - label: an option's label.
    @_disfavoredOverload
    public func m3eOptionSheet<S: StringProtocol, Item: Hashable>(
        _ title: S,
        isPresented: Binding<Bool>,
        items: [Item],
        selection: Binding<Item>,
        subtitle: Text? = nil,
        itemSubtitle: @escaping (Item) -> Text? = { _ in nil },
        systemImage: @escaping (Item) -> String? = { _ in nil },
        label: @escaping (Item) -> Text
    ) -> some View {
        m3eBottomSheet(title, isPresented: isPresented, subtitle: subtitle) {
            ShellOptionList(
                isPresented: isPresented, items: items, selection: selection,
                subtitle: itemSubtitle, systemImage: systemImage, label: label
            )
        }
    }
}

/// The option sheet's rows.
struct ShellOptionList<Item: Hashable>: View {
    @Binding var isPresented: Bool
    let items: [Item]
    @Binding var selection: Item
    let subtitle: (Item) -> Text?
    let systemImage: (Item) -> String?
    let label: (Item) -> Text

    @ScaledMetric(relativeTo: .body) private var badgeSize: CGFloat = 38
    @Environment(\.shellSheetScroller) private var scroller

    var body: some View {
        M3ESegmentedCardList {
            ForEach(items, id: \.self) { item in
                row(item)
                    .id(item)
            }
        }
        // A long list opens at the chosen one, as the other kits' do.
        .onAppear { scroller?.scrollTo(selection, anchor: .center) }
    }

    /// Chooses `item`: a selection haptic, then the selection and the sheet.
    func choose(_ item: Item, haptics: M3EHaptics = .shared) {
        FormsFeedback.rowTapped(haptics: haptics) {
            selection = item
            isPresented = false
        }
    }

    private func row(_ item: Item) -> some View {
        let isSelected = item == selection
        let symbol = systemImage(item)
        return Button {
            choose(item)
        } label: {
            HStack(spacing: 0) {
                FormsRowLabel(title: label(item), subtitle: subtitle(item), systemImage: symbol, iconTint: nil)
                Spacer(minLength: 0)
                Image(systemName: "checkmark")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.tint)
                    .padding(.leading, 8)
                    // Keeps its room, so no label wraps anew as it is chosen.
                    .opacity(isSelected ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .modifier(FormsRowInsets(isActive: true, verticalInset: FormsRowMetrics.settingVerticalInset))
            .contentShape(Rectangle())
        }
        .buttonStyle(FormsRowButtonStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .containerValue(\.formsRowInsetsItself, true)
        .containerValue(\.formsSeparatorLeading, FormsRowMetrics.separatorLeading(badgeSize: symbol == nil ? nil : badgeSize))
    }
}

#Preview("Option sheet") {
    @Previewable @State var isPresented = true
    @Previewable @State var sort = "Date"
    Button("Sort") { isPresented = true }
        .m3eOptionSheet("Sort by", isPresented: $isPresented, items: ["Date", "Amount", "Category"], selection: $sort) {
            Text(verbatim: $0)
        }
        .m3eTheme()
}
