import Foundation
#if canImport(UIKit)
import UIKit
#endif

/// The strength of a haptic played by ``M3EHaptics/perform(_:)``, lightest
/// first: the same four as the Flutter and KMP kits, at the same moments.
/// On iOS each is one of UIKit's feedback generators, as the KMP kit's iOS
/// side plays them.
public enum M3EHapticStyle: CaseIterable, Sendable {
    /// A light tick for a change of selection: `UISelectionFeedbackGenerator`.
    case selection

    /// A light impact, for a confirming tap: a light
    /// `UIImpactFeedbackGenerator`.
    case light

    /// A medium impact, for a weightier action such as a destructive
    /// confirm: a medium `UIImpactFeedbackGenerator`.
    case medium

    /// A heavy impact: a heavy `UIImpactFeedbackGenerator`.
    case heavy
}

/// Plays the kit's haptics. The kit's components play theirs through
/// ``shared``; an app can too, so its own haptics share the kit's switch and
/// spacing.
///
/// Nothing plays while ``isEnabled`` is false, and a haptic that comes less
/// than ``minimumInterval`` after the last one played is dropped, as in the
/// Flutter kit, whose throttle is app-wide too. On a Mac nothing plays.
@MainActor
public final class M3EHaptics {
    /// The app's haptics.
    public static let shared = M3EHaptics()

    /// Whether the kit plays haptics; true by default. Read each time a
    /// haptic would play, so a change takes effect at once.
    public var isEnabled = true

    /// The shortest time between two haptics: 55 milliseconds.
    public static let minimumInterval: Duration = .milliseconds(M3ETokens.hapticsMinIntervalMs)

    private let now: () -> ContinuousClock.Instant
    private let play: (M3EHapticStyle) -> Void
    private var lastPlayed: ContinuousClock.Instant?

    /// The app's haptics, played by UIKit's feedback generators.
    convenience init() {
        let clock = ContinuousClock()
        self.init(now: { clock.now }, play: Self.playOnDevice)
    }

    /// Haptics with their own clock and player, for tests.
    init(
        now: @escaping () -> ContinuousClock.Instant,
        play: @escaping (M3EHapticStyle) -> Void
    ) {
        self.now = now
        self.play = play
    }

    /// Plays a haptic of `style`, unless haptics are off or the last one
    /// played less than ``minimumInterval`` ago.
    public func perform(_ style: M3EHapticStyle) {
        guard isEnabled else { return }
        let instant = now()
        if let lastPlayed, instant - lastPlayed < Self.minimumInterval { return }
        lastPlayed = instant
        play(style)
    }

    /// Plays ``M3EHapticStyle/selection``: a change of selection, a tap on a
    /// row or chip.
    public func selectionClick() { perform(.selection) }

    /// Plays ``M3EHapticStyle/light``: a confirming tap.
    public func lightImpact() { perform(.light) }

    /// Plays ``M3EHapticStyle/medium``: a weightier action, such as a
    /// destructive confirm.
    public func mediumImpact() { perform(.medium) }

    /// Plays ``M3EHapticStyle/heavy``.
    public func heavyImpact() { perform(.heavy) }

    private static func playOnDevice(_ style: M3EHapticStyle) {
        #if canImport(UIKit) && !os(watchOS)
        switch style {
        case .selection:
            UISelectionFeedbackGenerator().selectionChanged()
        case .light:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .medium:
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .heavy:
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        }
        #endif
    }
}
