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

import { type AnimatedValue, createAnimatedValue, effect, type JSX, reduceMotion, signal, untracked, View } from "nsh";
import { Button } from "nsh/base";
import { BackHandler } from "nsh/mobile";
import { M3EHaptics } from "../primitives/haptics";
import { M3EIcon } from "../primitives/icons";
import { direction } from "../primitives/direction";
import { elevation, follow, type M3ETinted, stateStyles } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { m3eString } from "../theme/strings";
import { m3eColors, M3EMotion, m3eTransition } from "../theme/theme";

/** One of the actions of an `M3EExpandableFab`. */
export interface M3EFabAction {
  readonly label: string;
  /** A 24-point icon, drawn in the colour it is given. */
  readonly icon: M3ETinted;
  readonly onPress: () => void;
}

/** Between one action's start and the next one's: Compose's stagger. */
const STAGGER = 35;

/**
 * Material 3 Expressive's FAB menu with the kit's 64-point button: pressed,
 * it turns to a round close button and its actions come up above it, one
 * after another. Place it at the end of the page's bottom, 16 points in.
 */
export function M3EExpandableFab(props: {
  expanded: boolean;
  onToggle: () => void;
  actions: readonly M3EFabAction[];
  /** What it opens, for screen readers: "Quick actions" in the app's language by default. */
  accessibilityLabel?: string;
}): JSX.Element {
  const { rtl, probe } = direction();
  const mounted = signal(props.expanded);
  const shown: AnimatedValue[] = [];
  const value = (index: number) => (shown[index] ??= createAnimatedValue(untracked(() => (props.expanded ? 1 : 0))));
  let turn = 0;
  effect(() => {
    const expanded = props.expanded;
    const count = props.actions.length;
    const mine = ++turn;
    untracked(() => {
      if (expanded) mounted.set(true);
      if (!expanded && !mounted()) return;
      const to = expanded ? 1 : 0;
      for (let index = 0; index < count; index++) {
        if (reduceMotion()) value(index).set(to);
        // From the button up, and back down to it.
        else
          setTimeout(
            () => {
              if (mine === turn) value(index).spring(to, expanded ? M3EMotion.fastSpatial : M3EMotion.fastEffects);
            },
            STAGGER * (expanded ? count - 1 - index : index),
          );
      }
      if (!expanded)
        setTimeout(
          () => {
            if (mine === turn) mounted.set(false);
          },
          reduceMotion() ? 0 : STAGGER * count + 160,
        );
    });
  });
  // Android's back closes the menu, before it leaves the page.
  effect(() => {
    if (!props.expanded) return;
    BackHandler.on("press", () => {
      props.onToggle();
      return true;
    });
  });
  const rotation = follow(() => (props.expanded ? 90 : 0), M3EMotion.fastSpatial);
  const container = () => (props.expanded ? m3eColors().primary : m3eColors().primaryContainer);
  const content = () => (props.expanded ? m3eColors().onPrimary : m3eColors().onPrimaryContainer);
  const states = () => stateStyles(container(), content());
  const item = () => stateStyles(m3eColors().primaryContainer, m3eColors().onPrimaryContainer);
  return (
    <View style={{ pointerEvents: "box-none", alignItems: "flex-end" }}>
      {probe}
      <If when={mounted()}>
        <View
          role="menu"
          style={{
            pointerEvents: props.expanded ? "box-none" : "none",
            position: "absolute",
            end: 0,
            bottom: 72,
            alignItems: "flex-end",
            gap: 4,
          }}
        >
          <Each of={props.actions} key={(_, index) => index}>
            {(action, index) => (
              <View
                style={{
                  opacity: value(index()).interpolate({ inputRange: [0, 0.6], outputRange: [0, 1] }),
                  scale: [value(index()), 1],
                  transformOrigin: rtl() ? "left center" : "right center",
                }}
              >
                <Button
                  role="menuitem"
                  onPress={() => {
                    M3EHaptics.selection();
                    action().onPress();
                  }}
                  style={{
                    flexDirection: "row",
                    alignItems: "center",
                    gap: 8,
                    height: 56,
                    paddingHorizontal: 24,
                    borderRadius: 28,
                    backgroundColor: m3eColors().primaryContainer,
                    boxShadow: elevation[3],
                  }}
                  hoverStyle={item().hoverStyle}
                  focusVisibleStyle={item().focusVisibleStyle}
                  activeStyle={item().activeStyle}
                >
                  {action().icon(m3eColors().onPrimaryContainer)}
                  <M3EText role="cardTitle" color={m3eColors().onPrimaryContainer} lines={1}>
                    {action().label}
                  </M3EText>
                </Button>
              </View>
            )}
          </Each>
        </View>
      </If>
      <View style={{ width: 64, height: 64, alignItems: "flex-end" }}>
        <Button
          expanded={props.expanded}
          hasPopup
          accessibilityLabel={
            props.expanded ? m3eString("closeActions") : (props.accessibilityLabel ?? m3eString("quickActions"))
          }
          onPress={() => {
            M3EHaptics.impact("light");
            props.onToggle();
          }}
          style={{
            width: 64,
            height: 64,
            alignItems: "center",
            justifyContent: "center",
            // Open, a circle of 56 at the same corner.
            borderRadius: props.expanded ? 32 : 22,
            scale: props.expanded ? 56 / 64 : 1,
            transformOrigin: rtl() ? "left top" : "right top",
            backgroundColor: container(),
            boxShadow: elevation[3],
            ...m3eTransition("border-radius, transform, background-color", M3EMotion.fastSpatial),
          }}
          hoverStyle={states().hoverStyle}
          focusVisibleStyle={states().focusVisibleStyle}
          activeStyle={states().activeStyle}
        >
          <View style={{ rotate: rotation }}>
            <M3EIcon name={props.expanded ? "close" : "add"} size={props.expanded ? 23 : 28} color={content()} />
          </View>
        </Button>
      </View>
    </View>
  );
}
