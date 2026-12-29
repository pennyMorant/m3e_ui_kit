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

import { type JSX, PanResponder, signal, View } from "nsh";
import { m3eColors, M3EMotion, m3eTransition, stateLayer, withAlpha } from "../theme/theme";

/** Material's vertical drag handle, between two panes: a 4 by 48 capsule that thickens to 12 by 52 while it is held. */
export function M3EVerticalDragHandle(props: {
  /** How far it has been dragged sideways since the drag began. */
  onDrag: (distance: number) => void;
  onDragStart?: () => void;
  /** With the velocity it was let go at, in points per second. */
  onDragEnd?: (velocity: number) => void;
  /** What it resizes, for screen readers. */
  accessibilityLabel: string;
  /** What a press, or a screen reader, does in place of a drag: moving the split to its next place, say. */
  onPress?: () => void;
}): JSX.Element {
  const held = signal(false);
  const pan = PanResponder.create({
    onMoveShouldSetPanResponder: (_, gesture) => Math.abs(gesture.dx) > 2,
    onPanResponderGrant: () => {
      held.set(true);
      props.onDragStart?.();
    },
    onPanResponderMove: (_, gesture) => props.onDrag(gesture.dx),
    onPanResponderRelease: (_, gesture) => {
      held.set(false);
      props.onDragEnd?.(gesture.vx);
    },
    onPanResponderTerminate: () => {
      held.set(false);
      props.onDragEnd?.(0);
    },
  });
  return (
    <View
      {...pan.panHandlers}
      role="button"
      accessibilityLabel={props.accessibilityLabel}
      onPress={() => props.onPress?.()}
      onPressDown={() => held.set(true)}
      onPressUp={() => held.set(false)}
      focusVisibleStyle={{ backgroundColor: withAlpha(m3eColors().onSurface, stateLayer.focus) }}
      style={{
        cursor: "col-resize",
        borderRadius: 12,
        width: 48,
        minHeight: 52,
        alignSelf: "stretch",
        alignItems: "center",
        justifyContent: "center",
      }}
    >
      <View
        style={{
          width: held() ? 12 : 4,
          height: held() ? 52 : 48,
          borderRadius: held() ? 6 : 2,
          backgroundColor: held() ? m3eColors().onSurface : m3eColors().outline,
          ...m3eTransition("background-color", M3EMotion.fastEffects),
        }}
      />
    </View>
  );
}
