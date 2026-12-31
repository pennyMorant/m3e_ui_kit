import SwiftUI

/// A settings row that opens something: iOS's navigating grouped row, the
/// counterpart of the other kits' `M3ESettingRow`.
///
/// From the leading edge: an optional ``M3EIconBadge``, the title over an
/// optional subtitle, the value in the secondary colour, and a chevron in
/// the tertiary colour. The whole row is one button: a tap plays a
/// selection haptic, then calls `action`. VoiceOver reads it as one
/// button: the title, the subtitle, then the value. Without an `action` it
/// only shows something, such as the app's version: it takes no taps and has
/// no chevron.
///
/// It belongs in a grouped container:
/// - in a `List` or `Form` section, it draws only its content; the list
///   insets it, highlights it while pressed and separates it from the next
///   row, its separator starting past the icon, as iOS's rows do;
/// - in an ``M3EFormCard`` or ``M3ESegmentedCardList``, it insets itself
///   (16 points at the sides, 14 at the top and bottom, at least 44 tall),
///   and highlights itself while pressed.
///
/// At the accessibility text sizes the value moves under the title, where
/// it has room, as iOS's rows do. Where the other kits show the value as a
/// small label in the brand colour, iOS shows it in body text in the
/// secondary colour, as Settings does.
///
/// Disable it with SwiftUI's `disabled(_:)`, the other kits' `enabled`: it
/// then takes no taps and plays no haptic, VoiceOver hears it as dimmed,
/// its texts are in the tertiary colour and its badge at half opacity.
public struct M3ESettingRow: View {
    private let title: Text
    private let subtitle: Text?
    private let value: Text?
    private let systemImage: String?
    private let iconTint: Color?
    private let showsChevron: Bool
    private let action: (() -> Void)?

    @Environment(\.formsInGroupedCard) private var inGroupedCard
    @Environment(\.m3eTypography) private var type
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.isEnabled) private var isEnabled
    @ScaledMetric(relativeTo: .body) private var badgeSize: CGFloat = 38

    /// A row titled with a localized key.
    ///
    /// - Parameters:
    ///   - titleKey: the row's title.
    ///   - subtitle: a line under the title, or nil for none.
    ///   - value: the current setting, shown before the chevron, or nil for
    ///     none.
    ///   - systemImage: the SF Symbol of a leading ``M3EIconBadge``, or nil
    ///     for none.
    ///   - iconTint: the badge's colour; the environment's tint by default.
    ///   - showsChevron: whether the row ends in a chevron, as a row that
    ///     opens another page does. It points to the trailing side, mirrored
    ///     in right-to-left languages.
    ///   - action: called when the row is tapped, after a selection haptic, or
    ///     nil for a row that only shows something.
    public init(
        _ titleKey: LocalizedStringKey,
        subtitle: Text? = nil,
        value: Text? = nil,
        systemImage: String? = nil,
        iconTint: Color? = nil,
        showsChevron: Bool = true,
        action: (() -> Void)? = nil
    ) {
        self.init(
            title: Text(titleKey), subtitle: subtitle, value: value, systemImage: systemImage,
            iconTint: iconTint, showsChevron: showsChevron, action: action
        )
    }

    /// A row titled with a string, shown as it is.
    ///
    /// - Parameters:
    ///   - title: the row's title.
    ///   - subtitle: a line under the title, or nil for none.
    ///   - value: the current setting, shown before the chevron, or nil for
    ///     none.
    ///   - systemImage: the SF Symbol of a leading ``M3EIconBadge``, or nil
    ///     for none.
    ///   - iconTint: the badge's colour; the environment's tint by default.
    ///   - showsChevron: whether the row ends in a chevron, as a row that
    ///     opens another page does.
    ///   - action: called when the row is tapped, after a selection haptic, or
    ///     nil for a row that only shows something.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        subtitle: Text? = nil,
        value: Text? = nil,
        systemImage: String? = nil,
        iconTint: Color? = nil,
        showsChevron: Bool = true,
        action: (() -> Void)? = nil
    ) {
        self.init(
            title: Text(title), subtitle: subtitle, value: value, systemImage: systemImage,
            iconTint: iconTint, showsChevron: showsChevron, action: action
        )
    }

    private init(
        title: Text, subtitle: Text?, value: Text?, systemImage: String?,
        iconTint: Color?, showsChevron: Bool, action: (() -> Void)?
    ) {
        self.title = title
        self.subtitle = subtitle
        self.value = value
        self.systemImage = systemImage
        self.iconTint = iconTint
        self.showsChevron = showsChevron
        self.action = action
    }

    public var body: some View {
        Group {
            if let action {
                let button = Button {
                    FormsFeedback.rowTapped(haptics: .shared, action: action)
                } label: {
                    label
                }
                if inGroupedCard {
                    button.buttonStyle(FormsRowButtonStyle())
                } else {
                    // In a list, the list's own button row: the whole cell
                    // highlights while pressed.
                    button
                }
            } else {
                label.accessibilityElement(children: .combine)
            }
        }
        .containerValue(\.formsRowInsetsItself, true)
        .containerValue(\.formsSeparatorLeading, FormsRowMetrics.separatorLeading(badgeSize: systemImage == nil ? nil : badgeSize))
    }

    private var label: some View {
        let valueBelow = dynamicTypeSize.isAccessibilitySize
        return HStack(spacing: 0) {
            FormsRowLabel(
                title: title, subtitle: subtitle, systemImage: systemImage, iconTint: iconTint,
                valueBelow: valueBelow ? value : nil
            )
            Spacer(minLength: 0)
            if let value, !valueBelow {
                value
                    .font(type.body)
                    .foregroundStyle(FormsDisabled.style(.secondary, isEnabled: isEnabled))
                    .multilineTextAlignment(.trailing)
                    .padding(.leading, 8)
            }
            if showsChevron, action != nil {
                Image(systemName: "chevron.forward")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .padding(.leading, 6)
                    .accessibilityHidden(true)
            }
        }
        .modifier(FormsRowInsets(isActive: inGroupedCard, verticalInset: FormsRowMetrics.settingVerticalInset))
        // A list draws its button rows' labels in the tint; a setting row's
        // text keeps the label colours, as in iOS's Settings.
        .foregroundStyle(Color.primary)
        .contentShape(Rectangle())
    }
}

/// The leading part of a setting or toggle row: the icon badge, then the
/// title over the subtitle (and the value, when it moves under them). The
/// list's separator starts at the text.
struct FormsRowLabel: View {
    let title: Text
    let subtitle: Text?
    let systemImage: String?
    let iconTint: Color?
    var valueBelow: Text?

    @Environment(\.m3eTypography) private var type
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        HStack(spacing: FormsRowMetrics.badgeSpacing) {
            if let systemImage {
                M3EIconBadge(systemImage: systemImage, tint: iconTint)
                    .opacity(isEnabled ? 1 : FormsDisabled.badgeOpacity)
            }
            VStack(alignment: .leading, spacing: 2) {
                title
                    .font(type.listTitle)
                    .foregroundStyle(FormsDisabled.style(.primary, isEnabled: isEnabled))
                if let subtitle {
                    subtitle
                        .font(type.supporting)
                        .foregroundStyle(FormsDisabled.style(.secondary, isEnabled: isEnabled))
                }
                if let valueBelow {
                    valueBelow
                        .font(type.body)
                        .foregroundStyle(FormsDisabled.style(.secondary, isEnabled: isEnabled))
                }
            }
            .multilineTextAlignment(.leading)
            .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
        }
    }
}

#Preview("Setting rows") {
    @Previewable @State var opened = ""
    ScrollView {
        VStack(spacing: 24) {
            M3EFormCard("General") {
                M3ESettingRow("Language", value: Text(verbatim: "English"), systemImage: "globe") { opened = "Language" }
                M3ESettingRow(
                    "Currency", subtitle: Text("Shown on every amount"), value: Text(verbatim: "CNY"),
                    systemImage: "dollarsign.circle.fill", iconTint: .green
                ) { opened = "Currency" }
                M3ESettingRow("About") { opened = "About" }
            }
            Text(verbatim: opened.isEmpty ? " " : "Opened \(opened)").foregroundStyle(.secondary)
        }
        .padding()
    }
    .background(M3EExtendedColors(brand: M3ETheme.brandColor).scaffoldBg)
    .m3eTheme()
}

#Preview("Setting rows in a list, dark") {
    List {
        Section("General") {
            M3ESettingRow("Language", value: Text(verbatim: "English"), systemImage: "globe") {}
            M3ESettingRow("Notifications", systemImage: "bell.fill", iconTint: .red) {}
            M3ESettingRow("About") {}
        }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .m3eTheme(themeMode: .dark)
}
