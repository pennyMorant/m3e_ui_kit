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

import { type JSX, signal, View, type ViewStyle } from "nsh";
import { Button } from "nsh/base";
import { M3EHaptics } from "../primitives/haptics";
import { animateNextLayout, elevation, type M3ETinted, stateStyles, touchSlop } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { disabledContent, m3eColors, M3EMotion, m3eTransition, stateLayer, withAlpha } from "../theme/theme";

/** Compose's `ToggleButton`, `FilledTonalToggleButton`, `ElevatedToggleButton` and `OutlinedToggleButton`. */
export type M3EToggleButtonVariant = "filled" | "tonal" | "elevated" | "outlined";

function colorsOf(variant: M3EToggleButtonVariant, on: boolean): { container: string | null; content: string } {
  const c = m3eColors();
  switch (variant) {
    case "filled":
      return on
        ? { container: c.primary, content: c.onPrimary }
        : { container: c.surfaceContainer, content: c.onSurfaceVariant };
    case "tonal":
      return on
        ? { container: c.secondary, content: c.onSecondary }
        : { container: c.secondaryContainer, content: c.onSecondaryContainer };
    case "elevated":
      return on
        ? { container: c.primary, content: c.onPrimary }
        : { container: c.surfaceContainerLow, content: c.primary };
    case "outlined":
      return on
        ? { container: c.inverseSurface, content: c.inverseOnSurface }
        : { container: null, content: c.onSurfaceVariant };
  }
}

interface ToggleLook {
  label?: string;
  icon?: M3ETinted;
  on: boolean;
  variant: M3EToggleButtonVariant;
  disabled?: boolean;
  /** The corners at rest and pressed: start, then end. */
  corners: readonly [number, number];
  pressedCorners: readonly [number, number];
}

const HEIGHT = 40;

const cornerStyle = ([start, end]: readonly [number, number]): ViewStyle => ({
  borderTopStartRadius: start,
  borderBottomStartRadius: start,
  borderTopEndRadius: end,
  borderBottomEndRadius: end,
});

function ToggleBody(
  props: ToggleLook & {
    accessibilityLabel?: string;
    onPress: () => void;
    onPressDown?: () => void;
    onPressUp?: () => void;
    /** Said as one choice of a group rather than as on or off. */
    choice?: boolean;
    style?: ViewStyle;
  },
): JSX.Element {
  const colors = () => colorsOf(props.variant, props.on);
  const states = () => stateStyles(colors().container, colors().content);
  const content = () => (props.disabled ? disabledContent() : colors().content);
  return (
    <Button
      onPress={props.onPress}
      onPressDown={() => props.onPressDown?.()}
      onPressUp={() => props.onPressUp?.()}
      disabled={props.disabled}
      accessibilityLabel={props.accessibilityLabel ?? props.label}
      role={props.choice ? "radio" : "button"}
      accessibilityState={props.choice ? { checked: props.on } : { pressed: props.on }}
      hitSlop={{ top: touchSlop(HEIGHT), bottom: touchSlop(HEIGHT) }}
      style={{
        flexDirection: "row",
        alignItems: "center",
        justifyContent: "center",
        gap: 8,
        minHeight: HEIGHT,
        paddingHorizontal: 16,
        ...cornerStyle(props.corners),
        borderWidth: props.variant === "outlined" && !props.on ? 1 : 0,
        borderColor: m3eColors().outlineVariant,
        backgroundColor: colors().container ?? "transparent",
        boxShadow: props.variant === "elevated" && !props.disabled ? elevation[1] : "none",
        ...m3eTransition("border-radius, background-color", M3EMotion.fastSpatial),
        ...props.style,
      }}
      hoverStyle={states().hoverStyle}
      focusVisibleStyle={states().focusVisibleStyle}
      activeStyle={{ ...states().activeStyle, ...cornerStyle(props.pressedCorners) }}
      disabledStyle={
        colors().container ? { backgroundColor: withAlpha(m3eColors().onSurface, stateLayer.disabledContainer) } : {}
      }
    >
      {props.icon ? props.icon(content()) : null}
      <If when={props.label}>
        <M3EText role="actionLabel" color={content()} lines={1} style={{ flexShrink: 1 }}>
          {props.label}
        </M3EText>
      </If>
    </Button>
  );
}

/** A button that is on or off: a pill while off, squarer while on, and tighter still while pressed. */
export function M3EToggleButton(props: {
  label?: string;
  /** A 20-point icon, drawn in the colour it is given. */
  icon?: M3ETinted;
  /** What it turns on, when there is no label. */
  accessibilityLabel?: string;
  on: boolean;
  onChange: (on: boolean) => void;
  /** `"filled"` by default. */
  variant?: M3EToggleButtonVariant;
  disabled?: boolean;
  style?: ViewStyle;
}): JSX.Element {
  return (
    <ToggleBody
      label={props.label}
      icon={props.icon}
      accessibilityLabel={props.accessibilityLabel}
      on={props.on}
      variant={props.variant ?? "filled"}
      disabled={props.disabled}
      corners={props.on ? [12, 12] : [HEIGHT / 2, HEIGHT / 2]}
      pressedCorners={[8, 8]}
      style={props.style}
      onPress={() => {
        M3EHaptics.selection();
        props.onChange(!props.on);
      }}
    />
  );
}

/** One button of an `M3EButtonGroup`. */
export interface M3EButtonGroupItem {
  readonly label?: string;
  /** A 20-point icon, drawn in the colour it is given. */
  readonly icon?: M3ETinted;
  /** What it does, when there is no label. */
  readonly accessibilityLabel?: string;
  readonly on?: boolean;
  readonly disabled?: boolean;
  readonly onPress: () => void;
}

/**
 * Buttons side by side, as wide as their place. The one pressed grows by
 * 15% on a spring, and its neighbours make room. `connected` joins them, 2
 * points apart, for a choice of one (`choice`) or of several.
 */
export function M3EButtonGroup(props: {
  items: readonly M3EButtonGroupItem[];
  connected?: boolean;
  /** One of them is on at a time: they are said as radio buttons. */
  choice?: boolean;
  /** `"filled"` by default; `"tonal"` for a connected group. */
  variant?: M3EToggleButtonVariant;
  /** What the group is for, for screen readers. */
  accessibilityLabel?: string;
}): JSX.Element {
  const pressed = signal<number | null>(null);
  const press = (index: number | null) => {
    if (props.connected || pressed() === index) return;
    animateNextLayout(M3EMotion.fastSpatial);
    pressed.set(index);
  };
  const grow = (index: number) => {
    const held = pressed();
    if (held === null) return 1;
    if (held === index) return 1.15;
    const neighbours = (held > 0 ? 1 : 0) + (held < props.items.length - 1 ? 1 : 0);
    return Math.abs(held - index) === 1 ? 1 - 0.15 / neighbours : 1;
  };
  return (
    <View
      role={props.choice ? "radiogroup" : "group"}
      accessibilityLabel={props.accessibilityLabel}
      style={{ flexDirection: "row", gap: props.connected ? 2 : 12 }}
    >
      <Each of={props.items} key={(_, index) => index}>
        {(item, index) => {
          const on = () => item().on ?? false;
          const corner = (outer: boolean, inner: number) => (outer || (on() && inner === 8) ? HEIGHT / 2 : inner);
          const connected = (inner: number): readonly [number, number] => [
            corner(index() === 0, inner),
            corner(index() === props.items.length - 1, inner),
          ];
          return (
            <ToggleBody
              label={item().label}
              icon={item().icon}
              accessibilityLabel={item().accessibilityLabel}
              on={on()}
              choice={props.choice}
              variant={props.variant ?? (props.connected ? "tonal" : "filled")}
              disabled={item().disabled}
              corners={props.connected ? connected(8) : on() ? [12, 12] : [HEIGHT / 2, HEIGHT / 2]}
              pressedCorners={props.connected ? connected(4) : [8, 8]}
              onPressDown={() => press(index())}
              onPressUp={() => press(null)}
              onPress={() => {
                M3EHaptics.selection();
                item().onPress();
              }}
              style={{ flexGrow: grow(index()), flexShrink: 1, flexBasis: 0, paddingHorizontal: 12 }}
            />
          );
        }}
      </Each>
    </View>
  );
}
