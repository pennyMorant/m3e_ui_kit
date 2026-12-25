import SwiftUI

/// The kit's corner radii, the same as the Flutter and KMP kits'
/// `M3ERadius`, drawn with iOS's continuous corners.
public enum M3ERadius {
    /// A dialog or sheet: 28.
    public static let dialog = CGFloat(M3ETokens.radiusDpDialog)
    /// A card: 24.
    public static let card = CGFloat(M3ETokens.radiusDpCard)
    /// A tile in a grid: 18.
    public static let tile = CGFloat(M3ETokens.radiusDpTile)
    /// A card inside a card: 16.
    public static let subCard = CGFloat(M3ETokens.radiusDpSubCard)
    /// A control such as a field: 12.
    public static let control = CGFloat(M3ETokens.radiusDpControl)

    /// A card's shape.
    public static let cardShape = RoundedRectangle(cornerRadius: card, style: .continuous)
    /// A tile's shape.
    public static let tileShape = RoundedRectangle(cornerRadius: tile, style: .continuous)
    /// A sub-card's shape.
    public static let subCardShape = RoundedRectangle(cornerRadius: subCard, style: .continuous)
    /// A control's shape.
    public static let controlShape = RoundedRectangle(cornerRadius: control, style: .continuous)
}
