import SwiftUI

// MARK: - Bottom sheet

extension View {
    /// Presents the kit's bottom sheet while `isPresented` is true: the other
    /// kits' `M3EBottomSheet`, on iOS a sheet with a drag indicator, a title
    /// and the content under it.
    ///
    /// - Height: the sheet opens to its content's height, with no half-way
    ///   stop, as the other kits' opens fully expanded; content taller than
    ///   the screen scrolls in a full-height sheet. A sheet below full
    ///   height floats in Liquid Glass, as iOS's do.
    /// - Layout: the title (the kit's section title, a header for VoiceOver),
    ///   a subtitle 4 points under it in secondary text, then the content 16
    ///   points under them, inset 20 points at the sides and below, as in
    ///   the other kits.
    /// - It closes with a swipe down or a tap outside, as iOS's sheets do,
    ///   and VoiceOver's escape gesture closes it too.
    /// - It starts afresh: opened from a row of the kit's card
    ///   (``M3EFormCard``, ``M3ESegmentedCardList``), its own rows and
    ///   buttons are drawn as on a page, not as the card's. So a button style
    ///   set around the presenting view does not reach into the sheet; set
    ///   one in `content`.
    ///
    /// For a subtitle that is not one of the app's strings, such as a name,
    /// pass a `Text`: `subtitle: Text(entry.name)` (the overload taking a
    /// `Text` subtitle).
    ///
    /// - Parameters:
    ///   - titleKey: the sheet's title, looked up in the app's strings.
    ///   - isPresented: whether the sheet is shown; set to false when the
    ///     reader closes it.
    ///   - subtitle: a line under the title, looked up in the app's strings,
    ///     or nil for none.
    ///   - onDismiss: called when the sheet has closed.
    ///   - content: the sheet's body, under the title.
    public func m3eBottomSheet<Content: View>(
        _ titleKey: LocalizedStringKey,
        isPresented: Binding<Bool>,
        subtitle: LocalizedStringKey? = nil,
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        modifier(ShellSheetModifier(
            isPresented: isPresented,
            title: Text(titleKey),
            subtitle: subtitle.map { Text($0) },
            onDismiss: onDismiss,
            content: content
        ))
    }

    /// Presents the kit's bottom sheet while `isPresented` is true, its title
    /// looked up in the app's strings and its subtitle a `Text`: a sheet with
    /// a drag indicator, the title and the content under it, as
    /// `m3eBottomSheet(_:isPresented:subtitle:onDismiss:content:)` draws it.
    ///
    /// Use it for a subtitle that is not one of the app's strings:
    /// `.m3eBottomSheet("Edit entry", isPresented: $isEditing, subtitle: Text(entry.name))`
    /// looks up the title and shows the name as it is, as SwiftUI takes a
    /// secondary line (a text field's prompt, an empty state's description)
    /// as a `Text`. A `String` subtitle is taken by no overload: with a
    /// literal title it would take the one for a string title, and the
    /// title would not be looked up either.
    ///
    /// - Parameters:
    ///   - titleKey: the sheet's title, looked up in the app's strings.
    ///   - isPresented: whether the sheet is shown; set to false when the
    ///     reader closes it.
    ///   - subtitle: a line under the title, or nil for none: `Text(name)`
    ///     shows a string as it is, `Text("Key")` looks a key up. For no
    ///     subtitle, leave it out: a literal `nil` would fit this overload
    ///     and the one above alike.
    ///   - onDismiss: called when the sheet has closed.
    ///   - content: the sheet's body, under the title.
    public func m3eBottomSheet<Content: View>(
        _ titleKey: LocalizedStringKey,
        isPresented: Binding<Bool>,
        subtitle: Text?,
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        modifier(ShellSheetModifier(
            isPresented: isPresented,
            title: Text(titleKey),
            subtitle: subtitle,
            onDismiss: onDismiss,
            content: content
        ))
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
    ///   - subtitle: a line under the title, or nil for none: `Text(name)`
    ///     shows a string as it is, `Text("Key")` looks a key up.
    ///   - onDismiss: called when the sheet has closed.
    ///   - content: the sheet's body, under the title.
    @_disfavoredOverload
    public func m3eBottomSheet<S: StringProtocol, Content: View>(
        _ title: S,
        isPresented: Binding<Bool>,
        subtitle: Text? = nil,
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        modifier(ShellSheetModifier(
            isPresented: isPresented,
            title: Text(title),
            subtitle: subtitle,
            onDismiss: onDismiss,
            content: content
        ))
    }
}

/// Presents the kit's sheet: `m3eBottomSheet`, whichever way its title is
/// given.
struct ShellSheetModifier<SheetContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let title: Text
    let subtitle: Text?
    let onDismiss: (() -> Void)?
    let content: () -> SheetContent

    func body(content: Content) -> some View {
        content.sheet(isPresented: $isPresented, onDismiss: onDismiss) {
            ShellSheetBody(title: title, subtitle: subtitle, content: self.content)
        }
    }
}

extension EnvironmentValues {
    /// Scrolls the kit's sheet around, for content that opens at a place in
    /// it; nil outside one.
    @Entry var shellSheetScroller: ScrollViewProxy? = nil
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
        ScrollViewReader { scroller in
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
            .environment(\.shellSheetScroller, scroller)
        }
        .scrollBounceBehavior(.basedOnSize)
        // The sheet inherits the presenting view's environment. Opened from a
        // row of the kit's card, it starts afresh: its rows inset and draw
        // themselves as on a page, and its buttons take their own style, not
        // the card's borderless one.
        .environment(\.formsInGroupedCard, false)
        .buttonStyle(.automatic)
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
    /// a Liquid Glass capsule above the bottom safe area.
    ///
    /// Put it on a tab's content, inside ``M3EShellNavBar``: there the
    /// bottom safe area takes in the tab bar, so the snack bar floats above
    /// it. On the shell itself it would sit over the tab bar.
    ///
    /// - It holds an optional SF Symbol in the tint, the message, and an
    ///   optional action button in the tint; at accessibility text sizes the
    ///   button moves under the message. The button is drawn as its label
    ///   alone, but takes taps at least 44 points across, iOS's smallest tap
    ///   target, reaching into the capsule's padding. The capsule's corners
    ///   stay round when a long message wraps.
    /// - VoiceOver announces the message when it appears, and again when the
    ///   message changes, as the other kits' live region does, and its escape
    ///   gesture closes it.
    /// - It leaves by itself after `duration`, which the other kits leave to
    ///   the app; while VoiceOver runs, a snack bar with an action stays
    ///   until it is closed, so the action can be reached. It follows
    ///   VoiceOver being turned on or off while it shows: turned off, its
    ///   `duration` starts then.
    /// - Its time runs on while its page is off screen (another tab shown, a
    ///   page pushed over it). When the page comes back, the snack bar stays
    ///   only for the time left, or leaves at once, and is not announced
    ///   again.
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

/// When the snack bar's timer is planned again: on each showing, when the
/// message changes while it shows, and when how long it stays changes
/// (VoiceOver turned on or off, another duration). The timer's task starts
/// again with it, and when the page comes back on screen.
struct ShellSnackBarKey: Equatable {
    /// Whether the snack bar shows.
    let isPresented: Bool
    /// The message VoiceOver announces.
    let announcement: String
    /// How long it stays, or nil to stay:
    /// ``ShellSnackBar/autoDismissDelay(duration:hasAction:voiceOverRunning:)``.
    let delay: Duration?
}

/// The snack bar's announcement and countdown, kept while its page is off
/// screen. The timer's task stops as the page leaves the screen and starts
/// again as it comes back; planned here, the showing is announced once,
/// and leaves when its time is up, not a whole duration after the page
/// comes back.
struct ShellSnackBarTimer: Equatable {
    /// What a start of the timer's task does.
    struct Plan: Equatable {
        /// Whether VoiceOver announces the message.
        let announces: Bool
        /// When the snack bar leaves, or nil to stay.
        let deadline: ContinuousClock.Instant?
    }

    /// A countdown: the key it was planned for, and when it began.
    private struct Countdown: Equatable {
        let key: ShellSnackBarKey
        let start: ContinuousClock.Instant
    }

    /// The message announced in this showing; nil while none shows.
    private(set) var announced: String?
    private var countdown: Countdown?

    /// Plans the timer's task, started for `key` at `now`. A message not yet
    /// announced in this showing is announced. The countdown planned for the
    /// same key goes on (the page came back); any other starts at `now`.
    /// Hidden, the snack bar is forgotten: its next showing is announced and
    /// counts afresh.
    mutating func plan(for key: ShellSnackBarKey, at now: ContinuousClock.Instant) -> Plan {
        guard key.isPresented else {
            self = ShellSnackBarTimer()
            return Plan(announces: false, deadline: nil)
        }
        let announces = announced != key.announcement
        announced = key.announcement
        guard let delay = key.delay else {
            countdown = nil
            return Plan(announces: announces, deadline: nil)
        }
        let start = countdown.flatMap { $0.key == key ? $0.start : nil } ?? now
        countdown = Countdown(key: key, start: start)
        return Plan(announces: announces, deadline: start + delay)
    }
}

private struct ShellSnackBarModifier: ViewModifier {
    @Binding var isPresented: Bool
    let snack: ShellSnackBar

    @Environment(\.locale) private var locale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverRunning
    @State private var timer = ShellSnackBarTimer()

    func body(content: Content) -> some View {
        let announcement = snack.message.announcement(in: locale)
        let key = ShellSnackBarKey(
            isPresented: isPresented,
            announcement: announcement,
            delay: ShellSnackBar.autoDismissDelay(
                duration: snack.duration,
                hasAction: snack.showsAction,
                voiceOverRunning: voiceOverRunning
            )
        )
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
            .task(id: key) {
                var planned = timer
                let plan = planned.plan(for: key, at: .now)
                if planned != timer { timer = planned }
                if plan.announces { AccessibilityNotification.Announcement(announcement).post() }
                guard let deadline = plan.deadline else { return }
                // At once when the time ran out while the page was away.
                try? await Task.sleep(until: deadline, clock: .continuous)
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
                // Drawn and laid out at the label's size, as before; it
                // takes taps at least 44 points across, iOS's smallest tap
                // target, reaching into the bar's padding.
                M3ETapTarget {
                    Button {
                        snack.performAction(haptics: .shared, dismiss: dismiss)
                    } label: {
                        actionLabel
                            .font(type.actionLabel)
                            .padding(.vertical, 4)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.borderless)
                }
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

/// Liquid Glass in `shape`.
private struct ShellGlassBackground<S: Shape>: ViewModifier {
    let shape: S

    func body(content: Content) -> some View {
        content.glassEffect(.regular, in: shape)
    }
}

// MARK: - Search bar

/// The kit's search field: the other kits' `M3ESearchBar`, on iOS a search
/// field as iOS draws them — a Liquid Glass capsule — with a magnifying
/// glass, the placeholder, and a clear button while there is text.
///
/// Use it where the field sits in the page's content; for a search field in
/// the navigation bar, use SwiftUI's `.searchable`, which this matches.
///
/// - The clear button empties the field after a selection haptic, as in the
///   other kits; VoiceOver hears it as "Clear" (清除) in the reader's
///   language. It is drawn in 28 points, as iOS's, but takes taps 44 points
///   across, iOS's smallest tap target.
/// - The keyboard's return key reads Search; pressing it calls `onSearch`
///   with the query, as the other kits' search key does.
/// - The placeholder is also the field's name for VoiceOver, which hears it
///   as a search field.
/// - It grows with Dynamic Type.
/// - Disable it with SwiftUI's `disabled(_:)`, the other kits' `enabled`:
///   the field cannot be edited nor the clear button tapped, VoiceOver
///   hears them as dimmed, the glass no longer answers a touch, and the
///   magnifying glass and the text are in the tertiary colour.
public struct M3ESearchBar: View {
    @Binding private var text: String
    private let prompt: Text?
    private let clearLabel: Text?
    private let onSearch: ((String) -> Void)?

    @Environment(\.locale) private var locale
    @Environment(\.m3eTypography) private var type
    @Environment(\.isEnabled) private var isEnabled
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
    ///   - onSearch: called with the query when the reader presses the
    ///     keyboard's search key (Return on a hardware keyboard), as the
    ///     other kits' `onSearch` is; or nil for nothing. The query is passed
    ///     as it is, untrimmed, and may be empty.
    public init(
        text: Binding<String>,
        prompt: Text? = nil,
        clearLabel: Text? = nil,
        onSearch: ((String) -> Void)? = nil
    ) {
        self._text = text
        self.prompt = prompt
        self.clearLabel = clearLabel
        self.onSearch = onSearch
    }

    public var body: some View {
        let placeholder = prompt ?? Text(M3EString.search.forLocale(locale))
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: iconSize, weight: .medium))
                .foregroundStyle(FormsDisabled.style(.secondary, isEnabled: isEnabled))
                .accessibilityHidden(true)
            TextField(text: $text, prompt: placeholder) { placeholder }
                // As the input field's: by the layout, not the query's language.
                .multilineTextAlignment(strategy: .layoutBased)
                // iOS drops a field's name for its prompt, which goes as
                // something is typed.
                .accessibilityLabel(placeholder)
                .font(type.body)
                .foregroundStyle(FormsDisabled.style(.primary, isEnabled: isEnabled))
                .textFieldStyle(.plain)
                .autocorrectionDisabled()
                #if os(iOS)
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
                #endif
                .onSubmit(submit)
                .accessibilityAddTraits(.isSearchField)
            if ShellSearch.showsClearButton(for: text) {
                // Laid out in 28 points, as iOS's clear button, so the bar
                // keeps its height; it takes taps 44 points across, iOS's
                // smallest tap target, reaching the bar's top and bottom.
                M3ETapTarget {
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
                        .frame(minWidth: ShellSearch.clearButtonSize, minHeight: ShellSearch.clearButtonSize)
                        .m3eHoverHighlight(in: Circle())
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.leading, 12)
        .padding(.trailing, 6)
        .frame(minHeight: minHeight)
        .modifier(ShellSearchBackground(isInteractive: isEnabled))
    }

    /// The search key was pressed: hands `onSearch`, if any, the query.
    func submit() {
        onSearch?(text)
    }
}

/// The search field's rules and sizes.
enum ShellSearch {
    /// The field's least height at the standard text size, as iOS's
    /// capsule search field.
    static let minHeight: CGFloat = 44

    /// The room the clear button takes in the field, as iOS's: its tap
    /// target is larger (``M3ETapTarget``).
    static let clearButtonSize: CGFloat = 28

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

/// The search field's ground: a Liquid Glass capsule, as iOS's search bar,
/// that answers a touch unless the field is disabled.
private struct ShellSearchBackground: ViewModifier {
    let isInteractive: Bool

    func body(content: Content) -> some View {
        content.glassEffect(.regular.interactive(isInteractive), in: .capsule)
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
