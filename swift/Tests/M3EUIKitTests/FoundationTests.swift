import Foundation
import SwiftUI
import Testing
@testable import M3EUIKit

@Suite("The kit's own labels")
struct StringsTests {
    @Test("English outside Chinese")
    func english() {
        #expect(M3EString.retry.forLocale(Locale(identifier: "en_US")) == "Retry")
        #expect(M3EString.retry.forLocale(Locale(identifier: "fr_FR")) == "Retry")
    }

    @Test("Simplified or traditional Chinese, by script, then region", arguments: [
        ("zh_CN", "重试"), ("zh", "重试"), ("zh-Hans", "重试"), ("zh-Hans-TW", "重试"),
        ("zh-Hant", "重試"), ("zh_TW", "重試"), ("zh_HK", "重試"), ("zh_MO", "重試"),
        ("zh-Hant-CN", "重試"),
    ])
    func chinese(identifier: String, expected: String) {
        #expect(M3EString.retry.forLocale(Locale(identifier: identifier)) == expected)
    }
}

@MainActor
@Suite("Haptics")
struct HapticsTests {
    final class Clock {
        var instant = ContinuousClock().now
        func advance(_ duration: Duration) { instant = instant.advanced(by: duration) }
    }

    @Test("A haptic within 55ms of the last is dropped")
    func throttle() {
        let clock = Clock()
        var played: [M3EHapticStyle] = []
        let haptics = M3EHaptics(now: { clock.instant }, play: { played.append($0) })
        haptics.selectionClick()
        clock.advance(.milliseconds(54))
        haptics.lightImpact()
        clock.advance(.milliseconds(1))
        haptics.mediumImpact()
        clock.advance(.milliseconds(100))
        haptics.heavyImpact()
        #expect(played == [.selection, .medium, .heavy])
    }

    @Test("Nothing plays while haptics are off")
    func disabled() {
        let clock = Clock()
        var played: [M3EHapticStyle] = []
        let haptics = M3EHaptics(now: { clock.instant }, play: { played.append($0) })
        haptics.isEnabled = false
        haptics.selectionClick()
        #expect(played.isEmpty)
        haptics.isEnabled = true
        haptics.selectionClick()
        #expect(played == [.selection])
    }
}

@Suite("Theme")
struct ThemeTests {
    @Test("The theme mode's colour scheme")
    func themeMode() {
        #expect(M3EThemeMode.system.colorScheme == nil)
        #expect(M3EThemeMode.light.colorScheme == .light)
        #expect(M3EThemeMode.dark.colorScheme == .dark)
    }

    @Test("The radii are the shared tokens")
    func radii() {
        #expect([M3ERadius.dialog, M3ERadius.card, M3ERadius.tile, M3ERadius.subCard, M3ERadius.control]
            == [28, 24, 18, 16, 12])
    }
}

@MainActor
@Suite("Icon badge")
struct IconBadgeTests {
    @Test("38 points at the standard size, larger with larger text")
    func size() throws {
        func rendered(_ size: DynamicTypeSize) throws -> CGSize {
            let renderer = ImageRenderer(content: M3EIconBadge(systemImage: "bell.fill")
                .environment(\.dynamicTypeSize, size))
            return try #require(renderer.cgImage).size(scale: renderer.scale)
        }
        #expect(try rendered(.large) == CGSize(width: 38, height: 38))
        #if os(iOS)
        // Dynamic Type scales only on iOS; the Mac has none.
        #expect(try rendered(.accessibility3).width > 38)
        #endif
    }
}

extension CGImage {
    func size(scale: CGFloat) -> CGSize {
        CGSize(width: CGFloat(width) / scale, height: CGFloat(height) / scale)
    }
}
