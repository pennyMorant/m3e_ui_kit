import SwiftUI

/// A card that says a page or a section has nothing to show yet, and what
/// to do about it.
///
/// On iOS it takes the layout of iOS's `ContentUnavailableView` — a large
/// SF Symbol, a title, a description and an action, centred — in a card
/// washed with the tint (``M3EExtendedColors/tintedCardColor``) with 24-point
/// continuous corners, as wide as it may be. The symbol is drawn in the
/// tint, where the other kits put a Material icon in a tonal circle. The
/// action is iOS's bordered capsule button, which takes taps at least 44
/// points across, iOS's smallest tap target, around its capsule. Everything
/// grows with Dynamic Type.
///
/// VoiceOver reads the title and the description as one element; the
/// symbol is decorative.
///
/// ```swift
/// M3EEmptyStateCard("No transactions", description: Text("Add one to see it here."),
///                   actionTitle: "Add") { showEditor = true }
/// ```
public struct M3EEmptyStateCard: View {
    private let title: Text
    private let systemImage: String
    private let description: Text
    private let actionTitle: LocalizedStringKey?
    private let action: (() -> Void)?

    /// An empty-state card with a localized title.
    ///
    /// - Parameters:
    ///   - titleKey: the headline.
    ///   - systemImage: the SF Symbol above the title; a tray by default.
    ///     Decorative.
    ///   - description: the explanation under the title.
    ///   - actionTitle: the action button's title. The button shows only
    ///     when both it and `action` are given.
    ///   - action: what the action button does, called after a light
    ///     impact, as the kit's other buttons play.
    public init(
        _ titleKey: LocalizedStringKey,
        systemImage: String = "tray",
        description: Text,
        actionTitle: LocalizedStringKey? = nil,
        action: (() -> Void)? = nil
    ) {
        self.title = Text(titleKey)
        self.systemImage = systemImage
        self.description = description
        self.actionTitle = actionTitle
        self.action = action
    }

    /// An empty-state card with a title shown as it is, not localized.
    ///
    /// - Parameters:
    ///   - title: the headline.
    ///   - systemImage: the SF Symbol above the title; a tray by default.
    ///     Decorative.
    ///   - description: the explanation under the title.
    ///   - actionTitle: the action button's title. The button shows only
    ///     when both it and `action` are given.
    ///   - action: what the action button does, called after a light
    ///     impact, as the kit's other buttons play.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        systemImage: String = "tray",
        description: Text,
        actionTitle: LocalizedStringKey? = nil,
        action: (() -> Void)? = nil
    ) {
        self.title = Text(title)
        self.systemImage = systemImage
        self.description = description
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        ControlsUnavailableCard(
            systemImage: systemImage,
            symbolStyle: AnyShapeStyle(.tint),
            title: title,
            description: description
        ) {
            if let actionTitle, let action {
                ControlsCardButton(title: Text(actionTitle)) {
                    ControlsInteraction.cardAction(haptics: .shared, action: action)
                }
            }
        }
    }
}

/// A card that says a page could not load, with a button to try again;
/// ``M3EInlineErrorCard`` is the smaller one for a section of a page.
///
/// On iOS it takes the layout of iOS's `ContentUnavailableView` — a warning
/// symbol in iOS's red, a title, a description and a retry button, centred
/// — in a card washed with the tint, with 24-point continuous corners, as
/// ``M3EEmptyStateCard`` is. The other kits put a Material error icon in an
/// error-coloured circle. The retry button is iOS's bordered capsule, which
/// takes taps at least 44 points across, iOS's smallest tap target.
///
/// VoiceOver reads the title and the description as one element; the
/// symbol is decorative.
public struct M3EErrorStateCard: View {
    private let title: Text
    private let description: Text
    private let retryTitle: LocalizedStringKey?
    private let retrySystemImage: String?
    private let retryAction: () -> Void

    @Environment(\.locale) private var locale
    @Environment(\.m3eColors) private var colors

    /// An error card with a localized title.
    ///
    /// - Parameters:
    ///   - titleKey: the headline.
    ///   - description: what went wrong, under the title.
    ///   - retryTitle: the retry button's title; by default the kit's own
    ///     "Retry", in English or in Chinese ("重试" / "重試") as the
    ///     environment's locale says. Pass the app's own for other
    ///     languages.
    ///   - retrySystemImage: an SF Symbol before the retry button's title,
    ///     or nil for none; decorative.
    ///   - retryAction: what the retry button does, called after a light
    ///     impact, as the kit's other buttons play.
    public init(
        _ titleKey: LocalizedStringKey,
        description: Text,
        retryTitle: LocalizedStringKey? = nil,
        retrySystemImage: String? = nil,
        retryAction: @escaping () -> Void
    ) {
        self.title = Text(titleKey)
        self.description = description
        self.retryTitle = retryTitle
        self.retrySystemImage = retrySystemImage
        self.retryAction = retryAction
    }

    /// An error card with a title shown as it is, not localized.
    ///
    /// - Parameters:
    ///   - title: the headline.
    ///   - description: what went wrong, under the title.
    ///   - retryTitle: the retry button's title; by default the kit's own
    ///     "Retry", in English or in Chinese ("重试" / "重試") as the
    ///     environment's locale says. Pass the app's own for other
    ///     languages.
    ///   - retrySystemImage: an SF Symbol before the retry button's title,
    ///     or nil for none; decorative.
    ///   - retryAction: what the retry button does, called after a light
    ///     impact, as the kit's other buttons play.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        description: Text,
        retryTitle: LocalizedStringKey? = nil,
        retrySystemImage: String? = nil,
        retryAction: @escaping () -> Void
    ) {
        self.title = Text(title)
        self.description = description
        self.retryTitle = retryTitle
        self.retrySystemImage = retrySystemImage
        self.retryAction = retryAction
    }

    public var body: some View {
        ControlsUnavailableCard(
            systemImage: "exclamationmark.triangle",
            symbolStyle: AnyShapeStyle(colors.negativeAccent),
            title: title,
            description: description
        ) {
            ControlsCardButton(title: retryTitle.map { Text($0) } ?? Text(verbatim: ControlsLabels.retry(locale)), systemImage: retrySystemImage) {
                ControlsInteraction.cardAction(haptics: .shared, action: retryAction)
            }
        }
    }
}

/// A smaller error card for one section of a page, in line with the rest;
/// ``M3EErrorStateCard`` stands for a whole page.
///
/// On iOS it is a row in a card washed with iOS's red
/// (``M3EExtendedColors/negativeWash``), with 24-point continuous corners: a
/// warning symbol in red, the message, and a bordered capsule retry button
/// at the end, which takes taps at least 44 points across, iOS's smallest
/// tap target, without making the card taller. At accessibility text sizes
/// the button moves under the message, so the message keeps the width to
/// wrap in. The other kits wash the card with Material's error container.
public struct M3EInlineErrorCard: View {
    private let message: Text
    private let retryTitle: LocalizedStringKey?
    private let retryAction: () -> Void

    @Environment(\.locale) private var locale
    @Environment(\.m3eColors) private var colors
    @Environment(\.m3eTypography) private var type
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// An inline error card with a localized message.
    ///
    /// - Parameters:
    ///   - messageKey: what went wrong.
    ///   - retryTitle: the retry button's title; by default the kit's own
    ///     "Retry", in English or in Chinese ("重试" / "重試") as the
    ///     environment's locale says. Pass the app's own for other
    ///     languages.
    ///   - retryAction: what the retry button does, called after a light
    ///     impact, as the kit's other buttons play.
    public init(
        _ messageKey: LocalizedStringKey,
        retryTitle: LocalizedStringKey? = nil,
        retryAction: @escaping () -> Void
    ) {
        self.message = Text(messageKey)
        self.retryTitle = retryTitle
        self.retryAction = retryAction
    }

    /// An inline error card with a message shown as it is, not localized.
    ///
    /// - Parameters:
    ///   - message: what went wrong.
    ///   - retryTitle: the retry button's title; by default the kit's own
    ///     "Retry", in English or in Chinese ("重试" / "重試") as the
    ///     environment's locale says. Pass the app's own for other
    ///     languages.
    ///   - retryAction: what the retry button does, called after a light
    ///     impact, as the kit's other buttons play.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ message: S,
        retryTitle: LocalizedStringKey? = nil,
        retryAction: @escaping () -> Void
    ) {
        self.message = Text(message)
        self.retryTitle = retryTitle
        self.retryAction = retryAction
    }

    public var body: some View {
        let stacked = dynamicTypeSize.isAccessibilitySize
        let layout = stacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 8))
        layout {
            HStack(alignment: stacked ? .firstTextBaseline : .center, spacing: 12) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(colors.negativeAccent)
                    .accessibilityHidden(true)
                message
                    .font(type.body)
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            ControlsCardButton(title: retryTitle.map { Text($0) } ?? Text(verbatim: ControlsLabels.retry(locale))) {
                ControlsInteraction.cardAction(haptics: .shared, action: retryAction)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(colors.negativeWash, in: M3ERadius.cardShape)
    }
}

/// The empty and error cards' body: iOS's unavailable-content layout in a
/// card.
private struct ControlsUnavailableCard<Actions: View>: View {
    let systemImage: String
    let symbolStyle: AnyShapeStyle
    let title: Text
    let description: Text
    @ViewBuilder let actions: Actions

    @Environment(\.m3eColors) private var colors
    @Environment(\.m3eTypography) private var type
    @ScaledMetric(relativeTo: .largeTitle) private var symbolSize: CGFloat = 44

    var body: some View {
        VStack(spacing: 0) {
            Image(systemName: systemImage)
                .font(.system(size: symbolSize))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(symbolStyle)
                .accessibilityHidden(true)
            VStack(spacing: 6) {
                title
                    .font(type.cardTitle)
                    .foregroundStyle(.primary)
                description
                    .font(type.body)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 14)
            .accessibilityElement(children: .combine)
            actions
                .padding(.top, 16)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(colors.tintedCardColor, in: M3ERadius.cardShape)
    }
}

/// A state card's button: iOS's bordered capsule, the tonal button of the
/// other kits, its title legible in dark mode as ``ControlsTinted`` keeps
/// it.
///
/// The capsule is drawn, and laid out, at iOS's regular size, under 44
/// points high; it takes taps at least 44 by 44 points around it, iOS's
/// smallest tap target (``M3ETapTarget``), as the other kits' button takes
/// Material's 48. A tap around the capsule acts as one on it; VoiceOver
/// still finds the one button.
struct ControlsCardButton: View {
    let title: Text
    var systemImage: String?
    let action: () -> Void

    @Environment(\.m3eTypography) private var type
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        M3ETapTarget {
            Button(action: action) {
                HStack(spacing: 6) {
                    if let systemImage {
                        Image(systemName: systemImage)
                            .accessibilityHidden(true)
                    }
                    title
                        .multilineTextAlignment(.center)
                }
                .font(type.actionLabel)
                .foregroundStyle(ControlsTinted.label(colorScheme))
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
            // The system's bordered button takes taps only on its capsule;
            // the rest of the target passes its taps to the same action.
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .onTapGesture {
                if isEnabled { action() }
            }
        }
    }
}

#Preview("State cards") {
    ScrollView {
        VStack(spacing: 16) {
            M3EEmptyStateCard(
                "No transactions",
                description: Text("Transactions you add appear here."),
                actionTitle: "Add transaction"
            ) {}
            M3EErrorStateCard("Couldn't load", description: Text("Check your connection and try again.")) {}
            M3EInlineErrorCard("Rates couldn't refresh.") {}
        }
        .padding()
    }
    .background(M3EExtendedColors(brand: M3ETheme.brandColor).scaffoldBg)
    .m3eTheme()
}

#Preview("State cards, dark") {
    VStack(spacing: 16) {
        M3EEmptyStateCard("Nothing here", systemImage: "magnifyingglass", description: Text("Try another search."))
        M3EErrorStateCard("Couldn't load", description: Text("Check your connection and try again.")) {}
        M3EInlineErrorCard("Rates couldn't refresh.") {}
    }
    .padding()
    .m3eTheme(themeMode: .dark)
}

#Preview("State cards, Chinese") {
    VStack(spacing: 16) {
        M3EErrorStateCard("加载失败", description: Text("请检查网络连接后重试。")) {}
        M3EInlineErrorCard("汇率未能刷新。") {}
    }
    .padding()
    .environment(\.locale, Locale(identifier: "zh-Hans"))
    .m3eTheme()
}
