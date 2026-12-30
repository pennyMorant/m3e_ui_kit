import SwiftUI

/// How an ``M3ECarousel`` sizes its items: the three carousels of Material,
/// as Compose sets them out.
public struct M3ECarouselStyle: Sendable, Equatable {
    enum Kind: Sendable, Equatable {
        case multiBrowse(CGFloat)
        case hero(CGFloat?)
        case uncontained(CGFloat)
    }

    let kind: Kind

    /// Large, medium and small items, for many to be seen at once.
    ///
    /// - Parameter itemWidth: how wide a large item should be; the items are
    ///   made a little wider or narrower, to fill the carousel.
    public static func multiBrowse(itemWidth: CGFloat = 186) -> Self { Self(kind: .multiBrowse(itemWidth)) }

    /// A large item between two small ones, for one to be seen first.
    public static let hero = Self(kind: .hero(nil))

    /// As ``hero``, with large items about `itemWidth` wide: more than one
    /// where there is room.
    public static func hero(itemWidth: CGFloat) -> Self { Self(kind: .hero(itemWidth)) }

    /// Items of one width that scroll freely, the last cut off by the edge.
    public static func uncontained(itemWidth: CGFloat = 186) -> Self { Self(kind: .uncontained(itemWidth)) }
}

/// How much of an ``M3ECarousel``'s item shows, for its content to follow
/// as the carousel is scrolled: read it with
/// `@Environment(\.m3eCarouselItem)`. VoiceOver skips what has faded
/// altogether: give the item its label itself.
///
/// ```swift
/// struct AlbumCaption: View {
///     let name: String
///     @Environment(\.m3eCarouselItem) private var item
///
///     var body: some View {
///         Text(name)
///             .opacity(item.shownFraction)
///             .padding(.leading, item.inset)
///     }
/// }
/// ```
public struct M3ECarouselItemInfo: Sendable, Equatable {
    /// How wide the part that shows is.
    public var width: CGFloat = 0
    /// From 0, for an item as narrow as they rest, to 1 for one that shows
    /// whole.
    public var shownFraction: CGFloat = 1
    /// How far the item's own leading edge is behind the one that shows.
    public var inset: CGFloat = 0
}

extension EnvironmentValues {
    /// How much of the ``M3ECarousel`` item the view is in shows.
    @Entry public var m3eCarouselItem = M3ECarouselItemInfo()
}

/// Items side by side, which grow as they come to their place and narrow as
/// they leave it: Material's carousels, which SwiftUI has no counterpart
/// of. The other kits have Compose's `HorizontalMultiBrowseCarousel`,
/// `HorizontalCenteredHeroCarousel` and `HorizontalUncontainedCarousel`
/// (KMP), and `M3ECarousel` (Flutter).
///
/// The items' sizes are Compose's; the corners are iOS's continuous ones,
/// and it scrolls as iOS's scroll views do. A flick goes to the next item,
/// but in an ``M3ECarouselStyle/uncontained(itemWidth:)`` carousel, which
/// stops anywhere. As another item comes to its place under the finger a
/// selection haptic plays.
///
/// Give it a height. An item's content fills the item, as wide as a large
/// one, and shows its middle while the item is narrow:
///
/// ```swift
/// M3ECarousel(albums, style: .hero, spacing: 8, selection: $album) { album in
///     Image(album.cover).resizable().scaledToFill()
/// }
/// .frame(height: 200)
/// ```
///
/// All its items are made at once: it is for a few, not for a long list.
/// VoiceOver goes through the items, and the carousel scrolls with it.
public struct M3ECarousel<Data: RandomAccessCollection, Content: View>: View where Data.Element: Identifiable {
    private let data: Data
    private let style: M3ECarouselStyle
    private let spacing: CGFloat
    private let inset: CGFloat
    private let cornerRadius: CGFloat
    private let selection: Binding<Data.Element.ID>?
    private let content: (Data.Element) -> Content

    @State private var width: CGFloat = 0
    @State private var track = CarouselTrack()
    @State private var position = ScrollPosition(edge: .leading)
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// A carousel of `data`.
    ///
    /// - Parameters:
    ///   - data: what its items show.
    ///   - style: how the items are sized: ``M3ECarouselStyle/multiBrowse(itemWidth:)``
    ///     by default.
    ///   - spacing: the room between items, 8 points by default.
    ///   - inset: the room before the first item and after the last.
    ///   - cornerRadius: of the items' continuous corners; 28 by default, or
    ///     as much as a narrow item has.
    ///   - selection: the item in its place. The carousel sets it as it is
    ///     scrolled, and scrolls to it when the app does.
    ///   - content: an item's content.
    public init(
        _ data: Data,
        style: M3ECarouselStyle = .multiBrowse(),
        spacing: CGFloat = 8,
        inset: CGFloat = 0,
        cornerRadius: CGFloat = 28,
        selection: Binding<Data.Element.ID>? = nil,
        @ViewBuilder content: @escaping (Data.Element) -> Content
    ) {
        self.data = data
        self.style = style
        self.spacing = spacing
        self.inset = inset
        self.cornerRadius = cornerRadius
        self.selection = selection
        self.content = content
    }

    private var strategy: CarouselStrategy? {
        let lines = switch style.kind {
        case .multiBrowse(let item):
            CarouselKeylines.multiBrowse(space: width, spacing: spacing, preferred: item, count: data.count)
        case .hero(let item):
            CarouselKeylines.hero(space: width, spacing: spacing, preferred: item, count: data.count)
        case .uncontained(let item):
            CarouselKeylines.uncontained(space: width, spacing: spacing, size: item)
        }
        return CarouselStrategy(lines, space: width, spacing: spacing, padding: inset, count: data.count)
    }

    /// What a new layout, and a new selection, are told by.
    private struct Place: Equatable {
        var width: CGFloat
        var count: Int
        var style: M3ECarouselStyle
        var spacing: CGFloat
        var inset: CGFloat
        var selected: Int?
    }

    private var selectedIndex: Int? {
        guard let id = selection?.wrappedValue, let index = data.firstIndex(where: { $0.id == id }) else { return nil }
        return data.distance(from: data.startIndex, to: index)
    }

    public var body: some View {
        let strategy = self.strategy
        let place = Place(
            width: width, count: data.count, style: style, spacing: spacing, inset: inset, selected: selectedIndex
        )
        ScrollView(.horizontal) {
            HStack(spacing: spacing) {
                if let strategy {
                    ForEach(Array(data.enumerated()), id: \.element.id) { index, element in
                        CarouselItem(
                            index: index, strategy: strategy, track: track, cornerRadius: cornerRadius,
                            content: content(element)
                        )
                    }
                }
            }
        }
        .scrollIndicators(.hidden)
        .scrollPosition($position)
        .scrollTargetBehavior(CarouselTargets(strategy: strategy, isFree: style.isFree))
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            geometry.contentOffset.x + geometry.contentInsets.leading
        } action: { _, x in
            scrolled(to: x, strategy)
        }
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { width = $0 }
        .onChange(of: place, initial: true) { old, new in
            guard let strategy else { return }
            var relaid = new
            relaid.selected = old.selected
            // Laid out anew it stays with its item; the app's choice of
            // another one it goes to.
            let wanted = new.selected ?? track.current
            let isMove = relaid == old && track.isPlaced
            if isMove, wanted == track.current { return }
            track.current = min(max(0, wanted), data.count - 1)
            track.isPlaced = true
            go(to: track.current, strategy, animated: isMove)
        }
    }

    private func go(to index: Int, _ strategy: CarouselStrategy, animated: Bool) {
        let snap = strategy.snap(index)
        if animated, !reduceMotion {
            withAnimation(.snappy) { position.scrollTo(x: snap) }
        } else {
            position.scrollTo(x: snap)
            // Until the scroll view says so.
            track.scroll = snap
        }
    }

    private func scrolled(to x: CGFloat, _ strategy: CarouselStrategy?) {
        track.scroll = x
        guard let strategy, track.isPlaced else { return }
        let now = strategy.item(nearest: x, known: track.current)
        guard now != track.current else { return }
        track.current = now
        if position.isPositionedByUser {
            M3EHaptics.shared.selectionClick()
            let id = data[data.index(data.startIndex, offsetBy: now)].id
            if let selection, selection.wrappedValue != id { selection.wrappedValue = id }
        }
    }
}

extension M3ECarouselStyle {
    /// Whether it stops anywhere.
    fileprivate var isFree: Bool {
        if case .uncontained = kind { true } else { false }
    }
}

/// Where the carousel is scrolled to. Only what reads ``scroll`` is updated
/// as it is scrolled: the items' masks, and not their content.
@MainActor @Observable
private final class CarouselTrack {
    var scroll: CGFloat = 0
    @ObservationIgnored var current = 0
    /// Whether it has been put at its first item.
    @ObservationIgnored var isPlaced = false
}

/// An item: its content at its full size, masked and moved to where the
/// scrolling has it.
private struct CarouselItem<Content: View>: View {
    let index: Int
    let strategy: CarouselStrategy
    let track: CarouselTrack
    let cornerRadius: CGFloat
    let content: Content

    var body: some View {
        let (size, shift) = strategy.item(index, at: track.scroll)
        let inset = (strategy.itemSize - size) / 2
        let room = max(1, strategy.itemSize - strategy.minItemSize)
        let mask = CarouselMask(inset: inset, cornerRadius: cornerRadius)
        content
            .environment(\.m3eCarouselItem, M3ECarouselItemInfo(
                width: size,
                shownFraction: CarouselKeylines.clamp((size - strategy.minItemSize) / room, 0...1),
                inset: inset
            ))
            .frame(width: strategy.itemSize)
            .frame(maxHeight: .infinity)
            .clipShape(mask)
            .contentShape(mask)
            .offset(x: shift)
            .accessibilityElement(children: .contain)
    }
}

/// The part of an item that shows.
private struct CarouselMask: Shape {
    var inset: CGFloat
    var cornerRadius: CGFloat

    func path(in rect: CGRect) -> Path {
        let shown = rect.insetBy(dx: min(inset, rect.width / 2), dy: 0)
        let radius = min(cornerRadius, shown.width / 2, shown.height / 2)
        // A narrow item is a capsule, whose ends continuous corners would
        // draw to a point.
        return Path(roundedRect: shown, cornerRadius: radius, style: radius < cornerRadius ? .circular : .continuous)
    }
}

/// Has a drag end with an item in its place.
private struct CarouselTargets: ScrollTargetBehavior {
    let strategy: CarouselStrategy?
    let isFree: Bool

    func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
        guard let strategy, !isFree else { return }
        target.rect.origin.x = strategy.rest(
            from: context.originalTarget.rect.minX, projected: target.rect.minX, velocity: context.velocity.dx
        )
    }
}

private struct PreviewAlbum: Identifiable {
    let id: Int
    var color: Color { [.blue, .purple, .orange, .teal, .pink, .green][id % 6] }
}

#Preview("Carousels") {
    @Previewable @State var album = 0
    let albums = (0..<8).map(PreviewAlbum.init)
    VStack(spacing: 16) {
        M3ECarousel(albums, selection: $album) { $0.color.opacity(0.6) }
        M3ECarousel(albums, style: .hero, selection: $album) { $0.color.opacity(0.6) }
        M3ECarousel(albums, style: .uncontained()) { $0.color.opacity(0.6) }
        Text(verbatim: "Album \(album)")
    }
    .frame(height: 560)
    .padding(.horizontal)
    .m3eTheme()
}
