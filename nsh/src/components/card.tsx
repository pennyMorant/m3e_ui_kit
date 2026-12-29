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

import { type JSX, View, type ViewStyle } from "nsh";
import { Button } from "nsh/base";
import { M3EHaptics } from "../primitives/haptics";
import { elevation, stateStyles } from "../primitives/look";
import { blend, m3eColors, M3EMotion, m3eTransition, withAlpha } from "../theme/theme";

/** Compose's `Card`, `ElevatedCard` and `OutlinedCard`. */
export type M3ECardVariant = "filled" | "elevated" | "outlined";

/** Material's card: a surface for what belongs together, that can be pressed as one. */
export function M3ECard(props: {
  /** `"filled"` by default. */
  variant?: M3ECardVariant;
  onPress?: () => void;
  /** What a press does, when the content does not say. */
  accessibilityLabel?: string;
  disabled?: boolean;
  /** Its padding, among others: none by default. */
  style?: ViewStyle;
  children?: JSX.Element;
}): JSX.Element {
  const variant = () => props.variant ?? "filled";
  const container = () => {
    const c = m3eColors();
    const color = { filled: c.surfaceContainerHighest, elevated: c.surfaceContainerLow, outlined: c.surface }[
      variant()
    ];
    return props.disabled && variant() !== "outlined" ? blend(c.surface, color, 0.38) : color;
  };
  const states = () => stateStyles(container(), m3eColors().onSurface);
  const look = (): ViewStyle => ({
    borderRadius: 12,
    overflow: "hidden",
    borderWidth: variant() === "outlined" ? 1 : 0,
    borderColor: props.disabled ? withAlpha(m3eColors().outline, 0.12) : m3eColors().outlineVariant,
    backgroundColor: container(),
    boxShadow: variant() === "elevated" ? elevation[1] : "none",
    ...m3eTransition("background-color", M3EMotion.defaultEffects),
    ...props.style,
  });
  return (
    <If when={props.onPress} else={<View style={look()}>{props.children}</View>}>
      <Button
        onPress={() => {
          M3EHaptics.selection();
          props.onPress?.();
        }}
        disabled={props.disabled}
        accessibilityLabel={props.accessibilityLabel}
        style={look()}
        {...states()}
      >
        {props.children}
      </Button>
    </If>
  );
}
