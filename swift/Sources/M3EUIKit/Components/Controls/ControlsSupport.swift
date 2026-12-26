import SwiftUI

/// What the controls and state cards do when tapped, apart from what they
/// draw: which haptic plays, and what changes. The views call these with
/// ``M3EHaptics/shared``; the tests call them with haptics that record what
/// they play.
@MainActor
enum ControlsInteraction {
    /// A tap on ``M3EConfirmButton``: a light impact, then `action`; nothing
    /// while it is loading.
    static func confirm(isLoading: Bool, haptics: M3EHaptics, action: () -> Void) {
        guard !isLoading else { return }
        haptics.lightImpact()
        action()
    }

    /// A tap on a state card's action or retry button: a light impact, as
    /// the kit's other buttons play, then `action`.
    static func cardAction(haptics: M3EHaptics, action: () -> Void) {
        haptics.lightImpact()
        action()
    }

    /// The confirming button of ``SwiftUICore/View/m3eConfirmDialog(_:isPresented:confirmTitle:isDestructive:cancelTitle:showsCancelButton:onCancel:action:message:)``:
    /// a medium impact when it destroys something, a light one otherwise.
    static func dialogConfirm(isDestructive: Bool, haptics: M3EHaptics, action: () -> Void) {
        if isDestructive {
            haptics.mediumImpact()
        } else {
            haptics.lightImpact()
        }
        action()
    }

    /// The cancel button of the confirm dialog: a selection tick, then
    /// `action` if there is one.
    static func dialogCancel(haptics: M3EHaptics, action: (() -> Void)?) {
        haptics.selectionClick()
        action?()
    }

    /// A tap on a segment of ``M3EPillSegmentedControl``. A segment not yet
    /// selected becomes the selection, after a selection tick; a tap on the
    /// selected one does nothing. Returns whether the selection changed.
    @discardableResult
    static func segmentTap<Value: Equatable>(
        _ tapped: Value,
        selection: inout Value,
        haptics: M3EHaptics
    ) -> Bool {
        guard tapped != selection else { return false }
        haptics.selectionClick()
        selection = tapped
        return true
    }

    /// A tap on a ``M3ESelectablePillChip``. Not selected: a selection tick
    /// (unless the chip's haptics are off), then `select`. Selected:
    /// `reselect`, with no haptic, or nothing.
    static func pillTap(
        isSelected: Bool,
        enableHaptics: Bool,
        haptics: M3EHaptics,
        select: () -> Void,
        reselect: (() -> Void)?
    ) {
        if isSelected {
            reselect?()
        } else {
            if enableHaptics { haptics.selectionClick() }
            select()
        }
    }

    /// A tap on the row of ``M3EExpandablePillTile``: a selection tick
    /// (unless the tile's haptics are off), then it opens or closes.
    static func tileToggle(isExpanded: inout Bool, enableHaptics: Bool, haptics: M3EHaptics) {
        if enableHaptics { haptics.selectionClick() }
        isExpanded.toggle()
    }

    /// The selection the open tile gives its pill group: a pick sets
    /// `selection` and closes the tile. (The group plays the pick's tick;
    /// tapping the current choice closes the tile through the group's
    /// `onReselect`, silently.)
    static func tileChoice<Value>(selection: Binding<Value>, isExpanded: Binding<Bool>) -> Binding<Value> {
        Binding(
            get: { selection.wrappedValue },
            set: { picked in
                selection.wrappedValue = picked
                isExpanded.wrappedValue = false
            }
        )
    }
}

/// The labels the controls take from the kit's own table, when the app
/// passes none.
enum ControlsLabels {
    /// The retry button's label of the error cards.
    static func retry(_ locale: Locale) -> String { M3EString.retry.forLocale(locale) }

    /// The cancel button's label of the confirm dialog.
    static func cancel(_ locale: Locale) -> String { M3EString.cancel.forLocale(locale) }
}

/// The controls' motion in iOS's own springs, about as quick as the other
/// kits' springs from Material's motion scheme.
enum ControlsMotion {
    /// The segmented control's selection sliding to another segment: a
    /// snappy spring over the kit's segment morph time.
    static let segment = Animation.snappy(duration: Double(M3ETokens.motionSegmentMorphMs) / 1000)

    /// A pill's colours changing as it is selected: a smooth spring, as
    /// colours in the other kits never overshoot.
    static let pill = Animation.smooth(duration: 0.16)

    /// The expandable tile opening and closing.
    static let tile = Animation.smooth(duration: 0.24)

    /// `animation`, or none under Reduce Motion, so the change is immediate.
    static func animation(_ animation: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : animation
    }
}

/// iOS's tinted look, as a tinted button draws it: the tint at low opacity
/// under a label in the tint. In dark mode the label is the primary label
/// colour over a deeper wash instead, to stay legible whatever the tint.
/// The brand tint's dark-mode shade (`#4796A9`, see
/// ``M3ETheme/brandColor``) reads at 5.0:1 straight on a dark card, but on
/// its own wash over that card only at about 4:1, short of the 4.5:1 text
/// needs; and an app's own tint may have no lighter shade for dark mode.
enum ControlsTinted {
    /// The wash under the label.
    static func fill(_ scheme: ColorScheme) -> AnyShapeStyle {
        AnyShapeStyle(.tint.opacity(scheme == .dark ? 0.4 : 0.16))
    }

    /// The label's colour.
    static func label(_ scheme: ColorScheme) -> AnyShapeStyle {
        scheme == .dark ? AnyShapeStyle(.primary) : AnyShapeStyle(.tint)
    }
}

extension View {
    /// A prominent button: Liquid Glass in the tint.
    func controlsProminentButtonStyle() -> some View {
        buttonStyle(.glassProminent)
    }
}

/// A row that highlights while pressed, as a table cell does, instead of
/// dimming its content.
struct ControlsRowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background {
                if configuration.isPressed {
                    Rectangle().fill(.fill.secondary)
                }
            }
            .m3eHoverHighlight()
    }
}
