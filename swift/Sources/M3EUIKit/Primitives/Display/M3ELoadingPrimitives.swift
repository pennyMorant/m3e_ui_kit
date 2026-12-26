import SwiftUI

/// A placeholder block that pulses while its content loads: the other kits'
/// `M3EPulseBox`.
///
/// On iOS it is drawn as iOS draws a redacted placeholder: a block of the
/// system's secondary fill with continuous corners, as wide as it is given.
/// Its opacity pulses between 55% and 100%, 1.2 seconds each way, as in the
/// other kits; under Reduce Motion it holds still at 85%. VoiceOver skips
/// it.
public struct M3EPulseBox: View {
    private let height: CGFloat
    private let cornerRadius: CGFloat

    /// A pulsing placeholder.
    ///
    /// - Parameters:
    ///   - height: the block's height; it is as wide as it is given.
    ///   - cornerRadius: the radius of its continuous corners;
    ///     ``M3ERadius/tile`` (18) by default.
    public init(height: CGFloat, cornerRadius: CGFloat = M3ERadius.tile) {
        self.height = height
        self.cornerRadius = cornerRadius
    }

    public var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(.fill.secondary)
            .frame(height: height)
            .frame(maxWidth: .infinity)
            .modifier(PulseModifier())
            .accessibilityHidden(true)
    }
}

/// A whole page of pulsing placeholders while it loads: the other kits'
/// `M3EPageSkeleton`.
///
/// From the top: a hero card, a row of two metric tiles and two list rows,
/// in ``M3EPulseBox``es, so it pulses, and holds still, as they do. It fills
/// the space it is given, from the top, inset 16 points at the sides and 12
/// at the top and bottom. The blocks are 148, 92 and 68 points high at the
/// standard text size and grow with Dynamic Type, as the content they stand
/// for does.
///
/// VoiceOver reads the whole skeleton as one indeterminate progress
/// indicator, as iOS's activity indicator, named "In progress" (进行中,
/// 處理中) in the reader's language; the other kits' skeleton is one
/// indeterminate progress indicator to TalkBack too. Its blocks are not
/// read. For a name of the app's own, such as "Loading transactions" or
/// "In progress" in another language, apply `.accessibilityLabel(_:)` to
/// the skeleton.
public struct M3EPageSkeleton: View {
    @Environment(\.locale) private var locale
    @ScaledMetric(relativeTo: .body) private var heroHeight: CGFloat = 148
    @ScaledMetric(relativeTo: .body) private var tileHeight: CGFloat = 92
    @ScaledMetric(relativeTo: .body) private var rowHeight: CGFloat = 68

    /// A page skeleton.
    public init() {}

    public var body: some View {
        VStack(spacing: 14) {
            M3EPulseBox(height: heroHeight, cornerRadius: M3ERadius.card)
            HStack(spacing: 12) {
                M3EPulseBox(height: tileHeight, cornerRadius: M3ERadius.card)
                M3EPulseBox(height: tileHeight, cornerRadius: M3ERadius.card)
            }
            M3EPulseBox(height: rowHeight, cornerRadius: M3ERadius.tile)
            M3EPulseBox(height: rowHeight, cornerRadius: M3ERadius.tile)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        // From the top, whatever its height: at large text sizes the blocks
        // run past the bottom rather than push the top under the status bar.
        .frame(maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .top)
        .accessibilityRepresentation {
            ProgressView()
        }
        .accessibilityLabel(Text(M3EString.inProgress.forLocale(locale)))
    }
}

/// The app's loading screen, for a cold start or any app-wide wait: the
/// other kits' `M3EAppLoadingScreen`.
///
/// It fills the screen with the system background. In its middle is the
/// app's symbol, white on a 68-point square in the tint with 24-point
/// continuous corners, as an app icon is drawn, pulsing as
/// ``M3EPulseBox`` does; 16 points under it, iOS's large activity
/// indicator, where the other kits draw Material's loading indicator.
/// VoiceOver reads the indicator ("In progress"); the symbol is decorative.
public struct M3EAppLoadingScreen: View {
    private let systemImage: String
    @Environment(\.m3eTabActive) private var tabActive

    /// A loading screen.
    ///
    /// - Parameter systemImage: the app's SF Symbol, in the badge; a shield
    ///   by default, as in the other kits.
    public init(systemImage: String = "shield.fill") {
        self.systemImage = systemImage
    }

    public var body: some View {
        VStack(spacing: 16) {
            Image(systemName: systemImage)
                .font(.system(size: 32, weight: .medium))
                .foregroundStyle(.white)
                .frame(width: 68, height: 68)
                .background(.tint, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .modifier(PulseModifier())
                .accessibilityHidden(true)
            // In a tab out of sight, the same space without the spinner, as
            // in the other kits.
            if tabActive {
                ProgressView()
                    .progressViewStyle(.circular)
                    .controlSize(.large)
            } else {
                ProgressView()
                    .progressViewStyle(.circular)
                    .controlSize(.large)
                    .hidden()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.background)
    }
}

/// The pulse of the kit's placeholders.
enum DisplayPulse {
    /// The faintest the pulse gets.
    static let lowOpacity = 0.55

    /// The strongest the pulse gets.
    static let highOpacity = 1.0

    /// The opacity under Reduce Motion, which holds still.
    static let stillOpacity = 0.85

    /// One way of the pulse, faint to strong or back: 1.2 seconds, easing
    /// in and out.
    static let halfCycle = Animation.easeInOut(duration: 1.2)
}

/// Pulses the opacity of what it modifies, or holds it still under Reduce
/// Motion.
private struct PulseModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.m3eTabActive) private var tabActive

    func body(content: Content) -> some View {
        // Still under Reduce Motion, and in a tab out of sight, as in the
        // other kits.
        if reduceMotion || !tabActive {
            content.opacity(DisplayPulse.stillOpacity)
        } else {
            content.phaseAnimator([DisplayPulse.lowOpacity, DisplayPulse.highOpacity]) { view, opacity in
                view.opacity(opacity)
            } animation: { _ in
                DisplayPulse.halfCycle
            }
        }
    }
}

#Preview("Skeleton") {
    M3EPageSkeleton()
        .m3eTheme()
}

#Preview("Skeleton, dark") {
    M3EPageSkeleton()
        .m3eTheme(themeMode: .dark)
}

#Preview("Pulse box") {
    VStack(spacing: 12) {
        M3EPulseBox(height: 44)
        M3EPulseBox(height: 20, cornerRadius: M3ERadius.control)
            .frame(width: 160)
    }
    .padding()
    .m3eTheme()
}

#Preview("Loading screen") {
    M3EAppLoadingScreen()
        .m3eTheme()
}

#Preview("Loading screen, dark") {
    M3EAppLoadingScreen(systemImage: "book.closed.fill")
        .m3eTheme(themeMode: .dark)
}
