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
  context,
  createAnimatedValue,
  effect,
  type JSX,
  reduceMotion,
  Scroll,
  type ScrollRef,
  signal,
  untracked,
  View,
} from "nsh";
import { Tab, Tabs } from "nsh/base";
import { M3EHaptics } from "../primitives/haptics";
import { direction } from "../primitives/direction";
import { type M3ETinted, stateStyles } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { m3eColors } from "../theme/theme";
import { M3ETokens } from "../theme/tokens.g";

export interface M3ETab {
  readonly label: string;
  /** A 24-point icon over the label, drawn in the colour it is given. */
  readonly icon?: M3ETinted;
  readonly disabled?: boolean;
}

/**
 * Material's tabs, along the top of what they switch. The primary ones are
 * a page's; `secondary` ones divide a part of it. As Compose's, all the
 * labels have the selected one's colour.
 */
export function M3ETabRow(props: {
  tabs: readonly M3ETab[];
  index: number;
  onSelect: (index: number) => void;
  secondary?: boolean;
  /** As wide as their labels, 90 at least, and scrolling sideways to keep the selected one in the middle, rather than sharing the width. */
  scrollable?: boolean;
  /** What the tabs switch, for screen readers. */
  accessibilityLabel?: string;
}): JSX.Element {
  // A primary tab's indicator is as wide as its label, 24 at least.
  const insets = signal<Record<number, { x?: number; tab?: number; label?: number }>>({});
  const measured = (index: number, found: { x?: number; tab?: number; label?: number }) =>
    insets.update((all) => ({ ...all, [index]: { ...all[index], ...found } }));
  const inset = () => {
    const { tab, label } = insets()[props.index] ?? {};
    return props.secondary || !tab || !label ? 0 : Math.max(0, (tab - Math.max(24, label)) / 2);
  };
  const tall = () => props.tabs.some((tab) => tab.icon);
  let scroller: ScrollRef | undefined;
  const room = signal(0);
  let scrolledTo: number | null = null;
  effect(() => {
    const { x, tab } = insets()[props.index] ?? {};
    if (!props.scrollable || !room() || x === undefined || !tab || scrolledTo === props.index) return;
    const animated = scrolledTo !== null && !reduceMotion();
    scrolledTo = props.index;
    scroller?.scrollTo({ x: Math.max(0, x + tab / 2 - room() / 2), animated });
  });
  const row = () => (
    <Tabs
      orientation="horizontal"
      accessibilityLabel={props.accessibilityLabel}
      style={{ flexDirection: "row", ...(props.scrollable ? { paddingHorizontal: 52 } : {}) }}
      indicatorStyle={{
        bottom: 0,
        height: 3,
        marginHorizontal: inset(),
        borderRadius: props.secondary ? 0 : 1.5,
        backgroundColor: m3eColors().primary,
      }}
    >
      <Each of={props.tabs} key={(_, index) => index}>
        {(tab, index) => {
          const selected = () => index() === props.index;
          const color = () => (props.secondary ? m3eColors().onSurface : m3eColors().primary);
          const states = () => stateStyles(null, color());
          return (
            <Tab
              selected={selected()}
              disabled={tab().disabled}
              onPress={() => {
                if (!selected()) M3EHaptics.selection();
                props.onSelect(index());
              }}
              onLayout={({ bounds }) => measured(index(), { x: bounds.origin.x, tab: bounds.size.width })}
              style={{
                ...(props.scrollable ? { minWidth: 90 } : { flex: 1 }),
                height: tall() ? 72 : 48,
                alignItems: "center",
                justifyContent: "center",
                paddingHorizontal: 16,
              }}
              hoverStyle={states().hoverStyle}
              focusVisibleStyle={states().focusVisibleStyle}
              activeStyle={states().activeStyle}
            >
              <View
                onLayout={({ bounds }) => measured(index(), { label: bounds.size.width })}
                style={{ alignItems: "center", gap: 5 }}
              >
                {tab().icon ? tab().icon!(color()) : null}
                <M3EText role="listTitle" color={color()} lines={1}>
                  {tab().label}
                </M3EText>
              </View>
            </Tab>
          );
        }}
      </Each>
    </Tabs>
  );
  return (
    <View style={{ backgroundColor: m3eColors().surface }}>
      <If when={props.scrollable} else={row()}>
        <Scroll ref={scroller} horizontal scrollbar={false} onLayout={({ bounds }) => room.set(bounds.size.width)}>
          {row()}
        </Scroll>
      </If>
      <View
        style={{
          position: "absolute",
          left: 0,
          right: 0,
          bottom: 0,
          height: 1,
          zIndex: -1,
          backgroundColor: m3eColors().outlineVariant,
        }}
      />
    </View>
  );
}

/** Whether the page around is the one an `M3ESpringSlideTabStack` shows: the kit's endless animations stop where it is not. */
export const M3ETabActive = context<() => boolean>(() => true);

const TAB_SPRING = {
  stiffness: M3ETokens.motionTabSpringStiffness,
  damping: M3ETokens.motionTabSpringDamping,
} as const;

/**
 * A page for each destination, kept with its state once it has been shown.
 * A change slides the new page in on a spring as the old one fades out the
 * other way.
 */
export function M3ESpringSlideTabStack(props: {
  index: number;
  /** A page for each index. Each is made the first time it shows. */
  pages: readonly (() => JSX.Element)[];
}): JSX.Element {
  const width = signal(0);
  const visited = signal<ReadonlySet<number>>(new Set([props.index]));
  const leaving = signal<number | null>(null);
  const offsets: AnimatedValue[] = [];
  const fades: AnimatedValue[] = [];
  const offset = (index: number) => (offsets[index] ??= createAnimatedValue(0));
  const fade = (index: number) => (fades[index] ??= createAnimatedValue(1));
  const { rtl, probe } = direction();
  let shown = props.index;
  let turn = 0;
  effect(() => {
    const next = props.index;
    if (next === shown) return;
    const from = shown;
    shown = next;
    const mine = ++turn;
    untracked(() => {
      visited.update((all) => new Set(all).add(next));
      fade(next).set(1);
      if (reduceMotion() || !width()) {
        offset(next).set(0);
        return;
      }
      // Later pages come from the end side, where the bar's later items are.
      const side = next > from !== rtl() ? 1 : -1;
      const w = width();
      leaving.set(from);
      offset(next).set(side * w);
      offset(from).spring(-side * w, TAB_SPRING);
      fade(from).spring(1 - M3ETokens.motionTabSpringExitFadeFactor, TAB_SPRING);
      offset(next)
        .spring(0, { ...TAB_SPRING, velocity: -side * w * M3ETokens.motionTabSpringInitialVelocity })
        .then(() => {
          if (mine === turn) leaving.set(null);
        });
    });
  });
  return (
    <View onLayout={({ bounds }) => width.set(bounds.size.width)} style={{ flex: 1, overflow: "hidden" }}>
      {probe}
      <Each of={props.pages} key={(_, index) => index}>
        {(page, index) => {
          const current = () => index() === props.index;
          return (
            <If when={visited().has(index())}>
              <View
                importantForAccessibility={current() ? "auto" : "no-hide-descendants"}
                accessibilityElementsHidden={!current()}
                style={{
                  pointerEvents: current() ? "auto" : "none",
                  position: "absolute",
                  left: 0,
                  right: 0,
                  top: 0,
                  bottom: 0,
                  display: current() || leaving() === index() ? "flex" : "none",
                  translate: [offset(index()), 0],
                  opacity: fade(index()),
                }}
              >
                <M3ETabActive.Provider value={current}>{page()()}</M3ETabActive.Provider>
              </View>
            </If>
          );
        }}
      </Each>
    </View>
  );
}
