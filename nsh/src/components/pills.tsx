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
import { Button, Radio, RadioGroup } from "nsh/base";
import { M3EIconBadge } from "../primitives/badge";
import { M3EHaptics } from "../primitives/haptics";
import { M3EIcon } from "../primitives/icons";
import { animateNextLayout, follow, type M3ETinted, stacksForLargeText, stateStyles } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { disabledContent, m3eColors, M3EMotion, m3eTransition, withAlpha } from "../theme/theme";
import type { M3EChoice } from "./selection";

/** A choice with an icon, for the pill groups. */
export interface M3EPillChoice<T> extends M3EChoice<T> {
  /** An 18-point icon, drawn in the colour it is given. */
  readonly icon?: M3ETinted;
}

/** One pill of a choice. In a group, use `M3ESelectablePillGroup`. */
export function M3ESelectablePillChip(props: {
  label: string;
  selected: boolean;
  onSelect: () => void;
  /** An 18-point icon, drawn in the colour it is given. */
  icon?: M3ETinted;
  /** Outlined while it is not selected, in place of a fill. */
  outlined?: boolean;
  disabled?: boolean;
  /** Pressed while it is selected already, which plays no haptic. */
  onReselect?: () => void;
  /** Whether choosing it plays its haptic: true by default. `M3EHaptics.enabled` silences the whole kit instead. */
  enableHaptics?: boolean;
}): JSX.Element {
  const container = () =>
    props.selected ? m3eColors().secondaryContainer : props.outlined ? null : m3eColors().surfaceContainerHigh;
  const tone = () =>
    props.disabled
      ? disabledContent()
      : props.selected
        ? m3eColors().onSecondaryContainer
        : m3eColors().onSurfaceVariant;
  const states = () =>
    stateStyles(container(), props.selected ? m3eColors().onSecondaryContainer : m3eColors().onSurfaceVariant);
  const look = (): ViewStyle => ({
    flexDirection: "row",
    alignItems: "center",
    gap: 7,
    paddingStart: props.icon ? 11 : 14,
    paddingEnd: 14,
    paddingVertical: 8,
    borderRadius: 999,
    // Always there, so that the label stays put.
    borderWidth: props.outlined ? 1 : 0,
    borderColor: props.selected
      ? "transparent"
      : props.disabled
        ? withAlpha(m3eColors().onSurface, 0.12)
        : m3eColors().outlineVariant,
    backgroundColor: container() ?? "transparent",
    ...m3eTransition("background-color, border-color", M3EMotion.defaultEffects),
  });
  const content = () => (
    <>
      {props.icon ? props.icon(tone()) : null}
      <M3EText role="chipLabel" color={tone()}>
        {props.label}
      </M3EText>
    </>
  );
  return (
    <If
      // A selected `Radio` does not say that it was pressed.
      when={props.selected && props.onReselect}
      else={
        <Radio
          checked={props.selected}
          disabled={props.disabled}
          onChange={() => {
            if (props.enableHaptics ?? true) M3EHaptics.selection();
            props.onSelect();
          }}
          hitSlop={{ top: 8, bottom: 8 }}
          style={look()}
          {...states()}
        >
          {content()}
        </Radio>
      }
    >
      <Button
        role="radio"
        accessibilityState={{ checked: true }}
        disabled={props.disabled}
        onPress={() => props.onReselect?.()}
        hitSlop={{ top: 8, bottom: 8 }}
        style={look()}
        {...states()}
      >
        {content()}
      </Button>
    </If>
  );
}

/** Pills that wrap onto more lines, one of them selected. */
export function M3ESelectablePillGroup<T extends string | number>(props: {
  choices: readonly M3EPillChoice<T>[];
  value: T | null;
  onChange: (value: T) => void;
  /** The selected pill was pressed again. */
  onReselect?: (value: T) => void;
  outlined?: boolean;
  /** Whether choosing a pill plays its haptic: true by default. */
  enableHaptics?: boolean;
  /** What is chosen, for screen readers. */
  accessibilityLabel: string;
}): JSX.Element {
  return (
    <RadioGroup
      accessibilityLabel={props.accessibilityLabel}
      style={{ flexDirection: "row", flexWrap: "wrap", gap: 8 }}
    >
      <Each of={props.choices} key={(choice) => choice.value}>
        {(choice) => (
          <M3ESelectablePillChip
            label={choice().label}
            icon={choice().icon}
            disabled={choice().disabled}
            outlined={props.outlined}
            enableHaptics={props.enableHaptics}
            selected={choice().value === props.value}
            onSelect={() => props.onChange(choice().value)}
            onReselect={props.onReselect ? () => props.onReselect?.(choice().value) : undefined}
          />
        )}
      </Each>
    </RadioGroup>
  );
}

/** A row that opens to pills under it, and closes once one is chosen. */
export function M3EExpandablePillTile<T extends string | number>(props: {
  title: string;
  subtitle?: string;
  /** A 22-point icon, drawn in the colour it is given. */
  icon: M3ETinted;
  choices: readonly M3EPillChoice<T>[];
  value: T;
  onChange: (value: T) => void;
  /** Whether opening it, and choosing, play their haptics: true by default. */
  enableHaptics?: boolean;
}): JSX.Element {
  const expanded = signal(false);
  const turn = follow(() => (expanded() ? 180 : 0), M3EMotion.defaultSpatial);
  const toggle = () => {
    animateNextLayout(M3EMotion.defaultSpatial);
    expanded.update((open) => !open);
  };
  const selected = () => props.choices.find((choice) => choice.value === props.value)?.label ?? "";
  const states = () => stateStyles(null, m3eColors().onSurface);
  const badge = () => (
    <View
      style={{
        flexShrink: 1,
        borderRadius: 999,
        paddingHorizontal: 10,
        paddingVertical: 4,
        backgroundColor: m3eColors().primaryContainer,
      }}
    >
      <M3EText role="label" color={m3eColors().onPrimaryContainer} lines={1}>
        {selected()}
      </M3EText>
    </View>
  );
  return (
    <View style={{ overflow: "hidden" }}>
      <Button
        onPress={() => {
          if (props.enableHaptics ?? true) M3EHaptics.selection();
          toggle();
        }}
        expanded={expanded()}
        style={{
          flexDirection: "row",
          alignItems: "center",
          gap: 12,
          // A list item's, of one line or two.
          minHeight: props.subtitle ? 72 : 56,
          paddingHorizontal: 16,
          paddingVertical: 10,
        }}
        hoverStyle={states().hoverStyle}
        focusVisibleStyle={states().focusVisibleStyle}
        activeStyle={states().activeStyle}
      >
        <M3EIconBadge icon={props.icon} tint={m3eColors().onSurfaceVariant} />
        <View style={{ flex: 1 }}>
          <M3EText role="listTitle">{props.title}</M3EText>
          <If when={props.subtitle}>
            <M3EText
              role="supporting"
              color={m3eColors().onSurfaceVariant}
              lines={stacksForLargeText() ? undefined : 1}
            >
              {props.subtitle}
            </M3EText>
          </If>
          {/* Large text puts it here, as a setting row's value. */}
          <If when={stacksForLargeText()}>
            <View style={{ flexDirection: "row", marginTop: 4 }}>{badge()}</View>
          </If>
        </View>
        <If when={!stacksForLargeText()}>{badge()}</If>
        <View style={{ rotate: turn, marginStart: -6 }}>
          <M3EIcon name="expandMore" color={m3eColors().onSurfaceVariant} />
        </View>
      </Button>
      <If when={expanded()}>
        <View style={{ paddingHorizontal: 16, paddingTop: 4, paddingBottom: 16 }}>
          <M3ESelectablePillGroup
            accessibilityLabel={props.title}
            choices={props.choices}
            value={props.value}
            enableHaptics={props.enableHaptics}
            onChange={(value) => {
              animateNextLayout(M3EMotion.defaultSpatial);
              props.onChange(value);
              expanded.set(false);
            }}
            onReselect={toggle}
          />
        </View>
      </If>
    </View>
  );
}
