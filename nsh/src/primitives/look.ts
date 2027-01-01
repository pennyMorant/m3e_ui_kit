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
  type AnimatedValue,
  createAnimatedValue,
  effect,
  fontScale,
  type JSX,
  LayoutAnimation,
  locale,
  reduceMotion,
  type ViewStyle,
} from "nsh";
import { blend, type M3ESpring, stateLayer, withAlpha } from "../theme/theme";

/** An icon, or anything else drawn in the colour it is given, so that it follows its control's state. */
export type M3ETinted = (color: string) => JSX.Element;

/** Material's state layers on a control: `content` over its `container`, or over what is behind it when that is `null`. */
export function stateStyles(container: string | null, content: string) {
  const layer = (alpha: number): ViewStyle => ({
    backgroundColor: container ? blend(container, content, alpha) : withAlpha(content, alpha),
  });
  return {
    hoverStyle: layer(stateLayer.hover),
    focusVisibleStyle: layer(stateLayer.focus),
    activeStyle: layer(stateLayer.pressed),
  };
}

/**
 * The shadows of Material's elevation levels (1, 3 and 6dp), as Android draws
 * them: measured from its light, softer than the web's and none above.
 */
export const elevation = {
  1: "0 1px 1px rgba(0,0,0,0.18)",
  2: "0 2.5px 3px rgba(0,0,0,0.22)",
  3: "0 5px 6px rgba(0,0,0,0.25)",
} as const;

/** `elevation`'s shadow at `strength` of its darkness, as Compose's with a `spotColor` that is part clear. */
export const softShadow = (level: keyof typeof elevation, strength: number): string =>
  elevation[level].replace(/[\d.]+(?=\))/g, (alpha) => String(+(Number(alpha) * strength).toFixed(4)));

/** What Android dims by behind a dialog's window. */
export const DIALOG_DIM = "rgba(0,0,0,0.6)";

/** How far presses count outside a control drawn `size` high, for a finger's 48 points. */
export const touchSlop = (size: number): number => Math.max(0, (48 - size) / 2);

/**
 * Whether the reader's text is so large (half as large again, or more) that
 * what sits beside a text goes under it, as iOS's rows do at its
 * accessibility sizes: side by side, both would break inside their words.
 */
export const stacksForLargeText = (): boolean => fontScale() >= 1.5;

const rightToLeft = new Set(["ar", "he", "iw", "fa", "ur", "ps", "sd", "ug", "yi", "dv", "ckb"]);

/**
 * `figure` as it is drawn: in a language written from right to left, set apart from the direction around it by
 * Unicode's isolates, which do not show. A figure has no letter that says its direction, so Android would put its sign
 * at its other end ("12.4%+").
 */
export const isolatedFigure = (figure: string): string =>
  rightToLeft.has(locale().toLowerCase().split(/[-_]/)[0]!) ? `\u2068${figure}\u2069` : figure;

/** A value that springs to `target` whenever it changes: at once under reduced motion. Compose's `animateFloatAsState`. */
export function follow(target: () => number, spring: M3ESpring): AnimatedValue {
  const value = createAnimatedValue(target());
  let shown = target();
  effect(() => {
    const next = target();
    if (next === shown) return;
    shown = next;
    if (reduceMotion()) value.set(next);
    else value.spring(next, spring);
  });
  return value;
}

/** Springs the sizes and places that the next change gives: call it right before the change. */
export function animateNextLayout(spring: M3ESpring): void {
  if (reduceMotion()) return;
  LayoutAnimation.configureNext({
    duration: 300,
    create: { type: "easeOut", property: "opacity" },
    update: { type: "spring", stiffness: spring.stiffness, damping: spring.damping },
    delete: { type: "easeOut", property: "opacity", duration: 120 },
  });
}
