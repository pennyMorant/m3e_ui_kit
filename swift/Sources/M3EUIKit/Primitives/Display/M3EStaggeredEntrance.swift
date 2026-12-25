import SwiftUI

/// Content that fades in and rises into place when it first appears, a
/// little after the item before it: the other kits' `M3EStaggeredEntrance`.
///
/// Wrap each item of a list or grid in one, with its position:
///
/// ```swift
/// ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
///     M3EStaggeredEntrance(index: index) { CardView(card) }
/// }
/// ```
///
/// The content waits `index` times `delayPerItem` (30 milliseconds, the
/// kit's stagger; items past the eighth wait as long as the eighth), then
/// fades in over 220 milliseconds while it rises 12 points with an iOS
/// spring. It plays once, the first time the content appears. Under Reduce
/// Motion the content is there at once, without moving.
public struct M3EStaggeredEntrance<Content: View>: View {
    private let index: Int
    private let delayPerItem: TimeInterval
    private let content: Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasEntered = false

    /// Content that enters after the items before it.
    ///
    /// - Parameters:
    ///   - index: the item's position in its list, from 0, which sets how
    ///     long it waits.
    ///   - delayPerItem: the wait added per position, in seconds; the kit's
    ///     stagger, 0.03, by default.
    ///   - content: the content that enters.
    public init(
        index: Int,
        delayPerItem: TimeInterval = 0.03,
        @ViewBuilder content: () -> Content
    ) {
        self.index = index
        self.delayPerItem = delayPerItem
        self.content = content()
    }

    public var body: some View {
        let isShown = hasEntered || reduceMotion
        let delay = DisplayStagger.delay(index: index, perItem: delayPerItem)
        content
            .animation(reduceMotion ? nil : DisplayStagger.rise.delay(delay)) {
                $0.offset(y: isShown ? 0 : DisplayStagger.riseDistance)
            }
            .animation(reduceMotion ? nil : DisplayStagger.fade.delay(delay)) {
                $0.opacity(isShown ? 1 : 0)
            }
            .onAppear { hasEntered = true }
    }
}

/// The timing of ``M3EStaggeredEntrance``.
enum DisplayStagger {
    /// The wait per position: the kit's stagger, 30 milliseconds, which
    /// ``M3EStaggeredEntrance``'s `delayPerItem` defaults to.
    static let defaultDelayPerItem = TimeInterval(M3ETokens.motionStaggerDelayMs) / 1000

    /// The last position that waits longer than the one before it.
    static let lastStaggeredIndex = 8

    /// How far the content rises.
    static let riseDistance: CGFloat = 12

    /// The fade: 220 milliseconds, easing out, as in the other kits.
    static let fade = Animation.timingCurve(M3ETokens.easingEaseOutCubic, duration: 0.22)

    /// The rise: an iOS spring that settles in about the other kits' 260
    /// milliseconds.
    static let rise = Animation.smooth(duration: 0.26)

    /// How long the item at `index` waits: `index` (from 0 to
    /// ``lastStaggeredIndex``) times `perItem`.
    static func delay(index: Int, perItem: TimeInterval) -> TimeInterval {
        TimeInterval(min(max(index, 0), lastStaggeredIndex)) * max(perItem, 0)
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 12) {
            ForEach(0..<10, id: \.self) { index in
                M3EStaggeredEntrance(index: index) {
                    Text("Item \(index + 1)")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(.background, in: M3ERadius.tileShape)
                }
            }
        }
        .padding()
    }
    .background(Color.secondary.opacity(0.1))
    .m3eTheme()
}
