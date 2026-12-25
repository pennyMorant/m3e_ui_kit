import SwiftUI

/// Whether the app is light, dark, or follows the system: the same choice
/// as the Flutter and KMP kits' `M3EThemeMode`.
public enum M3EThemeMode: Sendable, CaseIterable {
    /// Light or dark as the system is.
    case system
    /// Always light.
    case light
    /// Always dark.
    case dark

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

/// The kit's theme on iOS: the M3E kits' structure in iOS's own style.
///
/// Where the Flutter and KMP kits build a Material colour scheme from the
/// brand colour, the SwiftUI kit keeps iOS's semantic colours — grouped
/// backgrounds, labels, separators, system red — and uses the brand colour
/// as the app's tint, as an iOS app's accent colour is used. Text takes
/// iOS's Dynamic Type styles, under the kit's names for what each text is
/// (``M3ETypography``).
///
/// Apply it once, at the root:
///
/// ```swift
/// ContentView()
///     .m3eTheme()                          // the brand tint, light or dark as the system is
/// ```
public enum M3ETheme {
    /// The kit's brand colour, the same seed as the other kits'
    /// (`#0B6C7E`): the default tint.
    public static let brandColor: Color = M3ETokens.brandSeedColor
}

extension View {
    /// Puts this view in the kit's theme: `tint` as its accent colour, the
    /// colour scheme `themeMode` asks for, and the kit's type roles and
    /// extended colours in its environment (``M3ETypography``,
    /// ``M3EExtendedColors``).
    ///
    /// - Parameters:
    ///   - themeMode: light, dark, or the system's.
    ///   - tint: the accent colour of controls, selections and the kit's
    ///     brand surfaces; the kit's brand colour by default.
    ///   - typography: the font of each of the kit's text roles.
    public func m3eTheme(
        themeMode: M3EThemeMode = .system,
        tint: Color = M3ETheme.brandColor,
        typography: M3ETypography = .standard
    ) -> some View {
        self
            .tint(tint)
            .preferredColorScheme(themeMode.colorScheme)
            .environment(\.m3eTypography, typography)
            .environment(\.m3eColors, M3EExtendedColors(brand: tint))
    }
}

extension EnvironmentValues {
    /// The font of each of the kit's text roles; ``M3ETypography/standard``
    /// unless ``SwiftUICore/View/m3eTheme(themeMode:tint:typography:)`` sets
    /// another.
    @Entry public var m3eTypography: M3ETypography = .standard

    /// The kit's colours beyond the system's, made from the theme's tint.
    @Entry public var m3eColors: M3EExtendedColors = M3EExtendedColors(brand: M3ETheme.brandColor)
}
