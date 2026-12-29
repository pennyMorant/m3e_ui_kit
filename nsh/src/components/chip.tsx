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
import { M3EIcon } from "../primitives/icons";
import { animateNextLayout, elevation, type M3ETinted, stateStyles } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { m3eString } from "../theme/strings";
import { disabledContent, m3eColors, M3EMotion, m3eTransition, withAlpha } from "../theme/theme";

/**
 * Material's chips: `"assist"` does something with what is around it,
 * `"filter"` is on or off, `"input"` is a piece of what the user has put in,
 * and `"suggestion"` offers one.
 */
export type M3EChipVariant = "assist" | "filter" | "input" | "suggestion";

/** Compose's `AssistChip`, `FilterChip`, `InputChip` and `SuggestionChip`, 32 points high. Put several in a row that wraps, 8 apart. */
export function M3EChip(props: {
  label: string;
  onPress: () => void;
  /** `"assist"` by default. */
  variant?: M3EChipVariant;
  /** A filter that is on, or an input that is picked: a pill, in the secondary colours. */
  selected?: boolean;
  /** On a surface with a shadow in place of an outline: over an image, say. Not for an input. */
  elevated?: boolean;
  /** An 18-point icon before the label, drawn in the colour it is given. A filter that is on has a check without one. */
  icon?: M3ETinted;
  /** An 18-point icon after it. */
  trailingIcon?: M3ETinted;
  /** An input's cross, which takes it out. */
  onRemove?: () => void;
  disabled?: boolean;
  style?: ViewStyle;
}): JSX.Element {
  const variant = () => props.variant ?? "assist";
  const chooses = () => variant() === "filter" || variant() === "input";
  const selected = () => chooses() && (props.selected ?? false);
  const raised = () => (props.elevated ?? false) && variant() !== "input";
  const container = () =>
    selected() ? m3eColors().secondaryContainer : raised() ? m3eColors().surfaceContainerLow : null;
  const label = () =>
    selected()
      ? m3eColors().onSecondaryContainer
      : variant() === "assist"
        ? m3eColors().onSurface
        : m3eColors().onSurfaceVariant;
  const tone = (color: string) => (props.disabled ? disabledContent() : color);
  const iconColor = () => {
    const c = m3eColors();
    if (variant() === "input") return selected() ? c.primary : c.onSurfaceVariant;
    return selected() ? c.onSecondaryContainer : c.primary;
  };
  const states = () => stateStyles(container(), label());
  const checked = () => variant() === "filter" && selected() && !props.icon;
  const leads = () => !!props.icon || checked();
  const trails = () => !!props.trailingIcon || !!props.onRemove;
  const side = (icon: boolean) => (icon ? 8 : variant() === "input" ? 12 : 16);
  // Compose's expressive shapes: a chip that is chosen becomes a pill.
  const corner = () => (selected() ? 16 : chooses() ? 12 : 8);
  const remove = () => {
    M3EHaptics.selection();
    props.onRemove?.();
  };
  return (
    <Button
      onPress={() => {
        M3EHaptics.selection();
        // The check makes room for itself.
        if (variant() === "filter" && !props.icon) animateNextLayout(M3EMotion.fastSpatial);
        props.onPress();
      }}
      disabled={props.disabled}
      role={variant() === "filter" ? "checkbox" : "button"}
      accessibilityLabel={props.label}
      accessibilityState={
        variant() === "filter" ? { checked: selected() } : variant() === "input" ? { selected: selected() } : {}
      }
      accessibilityActions={
        props.onRemove && !props.disabled ? [{ name: "remove", label: m3eString("remove") }] : undefined
      }
      onAccessibilityAction={({ actionName }) => {
        if (actionName === "remove") remove();
      }}
      hitSlop={{ top: 8, bottom: 8 }}
      style={{
        flexDirection: "row",
        alignItems: "center",
        alignSelf: "flex-start",
        gap: 8,
        minHeight: 32,
        paddingStart: side(leads()),
        paddingEnd: side(trails()),
        borderRadius: corner(),
        // Drawn over it, so that the label stays put.
        borderWidth: raised() ? 0 : 1,
        borderColor:
          selected() || raised()
            ? "transparent"
            : props.disabled
              ? withAlpha(m3eColors().onSurface, 0.1)
              : m3eColors().outlineVariant,
        backgroundColor: container() ?? "transparent",
        boxShadow: raised() && !props.disabled ? elevation[1] : "none",
        ...m3eTransition("border-radius, background-color, border-color", M3EMotion.fastSpatial),
        ...props.style,
      }}
      hoverStyle={states().hoverStyle}
      focusVisibleStyle={states().focusVisibleStyle}
      activeStyle={{ ...states().activeStyle, ...(chooses() ? { borderRadius: 8 } : {}) }}
      disabledStyle={container() ? { backgroundColor: withAlpha(m3eColors().onSurface, 0.12) } : {}}
    >
      {props.icon ? props.icon(tone(iconColor())) : null}
      <If when={checked()}>
        <M3EIcon name="check" size={18} color={tone(iconColor())} />
      </If>
      <M3EText role="label" color={tone(label())} lines={1} style={{ flexShrink: 1 }}>
        {props.label}
      </M3EText>
      {props.trailingIcon ? props.trailingIcon(tone(label())) : null}
      <If when={props.onRemove}>
        {/* A screen reader has it as an action of the chip's. */}
        <View
          testID="m3e-chip-remove"
          accessible={false}
          importantForAccessibility="no"
          onPress={props.disabled ? undefined : remove}
          hitSlop={{ top: 15, bottom: 15, left: 8, right: 8 }}
        >
          <M3EIcon name="close" size={18} color={tone(label())} />
        </View>
      </If>
    </Button>
  );
}
