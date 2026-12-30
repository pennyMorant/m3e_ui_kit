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

// How a carousel sets out its items: a port of Compose's `Arrangement`,
// `Keylines`, `KeylineList`, `Strategy` and `KeylineSnapPosition`
// (androidx.compose.material3.carousel). A keyline is a place in the
// carousel with the size an item has there. Items are laid out end to end
// at their full size; as they scroll, each is masked to the size, and moved
// to the place, between the two keylines it is at.

export interface Keyline {
  readonly size: number;
  /** Where the middle of an item is seen. */
  readonly offset: number;
  /** Where it would be with all items at their full size. */
  readonly unadjusted: number;
  readonly focal: boolean;
  /** Out of sight, for the items on their way in and out. */
  readonly anchor: boolean;
  readonly pivot: boolean;
  /** How much of it is beyond the carousel's edge. */
  readonly cutoff: number;
}
type Keylines = readonly Keyline[];
type Sized = Pick<Keyline, "size" | "anchor">;

/** Compose's `CarouselDefaults`. */
const ANCHOR = 10;
export const MIN_SMALL = 40;
export const MAX_SMALL = 56;

interface Arrangement {
  readonly smallSize: number;
  readonly smallCount: number;
  readonly mediumSize: number;
  readonly mediumCount: number;
  readonly largeSize: number;
  readonly largeCount: number;
}

const clamp = (value: number, min: number, max: number) => Math.max(min, Math.min(max, value));
const mix = (from: number, to: number, fraction: number) => from + (to - from) * fraction;

/** The arrangement of the counts allowed that changes the large items' size the least. */
function bestArrangement(
  space: number,
  spacing: number,
  targets: { small: number; medium: number; large: number },
  counts: { small: number[]; medium: number[]; large: number[] },
): Arrangement {
  let best: Arrangement | null = null;
  let lowest = Number.POSITIVE_INFINITY;
  let priority = 1;
  for (const largeCount of counts.large) {
    for (const mediumCount of counts.medium) {
      for (const smallCount of counts.small) {
        const room = space - (largeCount + mediumCount + smallCount - 1) * spacing;
        const taken = targets.large * largeCount + targets.medium * mediumCount + targets.small * smallCount;
        const smallSize = smallCount ? clamp(targets.small + (room - taken) / smallCount, MIN_SMALL, MAX_SMALL) : 0;
        let largeSize = (room - (smallCount + mediumCount / 2) * smallSize) / (largeCount + mediumCount / 2);
        let mediumSize = (largeSize + smallSize) / 2;
        if (mediumCount && largeSize !== targets.large) {
          // The medium item gives, or takes, a tenth of its size.
          const wanted = (targets.large - largeSize) * largeCount;
          const given = Math.min(Math.abs(wanted), mediumSize * 0.1 * mediumCount) * Math.sign(wanted);
          mediumSize -= given / mediumCount;
          largeSize += given / largeCount;
        }
        const valid =
          largeCount && smallCount && mediumCount
            ? largeSize > mediumSize && mediumSize > smallSize
            : largeCount && smallCount
              ? largeSize > smallSize
              : true;
        const cost = valid ? Math.abs(targets.large - largeSize) * priority : Number.MAX_VALUE;
        if (cost < lowest) {
          lowest = cost;
          best = { smallSize, smallCount, mediumSize, mediumCount, largeSize, largeCount };
        }
        if (cost === 0) return best!;
        priority++;
      }
    }
  }
  return best!;
}

const cutLeft = (size: number, offset: number) => offset - size / 2 < 0 && offset + size / 2 > 0;
const cutRight = (size: number, offset: number, space: number) =>
  offset - size / 2 < space && offset + size / 2 > space;

/** The first and the last of the largest items. */
function focalRange(sizes: readonly Sized[]): [number, number] {
  let first = -1;
  let size = 0;
  sizes.forEach((item, index) => {
    if (!item.anchor && item.size > size) {
      first = index;
      size = item.size;
    }
  });
  let last = first;
  while (last < sizes.length - 1 && sizes[last + 1]!.size === size) last++;
  return [first, last];
}

/** The keylines of these sizes, set out from the one at `pivotAt`, whose middle is at `pivotOffset`. */
function setOut(space: number, spacing: number, pivotAt: number, pivotOffset: number, sizes: readonly Sized[]) {
  const [first, last] = focalRange(sizes);
  const full = sizes[first]!.size;
  const line = (index: number, offset: number, unadjusted: number, cutoff: number): Keyline => ({
    ...sizes[index]!,
    offset,
    unadjusted,
    focal: index >= first && index <= last,
    pivot: index === pivotAt,
    cutoff,
  });
  const { size } = sizes[pivotAt]!;
  const lines = [
    line(
      pivotAt,
      pivotOffset,
      pivotOffset,
      cutLeft(size, pivotOffset)
        ? pivotOffset - size / 2
        : cutRight(size, pivotOffset, space)
          ? pivotOffset + size / 2 - space
          : 0,
    ),
  ];
  let edge = pivotOffset - full / 2 - spacing;
  let unadjusted = edge;
  for (let index = pivotAt - 1; index >= 0; index--) {
    const { size } = sizes[index]!;
    const offset = edge - size / 2;
    lines.unshift(line(index, offset, unadjusted - full / 2, cutLeft(size, offset) ? Math.abs(offset - size / 2) : 0));
    edge -= size + spacing;
    unadjusted -= full + spacing;
  }
  edge = unadjusted = pivotOffset + full / 2 + spacing;
  for (let index = pivotAt + 1; index < sizes.length; index++) {
    const { size } = sizes[index]!;
    const offset = edge + size / 2;
    lines.push(
      line(index, offset, unadjusted + full / 2, cutRight(size, offset, space) ? offset + size / 2 - space : 0),
    );
    edge += size + spacing;
    unadjusted += full + spacing;
  }
  return lines;
}

const several = (count: number, size: number): Sized[] =>
  Array.from({ length: count }, () => ({ size, anchor: false }));

/** The large items at the start, and then the medium and the small ones. */
function fromStart(space: number, spacing: number, before: number, of: Arrangement): Keylines {
  const sizes = [
    { size: before, anchor: true },
    ...several(of.largeCount, of.largeSize),
    ...several(of.mediumCount, of.mediumSize),
    ...several(of.smallCount, of.smallSize),
    { size: ANCHOR, anchor: true },
  ];
  const [first] = focalRange(sizes);
  return setOut(space, spacing, first, sizes[first]!.size / 2, sizes);
}

/** The large items in the middle, and a small one on each side. */
function fromMiddle(space: number, spacing: number, of: Arrangement): Keylines {
  const sizes = [
    { size: ANCHOR, anchor: true },
    ...several(of.smallCount / 2, of.smallSize),
    ...several(of.largeCount, of.largeSize),
    ...several(of.smallCount / 2, of.smallSize),
    { size: ANCHOR, anchor: true },
  ];
  const [first, last] = focalRange(sizes);
  const after = last - first;
  const split = after % 2 === 0 ? 0 : spacing / 2;
  const middle = space / 2 - (sizes[first]!.size / 2) * after - split - Math.floor(after / 2) * spacing;
  return setOut(space, spacing, first, middle, sizes);
}

const countdown = (from: number, to: number) => Array.from({ length: from - to + 1 }, (_, index) => from - index);

/** Large items, a medium and a small one: Compose's `HorizontalMultiBrowseCarousel`. */
export function multiBrowse(space: number, spacing: number, preferred: number, count: number): Keylines {
  if (space <= 0 || preferred <= 0) return [];
  const large = Math.min(preferred, space);
  const small = clamp(large / 3, MIN_SMALL, MAX_SMALL);
  const targets = { small, medium: (large + small) / 2, large };
  const smalls = space < MIN_SMALL * 2 ? 0 : 1;
  const least = Math.max(1, Math.floor((space - targets.medium - MAX_SMALL * smalls) / large));
  const larges = countdown(Math.ceil(space / large), least);
  const total = (of: Arrangement) => of.largeCount + of.mediumCount + of.smallCount;
  let found = bestArrangement(space, spacing, targets, { small: [smalls], medium: [1, 0], large: larges });
  if (total(found) > count) {
    // Too few items for it: without the small one.
    const left = Math.max(0, found.smallCount - (total(found) - count));
    found = bestArrangement(space, spacing, targets, { small: [left], medium: [found.mediumCount], large: larges });
  }
  return fromStart(space, spacing, ANCHOR, found);
}

/** One large item, or as many as fit, between two small ones: Compose's `HorizontalCenteredHeroCarousel`. */
export function hero(space: number, spacing: number, preferred: number | null, count: number): Keylines {
  if (space <= 0) return [];
  const centered = count >= 3;
  const large = Math.min(preferred ?? space, space);
  let smalls = count <= 1 ? 0 : centered ? 2 : 1;
  if (space < MIN_SMALL * smalls + MIN_SMALL * 1.25) smalls = 0;
  const least = Math.max(1, Math.floor((space - MIN_SMALL * smalls) / large));
  const found = bestArrangement(
    space,
    spacing,
    { small: clamp(large / 3, MIN_SMALL, MAX_SMALL), medium: 0, large },
    { small: [smalls], medium: [0], large: countdown(Math.ceil(space / large), least) },
  );
  return centered && count >= found.largeCount + found.smallCount
    ? fromMiddle(space, spacing, found)
    : fromStart(space, spacing, ANCHOR, found);
}

/** Items of one size, the last cut off by the edge: Compose's `HorizontalUncontainedCarousel`. */
export function uncontained(space: number, spacing: number, size: number): Keylines {
  if (space <= 0 || size <= 0) return [];
  const large = Math.min(size + spacing, space);
  const largeCount = Math.max(1, Math.floor(space / large));
  const left = space - largeCount * large;
  // A third of it cut off, unless that makes it too like the large ones.
  let medium = Math.max(left * 1.5, ANCHOR);
  if (medium > large * 0.85) medium = Math.min(Math.max(large * 0.85, left * 1.2), large);
  return fromStart(space, spacing, Math.max(Math.min(ANCHOR, size), medium / 2), {
    smallSize: 0,
    smallCount: 0,
    mediumSize: medium,
    mediumCount: left > 0 ? 1 : 0,
    largeSize: large,
    largeCount,
  });
}

const firstFocal = (lines: Keylines) => lines.findIndex((line) => line.focal);
const lastFocal = (lines: Keylines) => lines.findLastIndex((line) => line.focal);

/** The keylines with room at the start (`padding` above 0) or at the end (below it), which the items' sizes give. */
function padded(from: Keylines, space: number, spacing: number, padding: number, pivotAt: number): Keylines {
  const less = padding / from.filter((line) => !line.anchor).length;
  const sizes = from.map(({ size, anchor }) => ({ size: size - Math.abs(less), anchor }));
  return setOut(space, spacing, pivotAt, from[pivotAt]!.offset - less / 2 + padding, sizes).map((line, index) => ({
    ...line,
    unadjusted: from[index]!.unadjusted,
  }));
}

/** The keylines with one of them moved to another place among them, the others making room. */
function shifted(from: Keylines, space: number, spacing: number, source: number, target: number): Keylines {
  const way = source > target ? 1 : -1;
  const pivotAt = from.findIndex((line) => line.pivot);
  const sizes: Sized[] = from.map(({ size, anchor }) => ({ size, anchor }));
  sizes.splice(target, 0, ...sizes.splice(source, 1));
  const by = (from[source]!.size - from[source]!.cutoff + spacing) * way;
  return setOut(space, spacing, pivotAt + way, from[pivotAt]!.offset + by, sizes);
}

/** From the keylines in the middle of the list to those at its start, where the first item is large. */
function startSteps(lines: Keylines, space: number, spacing: number, padding: number): Keylines[] {
  const steps = [lines];
  const focal = firstFocal(lines);
  const outer = lines.findIndex((line) => !line.anchor);
  if (lines[focal]!.offset - lines[focal]!.size / 2 >= 0 && focal === outer) {
    if (padding) steps.push(padded(lines, space, spacing, padding, focal));
    return steps;
  }
  if (focal <= outer && lines[focal]!.cutoff > 0) return [...steps, shifted(lines, space, spacing, 0, 0)];
  for (let index = outer; index < focal; index++) {
    const step = steps.at(-1)!;
    let target = lines.length - 1;
    if (index > 0) {
      const { size } = lines[index - 1]!;
      const found = step.findIndex((line, at) => at >= lastFocal(step) && line.size === size);
      target = (found < 0 ? step.length - 1 : found) - 1;
    }
    steps.push(shifted(step, space, spacing, outer, target));
  }
  if (padding) {
    const step = steps.pop()!;
    steps.push(padded(step, space, spacing, padding, firstFocal(step)));
  }
  return steps;
}

/** And to those at its end, where the last one is. */
function endSteps(lines: Keylines, space: number, spacing: number, padding: number): Keylines[] {
  const steps = [lines];
  const focal = lastFocal(lines);
  const outer = lines.findLastIndex((line) => !line.anchor);
  if (lines[focal]!.offset + lines[focal]!.size / 2 <= space && focal === outer) {
    if (padding) steps.push(padded(lines, space, spacing, -padding, focal));
    return steps;
  }
  if (outer <= focal && lines[focal]!.cutoff > 0) return [...steps, shifted(lines, space, spacing, 0, 0)];
  for (let index = outer; index > focal; index--) {
    const step = steps.at(-1)!;
    let target = 0;
    if (index < lines.length - 1) {
      const { size } = lines[index + 1]!;
      const found = step.findLastIndex((line, at) => at < firstFocal(step) && line.size === size);
      target = Math.max(0, found) + 1;
    }
    steps.push(shifted(step, space, spacing, outer, target));
  }
  if (padding) {
    const step = steps.pop()!;
    steps.push(padded(step, space, spacing, -padding, lastFocal(step)));
  }
  return steps;
}

/** How far along the way each step is, from 0 to 1. */
function stepPoints(steps: Keylines[], distance: number, atStart: boolean): number[] {
  const points = [0];
  if (!distance) return points;
  for (let index = 1; index < steps.length; index++) {
    const [before, now] = [steps[index - 1]!, steps[index]!];
    const moved = atStart
      ? now[0]!.unadjusted - before[0]!.unadjusted
      : before.at(-1)!.unadjusted - now.at(-1)!.unadjusted;
    points.push(index === steps.length - 1 ? 1 : points[index - 1]! + moved / distance);
  }
  return points;
}

const between = (from: Keyline, to: Keyline, fraction: number): Keyline => ({
  size: mix(from.size, to.size, fraction),
  offset: mix(from.offset, to.offset, fraction),
  unadjusted: mix(from.unadjusted, to.unadjusted, fraction),
  cutoff: mix(from.cutoff, to.cutoff, fraction),
  focal: (fraction < 0.5 ? from : to).focal,
  anchor: (fraction < 0.5 ? from : to).anchor,
  pivot: (fraction < 0.5 ? from : to).pivot,
});

/** Where a carousel's items are, for each place it can be scrolled to. */
export interface Strategy {
  /** The full size of an item. */
  readonly itemSize: number;
  /** The smallest an item is while the carousel rests. */
  readonly smallest: number;
  /** The length of all items. */
  readonly length: number;
  readonly maxScroll: number;
  /** Where the carousel rests with each item in its place. */
  readonly snaps: readonly number[];
  /** How much of an item shows, and how far its middle is moved, with the carousel scrolled to `scroll`. */
  at(index: number, scroll: number): { size: number; shift: number };
}

export function strategyOf(
  lines: Keylines,
  space: number,
  spacing: number,
  padding: number,
  count: number,
): Strategy | null {
  if (!lines.length || !count) return null;
  const itemSize = lines[firstFocal(lines)]!.size;
  const pitch = itemSize + spacing;
  const length = pitch * count - spacing;
  const maxScroll = Math.max(0, length - space);
  const starts = startSteps(lines, space, spacing, padding);
  const ends = endSteps(lines, space, spacing, padding);
  const startShift = Math.max(starts.at(-1)![0]!.unadjusted - lines[0]!.unadjusted, padding);
  const endShift = Math.max(lines.at(-1)!.unadjusted - ends.at(-1)!.at(-1)!.unadjusted, padding);
  const startPoints = stepPoints(starts, startShift, true);
  const endPoints = stepPoints(ends, endShift, false);

  const linesAt = (scroll: number): Keylines => {
    const place = Math.max(0, scroll);
    const endFrom = Math.max(0, maxScroll - endShift);
    if (place >= startShift && place <= endFrom) return lines;
    let [steps, points] = [starts, startPoints];
    let along = startShift > 0 ? clamp(1 - place / startShift, 0, 1) : 0;
    if (place > endFrom) {
      [steps, points] = [ends, endPoints];
      along = maxScroll > endFrom ? clamp((place - endFrom) / (maxScroll - endFrom), 0, 1) : 1;
      // Few items: straight from the start's keylines to the end's.
      if (endFrom < 0.01 && starts.length === 2 && ends.length === 2) steps = [starts[1]!, ends[1]!];
    }
    for (let index = 1; index < steps.length && index < points.length; index++) {
      if (along > points[index]!) continue;
      const [low, high] = [points[index - 1]!, points[index]!];
      const fraction = high > low ? clamp((along - low) / (high - low), 0, 1) : 1;
      return steps[index - 1]!.map((line, at) => between(line, steps[index]![at]!, fraction));
    }
    return steps[0]!;
  };

  const snapOf = (index: number): number => {
    let line = lines[firstFocal(lines)]!;
    if (index < starts.length) {
      const step = starts[starts.length - 1 - index]!;
      line = step[firstFocal(step)]!;
    }
    const fromEnd = count - 1 - index;
    if (fromEnd < ends.length && count > lastFocal(lines) - firstFocal(lines) + 1) {
      const step = ends[ends.length - 1 - fromEnd]!;
      line = step[lastFocal(step)]!;
    }
    return clamp(index * pitch - (line.unadjusted - itemSize / 2), 0, maxScroll);
  };

  let last: { scroll: number; lines: Keylines } | null = null;
  return {
    itemSize,
    smallest: Math.min(
      ...[...starts, ...ends].flatMap((step) => step.filter((line) => !line.anchor).map((line) => line.size)),
    ),
    length,
    maxScroll,
    snaps: Array.from({ length: count }, (_, index) => snapOf(index)),
    at(index, scroll) {
      if (last?.scroll !== scroll) last = { scroll, lines: linesAt(scroll) };
      const shown = last.lines;
      const middle = index * pitch + itemSize / 2 - scroll;
      const before = shown.findLast((line) => line.unadjusted < middle) ?? shown[0]!;
      const after = shown.find((line) => line.unadjusted >= middle) ?? shown.at(-1)!;
      if (before === after) {
        return {
          size: before.size,
          shift: before.offset - middle + (middle - before.unadjusted) / before.size,
        };
      }
      const line = between(before, after, (middle - before.unadjusted) / (after.unadjusted - before.unadjusted));
      return { size: line.size, shift: line.offset - middle };
    },
  };
}

/**
 * How far along `size` is from the narrowest an item gets, 0, to its full
 * size, 1; 1 too where every item is the same size.
 */
export const shownOf = ({ itemSize, smallest }: Strategy, size: number): number =>
  itemSize - smallest >= 1 ? (size - smallest) / (itemSize - smallest) : 1;
