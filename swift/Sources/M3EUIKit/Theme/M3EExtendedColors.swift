import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// The kit's colours beyond the system's: the same roles as the Flutter and
/// KMP kits' `M3EExtendedColors`, in iOS's semantic colours and the theme's
/// tint. Each adapts to light and dark by itself, as iOS's colours do.
///
/// Read them from the environment: `@Environment(\.m3eColors)`.
public struct M3EExtendedColors: Sendable {
    /// The theme's tint, from which the brand roles are made.
    public let brand: Color

    /// Makes the roles from `brand`.
    public init(brand: Color) {
        self.brand = brand
    }

    /// A page's background: the grouped background behind inset cards.
    public var scaffoldBg: Color { .platform(ios: .systemGroupedBackground, mac: .windowBackgroundColor) }

    /// The navigation's background where it is not a material: the page's.
    public var navigationBg: Color { scaffoldBg }

    /// A card on the page.
    public var cardColor: Color {
        .platform(ios: .secondarySystemGroupedBackground, mac: .controlBackgroundColor)
    }

    /// A card washed with the brand colour.
    public var tintedCardColor: Color { brand.opacity(0.12) }

    /// A surface inset in a card: a field, a well.
    public var insetSurfaceColor: Color {
        .platform(ios: .tertiarySystemGroupedBackground, mac: .underPageBackgroundColor)
    }

    /// The brand-coloured hero card.
    public var heroSurface: Color { brand }

    /// Text and icons on ``heroSurface``.
    public var onHeroSurface: Color { .white }

    /// A card that accents a figure in the brand colour.
    public var accentCardSurface: Color { brand.opacity(0.15) }

    /// Text and icons on ``accentCardSurface``.
    public var onAccentCardSurface: Color { brand }

    /// A hairline: iOS's separator.
    public var subtleOutline: Color { .platform(ios: .separator, mac: .separatorColor) }

    /// A loss or a warning: iOS's red.
    public var negativeAccent: Color { .red }

    /// Text and icons on ``negativeAccent``.
    public var onNegativeAccent: Color { .white }

    /// A background washed with ``negativeAccent``.
    public var negativeWash: Color { Color.red.opacity(0.12) }

    /// A track under a negative bar or ring.
    public var negativeTrack: Color { Color.red.opacity(0.25) }

    /// The accent of a figure of `tone`: the tint, iOS's green, indigo or a
    /// secondary label, where the other kits use the scheme's primary,
    /// tertiary, secondary and on-surface-variant.
    public func accent(_ tone: M3EMetricTone) -> Color {
        switch tone {
        case .primary: brand
        case .positive: .green
        case .secondary: .indigo
        case .neutral: .secondary
        }
    }
}

/// The accent of a figure: the same tones as the other kits'.
public enum M3EMetricTone: Sendable, CaseIterable {
    /// The brand's.
    case primary
    /// A gain.
    case positive
    /// A second series beside the brand's.
    case secondary
    /// No emphasis.
    case neutral
}

// Each role names its iOS colour and the Mac colour that stands in for it
// when the kit is built for a Mac, for its tests.
extension Color {
    #if canImport(UIKit)
    fileprivate static func platform(ios: UIColor, mac: MacColorName) -> Color { Color(uiColor: ios) }
    #elseif canImport(AppKit)
    fileprivate static func platform(ios: IOSColorName, mac: NSColor) -> Color { Color(nsColor: mac) }
    #endif
}

#if canImport(UIKit)
/// The Mac's colour a role takes when the kit is built for a Mac (for its
/// tests); unused on iOS.
fileprivate enum MacColorName {
    case windowBackgroundColor, controlBackgroundColor, underPageBackgroundColor, separatorColor
}
#elseif canImport(AppKit)
/// The iOS colour a role takes on iOS; on a Mac its stand-in is used.
fileprivate enum IOSColorName {
    case systemGroupedBackground, secondarySystemGroupedBackground, tertiarySystemGroupedBackground, separator
}
#endif
