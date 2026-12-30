// Copyright 2024 The Android Open Source Project
// Copyright 2026 pennyMorant
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//
// Ported to Swift, and modified, from androidx material3 1.5.0's carousel:
// Arrangement.kt, Keylines.kt, KeylineList.kt, Strategy.kt and
// KeylineSnapPosition.kt.

import CoreGraphics

/// A place in a carousel, with the size an item has there. Items are laid
/// out end to end at their full size; as they scroll, each is masked to the
/// size, and moved to the place, between the two keylines it is at.
struct CarouselKeyline: Equatable {
    var size: CGFloat
    /// Where the middle of an item is seen.
    var offset: CGFloat
    /// Where it would be with all items at their full size.
    var unadjusted: CGFloat
    /// Whether it is one of the largest.
    var isFocal: Bool
    /// Out of sight, for the items on their way in and out.
    var isAnchor: Bool
    /// Whether the others are set out from it.
    var isPivot: Bool
    /// How much of it is beyond the carousel's edge.
    var cutoff: CGFloat

    static func mix(_ a: Self, _ b: Self, _ t: CGFloat) -> Self {
        func between(_ path: KeyPath<Self, CGFloat>) -> CGFloat {
            a[keyPath: path] + (b[keyPath: path] - a[keyPath: path]) * t
        }
        let near = t < 0.5 ? a : b
        return Self(
            size: between(\.size), offset: between(\.offset), unadjusted: between(\.unadjusted),
            isFocal: near.isFocal, isAnchor: near.isAnchor, isPivot: near.isPivot, cutoff: between(\.cutoff)
        )
    }
}

private struct Sized {
    var size: CGFloat
    var isAnchor = false

    static func several(_ count: Int, _ size: CGFloat) -> [Sized] {
        Array(repeating: Sized(size: size), count: count)
    }
}

/// How many small, medium and large items show, and their sizes.
private struct Arrangement {
    var small: CGFloat, smalls: Int
    var medium: CGFloat, mediums: Int
    var large: CGFloat, larges: Int

    var count: Int { smalls + mediums + larges }

    /// Of the counts allowed, those that change the large items' size the
    /// least.
    static func best(
        space: CGFloat, spacing: CGFloat, small: CGFloat, medium: CGFloat, large: CGFloat,
        smalls: [Int], mediums: [Int], larges: ClosedRange<Int>
    ) -> Arrangement {
        var best: (Arrangement, cost: CGFloat)?
        var priority: CGFloat = 1
        for largeCount in larges.reversed() {
            for mediumCount in mediums {
                for smallCount in smalls {
                    let (l, m, s) = (CGFloat(largeCount), CGFloat(mediumCount), CGFloat(smallCount))
                    let room = space - (l + m + s - 1) * spacing
                    let taken = large * l + medium * m + small * s
                    let smallSize = smallCount > 0
                        ? CarouselKeylines.clamp(small + (room - taken) / s, CarouselKeylines.smallSizes) : 0
                    var largeSize = (room - (s + m / 2) * smallSize) / (l + m / 2)
                    var mediumSize = (largeSize + smallSize) / 2
                    if mediumCount > 0, largeSize != large {
                        // The medium item gives, or takes, a tenth of its size.
                        let wanted = (large - largeSize) * l
                        let given = min(abs(wanted), mediumSize * 0.1 * m) * (wanted < 0 ? -1 : 1)
                        mediumSize -= given / m
                        largeSize += given / l
                    }
                    let valid = smallCount > 0 && mediumCount > 0
                        ? largeSize > mediumSize && mediumSize > smallSize
                        : smallCount == 0 || largeSize > smallSize
                    let cost = valid ? abs(large - largeSize) * priority : .greatestFiniteMagnitude
                    if best == nil || cost < best!.cost {
                        best = (
                            Arrangement(
                                small: smallSize, smalls: smallCount, medium: mediumSize, mediums: mediumCount,
                                large: largeSize, larges: largeCount
                            ), cost
                        )
                    }
                    if cost == 0 { return best!.0 }
                    priority += 1
                }
            }
        }
        return best!.0
    }
}

/// The keylines of Compose's three carousels.
enum CarouselKeylines {
    /// `CarouselDefaults`: how wide a small item may be, and one out of sight.
    static let smallSizes: ClosedRange<CGFloat> = 40...56
    private static let anchor: CGFloat = 10

    static func clamp(_ value: CGFloat, _ range: ClosedRange<CGFloat>) -> CGFloat {
        max(range.lowerBound, min(range.upperBound, value))
    }

    private static func largeCounts(_ space: CGFloat, _ large: CGFloat, left: CGFloat) -> ClosedRange<Int> {
        let least = max(1, Int((left / large).rounded(.down)))
        return least...max(least, Int((space / large).rounded(.up)))
    }

    /// `multiBrowseKeylineList`.
    static func multiBrowse(space: CGFloat, spacing: CGFloat, preferred: CGFloat, count: Int) -> [CarouselKeyline] {
        guard space > 0, preferred > 0 else { return [] }
        let large = min(preferred, space)
        let small = clamp(large / 3, smallSizes)
        let medium = (large + small) / 2
        let smalls = space < smallSizes.lowerBound * 2 ? 0 : 1
        let larges = largeCounts(space, large, left: space - medium - smallSizes.upperBound * CGFloat(smalls))
        func find(_ smalls: [Int], _ mediums: [Int]) -> Arrangement {
            .best(
                space: space, spacing: spacing, small: small, medium: medium, large: large,
                smalls: smalls, mediums: mediums, larges: larges
            )
        }
        var found = find([smalls], [1, 0])
        if found.count > count {
            // Too few items for it: without the small one.
            found = find([max(0, found.smalls - (found.count - count))], [found.mediums])
        }
        return fromStart(space, spacing, before: anchor, found)
    }

    /// `heroKeylineList`, centred.
    static func hero(space: CGFloat, spacing: CGFloat, preferred: CGFloat?, count: Int) -> [CarouselKeyline] {
        guard space > 0 else { return [] }
        let large = min(preferred ?? space, space)
        guard large > 0 else { return [] }
        let centered = count >= 3
        var smalls = count <= 1 ? 0 : centered ? 2 : 1
        let least = smallSizes.lowerBound
        if space < least * CGFloat(smalls) + least * 1.25 { smalls = 0 }
        let found = Arrangement.best(
            space: space, spacing: spacing, small: clamp(large / 3, smallSizes), medium: 0, large: large,
            smalls: [smalls], mediums: [0], larges: largeCounts(space, large, left: space - least * CGFloat(smalls))
        )
        return centered && count >= found.count
            ? fromMiddle(space, spacing, found) : fromStart(space, spacing, before: anchor, found)
    }

    /// `uncontainedKeylineList`.
    static func uncontained(space: CGFloat, spacing: CGFloat, size: CGFloat) -> [CarouselKeyline] {
        guard space > 0, size > 0 else { return [] }
        let large = min(size + spacing, space)
        let larges = max(1, Int((space / large).rounded(.down)))
        let left = space - CGFloat(larges) * large
        // A third of it cut off, unless that makes it too like the large ones.
        var medium = max(left * 1.5, anchor)
        if medium > large * 0.85 { medium = min(max(large * 0.85, left * 1.2), large) }
        return fromStart(
            space, spacing, before: max(min(anchor, size), medium / 2),
            Arrangement(small: 0, smalls: 0, medium: medium, mediums: left > 0 ? 1 : 0, large: large, larges: larges)
        )
    }

    /// `createLeftAlignedKeylineList`.
    private static func fromStart(
        _ space: CGFloat, _ spacing: CGFloat, before: CGFloat, _ of: Arrangement
    ) -> [CarouselKeyline] {
        let sizes = [Sized(size: before, isAnchor: true)]
            + Sized.several(of.larges, of.large) + Sized.several(of.mediums, of.medium)
            + Sized.several(of.smalls, of.small) + [Sized(size: anchor, isAnchor: true)]
        let first = focalRange(sizes).lowerBound
        return setOut(space, spacing, pivot: first, at: sizes[first].size / 2, sizes)
    }

    /// `createCenterAlignedKeylineList`.
    private static func fromMiddle(_ space: CGFloat, _ spacing: CGFloat, _ of: Arrangement) -> [CarouselKeyline] {
        let side = [Sized(size: anchor, isAnchor: true)]
        let small = Sized.several(of.smalls / 2, of.small)
        let sizes = side + small + Sized.several(of.larges, of.large) + small + side
        let focal = focalRange(sizes)
        let after = focal.count - 1
        let split = after.isMultiple(of: 2) ? 0 : spacing / 2
        let middle = space / 2 - sizes[focal.lowerBound].size / 2 * CGFloat(after) - split
            - CGFloat(after / 2) * spacing
        return setOut(space, spacing, pivot: focal.lowerBound, at: middle, sizes)
    }

    /// The largest items.
    private static func focalRange(_ sizes: [Sized]) -> ClosedRange<Int> {
        var first = 0
        var size: CGFloat = 0
        for (index, item) in sizes.enumerated() where !item.isAnchor && item.size > size {
            (first, size) = (index, item.size)
        }
        var last = first
        while last < sizes.count - 1, sizes[last + 1].size == size { last += 1 }
        return first...last
    }

    /// `createKeylinesWithPivot`: the keylines of `sizes`, set out from the
    /// one at `pivot`, whose middle is at `offset`.
    private static func setOut(
        _ space: CGFloat, _ spacing: CGFloat, pivot: Int, at pivotOffset: CGFloat, _ sizes: [Sized]
    ) -> [CarouselKeyline] {
        let focal = focalRange(sizes)
        let full = sizes[focal.lowerBound].size
        func cutLeft(_ size: CGFloat, _ offset: CGFloat) -> Bool { offset - size / 2 < 0 && offset + size / 2 > 0 }
        func cutRight(_ size: CGFloat, _ offset: CGFloat) -> Bool {
            offset - size / 2 < space && offset + size / 2 > space
        }
        func line(_ index: Int, _ offset: CGFloat, _ unadjusted: CGFloat, _ cutoff: CGFloat) -> CarouselKeyline {
            CarouselKeyline(
                size: sizes[index].size, offset: offset, unadjusted: unadjusted, isFocal: focal.contains(index),
                isAnchor: sizes[index].isAnchor, isPivot: index == pivot, cutoff: cutoff
            )
        }
        let size = sizes[pivot].size
        let pivotCut = cutLeft(size, pivotOffset) ? pivotOffset - size / 2
            : cutRight(size, pivotOffset) ? pivotOffset + size / 2 - space : 0
        var lines = [line(pivot, pivotOffset, pivotOffset, pivotCut)]
        var edge = pivotOffset - full / 2 - spacing
        var unadjusted = edge
        for index in stride(from: pivot - 1, through: 0, by: -1) {
            let size = sizes[index].size
            let offset = edge - size / 2
            lines.insert(
                line(index, offset, unadjusted - full / 2, cutLeft(size, offset) ? abs(offset - size / 2) : 0), at: 0
            )
            edge -= size + spacing
            unadjusted -= full + spacing
        }
        edge = pivotOffset + full / 2 + spacing
        unadjusted = edge
        for index in sizes.indices.dropFirst(pivot + 1) {
            let size = sizes[index].size
            let offset = edge + size / 2
            lines.append(
                line(index, offset, unadjusted + full / 2, cutRight(size, offset) ? offset + size / 2 - space : 0)
            )
            edge += size + spacing
            unadjusted += full + spacing
        }
        return lines
    }

    /// `createShiftedKeylineListForContentPadding`: room at the start for
    /// `padding` above 0, or at the end below it, which the items' sizes
    /// give.
    fileprivate static func padded(
        _ from: [CarouselKeyline], _ space: CGFloat, _ spacing: CGFloat, _ padding: CGFloat, pivot: Int
    ) -> [CarouselKeyline] {
        let less = padding / CGFloat(from.count { !$0.isAnchor })
        let sizes = from.map { Sized(size: $0.size - abs(less), isAnchor: $0.isAnchor) }
        var lines = setOut(space, spacing, pivot: pivot, at: from[pivot].offset - less / 2 + padding, sizes)
        for index in lines.indices { lines[index].unadjusted = from[index].unadjusted }
        return lines
    }

    /// `moveKeylineAndCreateShiftedKeylineList`.
    fileprivate static func shifted(
        _ from: [CarouselKeyline], _ space: CGFloat, _ spacing: CGFloat, _ source: Int, to target: Int
    ) -> [CarouselKeyline] {
        let way = source > target ? 1 : -1
        let pivot = from.firstIndex(where: \.isPivot)!
        var sizes = from.map { Sized(size: $0.size, isAnchor: $0.isAnchor) }
        sizes.insert(sizes.remove(at: source), at: target)
        let by = (from[source].size - from[source].cutoff + spacing) * CGFloat(way)
        return setOut(space, spacing, pivot: pivot + way, at: from[pivot].offset + by, sizes)
    }
}

/// Compose's `Strategy`: where a carousel's items are, for each place it can
/// be scrolled to.
struct CarouselStrategy {
    /// The carousel's length, the room between items, and how many there
    /// are.
    let space: CGFloat, spacing: CGFloat, count: Int
    /// The full size of an item.
    let itemSize: CGFloat
    /// The smallest an item is while the carousel rests.
    let minItemSize: CGFloat

    /// How far along `size` is from the narrowest an item gets, 0, to its
    /// full size, 1; 1 too where every item is the same size.
    func shownFraction(of size: CGFloat) -> CGFloat {
        let room = itemSize - minItemSize
        return room >= 1 ? CarouselKeylines.clamp((size - minItemSize) / room, 0...1) : 1
    }

    private let lines: [CarouselKeyline]
    private let starts: [[CarouselKeyline]], ends: [[CarouselKeyline]]
    private let startShift: CGFloat, endShift: CGFloat
    private let startPoints: [CGFloat], endPoints: [CGFloat]

    /// Nil without keylines, or without items.
    init?(_ lines: [CarouselKeyline], space: CGFloat, spacing: CGFloat, padding: CGFloat, count: Int) {
        guard !lines.isEmpty, count > 0 else { return nil }
        self.lines = lines
        self.space = space
        self.spacing = spacing
        self.count = count
        itemSize = lines[Self.firstFocal(lines)].size
        starts = Self.startSteps(lines, space, spacing, padding)
        ends = Self.endSteps(lines, space, spacing, padding)
        startShift = max(starts.last![0].unadjusted - lines[0].unadjusted, padding)
        endShift = max(lines.last!.unadjusted - ends.last!.last!.unadjusted, padding)
        startPoints = Self.points(starts, startShift) { $1[0].unadjusted - $0[0].unadjusted }
        endPoints = Self.points(ends, endShift) { $0.last!.unadjusted - $1.last!.unadjusted }
        minItemSize = (starts + ends).joined().filter { !$0.isAnchor }.map(\.size).min() ?? itemSize
    }

    /// From the start of an item to that of the next.
    var pitch: CGFloat { itemSize + spacing }
    /// How far it scrolls.
    var maxScroll: CGFloat { max(0, pitch * CGFloat(count) - spacing - space) }

    private static func firstFocal(_ lines: [CarouselKeyline]) -> Int { lines.firstIndex(where: \.isFocal)! }
    private static func lastFocal(_ lines: [CarouselKeyline]) -> Int { lines.lastIndex(where: \.isFocal)! }

    /// `getStartKeylineSteps`: from the keylines in the middle of the list
    /// to those at its start, where the first item is large.
    private static func startSteps(
        _ lines: [CarouselKeyline], _ space: CGFloat, _ spacing: CGFloat, _ padding: CGFloat
    ) -> [[CarouselKeyline]] {
        var steps = [lines]
        let focal = firstFocal(lines)
        let outer = lines.firstIndex { !$0.isAnchor }!
        if lines[focal].offset - lines[focal].size / 2 >= 0, focal == outer {
            if padding != 0 { steps.append(CarouselKeylines.padded(lines, space, spacing, padding, pivot: focal)) }
            return steps
        }
        if focal <= outer, lines[focal].cutoff > 0 {
            return steps + [CarouselKeylines.shifted(lines, space, spacing, 0, to: 0)]
        }
        for index in outer..<focal {
            let step = steps.last!
            var target = lines.count - 1
            if index > 0 {
                let size = lines[index - 1].size
                target = (step.indices.first { $0 >= lastFocal(step) && step[$0].size == size } ?? step.count - 1) - 1
            }
            steps.append(CarouselKeylines.shifted(step, space, spacing, outer, to: target))
        }
        if padding != 0 {
            let step = steps.removeLast()
            steps.append(CarouselKeylines.padded(step, space, spacing, padding, pivot: firstFocal(step)))
        }
        return steps
    }

    /// `getEndKeylineSteps`: and to those at its end, where the last one is.
    private static func endSteps(
        _ lines: [CarouselKeyline], _ space: CGFloat, _ spacing: CGFloat, _ padding: CGFloat
    ) -> [[CarouselKeyline]] {
        var steps = [lines]
        let focal = lastFocal(lines)
        let outer = lines.lastIndex { !$0.isAnchor }!
        if lines[focal].offset + lines[focal].size / 2 <= space, focal == outer {
            if padding != 0 { steps.append(CarouselKeylines.padded(lines, space, spacing, -padding, pivot: focal)) }
            return steps
        }
        if outer <= focal, lines[focal].cutoff > 0 {
            return steps + [CarouselKeylines.shifted(lines, space, spacing, 0, to: 0)]
        }
        for index in stride(from: outer, to: focal, by: -1) {
            let step = steps.last!
            var target = 0
            if index < lines.count - 1 {
                let size = lines[index + 1].size
                target = (step.indices.last { $0 < firstFocal(step) && step[$0].size == size } ?? 0) + 1
            }
            steps.append(CarouselKeylines.shifted(step, space, spacing, outer, to: target))
        }
        if padding != 0 {
            let step = steps.removeLast()
            steps.append(CarouselKeylines.padded(step, space, spacing, -padding, pivot: lastFocal(step)))
        }
        return steps
    }

    /// `getStepInterpolationPoints`: how far along each step is, from 0 to 1.
    private static func points(
        _ steps: [[CarouselKeyline]], _ distance: CGFloat,
        moved: ([CarouselKeyline], [CarouselKeyline]) -> CGFloat
    ) -> [CGFloat] {
        var points: [CGFloat] = [0]
        guard distance != 0 else { return points }
        for index in steps.indices.dropFirst() {
            points.append(
                index == steps.count - 1 ? 1 : points[index - 1] + moved(steps[index - 1], steps[index]) / distance
            )
        }
        return points
    }

    /// `getKeylineListForScrollOffset`.
    func keylines(at scroll: CGFloat) -> [CarouselKeyline] {
        let place = max(0, scroll)
        let endFrom = max(0, maxScroll - endShift)
        if place >= startShift, place <= endFrom { return lines }
        var (steps, points) = (starts, startPoints)
        var along = startShift > 0 ? CarouselKeylines.clamp(1 - place / startShift, 0...1) : 0
        if place > endFrom {
            (steps, points) = (ends, endPoints)
            along = maxScroll > endFrom
                ? CarouselKeylines.clamp((place - endFrom) / (maxScroll - endFrom), 0...1) : 1
            // Few items: straight from the start's keylines to the end's.
            if endFrom < 0.01, starts.count == 2, ends.count == 2 { steps = [starts[1], ends[1]] }
        }
        for index in 1..<max(1, min(steps.count, points.count)) where along <= points[index] {
            let (low, high) = (points[index - 1], points[index])
            let t = high > low ? CarouselKeylines.clamp((along - low) / (high - low), 0...1) : 1
            return zip(steps[index - 1], steps[index]).map { .mix($0, $1, t) }
        }
        return steps[0]
    }

    /// Where the carousel rests with item `index` in its place:
    /// `getSnapPositionOffset`, as an offset of the scroll.
    func snap(_ index: Int) -> CGFloat {
        var line = lines[Self.firstFocal(lines)]
        if index < starts.count {
            let step = starts[starts.count - 1 - index]
            line = step[Self.firstFocal(step)]
        }
        let fromEnd = count - 1 - index
        if fromEnd < ends.count, count > Self.lastFocal(lines) - Self.firstFocal(lines) + 1 {
            let step = ends[ends.count - 1 - fromEnd]
            line = step[Self.lastFocal(step)]
        }
        return CarouselKeylines.clamp(CGFloat(index) * pitch - (line.unadjusted - itemSize / 2), 0...maxScroll)
    }

    /// The item whose place `scroll` is nearest to; `known` where the last
    /// few share one.
    func item(nearest scroll: CGFloat, known: Int? = nil) -> Int {
        if let known, (0..<count).contains(known), abs(snap(known) - scroll) < 1 { return known }
        return (1..<max(1, count)).reduce(0) { nearest, index in
            abs(snap(index) - scroll) < abs(snap(nearest) - scroll) - 0.5 ? index : nearest
        }
    }

    /// Where a drag ends: with the next item in its place, the way of the
    /// flick, or with the nearest: Compose's `singleAdvanceFlingBehavior`.
    func rest(from start: CGFloat, projected: CGFloat, velocity: CGFloat) -> CGFloat {
        let first = item(nearest: start)
        var next = item(nearest: projected)
        // By where it is going: a velocity's sign is the screen's, not the
        // layout's.
        if next == first, abs(velocity) > 100, projected != start { next += projected > start ? 1 : -1 }
        return snap(max(0, first - 1, min(count - 1, first + 1, next)))
    }

    /// How much of item `index` shows with the carousel scrolled to
    /// `scroll`, and how far its middle is moved from where it is laid out.
    func item(_ index: Int, at scroll: CGFloat) -> (size: CGFloat, shift: CGFloat) {
        let shown = keylines(at: scroll)
        let middle = CGFloat(index) * pitch + itemSize / 2 - scroll
        let before = shown.lastIndex { $0.unadjusted < middle } ?? 0
        let after = shown.firstIndex { $0.unadjusted >= middle } ?? shown.count - 1
        let (a, b) = (shown[before], shown[after])
        if before == after {
            return (a.size, a.offset - middle + (middle - a.unadjusted) / a.size)
        }
        let line = CarouselKeyline.mix(a, b, (middle - a.unadjusted) / (b.unadjusted - a.unadjusted))
        return (line.size, line.offset - middle)
    }
}
