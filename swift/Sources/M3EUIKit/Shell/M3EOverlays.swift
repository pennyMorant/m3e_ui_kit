import SwiftUI

// MARK: - Bottom sheet

extension View {
    /// Presents the kit's bottom sheet while `isPresented` is true: the other
    /// kits' `M3EBottomSheet`, on iOS a sheet with a drag indicator, a title
    /// and the content under it.
    ///
    /// - Height: the sheet opens to its content's height, with no half-way
    ///   stop, as the other kits' opens fully expanded; content taller than
    ///   the screen scrolls in a full-height sheet. On iOS 26 and later a
    ///   sheet below full height floats in Liquid Glass, as iOS's do.
    /// - Layout: the title (the kit's section title, a header for VoiceOver),
    ///   a subtitle 4 points under it in secondary text, then the content 16
    ///   points under them, inset 20 points at the sides and below, as in
    ///   the other kits.
    /// - It closes with a swipe down or a tap outside, as iOS's sheets do,
    ///   and VoiceOver's escape gesture closes it too.
    ///
    /// - Parameters:
    ///   - titleKey: the sheet's title, looked up in the app's strings.
    ///   - isPresented: whether the sheet is shown; set to false when the
    ///     reader closes it.
    ///   - subtitle: a line under the title, or nil for none.
    ///   - onDismiss: called when the sheet has closed.
    ///   - content: the sheet's body, under the title.
    public func m3eBottomSheet<Content: View>(
        _ titleKey: LocalizedStringKey,
        isPresented: Binding<Bool>,
        subtitle: LocalizedStringKey? = nil,
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        sheet(isPresented: isPresented, onDismiss: onDismiss) {
            ShellSheetBody(title: Text(titleKey), subtitle: subtitle.map { Text($0) }, content: content)
        }
    }

    /// Presents the kit's bottom sheet while `isPresented` is true, its title
    /// a string shown as it is: a sheet with a drag indicator, the title and
    /// the content under it, as
    /// `m3eBottomSheet(_:isPresented:subtitle:onDismiss:content:)` draws it.
    ///
    /// - Parameters:
    ///   - title: the sheet's title, not localized.
    ///   - isPresented: whether the sheet is shown; set to false when the
    ///     reader closes it.
    ///   - subtitle: a line under the title, not localized, or nil for none.
    ///   - onDismiss: called when the sheet has closed.
    ///   - content: the sheet's body, under the title.
    @_disfavoredOverload
    public func m3eBottomSheet<S: StringProtocol, Content: View>(
        _ title: S,
        isPresented: Binding<Bool>,
        subtitle: S? = nil,
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        sheet(isPresented: isPresented, onDismiss: onDismiss) {
            ShellSheetBody(title: Text(title), subtitle: subtitle.map { Text($0) }, content: content)
        }
    }
}

/// The sheet's body: its header and content, measured so the sheet opens to
/// their height.
struct ShellSheetBody<Content: View>: View {
    let title: Text
    let subtitle: Text?
    let content: () -> Content

    @Environment(\.m3eTypography) private var type
    @State private var height: CGFloat = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                title
                    .font(type.sectionTitle)
                    .foregroundStyle(.primary)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    subtitle
                        .font(type.body)
                        .foregroundStyle(.secondary)
                        .padding(.top, ShellSheet.subtitleSpacing)
                }
                content()
                    .padding(.top, ShellSheet.contentSpacing)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, ShellSheet.inset)
            .padding(.top, ShellSheet.topInset)
            .padding(.bottom, ShellSheet.inset)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents(ShellSheet.detents(forContentHeight: height))
        .presentationDragIndicator(.visible)
    }
}

/// The sheet's spacing and height.
enum ShellSheet {
    /// The content's inset at the sides and below: 20, as in the other kits.
    static let inset: CGFloat = 20
    /// The space above the title, below the drag indicator.
    static let topInset: CGFloat = 24
    /// The space between the title and the subtitle.
    static let subtitleSpacing: CGFloat = 4
    /// The space between the header and the content.
    static let contentSpacing: CGFloat = 16

    /// The sheet's one stop: its content's height once measured (the system
    /// caps it at full height), the medium height until then.
    static func detents(forContentHeight height: CGFloat) -> Set<PresentationDetent> {
        height > 0 ? [.height(height)] : [.medium]
    }
}

// MARK: - Floating snack bar

extension View {
    /// Shows the kit's floating snack bar over the bottom of this view while
    /// `isPresented` is true: the other kits' `M3EFloatingSnackBar`, on iOS
    /// a Liquid Glass capsule (a material one before iOS 26) above the
    /// bottom safe area.
    ///
    /// Put it on a tab's content, inside ``M3EShellNavBar``: there the
    /// bottom safe area takes in the tab bar, so the snack bar floats above
    /// it. On the shell itself it would sit over the tab bar.
    ///
    /// - It holds an optional SF Symbol in the tint, the message, and an
    ///   optional action button in the tint; at accessibility text sizes the
    ///   button moves under the message. The capsule's corners stay round
    ///   when a long message wraps.
    /// - VoiceOver announces the message when it appears, as the other kits'
    ///   live region does, and its escape gesture closes it.
    /// - It leaves by itself after `duration`, which the other kits leave to
    ///   the app; while VoiceOver runs, a snack bar with an action stays
    ///   until it is closed, so the action can be reached.
    /// - It rises in from the bottom with a spring, and falls away; under
    ///   Reduce Motion it appears and goes at once.
    ///
    /// - Parameters:
    ///   - isPresented: whether the snack bar is shown; set to false when it
    ///     leaves, closes, or its action is tapped.
    ///   - message: the message, looked up in the app's strings.
    ///   - systemImage: an SF Symbol before the message, or nil for none;
    ///     decorative.
    ///   - actionLabel: the action button's label. The button shows only
    ///     when both it and `action` are given.
    ///   - action: called when the action button is tapped, after a
    ///     selection haptic; the snack bar then closes.
    ///   - duration: how long it stays, or nil to stay until `isPresented`
    ///     is set to false; 4 seconds by default.
    ///   - bottomClearance: the space below it, above the bottom safe area;
    ///     16 points by default. The other kits' 96 clears their floating
    ///     bar, which iOS's tab bar does through the safe area.
    public func m3eFloatingSnackBar(
        isPresented: Binding<Bool>,
        message: LocalizedStringResource,
        systemImage: String? = nil,
        actionLabel: Text? = nil,
        action: (() -> Void)? = nil,
        duration: Duration? = .seconds(4),
        bottomClearance: CGFloat = 16
    ) -> some View {
        modifier(ShellSnackBarModifier(
            isPresented: isPresented,
            snack: ShellSnackBar(
                message: .resource(message),
                systemImage: systemImage,
                actionLabel: actionLabel,
                action: action,
                duration: duration,
                bottomClearance: bottomClearance
            )
        ))
    }

    /// Shows the kit's floating snack bar while `isPresented` is true, its
    /// message a string shown as it is, as
    /// `m3eFloatingSnackBar(isPresented:message:systemImage:actionLabel:action:duration:bottomClearance:)`
    /// draws it.
    ///
    /// - Parameters:
    ///   - isPresented: whether the snack bar is shown; set to false when it
    ///     leaves, closes, or its action is tapped.
    ///   - message: the message, not localized.
    ///   - systemImage: an SF Symbol before the message, or nil for none.
    ///   - actionLabel: the action button's label; the button shows only
    ///     when both it and `action` are given.
    ///   - action: called when the action button is tapped, after a
    ///     selection haptic; the snack bar then closes.
    ///   - duration: how long it stays, or nil to stay until `isPresented`
    ///     is set to false.
    ///   - bottomClearance: the space below it, above the bottom safe area.
    @_disfavoredOverload
    public func m3eFloatingSnackBar<S: StringProtocol>(
        isPresented: Binding<Bool>,
        message: S,
        systemImage: String? = nil,
        actionLabel: Text? = nil,
        action: (() -> Void)? = nil,
        duration: Duration? = .seconds(4),
        bottomClearance: CGFloat = 16
    ) -> some View {
        modifier(ShellSnackBarModifier(
            isPresented: isPresented,
            snack: ShellSnackBar(
                message: .verbatim(String(message)),
                systemImage: systemImage,
                actionLabel: actionLabel,
                action: action,
                duration: duration,
                bottomClearance: bottomClearance
            )
        ))
    }
}

/// What a snack bar shows and how long.
struct ShellSnackBar {
    /// The snack bar's message: localized, or shown as it is.
    enum Message {
        case resource(LocalizedStringResource)
        case verbatim(String)

        /// The message as text.
        var text: Text {
            switch self {
            case .resource(let resource): Text(resource)
            case .verbatim(let string): Text(verbatim: string)
            }
        }

        /// The message VoiceOver announces, in `locale`'s language.
        func announcement(in locale: Locale) -> String {
            switch self {
            case .resource(var resource):
                resource.locale = locale
                return String(localized: resource)
            case .verbatim(let string):
                return string
            }
        }
    }

    let message: Message
    let systemImage: String?
    let actionLabel: Text?
    let action: (() -> Void)?
    let duration: Duration?
    let bottomClearance: CGFloat

    /// Whether the action button shows: only with both a label and an
    /// action, as in the other kits.
    var showsAction: Bool { actionLabel != nil && action != nil }

    /// How long the snack bar stays: `duration`, unless VoiceOver runs and
    /// there is an action to reach, or there is no duration; nil to stay.
    static func autoDismissDelay(duration: Duration?, hasAction: Bool, voiceOverRunning: Bool) -> Duration? {
        guard let duration, !(voiceOverRunning && hasAction) else { return nil }
        return duration
    }

    /// The action button was tapped: a selection haptic, the action, then
    /// the snack bar closes.
    @MainActor
    func performAction(haptics: M3EHaptics, dismiss: () -> Void) {
        haptics.selectionClick()
        action?()
        dismiss()
    }
}

/// When the snack bar's timer and announcement start again: on each showing,
/// and when the message changes while it shows.
private struct ShellSnackBarKey: Equatable {
    let isPresented: Bool
    let announcement: String
}

private struct ShellSnackBarModifier: ViewModifier {
    @Binding var isPresented: Bool
    let snack: ShellSnackBar

    @Environment(\.locale) private var locale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverRunning

    func body(content: Content) -> some View {
        let announcement = snack.message.announcement(in: locale)
        content
            .overlay(alignment: .bottom) {
                ZStack {
                    if isPresented {
                        ShellSnackBarView(snack: snack) { isPresented = false }
                            .padding(.horizontal, 16)
                            .padding(.bottom, snack.bottomClearance)
                            .transition(reduceMotion ? .identity : .move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .animation(reduceMotion ? nil : .spring(duration: 0.35, bounce: 0.15), value: isPresented)
            }
            .task(id: ShellSnackBarKey(isPresented: isPresented, announcement: announcement)) {
                guard isPresented else { return }
                AccessibilityNotification.Announcement(announcement).post()
                guard let delay = ShellSnackBar.autoDismissDelay(
                    duration: snack.duration,
                    hasAction: snack.showsAction,
                    voiceOverRunning: voiceOverRunning
                ) else { return }
                try? await Task.sleep(for: delay)
                if !Task.isCancelled { isPresented = false }
            }
    }
}

/// The snack bar itself.
struct ShellSnackBarView: View {
    let snack: ShellSnackBar
    let dismiss: () -> Void

    @Environment(\.m3eTypography) private var type
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .body) private var iconSize: CGFloat = 18

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 25, style: .continuous)
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 10))
        layout {
            HStack(spacing: 10) {
                if let systemImage = snack.systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: iconSize, weight: .semibold))
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true)
                }
                snack.message.text
                    .font(type.body)
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if snack.showsAction, let actionLabel = snack.actionLabel {
                Button {
                    snack.performAction(haptics: .shared, dismiss: dismiss)
                } label: {
                    actionLabel
                        .font(type.actionLabel)
                        .padding(.vertical, 4)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .frame(maxWidth: 560)
        .modifier(ShellGlassBackground(shape: shape))
        .accessibilityElement(children: .contain)
        .accessibilityAction(.escape, dismiss)
    }
}

/// Liquid Glass in `shape` on iOS 26 and later; before, the regular
/// material with a soft shadow.
private struct ShellGlassBackground<S: Shape>: ViewModifier {
    let shape: S

    func body(content: Content) -> some View {
        if #available(iOS 26.0, macOS 26.0, *) {
            content.glassEffect(.regular, in: shape)
        } else {
            content
                .background(.regularMaterial, in: shape)
                .shadow(color: .black.opacity(0.15), radius: 12, y: 4)
        }
    }
}

// MARK: - Search bar

/// The kit's search field: the other kits' `M3ESearchBar`, on iOS a search
/// field as iOS draws them — a Liquid Glass capsule on iOS 26 and later, a
/// rounded field in the system fill before — with a magnifying glass, the
/// placeholder, and a clear button while there is text.
///
/// Use it where the field sits in the page's content; for a search field in
/// the navigation bar, use SwiftUI's `.searchable`, which this matches.
///
/// - The clear button empties the field after a selection haptic, as in the
///   other kits; VoiceOver hears it as "Clear" (清除) in the reader's
///   language.
/// - The placeholder is also the field's name for VoiceOver, which hears it
///   as a search field.
/// - It grows with Dynamic Type.
public struct M3ESearchBar: View {
    @Binding private var text: String
    private let prompt: Text?
    private let clearLabel: Text?

    @Environment(\.locale) private var locale
    @Environment(\.m3eTypography) private var type
    @ScaledMetric(relativeTo: .body) private var minHeight: CGFloat = ShellSearch.minHeight
    @ScaledMetric(relativeTo: .body) private var iconSize: CGFloat = 17

    /// A search field editing `text`.
    ///
    /// - Parameters:
    ///   - text: the query; the field edits it, and the clear button empties
    ///     it.
    ///   - prompt: the placeholder shown while the field is empty, and the
    ///     field's name; "Search..." (搜索, 搜尋) in the reader's language by
    ///     default (pass the app's own for other languages).
    ///   - clearLabel: the clear button's name for VoiceOver; "Clear" (清除)
    ///     in the reader's language by default.
    public init(text: Binding<String>, prompt: Text? = nil, clearLabel: Text? = nil) {
        self._text = text
        self.prompt = prompt
        self.clearLabel = clearLabel
    }

    public var body: some View {
        let placeholder = prompt ?? Text(M3EString.search.forLocale(locale))
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: iconSize, weight: .medium))
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            TextField(text: $text, prompt: placeholder) { placeholder }
                .font(type.body)
                .textFieldStyle(.plain)
                .autocorrectionDisabled()
                #if os(iOS)
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
                #endif
                .accessibilityAddTraits(.isSearchField)
            if ShellSearch.showsClearButton(for: text) {
                Button {
                    ShellSearch.clear(&text, haptics: .shared)
                } label: {
                    Label {
                        clearLabel ?? Text(M3EString.clear.forLocale(locale))
                    } icon: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: iconSize))
                    }
                    .labelStyle(.iconOnly)
                    .foregroundStyle(.tertiary)
                    .frame(minWidth: 28, minHeight: 28)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.leading, 12)
        .padding(.trailing, 6)
        .frame(minHeight: minHeight)
        .modifier(ShellSearchBackground())
    }
}

/// The search field's rules and sizes.
enum ShellSearch {
    /// The field's least height at the standard text size: iOS 26's capsule
    /// field, or the older rounded one.
    static var minHeight: CGFloat {
        if #available(iOS 26.0, macOS 26.0, *) { 44 } else { 36 }
    }

    /// Whether the clear button shows: while there is text.
    static func showsClearButton(for text: String) -> Bool { !text.isEmpty }

    /// The clear button was tapped: a selection haptic, then the field is
    /// emptied.
    @MainActor
    static func clear(_ text: inout String, haptics: M3EHaptics) {
        haptics.selectionClick()
        text = ""
    }
}

/// The search field's ground: a Liquid Glass capsule on iOS 26 and later;
/// before, the system's tertiary fill with 10-point continuous corners, as
/// iOS's search bar.
private struct ShellSearchBackground: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, macOS 26.0, *) {
            content.glassEffect(.regular.interactive(), in: .capsule)
        } else {
            content.background(.fill.tertiary, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }
}

// MARK: - Previews

#Preview("Bottom sheet") {
    @Previewable @State var isPresented = true
    Button("Show sheet") { isPresented = true }
        .m3eBottomSheet("Filter", isPresented: $isPresented, subtitle: "Choose what the ledger shows") {
            VStack(alignment: .leading, spacing: 12) {
                Toggle("Income", isOn: .constant(true))
                Toggle("Expenses", isOn: .constant(true))
                Toggle("Transfers", isOn: .constant(false))
            }
        }
        .m3eTheme()
}

#Preview("Floating snack bar") {
    @Previewable @State var isPresented = true
    List(0..<20, id: \.self) { Text(verbatim: "Row \($0)") }
        .m3eFloatingSnackBar(
            isPresented: $isPresented,
            message: "Entry deleted",
            systemImage: "trash",
            actionLabel: Text("Undo"),
            action: {},
            duration: nil
        )
        .m3eTheme()
}

#Preview("Floating snack bar, dark") {
    @Previewable @State var isPresented = true
    Color.clear
        .m3eFloatingSnackBar(isPresented: $isPresented, message: "Saved", systemImage: "checkmark.circle", duration: nil)
        .m3eTheme(themeMode: .dark)
}

#Preview("Search bar") {
    @Previewable @State var query = ""
    @Previewable @State var filled = "Coffee"
    VStack(spacing: 16) {
        M3ESearchBar(text: $query)
        M3ESearchBar(text: $filled)
    }
    .padding()
    .m3eTheme()
}

#Preview("Search bar, dark") {
    @Previewable @State var query = "Rent"
    M3ESearchBar(text: $query)
        .padding()
        .m3eTheme(themeMode: .dark)
}
