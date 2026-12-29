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

import { createAnimatedValue, type JSX, reduceMotion, signal, View } from "nsh";
import { M3EHaptics } from "../primitives/haptics";
import { animateNextLayout, type M3ETinted } from "../primitives/look";
import { m3eColors, M3EMotion } from "../theme/theme";

/** What a swipe to one side does. */
export interface M3ESwipeAction {
  /** Its name: a screen reader offers it without a swipe. */
  readonly label: string;
  /** The icon behind the content, drawn in the colour it is given. */
  readonly icon: M3ETinted;
  /** The colour behind once letting go would do it: `errorContainer` by default. */
  readonly color?: string;
  readonly contentColor?: string;
  /** `false` brings the content back, for a swipe that only does something to it. */
  readonly dismisses?: boolean;
  readonly onAction: () => void;
}

/** How far a swipe has to go, and how fast a flick, to count: Compose's `SwipeToDismissBox`. */
const THRESHOLD = 56;
const FLING = 125;

/**
 * Content that is swiped sideways to dismiss it or to act on it. `start`
 * shows at the start edge as the content goes towards the end, and `end` the
 * other way. Once the content has slid out, take it out of the list: what
 * is below it moves up on a spring.
 */
export function M3ESwipeToDismissBox(props: {
  start?: M3ESwipeAction;
  end?: M3ESwipeAction;
  children?: JSX.Element;
}): JSX.Element {
  const x = createAnimatedValue(0);
  const width = signal(0);
  const gone = signal(false);
  const actions = () => [props.start, props.end].filter((action) => action !== undefined);
  const settle = async (to: number, velocity: number) => {
    if (reduceMotion()) x.set(to);
    else if (to === 0) await x.spring(0, { ...M3EMotion.defaultSpatial, velocity });
    else await x.timing(to, { duration: 200, easing: "easeOut" });
  };
  const act = async (action: M3ESwipeAction, side: 1 | -1, velocity = 0) => {
    if (gone()) return;
    M3EHaptics.selection();
    if (action.dismisses ?? true) {
      gone.set(true);
      await settle(side * width(), velocity);
      animateNextLayout(M3EMotion.defaultSpatial);
      action.onAction();
    } else {
      action.onAction();
      await settle(0, velocity);
    }
  };
  // Where nothing is to do, the content stays put.
  const shown = () => {
    const w = Math.max(1, width());
    return x.interpolate({ inputRange: [-w, 0, w], outputRange: [props.end ? -w : 0, 0, props.start ? w : 0] });
  };
  const background = (action: () => M3ESwipeAction | undefined, side: 1 | -1) => (
    <If when={action()}>
      {(action) => {
        const armed = () => action().color ?? m3eColors().errorContainer;
        const resting = () => m3eColors().surfaceContainerHighest;
        return (
          <View
            style={{
              position: "absolute",
              left: 0,
              right: 0,
              top: 0,
              bottom: 0,
              flexDirection: "row",
              alignItems: "center",
              justifyContent: side === 1 ? "flex-start" : "flex-end",
              paddingHorizontal: 24,
              opacity: x.interpolate(
                side === 1 ? { inputRange: [0, 1], outputRange: [0, 1] } : { inputRange: [-1, 0], outputRange: [1, 0] },
              ),
              backgroundColor: x.interpolate(
                side === 1
                  ? { inputRange: [THRESHOLD - 1, THRESHOLD], outputRange: [resting(), armed()] }
                  : { inputRange: [-THRESHOLD, 1 - THRESHOLD], outputRange: [armed(), resting()] },
              ),
            }}
          >
            {action().icon(action().contentColor ?? m3eColors().onErrorContainer)}
          </View>
        );
      }}
    </If>
  );
  return (
    <View
      onLayout={({ bounds }) => width.set(bounds.size.width)}
      style={{ overflow: "hidden" }}
      accessibilityActions={actions().map((action) => ({ name: action.label, label: action.label }))}
      onAccessibilityAction={({ actionName }) => {
        const action = actions().find((action) => action.label === actionName);
        if (action) act(action, action === props.start ? 1 : -1);
      }}
    >
      {background(() => props.start, 1)}
      {background(() => props.end, -1)}
      <View
        pan={{ x }}
        onPanEnd={(e) => {
          const at = e.value?.x ?? e.translation.x;
          const side = at > 0 ? 1 : -1;
          const action = side === 1 ? props.start : props.end;
          const flung = Math.abs(e.velocity.x) >= FLING;
          const goes = flung ? Math.sign(e.velocity.x) === side : Math.abs(at) > THRESHOLD;
          if (action && goes && !e.cancelled) act(action, side, e.velocity.x);
          else settle(0, e.velocity.x);
        }}
        style={{ translate: [shown(), 0] }}
      >
        {props.children}
      </View>
    </View>
  );
}
