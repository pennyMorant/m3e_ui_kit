import SwiftUI

/// A card that is a button and presses down slightly under the finger: the
/// other kits' `M3EPressableCard`.
///
/// While pressed it scales to 97.5% (the kit's press scale) and springs
/// back when let go, with no highlight, as in the other kits. A tap plays a
/// selection haptic, unless `enableHaptics` is false, then calls `action`.
/// Under Reduce Motion it does not scale.
///
/// On iOS the card is a continuous rounded rectangle, 24 points by default,
/// filled with the tint's wash (``M3EExtendedColors/tintedCardColor``) as in
/// the other kits. VoiceOver reads it as one button, its label made of the
/// content's text.
public struct M3EPressableCard<Content: View>: View {
    private let cornerRadius: CGFloat
    private let background: Color?
    private let padding: EdgeInsets
    private let enableHaptics: Bool
    private let action: () -> Void
    private let content: Content

    @Environment(\.m3eColors) private var colors

    /// A pressable card.
    ///
    /// - Parameters:
    ///   - cornerRadius: the radius of the card's continuous corners, which
    ///     also clip its content; ``M3ERadius/card`` (24) by default.
    ///   - background: the card's colour; the tint's wash
    ///     (``M3EExtendedColors/tintedCardColor``) by default.
    ///   - padding: the space between the card's edges and its content; none
    ///     by default. It is part of the card, so it takes taps.
    ///   - enableHaptics: whether a tap plays the card's selection haptic;
    ///     ``M3EHaptics/isEnabled`` silences the whole kit instead.
    ///   - action: what a tap does, after the selection haptic.
    ///   - content: the card's content.
    public init(
        cornerRadius: CGFloat = M3ERadius.card,
        background: Color? = nil,
        padding: EdgeInsets = EdgeInsets(),
        enableHaptics: Bool = true,
        action: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.background = background
        self.padding = padding
        self.enableHaptics = enableHaptics
        self.action = action
        self.content = content()
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        Button {
            DisplayPress.tap(haptics: enableHaptics ? M3EHaptics.shared : nil, action: action)
        } label: {
            content
                .padding(padding)
                .background(background ?? colors.tintedCardColor, in: shape)
                .clipShape(shape)
                .contentShape(shape)
                .m3eHoverHighlight(in: shape)
        }
        .buttonStyle(PressDownStyle())
    }
}

/// The press of ``M3EPressableCard``: its scale, its spring and its tap.
enum DisplayPress {
    /// The scale while pressed: the kit's press scale, 0.975.
    static let pressedScale = CGFloat(M3ETokens.motionPressScale)

    /// The spring down and back: iOS's snappy spring, about as quick as the
    /// other kits' press, which runs on the theme's fast spatial spring.
    static let spring = Animation.snappy(duration: 0.22)

    /// The card's scale: ``pressedScale`` while pressed, unless Reduce Motion
    /// is on.
    static func scale(isPressed: Bool, reduceMotion: Bool) -> CGFloat {
        isPressed && !reduceMotion ? pressedScale : 1
    }

    /// A tap: a selection haptic, if it has `haptics`, then `action`.
    @MainActor
    static func tap(haptics: M3EHaptics?, action: () -> Void) {
        haptics?.selectionClick()
        action()
    }
}

/// Scales the card down while it is pressed, with no highlight.
private struct PressDownStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        PressDownBody(configuration: configuration)
    }
}

private struct PressDownBody: View {
    let configuration: ButtonStyleConfiguration
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        configuration.label
            .scaleEffect(DisplayPress.scale(isPressed: configuration.isPressed, reduceMotion: reduceMotion))
            .animation(reduceMotion ? nil : DisplayPress.spring, value: configuration.isPressed)
    }
}

#Preview {
    VStack(spacing: 16) {
        M3EPressableCard(action: {}) {
            Label("Monthly budget", systemImage: "chart.pie.fill")
                .font(M3ETypography.standard.cardTitle)
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        M3EPressableCard(cornerRadius: M3ERadius.tile, background: .orange.opacity(0.15), action: {}) {
            Text("A tile")
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    .padding()
    .m3eTheme()
}
