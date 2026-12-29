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
import { Spinner } from "../primitives/spinner";
import { M3EText } from "../primitives/text";
import { m3eString } from "../theme/strings";
import { blend, disabledContent, m3eColors, M3EMotion, m3eTransition, stateLayer, withAlpha } from "../theme/theme";

/** How much a button stands out: Compose's `Button`, `FilledTonalButton`, `ElevatedButton`, `OutlinedButton` and `TextButton`. */
export type M3EButtonVariant = "filled" | "tonal" | "elevated" | "outlined" | "text";

export interface M3EButtonProps {
  label: string;
  onPress: () => void;
  /** `"filled"` by default. */
  variant?: M3EButtonVariant;
  /** For an action that destroys something: a filled one is `error`, the others' labels are. */
  destructive?: boolean;
  disabled?: boolean;
  /** Its action is running: it shows a spinner in place of its label, takes no presses and keeps its colours. */
  loading?: boolean;
  /** An 18-point icon before the label, drawn in the colour it is given. */
  icon?: (color: string) => JSX.Element;
  /** Its least height: 40 by default. The corners it takes while pressed follow it, as Compose's do. */
  height?: number;
  /** Its haptic on a phone: a light impact by default. */
  haptic?: "selection" | "light" | "medium" | "none";
  /** Where it sits: `flex`, `alignSelf`, margins. */
  style?: ViewStyle;
}

/** The container's and the content's colours. A container of `null` is what is behind it. */
function buttonColors(variant: M3EButtonVariant, destructive: boolean): { container: string | null; content: string } {
  const colors = m3eColors();
  switch (variant) {
    case "filled":
      return destructive
        ? { container: colors.error, content: colors.onError }
        : { container: colors.primary, content: colors.onPrimary };
    case "tonal":
      return destructive
        ? { container: colors.errorContainer, content: colors.onErrorContainer }
        : { container: colors.secondaryContainer, content: colors.onSecondaryContainer };
    case "elevated":
      return { container: colors.surfaceContainerLow, content: destructive ? colors.error : colors.primary };
    case "outlined":
      return { container: null, content: destructive ? colors.error : colors.onSurfaceVariant };
    case "text":
      return { container: null, content: destructive ? colors.error : colors.primary };
  }
}

/** The corners of a pressed button, by its height: `ButtonDefaults.shapesFor`. */
const pressedRadius = (height: number) => (height <= 36 ? 4 : height <= 48 ? 8 : height <= 76 ? 12 : 16);

/**
 * Material 3 Expressive's button: a pill that squeezes to small corners
 * while it is pressed, on a spring.
 */
export function M3EButton(props: M3EButtonProps): JSX.Element {
  const height = () => props.height ?? 40;
  const variant = () => props.variant ?? "filled";
  const colors = () => buttonColors(variant(), props.destructive ?? false);
  const off = () => (props.disabled ?? false) && !props.loading;
  const content = () => (off() ? disabledContent() : colors().content);
  const layer = (alpha: number): ViewStyle => {
    const { container, content } = colors();
    return { backgroundColor: container ? blend(container, content, alpha) : withAlpha(content, alpha) };
  };
  const press = () => {
    const haptic = props.haptic ?? "light";
    if (haptic === "selection") M3EHaptics.selection();
    else if (haptic !== "none") M3EHaptics.impact(haptic);
    props.onPress();
  };
  return (
    <Button
      onPress={press}
      disabled={props.disabled || props.loading}
      busy={props.loading}
      accessibilityLabel={props.loading ? `${props.label}, ${m3eString("inProgress")}` : props.label}
      hitSlop={{ top: Math.max(0, (48 - height()) / 2), bottom: Math.max(0, (48 - height()) / 2) }}
      style={{
        flexDirection: "row",
        alignItems: "center",
        justifyContent: "center",
        gap: 8,
        minHeight: height(),
        paddingVertical: 8,
        paddingStart: variant() === "text" ? 12 : props.icon ? 16 : 24,
        paddingEnd: variant() === "text" ? 12 : 24,
        borderRadius: height() / 2,
        borderWidth: variant() === "outlined" ? 1 : 0,
        borderColor: off() ? withAlpha(m3eColors().onSurface, 0.1) : m3eColors().outlineVariant,
        backgroundColor: colors().container ?? "transparent",
        boxShadow:
          variant() === "elevated" && !off() ? "0 1px 2px rgba(0,0,0,0.3), 0 1px 3px 1px rgba(0,0,0,0.15)" : "none",
        ...m3eTransition("border-radius, background-color", M3EMotion.defaultEffects),
        ...props.style,
      }}
      hoverStyle={layer(stateLayer.hover)}
      focusVisibleStyle={layer(stateLayer.focus)}
      activeStyle={{ ...layer(stateLayer.pressed), borderRadius: pressedRadius(height()) }}
      disabledStyle={
        off() && colors().container
          ? { backgroundColor: withAlpha(m3eColors().onSurface, stateLayer.disabledContainer) }
          : {}
      }
    >
      <If
        when={props.loading}
        else={
          <>
            <If when={props.icon}>{(icon) => icon()(content())}</If>
            <M3EText role="actionLabel" color={content()} style={{ textAlign: "center", flexShrink: 1 }}>
              {props.label}
            </M3EText>
          </>
        }
      >
        <Spinner size={20} strokeWidth={2.2} color={content()} />
      </If>
    </Button>
  );
}

/** The main action of a form, as wide as it: 52 points high, with a spinner while `loading`. */
export function M3EConfirmButton(props: {
  label: string;
  onPress: () => void;
  disabled?: boolean;
  loading?: boolean;
}): JSX.Element {
  return (
    <M3EButton
      label={props.label}
      onPress={props.onPress}
      disabled={props.disabled}
      loading={props.loading}
      height={52}
      style={{ alignSelf: "stretch" }}
    />
  );
}
