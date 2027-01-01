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
import { Button, Switch } from "nsh/base";
import { M3EIconBadge } from "../primitives/badge";
import { M3EHaptics } from "../primitives/haptics";
import { M3EIcon } from "../primitives/icons";
import { isolatedFigure, stacksForLargeText } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { disabledContent, m3eColors, M3ERadius, stateLayer, withAlpha } from "../theme/theme";
import { switchParts } from "./selection";

/** Rows joined in one card: 28-point corners around it, 3 points between the rows. Each child is a row. */
export function M3ESegmentedCardList(props: { children: readonly JSX.Element[] | JSX.Element }): JSX.Element {
  const rows = () =>
    Array.isArray(props.children) ? (props.children as JSX.Element[]) : [props.children as JSX.Element];
  return (
    <View style={{ borderRadius: 28, overflow: "hidden", gap: 3 }}>
      <Each of={rows()}>{(row) => <View style={{ backgroundColor: m3eColors().surfaceContainer }}>{row()}</View>}</Each>
    </View>
  );
}

interface RowProps {
  title: string;
  subtitle?: string;
  /** A 22-point icon, drawn in the colour it is given, on a tonal square. */
  icon?: (color: string) => JSX.Element;
  disabled?: boolean;
}

/** What is at the start of a row: its icon, its title and the line under it, and the value where large text puts it there. */
function RowStart(props: RowProps & { value?: string }): JSX.Element {
  const tone = (color: string) => (props.disabled ? disabledContent() : color);
  return (
    <>
      <If when={props.icon}>
        {(icon) => (
          <M3EIconBadge
            icon={icon()}
            tint={tone(m3eColors().primary)}
            surface={props.disabled ? withAlpha(m3eColors().onSurface, 0.09) : undefined}
          />
        )}
      </If>
      <View style={{ flex: 1, gap: 2, marginStart: props.icon ? 14 : 0 }}>
        <M3EText role="listTitle" color={tone(m3eColors().onSurface)}>
          {props.title}
        </M3EText>
        <If when={props.subtitle}>
          <M3EText role="supporting" color={tone(m3eColors().onSurfaceVariant)}>
            {props.subtitle}
          </M3EText>
        </If>
        <If when={props.value && stacksForLargeText()}>
          <M3EText role="supportingLabel" color={tone(m3eColors().primary)}>
            {isolatedFigure(props.value ?? "")}
          </M3EText>
        </If>
      </View>
    </>
  );
}

const rowLayer = (alpha: number): ViewStyle => ({ backgroundColor: withAlpha(m3eColors().onSurface, alpha) });

/** A row that opens something: a title, a value at its end and a chevron. Large text puts the value under the title. */
export function M3ESettingRow(
  props: RowProps & {
    /** Without it the row only shows something, such as the app's version, and has no chevron. */
    onPress?: () => void;
    /** What it is set to. */
    value?: string;
    /** `true` by default, on a row with an `onPress`. */
    chevron?: boolean;
  },
): JSX.Element {
  const tone = (color: string) => (props.disabled ? disabledContent() : color);
  const style: ViewStyle = { flexDirection: "row", alignItems: "center", paddingHorizontal: 16, paddingVertical: 14 };
  const content = () => (
    <>
      <RowStart {...props} />
      <If when={props.value && !stacksForLargeText()}>
        <M3EText
          role="supportingLabel"
          color={tone(m3eColors().primary)}
          style={{ marginStart: 8, maxWidth: "50%", textAlign: "end" }}
        >
          {isolatedFigure(props.value ?? "")}
        </M3EText>
      </If>
      <If when={props.onPress && (props.chevron ?? true)}>
        <View class="ms-1.5 rtl:-scale-x-100">
          <M3EIcon name="chevronRight" size={20} color={tone(m3eColors().onSurfaceVariant)} />
        </View>
      </If>
    </>
  );
  return (
    <If
      when={props.onPress}
      else={
        <View accessible style={style}>
          {content()}
        </View>
      }
    >
      <Button
        onPress={() => {
          M3EHaptics.selection();
          props.onPress?.();
        }}
        disabled={props.disabled}
        style={style}
        hoverStyle={rowLayer(stateLayer.hover)}
        focusVisibleStyle={rowLayer(stateLayer.focus)}
        activeStyle={rowLayer(stateLayer.pressed)}
      >
        {content()}
      </Button>
    </If>
  );
}

/** A row that is a switch: a press anywhere on it turns it on or off. */
export function M3EToggleRow(
  props: RowProps & { checked: boolean; onChange: (checked: boolean) => void },
): JSX.Element {
  return (
    <Switch
      checked={props.checked}
      disabled={props.disabled}
      onChange={({ checked }) => {
        M3EHaptics.selection();
        props.onChange(checked);
      }}
      // The track comes first in a Switch; reversed, it is at the row's end.
      class="group flex-row-reverse items-center"
      style={{ paddingHorizontal: 16, paddingVertical: 12, minHeight: 72, gap: 12 }}
      hoverStyle={rowLayer(stateLayer.hover)}
      focusVisibleStyle={rowLayer(stateLayer.focus)}
      activeStyle={rowLayer(stateLayer.pressed)}
      {...switchParts(props)}
    >
      <View style={{ flex: 1, flexDirection: "row", alignItems: "center" }}>
        <RowStart {...props} />
      </View>
    </Switch>
  );
}

/** A card for a part of a form, under its title. */
export function M3EFormCard(props: { title?: string; trailing?: JSX.Element; children?: JSX.Element }): JSX.Element {
  const stacked = () => !!props.title && !!props.trailing && stacksForLargeText();
  return (
    <View style={{ borderRadius: M3ERadius.card, padding: 16, backgroundColor: m3eColors().surfaceContainerLow }}>
      <If when={props.title || props.trailing}>
        <View
          style={{
            ...(stacked() ? { alignItems: "flex-start", gap: 4 } : { flexDirection: "row", alignItems: "center" }),
            marginBottom: 12,
          }}
        >
          <View style={stacked() ? {} : { flex: 1 }}>
            <If when={props.title}>
              <M3EText role="cardTitle" heading>
                {props.title}
              </M3EText>
            </If>
          </View>
          {props.trailing}
        </View>
      </If>
      {props.children}
    </View>
  );
}
