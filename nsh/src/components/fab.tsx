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

import { effect, type JSX, signal, untracked, type ViewStyle } from "nsh";
import { Button } from "nsh/base";
import { M3EHaptics } from "../primitives/haptics";
import { M3EIcon } from "../primitives/icons";
import { animateNextLayout, elevation, follow, type M3ETinted, stateStyles } from "../primitives/look";
import { M3EText } from "../primitives/text";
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

/** How large an `M3EFab` is: 56, 80 or 96 points high, for an icon of 24, 28 or 32. */
export type M3EFabSize = "standard" | "medium" | "large";

const SIZES = {
  standard: { height: 56, radius: 16, padding: 16, gap: 8, text: "cardTitle" },
  medium: { height: 80, radius: 20, padding: 26, gap: 12, text: "secondaryPageTitle" },
  large: { height: 96, radius: 28, padding: 28, gap: 16, text: "supportingMetric" },
} as const;

/**
 * Material's floating action button, for the main thing to do on a page:
 * Compose's `FloatingActionButton`, medium and large, and with a `label` the
 * extended one, which `expanded={false}` closes to its icon. Place it at the
 * end of the page's bottom, 16 points in.
 */
export function M3EFab(props: {
  /** An icon of the size's, drawn in the colour it is given. */
  icon: M3ETinted;
  onPress: () => void;
  label?: string;
  /** What it does, for screen readers: the label by default. */
  accessibilityLabel?: string;
  /** Whether the label shows: `true` by default. */
  expanded?: boolean;
  /** `"standard"` by default. */
  size?: M3EFabSize;
  /** `"primaryContainer"` by default. */
  color?: "primaryContainer" | "secondaryContainer" | "tertiaryContainer" | "primary";
  style?: ViewStyle;
}): JSX.Element {
  const size = () => SIZES[props.size ?? "standard"];
  const wanted = () => !!props.label && (props.expanded ?? true);
  // A step behind, so that the change of its width springs.
  const open = signal(untracked(wanted));
  effect(() => {
    const next = wanted();
    if (next === untracked(open)) return;
    animateNextLayout(M3EMotion.fastSpatial);
    open.set(next);
  });
  const colors = () => {
    const c = m3eColors();
    switch (props.color ?? "primaryContainer") {
      case "primaryContainer":
        return { container: c.primaryContainer, content: c.onPrimaryContainer };
      case "secondaryContainer":
        return { container: c.secondaryContainer, content: c.onSecondaryContainer };
      case "tertiaryContainer":
        return { container: c.tertiaryContainer, content: c.onTertiaryContainer };
      case "primary":
        return { container: c.primary, content: c.onPrimary };
    }
  };
  const states = () => stateStyles(colors().container, colors().content);
  return (
    <Button
      onPress={() => props.onPress()}
      accessibilityLabel={props.accessibilityLabel ?? props.label}
      style={{
        flexDirection: "row",
        alignItems: "center",
        justifyContent: "center",
        height: size().height,
        // As wide as what it holds, wherever it is.
        ...(open() ? { alignSelf: "flex-start", minWidth: size().height } : { width: size().height }),
        paddingHorizontal: open() ? size().padding : 0,
        gap: size().gap,
        borderRadius: size().radius,
        backgroundColor: colors().container,
        boxShadow: elevation[3],
        ...m3eTransition("background-color", M3EMotion.defaultEffects),
        ...props.style,
      }}
      {...states()}
    >
      {props.icon(colors().content)}
      <If when={open()}>
        <M3EText role={size().text} color={colors().content} lines={1}>
          {props.label}
        </M3EText>
      </If>
    </Button>
  );
}
