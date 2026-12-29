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

import { type JSX } from "nsh";
import { Button } from "nsh/base";
import { M3EHaptics } from "../primitives/haptics";
import { M3EIcon } from "../primitives/icons";
import { follow, type M3ETinted, stateStyles } from "../primitives/look";
import { disabledContent, m3eColors, M3EMotion, m3eTransition, withAlpha } from "../theme/theme";

/** The kit's round add button, 64 points: it sinks while it is pressed, and its plus turns to a cross while `expanded`. */
export function M3EAddFab(props: {
  onPress: () => void;
  /** What it adds, for screen readers. */
  accessibilityLabel: string;
  /** What it opens is open. */
  expanded?: boolean;
  /** A 28-point icon, drawn in the colour it is given: a plus by default. */
  icon?: M3ETinted;
  /** 64 by default. */
  size?: number;
  disabled?: boolean;
}): JSX.Element {
  const size = () => props.size ?? 64;
  const container = () => (props.expanded ? m3eColors().primary : m3eColors().primaryContainer);
  const content = () => (props.expanded ? m3eColors().onPrimary : m3eColors().onPrimaryContainer);
  const states = () => stateStyles(container(), content());
  const turn = follow(() => (props.expanded ? 45 : 0), M3EMotion.fastSpatial);
  const icon = () => props.icon ?? ((color: string) => <M3EIcon name="add" size={28} color={color} />);
  return (
    <Button
      onPress={() => {
        M3EHaptics.impact("light");
        props.onPress();
      }}
      disabled={props.disabled}
      expanded={props.expanded}
      accessibilityLabel={props.accessibilityLabel}
      style={{
        width: size(),
        height: size(),
        borderRadius: size() / 2,
        alignItems: "center",
        justifyContent: "center",
        backgroundColor: container(),
        rotate: turn,
        ...m3eTransition("transform, background-color", M3EMotion.fastSpatial),
      }}
      hoverStyle={states().hoverStyle}
      focusVisibleStyle={states().focusVisibleStyle}
      activeStyle={{ ...states().activeStyle, scale: 0.93 }}
      disabledStyle={{ backgroundColor: withAlpha(m3eColors().onSurface, 0.12) }}
    >
      {icon()(props.disabled ? disabledContent() : content())}
    </Button>
  );
}
