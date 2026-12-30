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

import {
  type AnimatedNode,
  computed,
  createAnimatedValue,
  effect,
  type JSX,
  Scroll,
  type ScrollRef,
  signal,
  untracked,
  View,
  type ViewStyle,
} from "nsh";
import { Button } from "nsh/base";
import { direction } from "../primitives/direction";
import { M3EHaptics } from "../primitives/haptics";
import { m3eColors, M3EMotion, m3eTransition, stateLayer, withAlpha } from "../theme/theme";
import { hero, multiBrowse, type Strategy, strategyOf, uncontained } from "./keylines";

/** Compose's `HorizontalMultiBrowseCarousel`, `HorizontalCenteredHeroCarousel` and `HorizontalUncontainedCarousel`. */
export type M3ECarouselVariant = "multiBrowse" | "hero" | "uncontained";

/** What an item of a carousel can follow as it is scrolled. Read both in JSX. */
export interface M3ECarouselMask {
  /** From 0, for an item as small as they get, to 1 for one that shows whole: the opacity of a caption. */
  readonly shown: () => AnimatedNode;
  /** How far the item's own edge is behind the one that shows, for `translate`: a caption moved by it stays in sight. */
  readonly inset: () => AnimatedNode;
}

interface Track {
  readonly stops: number[];
  readonly size: number[];
  readonly shift: number[];
}

/** How far apart the places looked at are, and how far off the lines between those kept may be, in points. */
const STEP = 4;
const NEAR = 0.2;

/** What an item does while it is in sight, as lines from stop to stop, for the phone to follow without the app. */
function trackOf(strategy: Strategy, index: number, space: number, spacing: number): Track {
  const from = index * (strategy.itemSize + spacing);
  const low = Math.max(0, Math.min(from - space - strategy.itemSize, strategy.maxScroll));
  const high = Math.max(low, Math.min(from + 2 * strategy.itemSize, strategy.maxScroll));
  const count = Math.max(1, Math.ceil((high - low) / STEP));
  const all = Array.from({ length: count + 1 }, (_, step) => {
    const scroll = low + ((high - low) * step) / count;
    return { scroll, ...strategy.at(index, scroll) };
  });
  const kept = new Set([0, count]);
  const keep = (first: number, last: number): void => {
    let [worst, off] = [first, NEAR];
    for (let at = first + 1; at < last; at++) {
      const along = (at - first) / (last - first);
      const away = (of: "size" | "shift") =>
        Math.abs(all[at]![of] - (all[first]![of] + (all[last]![of] - all[first]![of]) * along));
      const most = Math.max(away("size"), away("shift"));
      if (most > off) [worst, off] = [at, most];
    }
    if (worst === first) return;
    kept.add(worst);
    keep(first, worst);
    keep(worst, last);
  };
  keep(0, count);
  const points = [...kept].sort((a, b) => a - b).map((at) => all[at]!);
  return {
    // A carousel that does not scroll has one place, and a line two ends.
    stops: points.map(({ scroll }, at) => (high > low ? scroll : low + at)),
    size: points.map(({ size }) => size),
    shift: points.map(({ shift }) => shift),
  };
}

/**
 * Material's carousel: items side by side, that grow as they come into its
 * middle and narrow as they leave. A flick goes to the next item, but in an
 * `"uncontained"` one, which scrolls freely. All items are made at once:
 * it is for a few, not for a long list.
 */
export function M3ECarousel(props: {
  /** `"multiBrowse"` by default: large, medium and small items. `"hero"` has one large item between two small ones, and `"uncontained"` items of one size. */
  variant?: M3ECarouselVariant;
  count: number;
  /** An item's content. It fills the item, whose middle shows while it is narrow. */
  item: (index: number, mask: M3ECarouselMask) => JSX.Element;
  /** Of its items, in points. */
  height: number;
  /** How wide a large item should be: 186 by default, and as wide as fits in a `"hero"`. */
  itemWidth?: number;
  /** Between the items: 8 by default. */
  spacing?: number;
  /** Room before the first item and after the last: 0 by default. */
  padding?: number;
  /** Of the items' corners: 28 by default. */
  radius?: number;
  /** What it shows, for screen readers. */
  accessibilityLabel: string;
  /** The item in its place. The carousel scrolls to it as it changes. */
  index?: number;
  onIndexChange?: (index: number) => void;
  /** An item is pressed. */
  onPress?: (index: number) => void;
  /** What an item shows, for screen readers, when its content does not say. */
  itemLabel?: (index: number) => string;
  style?: ViewStyle;
}): JSX.Element {
  let scroller: ScrollRef | undefined;
  const { rtl, probe } = direction();
  const space = signal(0);
  const scrolled = createAnimatedValue(0);
  const spacing = () => props.spacing ?? 8;
  const variant = () => props.variant ?? "multiBrowse";
  const strategy = computed(() => {
    const [room, gap, count] = [space(), spacing(), props.count];
    const lines = {
      multiBrowse: () => multiBrowse(room, gap, props.itemWidth ?? 186, count),
      hero: () => hero(room, gap, props.itemWidth ?? null, count),
      uncontained: () => uncontained(room, gap, props.itemWidth ?? 186),
    }[variant()]();
    return strategyOf(lines, room, gap, props.padding ?? 0, count);
  });
  /** From the start as the layout runs, to the scroll view's own offset, and back. */
  const turned = (x: number) => (rtl() ? (strategy()?.maxScroll ?? 0) - x : x);
  const place = computed<AnimatedNode>(() => (rtl() ? scrolled.mul(-1).add(strategy()?.maxScroll ?? 0) : scrolled));
  /** Where it is scrolled to, from the start, and the item in its place there. */
  let at = 0;
  let current = 0;
  let laidOut: Strategy | null = null;
  effect(() => {
    const now = strategy();
    const turnedNow = rtl();
    const wanted = props.index;
    if (!now) return;
    if (wanted !== undefined && now.snaps[wanted] !== undefined) current = wanted;
    current = Math.min(current, now.snaps.length - 1);
    const snap = now.snaps[current]!;
    const anew = laidOut !== now;
    laidOut = now;
    if (!anew && Math.abs(snap - at) < 1) return;
    at = snap;
    const x = turnedNow ? now.maxScroll - snap : snap;
    // Laid out anew it stays with its item, and the scroll view says
    // nothing until it moves. The items that make it as long as this come
    // in this same update.
    if (anew) scrolled.set(x);
    queueMicrotask(() => scroller?.scrollTo({ x, animated: !anew }));
  });
  const rest = (x: number) => {
    const now = untracked(strategy);
    if (!now) return;
    at = untracked(() => turned(x));
    const off = (index: number) => Math.abs(now.snaps[index]! - at);
    const shown = untracked(() => props.index);
    // The last few may share a place: the one known is as good as another.
    if (now.snaps[current] !== undefined && off(current) < 1 && (shown === undefined || shown === current)) return;
    let next = 0;
    for (let index = 1; index < now.snaps.length; index++) if (off(index) < off(next) - 0.5) next = index;
    current = next;
    if (next !== shown) props.onIndexChange?.(next);
  };
  const snaps = () =>
    [...new Set((strategy()?.snaps ?? []).map((x) => Math.round(turned(x) * 2) / 2))].sort((a, b) => a - b);

  // An item narrower than its two corners has rounder ones: a pill's. They
  // are no part of what the phone moves by itself, so they change, once, as
  // an item becomes narrow or wide.
  const corner = () => props.radius ?? 28;
  const narrow = signal<ReadonlySet<number>>(new Set());
  const look = (scroll: number) => {
    const now = strategy();
    if (!now) return;
    const next = new Set<number>();
    for (let index = 0; index < props.count; index++) {
      if (now.at(index, scroll).size < corner() * 2 - 1) next.add(index);
    }
    const old = untracked(narrow);
    if (next.size !== old.size || [...next].some((index) => !old.has(index))) narrow.set(next);
  };
  effect(() => {
    strategy();
    look(at);
  });

  const item = (index: number) => {
    const track = computed(() => trackOf(strategy()!, index, space(), spacing()));
    const of = (output: (size: number, shift: number) => number) => {
      const { stops, size, shift } = track();
      return place().interpolate({
        inputRange: stops,
        outputRange: size.map((value, at) => output(value, shift[at]!)),
      });
    };
    const full = () => strategy()!.itemSize;
    const inset = (size: number) => (full() - size) / 2;
    const sign = () => (rtl() ? -1 : 1);
    const mask: M3ECarouselMask = {
      shown: () => of((size) => (size - strategy()!.smallest) / Math.max(1, full() - strategy()!.smallest)),
      inset: () => of((size) => sign() * inset(size)),
    };
    // Two views of the item's size, each moved to one side, show between
    // them what is masked, with the corners of both: a width that changes
    // would be laid out on every frame, and a move is not. The outer one
    // reaches beyond what shows only under the next item, which takes its own
    // presses. It is the item itself: Android draws no view whose own place,
    // unmoved, is out of sight.
    const fill: ViewStyle = { position: "absolute", left: 0, top: 0, width: "100%", height: "100%" };
    const corners = (): ViewStyle => ({
      overflow: "hidden",
      borderRadius: narrow().has(index) ? Math.min(corner(), strategy()!.smallest / 2) : corner(),
      ...m3eTransition("border-radius", M3EMotion.fastEffects),
    });
    return (
      <View
        style={{
          ...corners(),
          position: "absolute",
          top: 0,
          start: index * (full() + spacing()),
          width: full(),
          height: props.height,
          translate: [of((size, shift) => sign() * (shift + inset(size))), 0],
        }}
      >
        <View style={{ ...corners(), ...fill, translate: [of((size) => -2 * sign() * inset(size)), 0] }}>
          <View style={{ ...fill, translate: [of((size) => sign() * inset(size)), 0] }}>
            <If
              when={props.onPress}
              else={
                <View
                  accessible={props.itemLabel ? true : undefined}
                  accessibilityLabel={props.itemLabel?.(index)}
                  style={fill}
                >
                  {props.item(index, mask)}
                </View>
              }
            >
              <Button
                class="group"
                accessibilityLabel={props.itemLabel?.(index)}
                onPress={() => {
                  M3EHaptics.selection();
                  props.onPress?.(index);
                }}
                style={fill}
              >
                {props.item(index, mask)}
                <View
                  accessible={false}
                  class="opacity-0 group-hover:opacity-80 group-focus-visible:opacity-100 group-active:opacity-100"
                  style={{
                    ...fill,
                    pointerEvents: "none",
                    backgroundColor: withAlpha(m3eColors().onSurface, stateLayer.pressed),
                  }}
                />
              </Button>
            </If>
          </View>
        </View>
      </View>
    );
  };
  return (
    <View
      role="list"
      accessibilityLabel={props.accessibilityLabel}
      onLayout={({ bounds }) => space.set(bounds.size.width)}
      style={{ height: props.height, ...props.style }}
    >
      {probe}
      <If when={strategy()}>
        <Scroll
          ref={scroller}
          horizontal
          scrollbar={false}
          scrollValue={scrolled}
          snapToOffsets={variant() === "uncontained" ? [] : snaps()}
          disableIntervalMomentum={variant() !== "uncontained"}
          decelerationRate={variant() === "uncontained" ? "normal" : "fast"}
          onScroll={({ offset }) => {
            at = untracked(() => turned(offset.x));
            untracked(() => look(at));
          }}
          onScrollEnd={({ offset }) => rest(offset.x)}
          style={{ flex: 1 }}
        >
          <View style={{ width: strategy()?.length ?? 0, height: props.height }}>
            <Each of={Array.from({ length: props.count }, (_, index) => index)} key={(index) => index}>
              {(index) => item(untracked(index))}
            </Each>
          </View>
        </Scroll>
      </If>
    </View>
  );
}
