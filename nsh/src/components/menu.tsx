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
import { Button, Menu, MenuItem } from "nsh/base";
import { M3EHaptics } from "../primitives/haptics";
import { M3EIcon } from "../primitives/icons";
import { elevation, follow, type M3ETinted, stateStyles, touchSlop } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { disabledContent, m3eColors, M3EMotion, m3eTransition, stateLayer, withAlpha } from "../theme/theme";

/** An item of an `M3EDropdownMenu`. */
export interface M3EMenuItem {
  readonly label: string;
  readonly supportingText?: string;
  /** A 20-point icon before the label. A checked item has a check there without one. */
  readonly icon?: M3ETinted;
  /** Text after the label: a shortcut. */
  readonly trailingText?: string;
  /** Checked or not, for a setting or one choice of a group. */
  readonly checked?: boolean;
  readonly disabled?: boolean;
  /** `false` keeps the menu open, for a setting. */
  readonly closes?: boolean;
  readonly onSelect: () => void;
}

/** Items that belong together, on a surface of their own. */
export interface M3EMenuGroup {
  readonly label?: string;
  readonly items: readonly M3EMenuItem[];
}

function menuColors(vibrant: boolean) {
  const c = m3eColors();
  return vibrant
    ? {
        container: c.tertiaryContainer,
        label: c.onTertiaryContainer,
        quiet: c.onTertiaryContainer,
        checked: c.tertiary,
        onChecked: c.onTertiary,
      }
    : {
        container: c.surfaceContainerLow,
        label: c.onSurface,
        quiet: c.onSurfaceVariant,
        checked: c.tertiaryContainer,
        onChecked: c.onTertiaryContainer,
      };
}

function Item(props: { item: M3EMenuItem; first: boolean; last: boolean; vibrant: boolean }): JSX.Element {
  const colors = () => menuColors(props.vibrant);
  const checked = () => props.item.checked ?? false;
  const tone = (color: string) => (props.item.disabled ? disabledContent() : checked() ? colors().onChecked : color);
  const states = () =>
    stateStyles(checked() ? colors().checked : colors().container, checked() ? colors().onChecked : colors().label);
  const shape = (): ViewStyle => {
    const top = checked() || props.first ? 12 : 4;
    const bottom = checked() || props.last ? 12 : 4;
    return {
      borderTopLeftRadius: top,
      borderTopRightRadius: top,
      borderBottomLeftRadius: bottom,
      borderBottomRightRadius: bottom,
    };
  };
  return (
    <MenuItem
      disabled={props.item.disabled}
      checked={props.item.checked}
      closeOnSelect={props.item.closes ?? true}
      onSelect={() => {
        M3EHaptics.selection();
        props.item.onSelect();
      }}
      style={{
        flexDirection: "row",
        alignItems: "center",
        gap: 8,
        minHeight: 44,
        marginHorizontal: 4,
        paddingHorizontal: 12,
        paddingVertical: 8,
        ...shape(),
        backgroundColor: checked() ? colors().checked : colors().container,
        ...m3eTransition("border-radius, background-color", M3EMotion.fastEffects),
      }}
      hoverStyle={states().hoverStyle}
      focusStyle={states().focusVisibleStyle}
      activeStyle={states().activeStyle}
    >
      {props.item.icon ? props.item.icon(tone(colors().quiet)) : null}
      <If when={checked() && !props.item.icon}>
        <M3EIcon name="check" size={20} color={tone(colors().quiet)} />
      </If>
      <View style={{ flexGrow: 1, flexShrink: 1 }}>
        <M3EText role="label" color={tone(colors().label)}>
          {props.item.label}
        </M3EText>
        <If when={props.item.supportingText}>
          <M3EText role="supporting" color={tone(colors().quiet)}>
            {props.item.supportingText}
          </M3EText>
        </If>
      </View>
      <If when={props.item.trailingText}>
        <M3EText role="chipLabel" color={tone(colors().quiet)}>
          {props.item.trailingText}
        </M3EText>
      </If>
    </MenuItem>
  );
}

/**
 * Material's Expressive menu by the thing that opens it: groups, each on a
 * surface of its own, and a check with a rounder shape for what is chosen.
 */
export function M3EDropdownMenu(props: {
  /** What opens it when it is pressed: a view of its own, with no press of its own. */
  trigger: JSX.Element;
  groups: readonly M3EMenuGroup[];
  open?: boolean;
  onOpenChange?: (open: boolean) => void;
  align?: "start" | "center" | "end";
  /** The tertiary colours, to stand out more. */
  vibrant?: boolean;
}): JSX.Element {
  const vibrant = () => props.vibrant ?? false;
  const groupShape = (index: number): ViewStyle => {
    const top = index === 0 ? 16 : 8;
    const bottom = index === props.groups.length - 1 ? 16 : 8;
    return {
      borderTopLeftRadius: top,
      borderTopRightRadius: top,
      borderBottomLeftRadius: bottom,
      borderBottomRightRadius: bottom,
    };
  };
  return (
    <Menu
      trigger={props.trigger}
      open={props.open}
      onOpenChange={({ open }) => props.onOpenChange?.(open)}
      presentation="popover"
      align={props.align ?? "start"}
      offset={4}
      margin={8}
      popupStyle={{
        gap: 2,
        minWidth: 120,
        // The popup's own, as it cuts off its groups'.
        borderRadius: 16,
        boxShadow: elevation[2],
        maxWidth: 288,
        ...m3eTransition("opacity, transform", M3EMotion.fastSpatial),
      }}
      popupStartingStyle={{ opacity: 0, scale: 0.8 }}
      popupEndingStyle={{ opacity: 0, scale: 0.8 }}
    >
      <Each of={props.groups} key={(_, index) => index}>
        {(group, at) => (
          <View
            role="group"
            accessibilityLabel={group().label}
            style={{
              paddingVertical: 4,
              gap: 2,
              backgroundColor: menuColors(vibrant()).container,
              ...groupShape(at()),
            }}
          >
            <If when={group().label}>
              <View style={{ minHeight: 32, justifyContent: "center", paddingHorizontal: 16 }}>
                <M3EText role="supportingLabel" color={menuColors(vibrant()).quiet}>
                  {group().label}
                </M3EText>
              </View>
            </If>
            <Each of={group().items} key={(_, index) => index}>
              {(item, index) => (
                <Item
                  item={item()}
                  first={index() === 0}
                  last={index() === group().items.length - 1}
                  vibrant={vibrant()}
                />
              )}
            </Each>
          </View>
        )}
      </Each>
    </Menu>
  );
}

/** Compose's filled, tonal, elevated and outlined split buttons. */
export type M3ESplitButtonVariant = "filled" | "tonal" | "elevated" | "outlined";

function splitColors(variant: M3ESplitButtonVariant): { container: string | null; content: string } {
  const c = m3eColors();
  switch (variant) {
    case "filled":
      return { container: c.primary, content: c.onPrimary };
    case "tonal":
      return { container: c.secondaryContainer, content: c.onSecondaryContainer };
    case "elevated":
      return { container: c.surfaceContainerLow, content: c.primary };
    case "outlined":
      return { container: null, content: c.onSurfaceVariant };
  }
}

/** A button beside a smaller one that opens a menu of its variations, and rounds off while it is open. */
export function M3ESplitButton(props: {
  label: string;
  /** A 20-point icon, drawn in the colour it is given. */
  icon?: M3ETinted;
  onPress: () => void;
  menu: readonly M3EMenuGroup[];
  /** What the smaller button opens, for screen readers. */
  menuLabel: string;
  /** `"filled"` by default. */
  variant?: M3ESplitButtonVariant;
  disabled?: boolean;
}): JSX.Element {
  const open = signal(false);
  const variant = () => props.variant ?? "filled";
  const colors = () => splitColors(variant());
  const states = () => stateStyles(colors().container, colors().content);
  const content = () => (props.disabled ? disabledContent() : colors().content);
  const turn = follow(() => (open() ? 180 : 0), M3EMotion.fastSpatial);
  const surface = (): ViewStyle => ({
    minHeight: 40,
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "center",
    borderWidth: variant() === "outlined" ? 1 : 0,
    borderColor: m3eColors().outlineVariant,
    backgroundColor: props.disabled
      ? colors().container
        ? withAlpha(m3eColors().onSurface, stateLayer.disabledContainer)
        : "transparent"
      : (colors().container ?? "transparent"),
    boxShadow: variant() === "elevated" && !props.disabled ? elevation[1] : "none",
    ...m3eTransition("border-radius, background-color", M3EMotion.fastSpatial),
  });
  return (
    <View style={{ flexDirection: "row", gap: 2, alignSelf: "flex-start" }}>
      <Button
        onPress={() => {
          M3EHaptics.impact("light");
          props.onPress();
        }}
        disabled={props.disabled}
        hitSlop={{ top: touchSlop(40), bottom: touchSlop(40) }}
        style={{
          ...surface(),
          gap: 8,
          paddingStart: 16,
          paddingEnd: 12,
          borderTopStartRadius: 20,
          borderBottomStartRadius: 20,
          borderTopEndRadius: 4,
          borderBottomEndRadius: 4,
        }}
        hoverStyle={{ ...states().hoverStyle, borderTopEndRadius: 12, borderBottomEndRadius: 12 }}
        focusVisibleStyle={states().focusVisibleStyle}
        activeStyle={{ ...states().activeStyle, borderTopEndRadius: 12, borderBottomEndRadius: 12 }}
      >
        {props.icon ? props.icon(content()) : null}
        <M3EText role="actionLabel" color={content()}>
          {props.label}
        </M3EText>
      </Button>
      <M3EDropdownMenu
        open={open()}
        onOpenChange={open.set}
        align="end"
        groups={props.menu}
        trigger={
          <View
            role="button"
            accessibilityLabel={props.menuLabel}
            disabled={props.disabled}
            hitSlop={{ top: touchSlop(40), bottom: touchSlop(40) }}
            style={{
              ...surface(),
              width: 48,
              borderTopEndRadius: 20,
              borderBottomEndRadius: 20,
              borderTopStartRadius: open() ? 20 : 4,
              borderBottomStartRadius: open() ? 20 : 4,
            }}
            hoverStyle={{
              ...states().hoverStyle,
              borderTopStartRadius: open() ? 20 : 12,
              borderBottomStartRadius: open() ? 20 : 12,
            }}
            focusVisibleStyle={states().focusVisibleStyle}
            activeStyle={{
              ...states().activeStyle,
              borderTopStartRadius: open() ? 20 : 12,
              borderBottomStartRadius: open() ? 20 : 12,
            }}
          >
            <View style={{ rotate: turn }}>
              <M3EIcon name="expandMore" size={22} color={content()} />
            </View>
          </View>
        }
      />
    </View>
  );
}
