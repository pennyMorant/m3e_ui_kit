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
        ("zh_Hans", "重试"), ("zh_Hant", "重試"), ("zh_SG", "重试"),
        // An explicit script wins over the region.
        ("zh_Hans_TW", "重试"), ("zh_Hant_TW", "重試"), ("zh-Hans-US@rg=twzzzz", "重试"),
        // With no script, the region decides, its override (rg) first.
        ("zh_US@rg=twzzzz", "重試"), ("zh@rg=hkzzzz", "重試"), ("zh_CN@rg=mozzzz", "重試"),
        ("zh_US", "重试"),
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

@MainActor
@Suite("Brand colour")
struct BrandColorTests {
    static func resolved(_ color: Color, _ scheme: ColorScheme) -> Color.Resolved {
        var environment = EnvironmentValues()
        environment.colorScheme = scheme
        return color.resolve(in: environment)
    }

    /// WCAG's relative luminance, from linear components.
    static func luminance(_ c: Color.Resolved) -> Double {
        0.2126 * Double(c.linearRed) + 0.7152 * Double(c.linearGreen) + 0.0722 * Double(c.linearBlue)
    }

    static func contrast(_ a: Double, _ b: Double) -> Double {
        (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }

    @Test("The seed in light mode, tone 58 in dark")
    func adapts() {
        let light = Self.resolved(M3ETheme.brandColor, .light)
        let dark = Self.resolved(M3ETheme.brandColor, .dark)
        #expect(abs(Double(light.red) - 0x0B / 255.0) < 0.005)
        #expect(abs(Double(dark.red) - 0x47 / 255.0) < 0.005)
        #expect(abs(Double(dark.blue) - 0xA9 / 255.0) < 0.005)
    }

    @Test("Readable as text on its mode's cards, and under a white label")
    func contrast() {
        let light = Self.luminance(Self.resolved(M3ETheme.brandColor, .light))
        let dark = Self.luminance(Self.resolved(M3ETheme.brandColor, .dark))
        let darkCard = Self.luminance(Color.Resolved(red: 0x1C / 255, green: 0x1C / 255, blue: 0x1E / 255))
        #expect(Self.contrast(light, 1) >= 4.5)    // on white, and white on it
        #expect(Self.contrast(dark, darkCard) >= 4.5)
        #expect(Self.contrast(1, dark) >= 3)        // a white glyph or bold label
    }
}
