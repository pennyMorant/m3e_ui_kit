import SwiftUI

/// A settings row with a switch: iOS's switch row, the counterpart of the
/// other kits' `M3EToggleRow`.
///
/// From the leading edge: an optional ``M3EIconBadge``, the title over an
/// optional subtitle, and iOS's switch in the tint. Turning the switch
/// plays a selection haptic. VoiceOver reads the row as one switch: the
/// title, the subtitle, and whether it is on.
///
/// It belongs in a grouped container, as ``M3ESettingRow`` does: in a
/// `List` or `Form` section the list insets and separates it; in an
/// ``M3EFormCard`` or ``M3ESegmentedCardList`` it insets itself (16 points
/// at the sides, 12 at the top and bottom, at least 44 tall).
///
/// Where the other kits' row toggles on a tap anywhere on it, with a check
/// mark on the switch's thumb, iOS's switch rows toggle on the switch, as
/// in Settings, and the switch has no mark; with VoiceOver, the whole row
/// is the switch.
///
/// Disable it with SwiftUI's `disabled(_:)`, the other kits' `enabled`: the
/// switch then cannot be turned and is drawn dimmed, VoiceOver hears it as
/// dimmed, and the row's texts and badge are drawn as a disabled
/// ``M3ESettingRow``'s.
public struct M3EToggleRow: View {
    private let title: Text
    private let subtitle: Text?
    private let systemImage: String?
    private let iconTint: Color?
    private let isOn: Binding<Bool>

    @Environment(\.formsInGroupedCard) private var inGroupedCard
    @ScaledMetric(relativeTo: .body) private var badgeSize: CGFloat = 38

    /// A switch row titled with a localized key.
    ///
    /// - Parameters:
    ///   - titleKey: the row's title.
    ///   - subtitle: a line under the title, or nil for none.
    ///   - systemImage: the SF Symbol of a leading ``M3EIconBadge``, or nil
    ///     for none.
    ///   - iconTint: the badge's colour; the environment's tint by default.
    ///   - isOn: whether the switch is on; the row sets it when the switch is
    ///     turned, after a selection haptic.
    public init(
        _ titleKey: LocalizedStringKey,
        subtitle: Text? = nil,
        systemImage: String? = nil,
        iconTint: Color? = nil,
        isOn: Binding<Bool>
    ) {
        self.init(title: Text(titleKey), subtitle: subtitle, systemImage: systemImage, iconTint: iconTint, isOn: isOn)
    }

    /// A switch row titled with a string, shown as it is.
    ///
    /// - Parameters:
    ///   - title: the row's title.
    ///   - subtitle: a line under the title, or nil for none.
    ///   - systemImage: the SF Symbol of a leading ``M3EIconBadge``, or nil
    ///     for none.
    ///   - iconTint: the badge's colour; the environment's tint by default.
    ///   - isOn: whether the switch is on; the row sets it when the switch is
    ///     turned, after a selection haptic.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        subtitle: Text? = nil,
        systemImage: String? = nil,
        iconTint: Color? = nil,
        isOn: Binding<Bool>
    ) {
        self.init(title: Text(title), subtitle: subtitle, systemImage: systemImage, iconTint: iconTint, isOn: isOn)
    }

    private init(title: Text, subtitle: Text?, systemImage: String?, iconTint: Color?, isOn: Binding<Bool>) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.iconTint = iconTint
        self.isOn = isOn
    }

    public var body: some View {
        let isOn = self.isOn
        let switchState = Binding<Bool>(
            get: { isOn.wrappedValue },
            set: { newValue, transaction in
                FormsFeedback.toggled(from: isOn.wrappedValue, to: newValue, haptics: .shared) {
                    isOn.transaction(transaction).wrappedValue = $0
                }
            }
        )
        Toggle(isOn: switchState) {
            FormsRowLabel(title: title, subtitle: subtitle, systemImage: systemImage, iconTint: iconTint)
        }
        .toggleStyle(.switch)
        .modifier(FormsRowInsets(isActive: inGroupedCard, verticalInset: FormsRowMetrics.toggleVerticalInset))
        .containerValue(\.formsRowInsetsItself, true)
        .containerValue(\.formsSeparatorLeading, FormsRowMetrics.separatorLeading(badgeSize: systemImage == nil ? nil : badgeSize))
    }
}

#Preview("Toggle rows") {
    @Previewable @State var haptics = true
    @Previewable @State var sync = false
    ScrollView {
        M3EFormCard("Feedback", footer: Text("Haptics play on taps and as sliders pass their stops.")) {
            M3EToggleRow("Haptics", systemImage: "hand.tap.fill", isOn: $haptics)
            M3EToggleRow(
                "iCloud sync", subtitle: Text("Keep records on every device"),
                systemImage: "icloud.fill", iconTint: .blue, isOn: $sync
            )
        }
        .padding()
    }
    .background(M3EExtendedColors(brand: M3ETheme.brandColor).scaffoldBg)
    .m3eTheme()
}

#Preview("Toggle rows in a form, dark") {
    @Previewable @State var haptics = true
    Form {
        Section {
            M3EToggleRow("Haptics", subtitle: Text("Play on taps"), systemImage: "hand.tap.fill", isOn: $haptics)
            M3EToggleRow("Plain row", isOn: $haptics)
        }
    }
    .m3eTheme(themeMode: .dark)
}
