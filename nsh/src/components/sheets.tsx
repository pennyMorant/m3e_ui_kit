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
  type AnimatedValue,
  createAnimatedValue,
  effect,
  type JSX,
  type PanEvent,
  platform,
  reduceMotion,
  safeArea,
  Scroll,
  type ScrollRef,
  signal,
  View,
  type ViewStyle,
} from "nsh";
import { Button } from "nsh/base";
import { M3EHaptics } from "../primitives/haptics";
import { M3EIcon } from "../primitives/icons";
import { elevation, type M3ETinted, stateStyles } from "../primitives/look";
import { m3eString } from "../theme/strings";
import { m3eColors, M3EMotion } from "../theme/theme";
import { M3ESegmentedList } from "./list-item";
import { M3EBottomSheet } from "./overlays";

/** One of the options of an `M3EOptionSheet`. */
export interface M3EOption<T> {
  readonly value: T;
  readonly label: string;
  readonly supportingText?: string;
  /** A 24-point icon, drawn in the colour it is given. */
  readonly icon?: M3ETinted;
}

/** A bottom sheet to choose one of a list from, in place of a dropdown. Choosing closes it. */
export function M3EOptionSheet<T extends string | number>(props: {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  title: string;
  subtitle?: string;
  options: readonly M3EOption<T>[];
  value: T | null;
  onChange: (value: T) => void;
}): JSX.Element {
  // A long list opens at the chosen one, as the other kits'.
  let scroller: ScrollRef | undefined;
  const room = signal(0);
  const tall = signal(0);
  let shownAt = false;
  effect(() => {
    if (props.open) return;
    // Its content is made anew on each opening.
    shownAt = false;
    room.set(0);
    tall.set(0);
  });
  effect(() => {
    const at = props.options.findIndex((option) => option.value === props.value);
    if (!props.open || shownAt || !room() || !tall()) return;
    shownAt = true;
    const middle = (tall() * (at + 0.5)) / props.options.length;
    if (at > 0 && tall() > room()) {
      scroller?.scrollTo({ y: Math.min(tall() - room(), Math.max(0, middle - room() / 2)), animated: false });
    }
  });
  return (
    <M3EBottomSheet open={props.open} onOpenChange={props.onOpenChange} title={props.title} subtitle={props.subtitle}>
      <Scroll
        ref={scroller}
        onLayout={({ bounds }) => room.set(bounds.size.height)}
        style={{ flexGrow: 0, flexShrink: 1, maxHeight: 480 }}
        keyboardShouldPersistTaps="handled"
      >
        <View onLayout={({ bounds }) => tall.set(bounds.size.height)}>
          <M3ESegmentedList
            choiceLabel={props.title}
            items={props.options.map((option) => ({
              title: option.label,
              supportingText: option.supportingText,
              leading: option.icon,
              trailing: option.value === props.value ? (color) => <M3EIcon name="check" color={color} /> : undefined,
              selected: option.value === props.value,
              onPress: () => {
                if (option.value !== props.value) props.onChange(option.value);
                props.onOpenChange(false);
              },
            }))}
          />
        </View>
      </Scroll>
    </M3EBottomSheet>
  );
}

/** How far a drag has to go, and how fast a flick, to move the sheet: Compose's `BottomSheetScaffold`. */
const THRESHOLD = 56;
const FLING = 125;
/** On iOS a list in the sheet keeps a drag down at its top, and bounces: the sheet goes with it. */
const BOUNCES = platform.os === "ios";

/** What the list of a sheet's content takes, `<Scroll {...list}>`, to share its drags with the sheet. */
export interface M3ESheetList {
  readonly scrollable: boolean;
  readonly bounces: boolean;
  /** Keeps it to the sheet's height: put it into a `style` of its own, too. */
  readonly style: ViewStyle;
  readonly scrollValue: AnimatedValue;
  readonly onScroll: (event: { offset: { y: number } }) => void;
  readonly onScrollDragEnd: (event: { offset: { y: number } }) => void;
}

/**
 * A page with a sheet that stays at its bottom: it peeks out by
 * `peekHeight`, and is dragged, or its handle pressed, to show all of it.
 *
 * A list in it needs what `sheet`, as a function, is given:
 *
 *     sheet={(list) => <Scroll {...list}>...</Scroll>}
 *
 * It scrolls once the sheet is expanded, and at its top a drag down brings
 * the sheet back. Without them the content of an expanded sheet keeps its
 * drags, and the handle takes the sheet's.
 */
export function M3EBottomSheetScaffold(props: {
  expanded: boolean;
  onExpandedChange: (expanded: boolean) => void;
  /** The sheet's content, under its handle; a function of what its list takes, if it has one. */
  sheet: JSX.Element | ((list: M3ESheetList) => JSX.Element);
  /** From the window's bottom edge: 56 by default, and the home indicator's height. */
  peekHeight?: number;
  /** The page. Leave `peekHeight` free at its bottom. */
  children?: JSX.Element;
}): JSX.Element {
  const page = signal(0);
  const sheet = signal(0);
  const peek = () => props.peekHeight ?? 56 + safeArea().bottom;
  /** How far down the sheet is from all of it showing. */
  const range = () => Math.max(0, sheet() - peek());
  const y = createAnimatedValue(0);
  let last: { expanded: boolean; range: number } | null = null;
  const settle = (velocity?: number) => {
    const to = props.expanded ? 0 : range();
    if (reduceMotion()) y.set(to);
    else y.spring(to, { ...M3EMotion.defaultSpatial, ...(velocity === undefined ? {} : { velocity }) });
  };
  effect(() => {
    const now = { expanded: props.expanded, range: range() };
    if (!sheet()) return;
    // A sheet whose content has changed size is where it belongs at once.
    if (!last || last.expanded === now.expanded) y.set(now.expanded ? 0 : now.range);
    else settle();
    last = now;
  });
  // Neither past its top nor out of sight, but for the spring's overshoot:
  // the sheet goes on below the edge, so that it shows no gap.
  const place = () => {
    const [from, to] = [-24, range() + 24];
    return y.interpolate({ inputRange: [from, to], outputRange: [from, to] });
  };
  const end = (from: number, moved: number, velocity: number) => {
    const next = Math.abs(velocity) >= FLING ? velocity < 0 : from ? moved < THRESHOLD : moved < -THRESHOLD;
    if (next === props.expanded) settle(velocity);
    else {
      M3EHaptics.selection();
      props.onExpandedChange(next);
      // The app has kept it where it was.
      if (props.expanded !== next) settle(velocity);
    }
  };
  const content = props.sheet;
  const shares = typeof content === "function";
  const atTop = signal(true);
  const scrolled = createAnimatedValue(0);
  const list: M3ESheetList = {
    get scrollable() {
      return props.expanded || !range();
    },
    get bounces() {
      return !range() || (BOUNCES && props.expanded);
    },
    style: { flexShrink: 1 },
    scrollValue: scrolled,
    onScroll: ({ offset }) => atTop.set(offset.y < 1),
    onScrollDragEnd: ({ offset }) => {
      // A bounce goes half as far as the finger.
      if (!BOUNCES || !props.expanded || !range() || offset.y > -THRESHOLD / 2) return;
      // The bounce ends with the list's scrolling: the sheet goes on from there by itself.
      y.set(-offset.y);
      end(1, THRESHOLD, 0);
    },
  };
  /** Whether a drag on the content moves the sheet: not one of a list that is on its way. */
  const drags = () => range() > 0 && (!props.expanded || (shares && !BOUNCES && atTop()));
  /** How far a list pulled down past its top takes the sheet with it. */
  const pulled = (sign: 1 | -1) =>
    scrolled.interpolate({
      inputRange: [-1000, 0],
      outputRange: [BOUNCES && range() ? sign * 1000 : 0, 0],
    });
  const released = (e: PanEvent) => end(props.expanded ? 1 : 0, e.translation.y, e.cancelled ? 0 : e.velocity.y);
  return (
    <View
      onLayout={({ bounds }) => page.set(bounds.size.height)}
      style={{ flex: 1, overflow: "hidden", backgroundColor: m3eColors().surface }}
    >
      <View style={{ flex: 1 }}>{props.children}</View>
      <View
        onLayout={({ bounds }) => sheet.set(bounds.size.height)}
        style={{
          position: "absolute",
          bottom: 0,
          alignSelf: "center",
          width: "100%",
          maxWidth: 640,
          minHeight: peek(),
          maxHeight: Math.max(0, page() - safeArea().top),
          borderTopLeftRadius: 28,
          borderTopRightRadius: 28,
          backgroundColor: m3eColors().surfaceContainerLow,
          boxShadow: elevation[1],
          translate: [0, place().add(pulled(1))],
        }}
      >
        <View
          style={{
            position: "absolute",
            left: 0,
            right: 0,
            top: "100%",
            height: 32,
            backgroundColor: m3eColors().surfaceContainerLow,
          }}
        />
        <View pan={{ y }} onPanEnd={released}>
          <Button
            accessibilityLabel={m3eString("dragHandle")}
            expanded={props.expanded}
            onPress={() => {
              M3EHaptics.selection();
              props.onExpandedChange(!props.expanded);
            }}
            style={{ height: 48, alignItems: "center", justifyContent: "center", borderRadius: 24 }}
            {...stateStyles(null, m3eColors().onSurface)}
          >
            <View style={{ width: 32, height: 4, borderRadius: 2, backgroundColor: m3eColors().onSurfaceVariant }} />
          </Button>
        </View>
        <View
          pan={drags() ? { y } : undefined}
          panActivation={{ direction: props.expanded ? "down" : "up" }}
          onPanEnd={released}
          // The list moves down in its bounce: the sheet does, and it stays in it.
          style={{ flexShrink: 1, translate: [0, pulled(-1)] }}
        >
          {typeof content === "function" ? content(list) : content}
        </View>
      </View>
    </View>
  );
}
