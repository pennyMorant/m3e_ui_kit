import SwiftUI

/// The round add button that floats over a page's content: the other kits'
/// `M3EAddFab`, drawn as a round Liquid Glass button in the theme's tint on
/// iOS 26 and later, and before as a tinted circle with a soft shadow.
///
/// Place it over the content at the bottom trailing corner:
///
/// ```swift
/// content.overlay(alignment: .bottomTrailing) {
///     M3EAddFab("New entry") { isAdding = true }
///         .padding()
/// }
/// ```
///
/// - It is 64 points across, as the other kits' FAB, beside the tab bar,
///   with a white SF Symbol (a plus by default).
/// - A tap plays a light haptic, then `action`.
/// - While `isExpanded`, the symbol is turned 45 degrees (a plus becomes a
///   cross); each change of `isExpanded` plays a pop from 93% that
///   overshoots, as in the other kits. Under Reduce Motion it turns at once,
///   without the pop.
/// - Pressed, the glass reacts to the touch as iOS's glass buttons do;
///   before iOS 26 it shrinks to 93%, as the other kits' does.
/// - Disabled (`.disabled(true)`), it is drawn at half opacity and VoiceOver
///   hears that it is dimmed.
/// - VoiceOver hears a button named `title`. The other kits show the name as
///   a tooltip on a long press; on iOS the large content viewer shows it
///   when the button is long-pressed at accessibility text sizes, and a
///   pointer hovering over it on iPad shows it as help.
public struct M3EAddFab: View {
    private let title: Text
    private let systemImage: String
    private let isExpanded: Bool
    private let size: CGFloat
    private let tint: Color?
    private let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.m3eColors) private var colors

    /// A round add button named by a localized string key.
    ///
    /// - Parameters:
    ///   - titleKey: the button's name for VoiceOver, the large content
    ///     viewer and pointer help, looked up in the app's strings.
    ///   - systemImage: the SF Symbol on the button; a plus by default.
    ///   - isExpanded: whether what the button opens is open: the symbol
    ///     turns 45 degrees.
    ///   - size: the button's diameter, 64 points by default.
    ///   - tint: the button's colour; the theme's tint by default.
    ///   - action: called when the button is tapped, after a light haptic.
    public init(
        _ titleKey: LocalizedStringKey,
        systemImage: String = "plus",
        isExpanded: Bool = false,
        size: CGFloat = 64,
        tint: Color? = nil,
        action: @escaping () -> Void
    ) {
        self.init(title: Text(titleKey), systemImage: systemImage, isExpanded: isExpanded, size: size, tint: tint, action: action)
    }

    /// A round add button named by a string shown as it is, not localized.
    ///
    /// - Parameters:
    ///   - title: the button's name for VoiceOver, the large content viewer
    ///     and pointer help.
    ///   - systemImage: the SF Symbol on the button; a plus by default.
    ///   - isExpanded: whether what the button opens is open: the symbol
    ///     turns 45 degrees.
    ///   - size: the button's diameter, 64 points by default.
    ///   - tint: the button's colour; the theme's tint by default.
    ///   - action: called when the button is tapped, after a light haptic.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        systemImage: String = "plus",
        isExpanded: Bool = false,
        size: CGFloat = 64,
        tint: Color? = nil,
        action: @escaping () -> Void
    ) {
        self.init(title: Text(title), systemImage: systemImage, isExpanded: isExpanded, size: size, tint: tint, action: action)
    }

    private init(
        title: Text,
        systemImage: String,
        isExpanded: Bool,
        size: CGFloat,
        tint: Color?,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.isExpanded = isExpanded
        self.size = size
        self.tint = tint
        self.action = action
    }

    public var body: some View {
        Button {
            ShellFab.tap(haptics: .shared, action: action)
        } label: {
            Label {
                title
            } icon: {
                Image(systemName: systemImage)
                    .rotationEffect(.degrees(ShellFab.turn(isExpanded: isExpanded)))
                    .animation(reduceMotion ? nil : ShellFab.turnAnimation, value: isExpanded)
            }
            .labelStyle(.iconOnly)
        }
        .buttonStyle(ShellFabButtonStyle(size: size, tint: tint ?? colors.brand))
        .modifier(ShellFabPop(trigger: isExpanded, reduceMotion: reduceMotion))
        .help(title)
        .accessibilityShowsLargeContentViewer()
    }
}

/// An action of ``M3EExpandableFab``'s menu: the other kits'
/// `M3EFabAction`, with an SF Symbol for its icon.
public struct M3EFabAction {
    /// The action's name, in the menu and for VoiceOver.
    public var label: Text

    /// The SF Symbol beside the name.
    public var systemImage: String

    /// What the action does. It is called after a selection haptic, and the
    /// menu closes, as iOS's menus do (the other kits' menu stays open).
    public var action: () -> Void

    /// An action named by a localized string key.
    ///
    /// - Parameters:
    ///   - titleKey: the action's name, looked up in the app's strings.
    ///   - systemImage: the SF Symbol beside the name.
    ///   - action: what the action does.
    public init(_ titleKey: LocalizedStringKey, systemImage: String, action: @escaping () -> Void) {
        self.label = Text(titleKey)
        self.systemImage = systemImage
        self.action = action
    }

    /// An action named by a string shown as it is, not localized.
    ///
    /// - Parameters:
    ///   - title: the action's name.
    ///   - systemImage: the SF Symbol beside the name.
    ///   - action: what the action does.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, systemImage: String, action: @escaping () -> Void) {
        self.label = Text(title)
        self.systemImage = systemImage
        self.action = action
    }
}

/// The add button that opens a list of actions: the other kits'
/// `M3EExpandableFab`. On iOS it is the same round glass button as
/// ``M3EAddFab``, and its actions open in a menu that grows out of it, as
/// iOS's buttons with several actions do (a pull-down menu; on iOS 26 and
/// later the menu morphs out of the glass).
///
/// The other kits open their actions as labelled buttons stacked above the
/// FAB over a scrim, and turn the FAB into a close button. iOS's own answer
/// to one button with several actions is the menu, which brings what the
/// reader expects with it: a tap outside closes it, VoiceOver reads it as a
/// menu and closes it with the escape gesture, and a keyboard and a pointer
/// work in it. So the menu owns its open state: there is no `isExpanded` to
/// bind, and no close button, so the other kits' "Close actions" label has
/// no use here.
///
/// - It keeps the other kits' 16-point margins at the side and below, so put
///   it at the bottom trailing corner without margins of its own:
///   `content.overlay(alignment: .bottomTrailing) { M3EExpandableFab(...) }`.
/// - A tap plays a light haptic as the menu opens; picking an action plays
///   a selection haptic, then the action, and the menu closes.
/// - The actions are listed top to bottom in their order, wherever the menu
///   opens.
/// - VoiceOver hears a button named "Quick actions" (快捷操作) in the
///   reader's language, unless `label` names it.
public struct M3EExpandableFab: View {
    private let actions: [M3EFabAction]
    private let label: Text?
    private let tint: Color?

    @Environment(\.locale) private var locale
    @Environment(\.m3eColors) private var colors

    /// A round glass button that opens `actions` in a menu.
    ///
    /// - Parameters:
    ///   - actions: the menu's actions, top to bottom.
    ///   - label: the button's name for VoiceOver; "Quick actions" in the
    ///     reader's language by default (English, or simplified or
    ///     traditional Chinese; pass the app's own for other languages).
    ///   - tint: the button's colour; the theme's tint by default.
    public init(actions: [M3EFabAction], label: Text? = nil, tint: Color? = nil) {
        self.actions = actions
        self.label = label
        self.tint = tint
    }

    public var body: some View {
        let name = label ?? Text(M3EString.quickActions.forLocale(locale))
        Menu {
            ForEach(actions.indices, id: \.self) { index in
                let item = actions[index]
                Button {
                    ShellFab.pick(item, haptics: .shared)
                } label: {
                    Label {
                        item.label
                    } icon: {
                        Image(systemName: item.systemImage)
                    }
                }
            }
        } label: {
            Label {
                name
            } icon: {
                Image(systemName: "plus")
            }
            .labelStyle(.iconOnly)
        }
        .menuOrder(.fixed)
        .menuStyle(.button)
        .buttonStyle(ShellFabButtonStyle(size: ShellFab.size, tint: tint ?? colors.brand))
        .simultaneousGesture(TapGesture().onEnded { M3EHaptics.shared.lightImpact() })
        .accessibilityLabel(name)
        .accessibilityShowsLargeContentViewer()
        .padding(ShellFab.margin)
    }
}

// MARK: - Shared by the FABs

/// The FABs' sizes, motion and haptics.
enum ShellFab {
    /// The FAB's diameter: as tall as the other kits' floating bar.
    static let size: CGFloat = 64
    /// The expandable FAB's margins, Material's FAB margins in the other kits.
    static let margin: CGFloat = 16
    /// The scale the FAB pops from, and shrinks to while pressed before
    /// iOS 26.
    static let popScale: CGFloat = 0.93
    /// The symbol's size on a FAB of `size`: 24 points on 64.
    static func symbolSize(for size: CGFloat) -> CGFloat { size * 0.375 }
    /// The symbol's turn: 45 degrees while expanded.
    static func turn(isExpanded: Bool) -> Double { isExpanded ? 45 : 0 }
    /// The turn's motion: an iOS spring of the other kits' 240 ms, without a
    /// bounce.
    static let turnAnimation = Animation.spring(duration: 0.24, bounce: 0)

    /// The add button was tapped: a light haptic, then the action.
    @MainActor
    static func tap(haptics: M3EHaptics, action: () -> Void) {
        haptics.lightImpact()
        action()
    }

    /// An action of the menu was picked: a selection haptic, then the
    /// action.
    @MainActor
    static func pick(_ item: M3EFabAction, haptics: M3EHaptics) {
        haptics.selectionClick()
        item.action()
    }
}

/// The FAB's face: tinted Liquid Glass on iOS 26 and later; before, a
/// tinted circle with a shadow that shrinks while pressed.
struct ShellFabButtonStyle: ButtonStyle {
    let size: CGFloat
    let tint: Color

    func makeBody(configuration: Configuration) -> some View {
        ShellFabFace(label: configuration.label, isPressed: configuration.isPressed, size: size, tint: tint)
    }
}

private struct ShellFabFace<Label: View>: View {
    let label: Label
    let isPressed: Bool
    let size: CGFloat
    let tint: Color

    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let face = label
            .font(.system(size: ShellFab.symbolSize(for: size), weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .contentShape(Circle())
        Group {
            if #available(iOS 26.0, macOS 26.0, *) {
                face.glassEffect(.regular.tint(tint).interactive(), in: .circle)
            } else {
                face
                    .background(Circle().fill(tint))
                    .shadow(color: .black.opacity(0.18), radius: 8, y: 4)
                    .scaleEffect(isPressed ? ShellFab.popScale : 1)
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.09), value: isPressed)
            }
        }
        .opacity(isEnabled ? 1 : 0.5)
    }
}

/// The pop each change of `trigger` plays: from 93% to full size with a
/// bouncy spring, as the other kits' overshooting pop; nothing under
/// Reduce Motion.
private struct ShellFabPop: ViewModifier {
    let trigger: Bool
    let reduceMotion: Bool

    func body(content: Content) -> some View {
        if reduceMotion {
            content
        } else {
            content.keyframeAnimator(initialValue: 1.0, trigger: trigger) { view, scale in
                view.scaleEffect(scale)
            } keyframes: { _ in
                MoveKeyframe(ShellFab.popScale)
                SpringKeyframe(1.0, duration: 0.26, spring: .bouncy)
            }
        }
    }
}

#Preview("Add FAB") {
    @Previewable @State var isExpanded = false
    Color.clear
        .overlay(alignment: .bottomTrailing) {
            M3EAddFab("New entry", isExpanded: isExpanded) { isExpanded.toggle() }
                .padding()
        }
        .m3eTheme()
}

#Preview("Add FAB, dark and disabled") {
    HStack(spacing: 24) {
        M3EAddFab("New entry") {}
        M3EAddFab("New entry") {}.disabled(true)
    }
    .padding()
    .m3eTheme(themeMode: .dark)
}

#Preview("Expandable FAB") {
    List(0..<20, id: \.self) { Text(verbatim: "Row \($0)") }
        .overlay(alignment: .bottomTrailing) {
            M3EExpandableFab(actions: [
                M3EFabAction("Expense", systemImage: "minus.circle") {},
                M3EFabAction("Income", systemImage: "plus.circle") {},
                M3EFabAction("Transfer", systemImage: "arrow.left.arrow.right") {},
            ])
        }
        .m3eTheme()
}
