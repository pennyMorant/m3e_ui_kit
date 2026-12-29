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

import {
  accentColor,
  colorScheme,
  computed,
  platform,
  reduceMotion,
  signal,
  type TextStyle,
  type ViewStyle,
} from "nsh";
import { dynamicScheme } from "./dynamic";
import type { M3EColors, M3EScheme } from "./scheme";
import { brandScheme } from "./scheme.g";
import { M3ETokens } from "./tokens.g";

const scheme = signal<M3EScheme>(brandScheme);
const followsSystem = signal(true);
/** Android's own colours, from the wallpaper; `null` where there are none, before Android 12 and on iOS. */
const system = computed(() => {
  const accent = followsSystem() && platform.os === "android" ? accentColor() : null;
  return accent ? dynamicScheme(accent) : null;
});

/**
 * Makes `next` the colours of every component of the kit, while the app
 * runs; `null` gives the kit's own back. `flutter/tool/nsh_scheme.dart`
 * makes one from a seed colour. Android's dynamic colours come before them,
 * unless `setM3EDynamicColor(false)` is called.
 */
export function setM3EScheme(next: M3EScheme | null): void {
  scheme.set(next ?? brandScheme);
}

/** Whether the components take Android's dynamic colours, from the wallpaper, on Android 12 and later: `true` by default. */
export function setM3EDynamicColor(on: boolean): void {
  followsSystem.set(on);
}

/** The colours of the appearance shown. Reactive: read it in JSX or a closure. */
export function m3eColors(): M3EColors {
  const shown = system() ?? scheme();
  return isDark() ? shown.dark : shown.light;
}

/** Whether the dark appearance shows. Reactive. */
export const isDark = (): boolean => colorScheme() === "dark";

/** The kit's corner radii, in points. */
export const M3ERadius = {
  dialog: M3ETokens.radiusDpDialog,
  card: M3ETokens.radiusDpCard,
  tile: M3ETokens.radiusDpTile,
  subCard: M3ETokens.radiusDpSubCard,
  control: M3ETokens.radiusDpControl,
  pill: M3ETokens.radiusDpPill,
} as const;

/** A spring as NSH takes it: `damping` is a coefficient, not Compose's ratio. */
export interface M3ESpring {
  readonly stiffness: number;
  readonly damping: number;
}

/** Compose's `spring(dampingRatio, stiffness)`. */
const spring = (dampingRatio: number, stiffness: number): M3ESpring => ({
  stiffness,
  damping: 2 * dampingRatio * Math.sqrt(stiffness),
});

/**
 * Material's expressive springs, Compose's `MotionScheme.expressive()`.
 * Spatial ones move and resize things, and overshoot a little; effects ones
 * change colours and opacity, and never do.
 */
export const M3EMotion = {
  fastSpatial: spring(0.6, 800),
  defaultSpatial: spring(0.8, 380),
  slowSpatial: spring(0.8, 200),
  fastEffects: spring(1, 3800),
  defaultEffects: spring(1, 1600),
  slowEffects: spring(1, 800),
} as const;

/** A style that changes `property` on `spring`: at once under reduced motion. */
export function m3eTransition(property: string, spring: M3ESpring): ViewStyle {
  return {
    transitionProperty: reduceMotion() ? "none" : property,
    transitionTimingFunction: `spring(${spring.stiffness}, ${spring.damping.toFixed(2)})`,
  };
}

const style = (fontSize: number, lineHeight: number, fontWeight: 400 | 600 | 700, tabular = false): TextStyle => ({
  fontSize,
  lineHeight,
  fontWeight,
  ...(tabular ? { fontVariant: ["tabular-nums"] } : {}),
});

/** The kit's text styles, by what the text is for: the KMP kit's `M3ETypography`. */
export const M3ETypography = {
  pageTitle: style(28, 36, 700),
  secondaryPageTitle: style(22, 28, 600),
  amountInput: style(36, 44, 700, true),
  heroMetric: style(32, 40, 700, true),
  featuredMetric: style(28, 36, 700, true),
  supportingMetric: style(24, 32, 700, true),
  sectionTitle: style(18, 24, 600),
  cardTitle: style(16, 24, 600),
  compactMetric: style(16, 24, 600, true),
  listTitle: style(14, 20, 600),
  prominentBody: style(16, 24, 400),
  body: style(14, 20, 400),
  supporting: style(12, 16, 400),
  label: style(14, 20, 600),
  supportingLabel: style(12, 16, 600),
  chipLabel: style(11, 16, 600),
  segmentLabel: style(12, 16, 600),
  actionLabel: style(14, 20, 600),
} as const;

/** The red, green, blue and opacity of `#rgb`, `#rrggbb` or `rgb()`, with an opacity or without; `null` for another colour. */
function channels(color: string): [number, number, number, number] | null {
  const text = color.trim();
  if (/^#([\da-f]{3,4}|[\da-f]{6}|[\da-f]{8})$/i.test(text)) {
    const digits = text.length <= 5 ? [...text.slice(1)].map((digit) => digit + digit).join("") : text.slice(1);
    const [r, g, b, a = 255] = digits.match(/../g)!.map((pair) => Number.parseInt(pair, 16));
    return [r!, g!, b!, a / 255];
  }
  const found = /^rgba?\(([^)%]*)\)$/i.exec(text);
  if (!found) return null;
  const [r, g, b, a = 1] = found[1]!
    .split(/[\s,/]+/)
    .filter(Boolean)
    .map(Number);
  return [r, g, b, a].every((part) => Number.isFinite(part)) ? [r!, g!, b!, a] : null;
}

/** `color` at `alpha` of its opacity. A colour given by name stays as it is. */
export function withAlpha(color: string, alpha: number): string {
  const parts = channels(color);
  return parts ? `rgba(${parts.slice(0, 3).join(",")},${+(parts[3] * alpha).toFixed(4)})` : color;
}

/** `over` at `alpha` drawn on `under`: a state layer on a container, as one colour. */
export function blend(under: string, over: string, alpha: number): string {
  const [below, top] = [channels(under), channels(over)];
  if (!below || !top) return under;
  const mixed = below.slice(0, 3).map((value, i) => Math.round(value + (top[i]! - value) * alpha));
  if (below[3] < 1) return `rgba(${mixed.join(",")},${below[3]})`;
  return `#${mixed.map((value) => value.toString(16).padStart(2, "0")).join("")}`;
}

/** The opacities of Material's state layers (`StateTokens`), and of what is disabled. */
export const stateLayer = {
  hover: 0.08,
  focus: 0.1,
  pressed: 0.1,
  disabledContainer: 0.1,
  disabledContent: 0.38,
} as const;

/** Content that is disabled. */
export const disabledContent = () => withAlpha(m3eColors().onSurface, stateLayer.disabledContent);
