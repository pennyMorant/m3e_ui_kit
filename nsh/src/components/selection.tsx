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

import { Image, type JSX, Scroll, View, type ViewStyle } from "nsh";
import { Checkbox, Radio, RadioGroup, Switch, type SwitchProps, Tab, Tabs } from "nsh/base";
import { M3EHaptics } from "../primitives/haptics";
import { M3EIcon } from "../primitives/icons";
import type { M3ETinted } from "../primitives/look";
import { StateLayer } from "../primitives/state-layer";
import { M3EText } from "../primitives/text";
import { blend, disabledContent, m3eColors, M3EMotion, m3eTransition, stateLayer, withAlpha } from "../theme/theme";

/** Material's switch as the parts of an `nsh/base` `Switch`: a 52 by 32 track, and a handle of 16, 24 with its check, or 28 while pressed. */
export function switchParts(props: {
  readonly checked: boolean;
  readonly disabled?: boolean;
}): Pick<SwitchProps, "trackStyle" | "thumbClass" | "thumbStyle" | "thumb"> {
  return {
    get trackStyle(): ViewStyle {
      const colors = m3eColors();
      const off = props.disabled;
      return {
        width: 52,
        height: 32,
        flexShrink: 0,
        borderRadius: 16,
        borderWidth: 2,
        borderColor: props.checked ? "transparent" : off ? withAlpha(colors.onSurface, 0.12) : colors.outline,
        backgroundColor: props.checked
          ? off
            ? withAlpha(colors.onSurface, 0.12)
            : colors.primary
          : off
            ? withAlpha(colors.surfaceContainerHighest, 0.12)
            : colors.surfaceContainerHighest,
      };
    },
    // The handle's size is a scale of 24, which springs without a layout.
    thumbClass:
      "scale-[0.6667] checked:scale-100 checked:translate-x-5 rtl:checked:-translate-x-5 group-active:scale-[1.1667]",
    get thumbStyle(): ViewStyle {
      const colors = m3eColors();
      return {
        position: "absolute",
        start: 2,
        top: 2,
        width: 24,
        height: 24,
        borderRadius: 12,
        alignItems: "center",
        justifyContent: "center",
        backgroundColor: props.checked
          ? props.disabled
            ? colors.surface
            : colors.onPrimary
          : props.disabled
            ? withAlpha(colors.onSurface, stateLayer.disabledContent)
            : colors.outline,
        ...m3eTransition("transform", M3EMotion.fastSpatial),
      };
    },
    get thumb() {
      return <SwitchCheck {...props} />;
    },
  };
}

function SwitchCheck(props: { checked: boolean; disabled?: boolean }): JSX.Element {
  return (
    <If when={props.checked}>
      <M3EIcon name="check" size={14} color={props.disabled ? disabledContent() : m3eColors().onPrimaryContainer} />
    </If>
  );
}

/** Material's switch, alone, its handle plain as Compose's is. With a title beside it, and a check in it, use `M3EToggleRow`. */
export function M3ESwitch(props: {
  checked: boolean;
  onChange: (checked: boolean) => void;
  disabled?: boolean;
  /** What it turns on, for screen readers. */
  accessibilityLabel: string;
}): JSX.Element {
  return (
    <Switch
      checked={props.checked}
      disabled={props.disabled}
      accessibilityLabel={props.accessibilityLabel}
      onChange={({ checked }) => props.onChange(checked)}
      hitSlop={8}
      class="group"
      style={{ width: 52 }}
      {...switchParts(props)}
      thumb={
        <>
          {/* The handle's own scale shrinks it. */}
          <StateLayer inside={24} size={props.checked ? 40 : 60} />
        </>
      }
    />
  );
}

/** Compose's checkmark in its 20-point box, drawn with a stroke of 2. */
const CHECKMARK = `data:image/svg+xml,${encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 20 20"><path d="M4.5 10 8 13.5 15.5 6.5" fill="none" stroke="#000" stroke-width="2" stroke-linecap="square"/></svg>',
)}`;

/** Material's checkbox, with its label beside it. */
export function M3ECheckbox(props: {
  label: string;
  checked: boolean;
  onChange: (checked: boolean) => void;
  disabled?: boolean;
}): JSX.Element {
  const colors = m3eColors;
  const box = () => (props.disabled ? disabledContent() : props.checked ? colors().primary : colors().onSurfaceVariant);
  return (
    <Checkbox
      checked={props.checked}
      disabled={props.disabled}
      onChange={({ checked }) => props.onChange(checked)}
      class="group"
      style={{ flexDirection: "row", alignItems: "center", gap: 15, minHeight: 48, paddingStart: 15 }}
      indicatorStyle={{
        width: 18,
        height: 18,
        flexShrink: 0,
        borderRadius: 2,
        borderWidth: 2,
        alignItems: "center",
        justifyContent: "center",
        borderColor: props.checked && props.disabled ? "transparent" : box(),
        backgroundColor: props.checked ? box() : "transparent",
        ...m3eTransition("background-color, border-color", M3EMotion.defaultEffects),
      }}
      indicator={
        <>
          <StateLayer inside={14} />
          <View
            style={{
              opacity: props.checked ? 1 : 0,
              scale: props.checked ? 1 : 0.4,
              ...m3eTransition("opacity, transform", M3EMotion.defaultEffects),
            }}
          >
            <Image
              src={CHECKMARK}
              style={{ width: 20, height: 20, tintColor: props.disabled ? colors().surface : colors().onPrimary }}
            />
          </View>
        </>
      }
    >
      <M3EText role="prominentBody" color={props.disabled ? disabledContent() : undefined} style={{ flexShrink: 1 }}>
        {props.label}
      </M3EText>
    </Checkbox>
  );
}

/** One of the choices of an `M3ERadioGroup` or an `M3EPillSegmentedControl`. */
export interface M3EChoice<T> {
  readonly value: T;
  readonly label: string;
  readonly disabled?: boolean;
}

/** Material's radio buttons, one under another with their labels: one choice of a few. */
export function M3ERadioGroup<T extends string | number>(props: {
  choices: readonly M3EChoice<T>[];
  value: T | null;
  onChange: (value: T) => void;
  /** What is chosen, for screen readers. */
  accessibilityLabel: string;
}): JSX.Element {
  return (
    <RadioGroup axis="vertical" accessibilityLabel={props.accessibilityLabel}>
      <Each of={props.choices} key={(choice) => choice.value}>
        {(choice) => {
          const checked = () => choice().value === props.value;
          const color = () =>
            choice().disabled ? disabledContent() : checked() ? m3eColors().primary : m3eColors().onSurfaceVariant;
          return (
            <Radio
              checked={checked()}
              disabled={choice().disabled}
              onChange={() => props.onChange(choice().value)}
              class="group"
              style={{ flexDirection: "row", alignItems: "center", gap: 14, minHeight: 48, paddingStart: 14 }}
            >
              <View
                style={{
                  width: 20,
                  height: 20,
                  flexShrink: 0,
                  borderRadius: 10,
                  borderWidth: 2,
                  alignItems: "center",
                  justifyContent: "center",
                  borderColor: color(),
                  ...m3eTransition("border-color", M3EMotion.defaultEffects),
                }}
              >
                <StateLayer inside={16} />
                <View
                  style={{
                    width: 10,
                    height: 10,
                    borderRadius: 5,
                    backgroundColor: color(),
                    scale: checked() ? 1 : 0,
                    ...m3eTransition("transform", M3EMotion.fastSpatial),
                  }}
                />
              </View>
              <M3EText
                role="prominentBody"
                color={choice().disabled ? disabledContent() : undefined}
                style={{ flexShrink: 1 }}
              >
                {choice().label}
              </M3EText>
            </Radio>
          );
        }}
      </Each>
    </RadioGroup>
  );
}

/** Connected pills, one of them selected: the selected one rounds off on a spring. */
export function M3EPillSegmentedControl<T extends string | number>(props: {
  /** `icon` is a 14-point one before the label, drawn in the colour it is given. */
  choices: readonly (M3EChoice<T> & { readonly icon?: M3ETinted })[];
  value: T;
  onChange: (value: T) => void;
  /** What the control switches, for screen readers. */
  accessibilityLabel: string;
  /** 40 by default. */
  height?: number;
  /** As wide as their labels, and scrolling sideways when they do not fit, rather than sharing the width. */
  scrollable?: boolean;
}): JSX.Element {
  const height = () => props.height ?? 40;
  const row = () => (
    <Tabs
      orientation="horizontal"
      accessibilityLabel={props.accessibilityLabel}
      style={{ flexDirection: "row", gap: 3 }}
    >
      <Each of={props.choices} key={(choice) => choice.value}>
        {(choice, index) => {
          const selected = () => choice().value === props.value;
          const radius = (outer: boolean) => (selected() || outer ? height() / 2 : 6);
          const start = () => radius(index() === 0);
          const end = () => radius(index() === props.choices.length - 1);
          const container = () => (selected() ? m3eColors().primary : m3eColors().surfaceContainerHigh);
          const content = () =>
            choice().disabled ? disabledContent() : selected() ? m3eColors().onPrimary : m3eColors().onSurfaceVariant;
          const layer = (alpha: number): ViewStyle => ({
            backgroundColor: blend(
              container(),
              selected() ? m3eColors().onPrimary : m3eColors().onSurfaceVariant,
              alpha,
            ),
          });
          return (
            <Tab
              selected={selected()}
              disabled={choice().disabled}
              onPress={() => {
                if (selected()) return;
                M3EHaptics.selection();
                props.onChange(choice().value);
              }}
              style={{
                ...(props.scrollable ? {} : { flex: 1 }),
                gap: 5,
                flexDirection: "row",
                alignItems: "center",
                justifyContent: "center",
                height: height(),
                paddingHorizontal: 12,
                borderTopStartRadius: start(),
                borderBottomStartRadius: start(),
                borderTopEndRadius: end(),
                borderBottomEndRadius: end(),
                backgroundColor: container(),
                ...m3eTransition("border-radius, background-color", M3EMotion.fastSpatial),
              }}
              hoverStyle={layer(stateLayer.hover)}
              focusVisibleStyle={layer(stateLayer.focus)}
              activeStyle={layer(stateLayer.pressed)}
            >
              {choice().icon?.(content()) ?? null}
              <M3EText role="segmentLabel" color={content()} lines={1} style={{ flexShrink: 1 }}>
                {choice().label}
              </M3EText>
            </Tab>
          );
        }}
      </Each>
    </Tabs>
  );
  return (
    <If when={props.scrollable} else={row()}>
      <Scroll horizontal scrollbar={false} style={{ flexGrow: 0 }}>
        {row()}
      </Scroll>
    </If>
  );
}
