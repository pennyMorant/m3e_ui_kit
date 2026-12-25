import SwiftUI

/// A settings row that shows the current choice in a capsule and, when
/// tapped, opens a ``M3ESelectablePillGroup`` of the choices beneath it,
/// instead of leaving the page for a sheet.
///
/// On iOS it is a grouped row, as in Settings: an ``M3EIconBadge`` of
/// `systemImage`, the title in the ``M3ETypography/listTitle`` role over an
/// optional subtitle in the ``M3ETypography/supporting`` role (one line,
/// ending in an ellipsis), and at the trailing end `selectedBadgeLabel` in
/// the ``M3ETypography/label`` role on a capsule tinted as a selected
/// ``M3ESelectablePillChip`` is, then a disclosure chevron that turns down
/// as the tile opens, as iOS's `DisclosureGroup` turns its own. The other
/// kits' chevron points down and turns over. The row is padded 16 points at its sides
/// and 10 above and below, 12 between its parts; at accessibility text
/// sizes the capsule moves under the title. The row has no background of
/// its own: it sits in a card or a grouped section, and highlights while
/// pressed. As it opens it grows to make room for the choices, which fade
/// in sliding down a little, over 240 ms on an iOS curve; under Reduce
/// Motion they appear and go at once.
///
/// A tap on the row opens or closes the tile, after a selection tick.
/// Picking a choice plays the group's selection tick, sets `selection` and
/// closes the tile; tapping the current choice only closes it.
///
/// To VoiceOver the row is one disclosure element, read as iOS's
/// `DisclosureGroup` is, that opens and closes the tile: its title,
/// subtitle and current choice, and whether it is expanded.
///
/// ```swift
/// M3EExpandablePillTile("Currency", systemImage: "dollarsign.circle.fill",
///                       items: Currency.allCases, selection: $currency,
///                       selectedBadgeLabel: Text(currency.code)) { Text($0.name) }
/// ```
public struct M3EExpandablePillTile<Item: Equatable>: View {
    private let title: Text
    private let subtitle: String?
    private let systemImage: String
    private let items: [Item]
    @Binding private var selection: Item
    private let selectedBadgeLabel: Text
    private let isExpandedBinding: Binding<Bool>?
    private let enableHaptics: Bool
    private let label: (Item) -> Text

    @State private var ownIsExpanded = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.m3eTypography) private var type

    /// A tile with a localized title.
    ///
    /// - Parameters:
    ///   - titleKey: the row's title.
    ///   - subtitle: a line under the title, or nil (or blank) for none;
    ///     shown as it is. Pass `String(localized:)` for a translation.
    ///   - systemImage: the SF Symbol of the row's ``M3EIconBadge``;
    ///     decorative.
    ///   - items: the choices, a chip each, in order from the leading side.
    ///   - selection: the current choice, compared with `items` by
    ///     equality. Picking another choice sets it.
    ///   - selectedBadgeLabel: the text of the capsule at the row's end,
    ///     which shows the current choice; give the new one with the new
    ///     `selection`.
    ///   - isExpanded: whether the choices show; nil (the default) lets the
    ///     tile keep this itself, closed at first.
    ///   - enableHaptics: whether the tile plays its selection ticks, when
    ///     the row is tapped and when a choice is picked.
    ///     ``M3EHaptics/isEnabled`` turns off every haptic of the kit; this,
    ///     this tile's only.
    ///   - label: the title of a choice's chip.
    public init(
        _ titleKey: LocalizedStringKey,
        subtitle: String? = nil,
        systemImage: String,
        items: [Item],
        selection: Binding<Item>,
        selectedBadgeLabel: Text,
        isExpanded: Binding<Bool>? = nil,
        enableHaptics: Bool = true,
        label: @escaping (Item) -> Text
    ) {
        self.init(
            title: Text(titleKey), subtitle: subtitle, systemImage: systemImage, items: items,
            selection: selection, selectedBadgeLabel: selectedBadgeLabel, isExpanded: isExpanded,
            enableHaptics: enableHaptics, label: label
        )
    }

    /// A tile with a title shown as it is, not localized.
    ///
    /// - Parameters:
    ///   - title: the row's title.
    ///   - subtitle: a line under the title, or nil (or blank) for none;
    ///     shown as it is.
    ///   - systemImage: the SF Symbol of the row's ``M3EIconBadge``;
    ///     decorative.
    ///   - items: the choices, a chip each, in order from the leading side.
    ///   - selection: the current choice, compared with `items` by
    ///     equality. Picking another choice sets it.
    ///   - selectedBadgeLabel: the text of the capsule at the row's end,
    ///     which shows the current choice; give the new one with the new
    ///     `selection`.
    ///   - isExpanded: whether the choices show; nil (the default) lets the
    ///     tile keep this itself, closed at first.
    ///   - enableHaptics: whether the tile plays its selection ticks, when
    ///     the row is tapped and when a choice is picked.
    ///     ``M3EHaptics/isEnabled`` turns off every haptic of the kit; this,
    ///     this tile's only.
    ///   - label: the title of a choice's chip.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        subtitle: String? = nil,
        systemImage: String,
        items: [Item],
        selection: Binding<Item>,
        selectedBadgeLabel: Text,
        isExpanded: Binding<Bool>? = nil,
        enableHaptics: Bool = true,
        label: @escaping (Item) -> Text
    ) {
        self.init(
            title: Text(title), subtitle: subtitle, systemImage: systemImage, items: items,
            selection: selection, selectedBadgeLabel: selectedBadgeLabel, isExpanded: isExpanded,
            enableHaptics: enableHaptics, label: label
        )
    }

    init(
        title: Text,
        subtitle: String?,
        systemImage: String,
        items: [Item],
        selection: Binding<Item>,
        selectedBadgeLabel: Text,
        isExpanded: Binding<Bool>?,
        enableHaptics: Bool,
        label: @escaping (Item) -> Text
    ) {
        self.title = title
        self.subtitle = Self.visibleSubtitle(subtitle)
        self.systemImage = systemImage
        self.items = items
        self._selection = selection
        self.selectedBadgeLabel = selectedBadgeLabel
        self.isExpandedBinding = isExpanded
        self.enableHaptics = enableHaptics
        self.label = label
    }

    /// The subtitle the row shows: none for nil or blank.
    nonisolated static func visibleSubtitle(_ subtitle: String?) -> String? {
        guard let subtitle, !subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        return subtitle
    }

    /// How far the chevron has turned: down when open, towards the leading
    /// side's reading direction, as `DisclosureGroup`'s does.
    nonisolated static func chevronDegrees(isExpanded: Bool, layoutDirection: LayoutDirection) -> Double {
        guard isExpanded else { return 0 }
        return layoutDirection == .rightToLeft ? -90 : 90
    }

    private var isExpanded: Binding<Bool> {
        isExpandedBinding ?? $ownIsExpanded
    }

    public var body: some View {
        VStack(spacing: 0) {
            Button(action: toggle) { header }
                .buttonStyle(ControlsRowButtonStyle())
                // VoiceOver hears the row as iOS's disclosure control: its
                // title, subtitle and choice, and whether it is expanded;
                // activating it opens or closes the tile.
                .accessibilityRepresentation {
                    DisclosureGroup(isExpanded: Binding(get: { isExpanded.wrappedValue }, set: { _ in toggle() })) {
                        EmptyView()
                    } label: {
                        VStack {
                            title
                            if let subtitle { Text(subtitle) }
                            selectedBadgeLabel
                        }
                    }
                }
            if isExpanded.wrappedValue {
                M3ESelectablePillGroup(
                    items,
                    selection: ControlsInteraction.tileChoice(selection: $selection, isExpanded: isExpanded),
                    enableHaptics: enableHaptics,
                    // Tapping the current choice closes the tile too.
                    onReselect: { _ in isExpanded.wrappedValue = false },
                    label: label
                )
                .padding(EdgeInsets(top: 4, leading: 16, bottom: 16, trailing: 16))
                // They fade in, sliding down a little, as the tile grows to make
                // room for them: from the top down, as the other kits reveal
                // them, without passing under the row.
                .transition(.opacity.combined(with: .offset(y: -8)))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipped()
        .animation(ControlsMotion.animation(ControlsMotion.tile, reduceMotion: reduceMotion), value: isExpanded.wrappedValue)
    }

    private var header: some View {
        let stacked = dynamicTypeSize.isAccessibilitySize
        let layout = stacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 12))
        return HStack(alignment: stacked ? .top : .center, spacing: 12) {
            M3EIconBadge(systemImage: systemImage)
            layout {
                VStack(alignment: .leading, spacing: 2) {
                    title
                        .font(type.listTitle)
                        .foregroundStyle(.primary)
                    if let subtitle {
                        Text(subtitle)
                            .font(type.supporting)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                HStack(spacing: 6) {
                    selectedBadgeLabel
                        .font(type.label)
                        .foregroundStyle(ControlsTinted.label(colorScheme))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(ControlsTinted.fill(colorScheme), in: Capsule())
                    Image(systemName: "chevron.forward")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tertiary)
                        .rotationEffect(.degrees(Self.chevronDegrees(
                            isExpanded: isExpanded.wrappedValue, layoutDirection: layoutDirection
                        )))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func toggle() {
        ControlsInteraction.tileToggle(
            isExpanded: &isExpanded.wrappedValue, enableHaptics: enableHaptics, haptics: .shared
        )
    }
}

#Preview("Expandable pill tile") {
    @Previewable @State var currency = "USD"
    @Previewable @State var start = "Monday"
    VStack(spacing: 0) {
        M3EExpandablePillTile(
            "Currency",
            subtitle: "For new transactions",
            systemImage: "dollarsign.circle.fill",
            items: ["USD", "EUR", "GBP", "JPY", "CNY"],
            selection: $currency,
            selectedBadgeLabel: Text(currency)
        ) { Text($0) }
        Divider().padding(.leading, 66)
        M3EExpandablePillTile(
            "Week starts on",
            systemImage: "calendar",
            items: ["Saturday", "Sunday", "Monday"],
            selection: $start,
            selectedBadgeLabel: Text(start.prefix(3)),
            isExpanded: .constant(true)
        ) { Text($0) }
    }
    .background(M3EExtendedColors(brand: M3ETheme.brandColor).cardColor, in: M3ERadius.cardShape)
    .padding()
    .m3eTheme()
}

#Preview("Expandable pill tile, dark") {
    @Previewable @State var currency = "EUR"
    M3EExpandablePillTile(
        "Currency",
        systemImage: "dollarsign.circle.fill",
        items: ["USD", "EUR", "GBP"],
        selection: $currency,
        selectedBadgeLabel: Text(currency),
        isExpanded: .constant(true)
    ) { Text($0) }
    .background(M3EExtendedColors(brand: M3ETheme.brandColor).cardColor, in: M3ERadius.cardShape)
    .padding()
    .m3eTheme(themeMode: .dark)
}
