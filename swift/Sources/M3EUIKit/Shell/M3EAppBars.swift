import SwiftUI

extension View {
    /// Gives this page the kit's top-level app bar, the other kits'
    /// `M3EShellAppBar`: on iOS, the navigation bar of the page's
    /// `NavigationStack` with a large title, its actions at the trailing
    /// end.
    ///
    /// Apply it to the root page of a `NavigationStack`. The large title
    /// shrinks into the bar as the page scrolls, as iOS's do; the other kits'
    /// bar keeps a one-line title in the page title style. On iOS 26 and
    /// later the bar's buttons sit on Liquid Glass.
    ///
    /// - Parameters:
    ///   - titleKey: the page's title, looked up in the app's strings.
    ///   - actions: the bar's buttons, at its trailing end; give each a
    ///     label, which VoiceOver reads (`Button("Add", systemImage: "plus")`).
    public func m3eShellAppBar<Actions: View>(
        _ titleKey: LocalizedStringKey,
        @ViewBuilder actions: () -> Actions
    ) -> some View {
        modifier(ShellAppBarModifier(title: Text(titleKey), actions: actions()))
    }

    /// Gives this page the kit's top-level app bar, without actions: a large
    /// title in the navigation bar, as `m3eShellAppBar(_:actions:)` draws it.
    ///
    /// - Parameter titleKey: the page's title, looked up in the app's
    ///   strings.
    public func m3eShellAppBar(_ titleKey: LocalizedStringKey) -> some View {
        modifier(ShellAppBarModifier<EmptyView>(title: Text(titleKey), actions: nil))
    }

    /// Gives this page the kit's top-level app bar, its title a string shown
    /// as it is: a large title in the navigation bar, its actions at the
    /// trailing end.
    ///
    /// - Parameters:
    ///   - title: the page's title, not localized.
    ///   - actions: the bar's buttons, at its trailing end.
    @_disfavoredOverload
    public func m3eShellAppBar<S: StringProtocol, Actions: View>(
        _ title: S,
        @ViewBuilder actions: () -> Actions
    ) -> some View {
        modifier(ShellAppBarModifier(title: Text(title), actions: actions()))
    }

    /// Gives this page the kit's top-level app bar, its title a string shown
    /// as it is, without actions.
    ///
    /// - Parameter title: the page's title, not localized.
    @_disfavoredOverload
    public func m3eShellAppBar<S: StringProtocol>(_ title: S) -> some View {
        modifier(ShellAppBarModifier<EmptyView>(title: Text(title), actions: nil))
    }

    /// Gives this pushed page the kit's secondary app bar, the other kits'
    /// `M3ESecondaryAppBar`: on iOS, the navigation bar with an inline,
    /// centred title, the back button at the leading end and the actions at
    /// the trailing end.
    ///
    /// The back button is the system's unless `onBack` is given: it goes
    /// back by itself, and the page can be swiped away from the leading edge,
    /// as on every iOS page. The other kits draw their own round back button,
    /// which plays a selection haptic; the system's plays none.
    ///
    /// - Parameters:
    ///   - titleKey: the page's title, looked up in the app's strings.
    ///   - showsBackButton: whether the bar has a back button.
    ///   - onBack: nil to keep the system's back button; otherwise the kit
    ///     draws a back chevron that plays a selection haptic and calls this
    ///     instead of going back, for a page that must confirm before it is
    ///     left. The swipe from the edge is lost then.
    ///   - backLabel: the drawn back button's name for VoiceOver:
    ///     "Back" (返回) in the reader's language by default.
    ///   - actions: the bar's buttons, at its trailing end.
    public func m3eSecondaryAppBar<Actions: View>(
        _ titleKey: LocalizedStringKey,
        showsBackButton: Bool = true,
        onBack: (() -> Void)? = nil,
        backLabel: Text? = nil,
        @ViewBuilder actions: () -> Actions
    ) -> some View {
        modifier(ShellSecondaryAppBarModifier(
            title: Text(titleKey),
            back: ShellBackButton(isShown: showsBackButton, action: onBack, label: backLabel),
            actions: actions()
        ))
    }

    /// Gives this pushed page the kit's secondary app bar, without actions:
    /// an inline title and a back button, as
    /// `m3eSecondaryAppBar(_:showsBackButton:onBack:backLabel:actions:)`
    /// draws them.
    ///
    /// - Parameters:
    ///   - titleKey: the page's title, looked up in the app's strings.
    ///   - showsBackButton: whether the bar has a back button.
    ///   - onBack: nil to keep the system's back button; otherwise called by
    ///     the kit's back chevron, after a selection haptic.
    ///   - backLabel: the drawn back button's name for VoiceOver.
    public func m3eSecondaryAppBar(
        _ titleKey: LocalizedStringKey,
        showsBackButton: Bool = true,
        onBack: (() -> Void)? = nil,
        backLabel: Text? = nil
    ) -> some View {
        modifier(ShellSecondaryAppBarModifier<EmptyView>(
            title: Text(titleKey),
            back: ShellBackButton(isShown: showsBackButton, action: onBack, label: backLabel),
            actions: nil
        ))
    }

    /// Gives this pushed page the kit's secondary app bar, its title a
    /// string shown as it is.
    ///
    /// - Parameters:
    ///   - title: the page's title, not localized.
    ///   - showsBackButton: whether the bar has a back button.
    ///   - onBack: nil to keep the system's back button; otherwise called by
    ///     the kit's back chevron, after a selection haptic.
    ///   - backLabel: the drawn back button's name for VoiceOver.
    ///   - actions: the bar's buttons, at its trailing end.
    @_disfavoredOverload
    public func m3eSecondaryAppBar<S: StringProtocol, Actions: View>(
        _ title: S,
        showsBackButton: Bool = true,
        onBack: (() -> Void)? = nil,
        backLabel: Text? = nil,
        @ViewBuilder actions: () -> Actions
    ) -> some View {
        modifier(ShellSecondaryAppBarModifier(
            title: Text(title),
            back: ShellBackButton(isShown: showsBackButton, action: onBack, label: backLabel),
            actions: actions()
        ))
    }

    /// Gives this pushed page the kit's secondary app bar, its title a
    /// string shown as it is, without actions.
    ///
    /// - Parameters:
    ///   - title: the page's title, not localized.
    ///   - showsBackButton: whether the bar has a back button.
    ///   - onBack: nil to keep the system's back button; otherwise called by
    ///     the kit's back chevron, after a selection haptic.
    ///   - backLabel: the drawn back button's name for VoiceOver.
    @_disfavoredOverload
    public func m3eSecondaryAppBar<S: StringProtocol>(
        _ title: S,
        showsBackButton: Bool = true,
        onBack: (() -> Void)? = nil,
        backLabel: Text? = nil
    ) -> some View {
        modifier(ShellSecondaryAppBarModifier<EmptyView>(
            title: Text(title),
            back: ShellBackButton(isShown: showsBackButton, action: onBack, label: backLabel),
            actions: nil
        ))
    }
}

/// The top-level bar: a large title and trailing actions.
private struct ShellAppBarModifier<Actions: View>: ViewModifier {
    let title: Text
    let actions: Actions?

    func body(content: Content) -> some View {
        content
            .navigationTitle(title)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .toolbar {
                if let actions {
                    ToolbarItemGroup(placement: .primaryAction) { actions }
                }
            }
    }
}

/// The secondary bar's back button: the system's, none, or the kit's
/// chevron calling `action`.
struct ShellBackButton {
    /// Whether the bar has a back button.
    let isShown: Bool
    /// What the kit's chevron does; nil for the system's back button.
    let action: (() -> Void)?
    /// The chevron's name for VoiceOver; the kit's "Back" when nil.
    let label: Text?

    /// Whether the system's back button is hidden: when there is none, or
    /// the kit draws its own.
    var hidesSystemButton: Bool { !isShown || action != nil }

    /// Whether the kit draws its own back chevron.
    var drawsOwnButton: Bool { isShown && action != nil }

    /// The chevron was tapped: a selection haptic, as the other kits' back
    /// button plays, then the action.
    @MainActor
    func tap(haptics: M3EHaptics) {
        haptics.selectionClick()
        action?()
    }
}

/// The secondary bar: an inline title, a back button, trailing actions.
private struct ShellSecondaryAppBarModifier<Actions: View>: ViewModifier {
    let title: Text
    let back: ShellBackButton
    let actions: Actions?

    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content
            .navigationTitle(title)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .navigationBarBackButtonHidden(back.hidesSystemButton)
            .toolbar {
                if back.drawsOwnButton {
                    ToolbarItem(placement: .navigation) {
                        Button {
                            back.tap(haptics: .shared)
                        } label: {
                            Label {
                                back.label ?? Text(M3EString.back.forLocale(locale))
                            } icon: {
                                Image(systemName: "chevron.backward")
                            }
                        }
                        .labelStyle(.iconOnly)
                    }
                }
                if let actions {
                    ToolbarItemGroup(placement: .primaryAction) { actions }
                }
            }
    }
}

#Preview("Shell app bar") {
    NavigationStack {
        List(0..<20, id: \.self) { Text(verbatim: "Row \($0)") }
            .m3eShellAppBar("Ledger") {
                Button("Add", systemImage: "plus") {}
            }
    }
    .m3eTheme()
}

#Preview("Secondary app bar") {
    NavigationStack {
        Text(verbatim: "Root")
            .navigationDestination(isPresented: .constant(true)) {
                List(0..<20, id: \.self) { Text(verbatim: "Row \($0)") }
                    .m3eSecondaryAppBar("Details") {
                        Button("Share", systemImage: "square.and.arrow.up") {}
                    }
            }
    }
    .m3eTheme()
}

#Preview("Secondary app bar, own back, dark") {
    NavigationStack {
        List(0..<20, id: \.self) { Text(verbatim: "Row \($0)") }
            .m3eSecondaryAppBar("Edit entry", onBack: {})
    }
    .m3eTheme(themeMode: .dark)
}
