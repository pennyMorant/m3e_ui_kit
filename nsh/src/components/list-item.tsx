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
import { type M3ETinted, stateStyles } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { disabledContent, m3eColors, M3EMotion, m3eTransition } from "../theme/theme";

export interface M3EListItemProps {
  title: string;
  /** A small line above the title. */
  overline?: string;
  supportingText?: string;
  /** What is before the text, such as a 24-point icon, drawn in the colour it is given. */
  leading?: M3ETinted;
  /** What is after it, such as a 24-point icon, drawn in the colour it is given. */
  trailing?: M3ETinted;
  trailingText?: string;
  /** Without it the item takes no presses. */
  onPress?: () => void;
  /** One choice of a list: rounder, in the secondary colours. */
  selected?: boolean;
  disabled?: boolean;
  /** Its colour: `surface` by default. */
  containerColor?: string;
}

/** The corners of an item that is pressed or selected. */
const ACTIVE = 16;

function ItemBody(props: M3EListItemProps & { top: number; bottom: number }): JSX.Element {
  const container = () =>
    props.selected ? m3eColors().secondaryContainer : (props.containerColor ?? m3eColors().surface);
  const tone = (color: string) =>
    props.disabled ? disabledContent() : props.selected ? m3eColors().onSecondaryContainer : color;
  const states = () =>
    stateStyles(container(), props.selected ? m3eColors().onSecondaryContainer : m3eColors().onSurface);
  const corners = (top: number, bottom: number): ViewStyle => ({
    borderTopLeftRadius: top,
    borderTopRightRadius: top,
    borderBottomLeftRadius: bottom,
    borderBottomRightRadius: bottom,
  });
  const style = (): ViewStyle => ({
    flexDirection: "row",
    alignItems: props.overline && props.supportingText ? "flex-start" : "center",
    gap: 12,
    minHeight: props.overline && props.supportingText ? 88 : props.overline || props.supportingText ? 72 : 56,
    paddingHorizontal: 16,
    paddingVertical: 10,
    backgroundColor: container(),
    ...(props.selected ? corners(ACTIVE, ACTIVE) : corners(props.top, props.bottom)),
    ...m3eTransition("border-radius, background-color", M3EMotion.fastSpatial),
  });
  const content = () => (
    <>
      {props.leading ? props.leading(tone(m3eColors().onSurfaceVariant)) : null}
      <View style={{ flex: 1 }}>
        <If when={props.overline}>
          <M3EText role="chipLabel" color={tone(m3eColors().onSurfaceVariant)}>
            {props.overline}
          </M3EText>
        </If>
        <M3EText role="prominentBody" color={tone(m3eColors().onSurface)}>
          {props.title}
        </M3EText>
        <If when={props.supportingText}>
          <M3EText role="body" color={tone(m3eColors().onSurfaceVariant)}>
            {props.supportingText}
          </M3EText>
        </If>
      </View>
      <If when={props.trailingText}>
        <M3EText role="chipLabel" color={tone(m3eColors().onSurfaceVariant)}>
          {props.trailingText}
        </M3EText>
      </If>
      {props.trailing ? props.trailing(tone(m3eColors().onSurfaceVariant)) : null}
    </>
  );
  return (
    <If when={props.onPress} else={<View style={style()}>{content()}</View>}>
      <Button
        onPress={() => {
          M3EHaptics.selection();
          props.onPress?.();
        }}
        disabled={props.disabled}
        role={props.selected === undefined ? "button" : "radio"}
        accessibilityState={props.selected === undefined ? {} : { checked: props.selected }}
        style={style()}
        hoverStyle={{ ...states().hoverStyle, ...(props.selected ? {} : corners(12, 12)) }}
        focusVisibleStyle={{ ...states().focusVisibleStyle, ...corners(ACTIVE, ACTIVE) }}
        activeStyle={{ ...states().activeStyle, ...corners(ACTIVE, ACTIVE) }}
      >
        {content()}
      </Button>
    </If>
  );
}

/** Material's Expressive list item: its corners round off while it is pressed or selected. */
export function M3EListItem(props: M3EListItemProps): JSX.Element {
  return <ItemBody {...props} top={4} bottom={4} />;
}

/** List items as one block, 2 points apart, with 16-point corners around it. */
export function M3ESegmentedList(props: {
  items: readonly M3EListItemProps[];
  /** The items' colour: `surface` by default. */
  containerColor?: string;
  /** The items are one choice: what is chosen, for screen readers. */
  choiceLabel?: string;
}): JSX.Element {
  return (
    <View role={props.choiceLabel ? "radiogroup" : undefined} accessibilityLabel={props.choiceLabel} style={{ gap: 2 }}>
      <Each of={props.items} key={(_, index) => index}>
        {(item, index) => (
          <ItemBody
            {...item()}
            containerColor={item().containerColor ?? props.containerColor}
            top={index() === 0 ? ACTIVE : 4}
            bottom={index() === props.items.length - 1 ? ACTIVE : 4}
          />
        )}
      </Each>
    </View>
  );
}
