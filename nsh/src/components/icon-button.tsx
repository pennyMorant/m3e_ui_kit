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

import { type JSX, type ViewStyle } from "nsh";
import { Button } from "nsh/base";
import { M3EHaptics } from "../primitives/haptics";
import { type M3ETinted, stateStyles } from "../primitives/look";
import { disabledContent, m3eColors, M3EMotion, m3eTransition, stateLayer, withAlpha } from "../theme/theme";

/** How much an icon button stands out: Compose's `IconButton`, `FilledIconButton`, `FilledTonalIconButton` and `OutlinedIconButton`. */
export type M3EIconButtonVariant = "standard" | "filled" | "tonal" | "outlined";

function colorsOf(
  variant: M3EIconButtonVariant,
  selected: boolean | undefined,
): { container: string | null; content: string } {
  const c = m3eColors();
  switch (variant) {
    case "standard":
      return { container: null, content: selected ? c.primary : c.onSurfaceVariant };
    case "filled":
      return selected === false
        ? { container: c.surfaceContainer, content: c.onSurfaceVariant }
        : { container: c.primary, content: c.onPrimary };
    case "tonal":
      return selected
        ? { container: c.secondary, content: c.onSecondary }
        : { container: c.secondaryContainer, content: c.onSecondaryContainer };
    case "outlined":
      return selected
        ? { container: c.inverseSurface, content: c.inverseOnSurface }
        : { container: null, content: c.onSurfaceVariant };
  }
}

/**
 * Material's 40-point icon button. With `selected` it is one that is on or
 * off, squarer while it is on. Its corners squeeze while it is pressed.
 */
export function M3EIconButton(props: {
  /** A 24-point icon, drawn in the colour it is given. */
  icon: M3ETinted;
  /** What it does, for screen readers and as its tooltip. */
  accessibilityLabel: string;
  onPress: () => void;
  /** `"standard"` by default. */
  variant?: M3EIconButtonVariant;
  selected?: boolean;
  disabled?: boolean;
  style?: ViewStyle;
}): JSX.Element {
  const variant = () => props.variant ?? "standard";
  const colors = () => colorsOf(variant(), props.selected);
  const states = () => stateStyles(colors().container, colors().content);
  return (
    <Button
      onPress={() => {
        M3EHaptics.selection();
        props.onPress();
      }}
      disabled={props.disabled}
      accessibilityLabel={props.accessibilityLabel}
      accessibilityState={props.selected === undefined ? {} : { pressed: props.selected }}
      hitSlop={4}
      style={{
        width: 40,
        height: 40,
        flexShrink: 0,
        alignItems: "center",
        justifyContent: "center",
        borderRadius: props.selected ? 12 : 20,
        borderWidth: variant() === "outlined" && !props.selected ? 1 : 0,
        borderColor: m3eColors().outlineVariant,
        backgroundColor: colors().container ?? "transparent",
        ...m3eTransition("border-radius, background-color", M3EMotion.defaultEffects),
        ...props.style,
      }}
      hoverStyle={states().hoverStyle}
      focusVisibleStyle={states().focusVisibleStyle}
      activeStyle={{ ...states().activeStyle, borderRadius: 8 }}
      disabledStyle={
        colors().container ? { backgroundColor: withAlpha(m3eColors().onSurface, stateLayer.disabledContainer) } : {}
      }
    >
      {props.icon(props.disabled ? disabledContent() : colors().content)}
    </Button>
  );
}
