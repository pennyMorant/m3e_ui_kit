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
  Canvas,
  createAnimatedValue,
  effect,
  type JSX,
  PanResponder,
  reduceMotion,
  safeArea,
  signal,
  untracked,
  View,
  type ViewStyle,
  windowSize,
} from "nsh";
import { Tab, Tabs } from "nsh/base";
import { M3EHaptics } from "../primitives/haptics";
import { animateNextLayout, elevation, stateStyles } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { m3eColors, M3EMotion, m3eTransition, withAlpha } from "../theme/theme";
import { DestinationIcon, type M3ENavigationProps } from "./destination";

/** The floating bar's own spring, for its pill and its items: the other kits' `snapSpring`. */
const SNAP = { stiffness: 520, damping: 32 } as const;
/** A flick goes one destination on. */
const FLING = 450;
/** A finger that has been still for so many milliseconds is not flicking. */
const STILL = 60;
const OVERSHOOT = 4;
/** Around the items. */
const PADDING = 8;

/**
 * The kit's floating navigation bar: a capsule whose pill slides to the
 * destination chosen and opens to its label. The pill can be dragged too:
 * the destination under it is chosen when it is let go.
 */
export function M3EShellNavBar(props: M3ENavigationProps): JSX.Element {
  // The pill, along the items.
  const left = createAnimatedValue(0);
  const width = createAnimatedValue(0);
  let placed = false;
  const dragging = signal(false);
  const preview = signal<number | null>(null);
  const slots: { x: number; width: number }[] = [];
  let moved = 0;
  const lit = () => preview() ?? props.index;
  const select = (index: number) => {
    if (index === props.index) return;
    animateNextLayout(SNAP);
    props.onSelect(index);
  };
  /** Springs the pill to the current item: at once the first time. */
  const settle = (velocity?: number) =>
    untracked(() => {
      const slot = slots[props.index];
      if (!slot || dragging()) return;
      if (!placed || reduceMotion()) {
        placed = true;
        left.set(slot.x);
        width.set(slot.width);
      } else {
        left.spring(slot.x, velocity === undefined ? SNAP : { ...SNAP, velocity });
        width.spring(slot.width, SNAP);
      }
    });
  effect(() => {
    if (props.index >= 0) settle();
  });
  /** How far the pill can go, with a little give at the ends. */
  const reach = (dx: number) => {
    const from = slots[props.index];
    const last = slots[props.destinations.length - 1];
    const first = slots[0];
    if (!from || !first || !last) return 0;
    const low = Math.min(first.x, last.x) - from.x;
    const high = Math.max(first.x + first.width, last.x + last.width) - (from.x + from.width);
    return Math.min(high + OVERSHOOT, Math.max(low - OVERSHOOT, dx));
  };
  const nearest = (dx: number) => {
    const from = slots[props.index];
    if (!from) return props.index;
    const middle = from.x + from.width / 2 + dx;
    let best = props.index;
    let distance = Number.POSITIVE_INFINITY;
    slots.forEach((slot, index) => {
      const away = Math.abs(slot.x + slot.width / 2 - middle);
      if (index < props.destinations.length && away < distance) [best, distance] = [index, away];
    });
    return best;
  };
  const finish = (velocity: number, commit: boolean) => {
    const from = props.index;
    let target = commit ? (preview() ?? from) : from;
    if (commit && target === from && Math.abs(velocity) >= FLING) {
      // A flick from where it is goes to the next one that way.
      const next = slots.findIndex(
        (_, index) => Math.abs(index - from) === 1 && slots[index]!.x > slots[from]!.x === velocity > 0,
      );
      if (next >= 0) target = next;
    }
    dragging.set(false);
    preview.set(null);
    select(target);
    settle(velocity);
  };
  const pan = PanResponder.create({
    onMoveShouldSetPanResponder: (_, gesture) =>
      props.destinations.length > 1 && Math.abs(gesture.dx) > 8 && Math.abs(gesture.dx) > Math.abs(gesture.dy),
    onPanResponderGrant: () => {
      dragging.set(true);
      preview.set(props.index);
      moved = Date.now();
      M3EHaptics.selection();
    },
    onPanResponderMove: (_, gesture) => {
      const dx = reach(gesture.dx);
      moved = Date.now();
      left.set((slots[props.index]?.x ?? 0) + dx);
      const over = nearest(dx);
      if (over !== untracked(preview)) {
        M3EHaptics.selection();
        preview.set(over);
      }
    },
    onPanResponderRelease: (_, gesture) => finish(Date.now() - moved < STILL ? gesture.vx : 0, true),
    onPanResponderTerminate: () => finish(0, false),
  });
  return (
    <View
      {...pan.panHandlers}
      style={{
        alignSelf: "center",
        minHeight: 64,
        padding: PADDING,
        borderRadius: 999,
        borderWidth: 0.6,
        borderColor: withAlpha(m3eColors().outlineVariant, 0.3),
        backgroundColor: m3eColors().surfaceContainer,
        boxShadow: elevation[3],
      }}
    >
      <Canvas
        accessible={false}
        style={{ position: "absolute", left: 0, right: 0, top: 0, bottom: 0 }}
        draw={(cx, { height }) => {
          if (!props.destinations[props.index]) return;
          // Held, it is a little larger, over a shadow.
          const grown = dragging() ? 0.01 : 0;
          const tall = (height - PADDING * 2) * (1 + grown * 2);
          if (dragging()) {
            cx.shadowColor = withAlpha(m3eColors().scrim, 0.2);
            cx.shadowBlur = 12;
            cx.shadowOffsetY = 3;
          }
          cx.fillStyle = m3eColors().secondaryContainer;
          cx.beginPath();
          cx.roundRect(
            left.sub(width.mul(grown)).add(PADDING),
            (height - tall) / 2,
            width.mul(1 + grown * 2),
            tall,
            tall / 2,
          );
          cx.fill();
        }}
      />
      <Tabs orientation="horizontal" style={{ flexDirection: "row", gap: 4 }}>
        <Each of={props.destinations} key={(_, index) => index}>
          {(destination, index) => {
            const selected = () => index() === props.index;
            const color = () => (index() === lit() ? m3eColors().onSecondaryContainer : m3eColors().onSurfaceVariant);
            return (
              <Tab
                selected={selected()}
                accessibilityLabel={destination().label}
                onPress={() => {
                  if (!selected()) M3EHaptics.selection();
                  select(index());
                }}
                onLayout={({ bounds }) => {
                  slots[index()] = { x: bounds.origin.x, width: bounds.size.width };
                  if (selected()) settle();
                }}
                style={{
                  flexDirection: "row",
                  alignItems: "center",
                  justifyContent: "center",
                  height: 48,
                  minWidth: 48,
                  paddingHorizontal: selected() ? 16 : 12,
                  borderRadius: 24,
                }}
                focusVisibleStyle={{ backgroundColor: withAlpha(m3eColors().onSurface, 0.1) }}
              >
                <DestinationIcon destination={destination()} selected={selected()} color={color()} />
                <If when={selected()}>
                  <M3EText role="segmentLabel" color={color()} lines={1} style={{ marginStart: 8, maxWidth: 120 }}>
                    {destination().label}
                  </M3EText>
                </If>
              </Tab>
            );
          }}
        </Each>
      </Tabs>
    </View>
  );
}

/** The indicator behind an item's icon: it grows from the middle as the item is chosen. */
const indicator = (selected: boolean): ViewStyle => ({
  position: "absolute",
  left: 0,
  right: 0,
  top: 0,
  bottom: 0,
  borderRadius: 999,
  backgroundColor: m3eColors().secondaryContainer,
  opacity: selected ? 1 : 0,
  scale: [selected ? 1 : 0.4, 1],
  ...m3eTransition("transform, opacity", M3EMotion.fastSpatial),
});

/** An item of the short bar or of the rail: its icon in an indicator, with the label under it or beside it. */
export function NavigationItem(
  props: Omit<M3ENavigationProps, "onSelect" | "index"> & {
    at: number;
    selected: boolean;
    onPress: () => void;
    /** The label beside the icon, inside the indicator. */
    beside: boolean;
    /** The indicator's height and padding beside a label: the bar's 40, or the rail's 56. */
    height: number;
    style?: ViewStyle;
  },
): JSX.Element {
  const destination = () => props.destinations[props.at]!;
  const icon = () => (props.selected ? m3eColors().onSecondaryContainer : m3eColors().onSurfaceVariant);
  const label = () =>
    props.selected
      ? props.beside
        ? m3eColors().onSecondaryContainer
        : m3eColors().secondary
      : m3eColors().onSurfaceVariant;
  const layer = () => stateStyles(null, icon());
  return (
    <Tab
      selected={props.selected}
      accessibilityLabel={destination().label}
      onPress={() => {
        if (!props.selected) M3EHaptics.selection();
        props.onPress();
      }}
      class="group"
      style={{ alignItems: "center", justifyContent: "center", ...props.style }}
    >
      <View
        style={
          props.beside
            ? {
                flexDirection: "row",
                alignItems: "center",
                height: props.height,
                paddingHorizontal: 16,
                borderRadius: 999,
              }
            : { alignItems: "center", justifyContent: "center", width: 56, height: 32, borderRadius: 16 }
        }
      >
        <View style={indicator(props.selected)} />
        <View
          class="opacity-0 group-hover:opacity-100 group-focus-visible:opacity-100 group-active:opacity-100"
          style={{
            position: "absolute",
            left: 0,
            right: 0,
            top: 0,
            bottom: 0,
            borderRadius: 999,
            ...layer().hoverStyle,
          }}
        />
        <DestinationIcon destination={destination()} selected={props.selected} color={icon()} />
        <If when={props.beside}>
          <M3EText
            role={props.height > 40 ? "label" : "supportingLabel"}
            color={label()}
            lines={1}
            style={{ marginStart: props.height > 40 ? 8 : 4 }}
          >
            {destination().label}
          </M3EText>
        </If>
      </View>
      <If when={!props.beside}>
        <M3EText role="supportingLabel" color={label()} lines={1} style={{ marginTop: 4 }}>
          {destination().label}
        </M3EText>
      </If>
    </Tab>
  );
}

/** Material's short navigation bar, along the bottom of the window: the labels are beside the icons where it is wide. */
export function M3EShortNavigationBar(props: M3ENavigationProps): JSX.Element {
  const wide = () => windowSize().width >= 600;
  return (
    <View
      style={{
        backgroundColor: m3eColors().surfaceContainer,
        paddingBottom: safeArea().bottom,
        paddingLeft: safeArea().left,
        paddingRight: safeArea().right,
      }}
    >
      <Tabs orientation="horizontal" style={{ flexDirection: "row", minHeight: 64, justifyContent: "center" }}>
        <Each of={props.destinations} key={(_, index) => index}>
          {(_, index) => (
            <NavigationItem
              destinations={props.destinations}
              at={index()}
              selected={index() === props.index}
              onPress={() => props.onSelect(index())}
              beside={wide()}
              height={40}
              style={wide() ? { paddingHorizontal: 4 } : { flex: 1, paddingVertical: 6 }}
            />
          )}
        </Each>
      </Tabs>
    </View>
  );
}

/** The kit's bottom navigation: the floating bar, or Material's with `variant="standard"`. */
export function M3ENavBar(props: M3ENavigationProps & { variant?: "floating" | "standard" }): JSX.Element {
  return (
    <If when={props.variant === "standard"} else={<M3EShellNavBar {...props} />}>
      <M3EShortNavigationBar {...props} />
    </If>
  );
}
