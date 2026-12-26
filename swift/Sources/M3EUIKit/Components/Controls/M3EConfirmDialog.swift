import SwiftUI

extension View {
    /// Asks the user to confirm an action, in an alert: the kit's
    /// `M3EConfirmDialog`, presented as SwiftUI presents its alerts.
    ///
    /// On iOS it is iOS's own alert: the title, the message, a cancel button
    /// and the confirming one. The confirming button takes the destructive
    /// role (red) when `isDestructive`, and otherwise the confirm role that
    /// makes it the alert's prominent button. The
    /// other kits draw a Material dialog with full-pill buttons and an
    /// optional icon in a tonal circle; an iOS alert has no icon, so there
    /// is none here.
    ///
    /// Either button closes the alert by itself, setting `isPresented` to
    /// false, as iOS's alerts do; the other kits leave closing to the app.
    /// Confirming plays a medium impact when `isDestructive` and a light one
    /// otherwise, then calls `action`; cancelling plays a selection tick,
    /// then calls `onCancel`.
    ///
    /// An iOS alert does not close on a tap outside it, as the other kits'
    /// dialog does, so its buttons are the only way out. A destructive
    /// alert therefore always has its cancel button, whatever
    /// `showsCancelButton` says, so that no one is made to destroy
    /// something to get out; an alert without one closes only by
    /// confirming.
    ///
    /// ```swift
    /// .m3eConfirmDialog("Delete this budget?", isPresented: $isAsking,
    ///                   confirmTitle: "Delete", isDestructive: true) {
    ///     deleteBudget()
    /// } message: {
    ///     Text("Its history is deleted with it.")
    /// }
    /// ```
    ///
    /// - Parameters:
    ///   - titleKey: the alert's title.
    ///   - isPresented: whether the alert shows; the alert sets it to false
    ///     as it closes.
    ///   - confirmTitle: the confirming button's title.
    ///   - isDestructive: whether confirming destroys something: the button
    ///     is then destructive, and its haptic medium rather than light.
    ///   - cancelTitle: the cancel button's title; by default the kit's own
    ///     "Cancel", in English or in Chinese ("取消") as the environment's
    ///     locale says. Pass the app's own for other languages.
    ///   - showsCancelButton: whether the alert has a cancel button; true by
    ///     default. Not used when `isDestructive`: the cancel button is
    ///     then always there. Without it, confirming is the only way to
    ///     close the alert.
    ///   - onCancel: called when the cancel button is tapped, after a
    ///     selection tick.
    ///   - action: what confirming does, called after the haptic.
    ///   - message: the alert's message, a `Text`.
    public func m3eConfirmDialog<Message: View>(
        _ titleKey: LocalizedStringKey,
        isPresented: Binding<Bool>,
        confirmTitle: LocalizedStringKey,
        isDestructive: Bool = false,
        cancelTitle: LocalizedStringKey? = nil,
        showsCancelButton: Bool = true,
        onCancel: (() -> Void)? = nil,
        action: @escaping () -> Void,
        @ViewBuilder message: () -> Message
    ) -> some View {
        modifier(ControlsConfirmDialogModifier(
            title: Text(titleKey),
            isPresented: isPresented,
            confirmTitle: confirmTitle,
            isDestructive: isDestructive,
            cancelTitle: cancelTitle,
            showsCancelButton: showsCancelButton,
            onCancel: onCancel,
            action: action,
            message: message()
        ))
    }

    /// Asks the user to confirm an action, in an alert whose title is shown
    /// as it is, not localized. Otherwise as
    /// ``SwiftUICore/View/m3eConfirmDialog(_:isPresented:confirmTitle:isDestructive:cancelTitle:showsCancelButton:onCancel:action:message:)``
    /// with a localized title.
    ///
    /// - Parameters:
    ///   - title: the alert's title.
    ///   - isPresented: whether the alert shows; the alert sets it to false
    ///     as it closes.
    ///   - confirmTitle: the confirming button's title.
    ///   - isDestructive: whether confirming destroys something: the button
    ///     is then destructive, and its haptic medium rather than light.
    ///   - cancelTitle: the cancel button's title; by default the kit's own
    ///     "Cancel", in English or in Chinese ("取消") as the environment's
    ///     locale says. Pass the app's own for other languages.
    ///   - showsCancelButton: whether the alert has a cancel button; true by
    ///     default. Not used when `isDestructive`: the cancel button is
    ///     then always there. Without it, confirming is the only way to
    ///     close the alert.
    ///   - onCancel: called when the cancel button is tapped, after a
    ///     selection tick.
    ///   - action: what confirming does, called after the haptic.
    ///   - message: the alert's message, a `Text`.
    @_disfavoredOverload
    public func m3eConfirmDialog<S: StringProtocol, Message: View>(
        _ title: S,
        isPresented: Binding<Bool>,
        confirmTitle: LocalizedStringKey,
        isDestructive: Bool = false,
        cancelTitle: LocalizedStringKey? = nil,
        showsCancelButton: Bool = true,
        onCancel: (() -> Void)? = nil,
        action: @escaping () -> Void,
        @ViewBuilder message: () -> Message
    ) -> some View {
        modifier(ControlsConfirmDialogModifier(
            title: Text(title),
            isPresented: isPresented,
            confirmTitle: confirmTitle,
            isDestructive: isDestructive,
            cancelTitle: cancelTitle,
            showsCancelButton: showsCancelButton,
            onCancel: onCancel,
            action: action,
            message: message()
        ))
    }
}

/// The confirm dialog's buttons, apart from the alert.
enum ControlsConfirmDialog {
    /// The confirming button's role: destructive when it destroys
    /// something; otherwise the confirm role, which makes it the alert's
    /// prominent button.
    static func confirmRole(isDestructive: Bool) -> ButtonRole {
        isDestructive ? .destructive : .confirm
    }

    /// Whether the alert has its cancel button: always when confirming
    /// destroys something, and otherwise as `requested`. An iOS alert does
    /// not close on a tap outside it, so without the cancel button the
    /// only way out of a destructive one would be to destroy.
    static func showsCancelButton(_ requested: Bool, isDestructive: Bool) -> Bool {
        requested || isDestructive
    }
}

private struct ControlsConfirmDialogModifier<Message: View>: ViewModifier {
    let title: Text
    @Binding var isPresented: Bool
    let confirmTitle: LocalizedStringKey
    let isDestructive: Bool
    let cancelTitle: LocalizedStringKey?
    let showsCancelButton: Bool
    let onCancel: (() -> Void)?
    let action: () -> Void
    let message: Message

    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content.alert(title, isPresented: $isPresented) {
            if ControlsConfirmDialog.showsCancelButton(showsCancelButton, isDestructive: isDestructive) {
                Button(role: .cancel) {
                    ControlsInteraction.dialogCancel(haptics: .shared, action: onCancel)
                } label: {
                    cancelTitle.map { Text($0) } ?? Text(verbatim: ControlsLabels.cancel(locale))
                }
            }
            Button(role: ControlsConfirmDialog.confirmRole(isDestructive: isDestructive)) {
                ControlsInteraction.dialogConfirm(isDestructive: isDestructive, haptics: .shared, action: action)
            } label: {
                Text(confirmTitle)
            }
        } message: {
            message
        }
    }
}

#Preview("Confirm dialog") {
    @Previewable @State var isAsking = true
    @Previewable @State var isAskingToDelete = false
    VStack(spacing: 16) {
        Button("Archive") { isAsking = true }
        Button("Delete", role: .destructive) { isAskingToDelete = true }
    }
    .m3eConfirmDialog("Archive this budget?", isPresented: $isAsking, confirmTitle: "Archive") {
    } message: {
        Text("You can restore it from Settings.")
    }
    .m3eConfirmDialog(
        "Delete this budget?",
        isPresented: $isAskingToDelete,
        confirmTitle: "Delete",
        isDestructive: true
    ) {
    } message: {
        Text("Its history is deleted with it.")
    }
    .m3eTheme()
}
