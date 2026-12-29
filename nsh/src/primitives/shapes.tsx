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

import { type AnimatedValue, Canvas, createAnimatedValue, effect, type JSX, Path2D, reduceMotion, View } from "nsh";
import { m3eColors, M3EMotion } from "../theme/theme";
import type { M3ETinted } from "./look";
import { materialShapes } from "./shapes.g";

/** Material's shapes, Compose's `MaterialShapes`. */
export type M3EMaterialShape = keyof typeof materialShapes;

/** The kit's own decorative shapes, beside Material's: the other kits' `M3EExpressiveShapes`. */
export type M3EExpressiveShape =
  | M3EMaterialShape
  | "scallopedCookie"
  | "clover"
  | "softHexagon"
  | "beveledOctagon"
  | "scallopedStamp"
  | "ticketNotch"
  | "diagonalLeaf"
  | "beveledTag"
  | "flatBaseArch"
  | "stadium";

/** A rectangle with its corners cut `cut` in. */
const beveled = (w: number, h: number, cut: number) => {
  const c = Math.min(cut, w / 2, h / 2);
  return `M${c} 0H${w - c}L${w} ${c}V${h - c}L${w - c} ${h}H${c}L0 ${h - c}V${c}Z`;
};

/** A rectangle with round corners, from the top left one clockwise. */
const rounded = (w: number, h: number, corners: readonly [number, number, number, number]) => {
  const [tl, tr, br, bl] = corners.map((corner) => Math.min(corner, w / 2, h / 2)) as [number, number, number, number];
  return `M${tl} 0H${w - tr}A${tr} ${tr} 0 0 1 ${w} ${tr}V${h - br}A${br} ${br} 0 0 1 ${w - br} ${h}H${bl}A${bl} ${bl} 0 0 1 0 ${h - bl}V${tl}A${tl} ${tl} 0 0 1 ${tl} 0Z`;
};

const hexagon = (w: number, h: number) => {
  const radius = Math.min(w, h) * 0.48;
  const corner = (index: number) => {
    const angle = -Math.PI / 2 + (index * Math.PI) / 3;
    return [w / 2 + radius * Math.cos(angle), h / 2 + radius * Math.sin(angle)] as const;
  };
  const between = (a: readonly [number, number], b: readonly [number, number]) =>
    `${a[0] + (b[0] - a[0]) * 0.24} ${a[1] + (b[1] - a[1]) * 0.24}`;
  let path = "";
  for (let index = 0; index < 6; index++) {
    const at = corner(index);
    path += `${index ? "L" : "M"}${between(at, corner(index + 5))}Q${at[0]} ${at[1]} ${between(at, corner(index + 1))}`;
  }
  return `${path}Z`;
};

const stamp = (w: number, h: number) => {
  const waves = Math.max(10, Math.round(w / 18) * 2);
  let path = "";
  for (let step = 0; step <= 180; step++) {
    const angle = (step / 180) * Math.PI * 2;
    const wave = 4 * Math.cos(waves * angle);
    const [cos, sin] = [Math.cos(angle), Math.sin(angle)];
    const x = w / 2 + w * 0.468 * Math.sign(cos) * Math.abs(cos) ** 0.65 + wave * cos;
    const y = h / 2 + h * 0.42 * Math.sign(sin) * Math.abs(sin) ** 0.65 + wave * sin;
    path += `${step ? "L" : "M"}${x.toFixed(2)} ${y.toFixed(2)}`;
  }
  return `${path}Z`;
};

const ticket = (w: number, h: number) => {
  const c = Math.min(18, Math.min(w, h) * 0.35);
  const n = Math.min(10, Math.max(6, h * 0.14));
  const m = h / 2;
  return `M${c} 0H${w - c}Q${w} 0 ${w} ${c}V${m - n}A${n} ${n} 0 0 0 ${w} ${m + n}V${h - c}Q${w} ${h} ${w - c} ${h}H${c}Q0 ${h} 0 ${h - c}V${m + n}A${n} ${n} 0 0 0 0 ${m - n}V${c}Q0 0 ${c} 0Z`;
};

/** The shape's path in a box of `w` by `h`, or a Material one's in 100 by 100. */
function pathOf(shape: M3EExpressiveShape, w: number, h: number): { d: string; material: boolean } {
  const own = (d: string) => ({ d, material: false });
  switch (shape) {
    case "scallopedCookie":
      return { d: materialShapes.cookie12Sided, material: true };
    case "clover":
      return { d: materialShapes.clover4Leaf, material: true };
    case "softHexagon":
      return own(hexagon(w, h));
    case "beveledOctagon":
      return own(beveled(w, h, 18));
    case "beveledTag":
      return own(beveled(w, h, 14));
    case "scallopedStamp":
      return own(stamp(w, h));
    case "ticketNotch":
      return own(ticket(w, h));
    case "diagonalLeaf":
      return own(rounded(w, h, [28, 4, 28, 4]));
    case "flatBaseArch":
      return own(rounded(w, h, [28, 28, 6, 6]));
    case "stadium":
      return own(rounded(w, h, [w, w, w, w]));
    default:
      return { d: materialShapes[shape], material: true };
  }
}

/** One of Material's or the kit's shapes, filled, as large as its place. */
export function M3EShape(props: { shape: M3EExpressiveShape; color: string }): JSX.Element {
  return (
    <Canvas
      accessible={false}
      style={{ position: "absolute", left: 0, right: 0, top: 0, bottom: 0 }}
      draw={(cx, { width, height }) => {
        if (!width || !height) return;
        const { d, material } = pathOf(props.shape, width, height);
        if (material) cx.scale(width / 100, height / 100);
        cx.fillStyle = props.color;
        cx.fill(new Path2D(d));
      }}
    />
  );
}

/** A little pop: it springs to its size and then upright. It plays when `key` changes. */
export function badgePop(key: () => unknown): { scale: AnimatedValue; rotate: AnimatedValue } {
  const scale = createAnimatedValue(1);
  const rotate = createAnimatedValue(0);
  let last = key();
  effect(() => {
    const next = key();
    if (next === last) return;
    last = next;
    if (reduceMotion()) return;
    scale.set(0.86);
    rotate.set(-10);
    scale.spring(1, M3EMotion.fastSpatial).then(() => rotate.spring(0, M3EMotion.defaultSpatial));
  });
  return { scale, rotate };
}

/** An icon on one of Material's or the kit's shapes: a twelve-sided cookie by default. */
export function M3EExpressiveBadge(props: {
  /** An icon of about half the badge, drawn in the colour it is given. */
  icon: M3ETinted;
  shape?: M3EExpressiveShape;
  /** 44 by default. */
  size?: number;
  containerColor?: string;
  contentColor?: string;
  /** The badge pops when this changes. */
  pulseKey?: string | number;
}): JSX.Element {
  const size = () => props.size ?? 44;
  const pop = badgePop(() => props.pulseKey);
  return (
    <View
      style={{
        width: size(),
        height: size(),
        flexShrink: 0,
        alignItems: "center",
        justifyContent: "center",
        scale: pop.scale,
        rotate: pop.rotate,
      }}
    >
      <M3EShape shape={props.shape ?? "cookie12Sided"} color={props.containerColor ?? m3eColors().primaryContainer} />
      {props.icon(props.contentColor ?? m3eColors().onPrimaryContainer)}
    </View>
  );
}

/** A dashed line down its place, between the steps of a timeline. */
export function M3EDashedVerticalLine(props: { color?: string }): JSX.Element {
  return (
    <Canvas
      accessible={false}
      style={{ width: 2, alignSelf: "stretch" }}
      draw={(cx, { width, height }) => {
        cx.strokeStyle = props.color ?? m3eColors().outlineVariant;
        cx.lineWidth = 1.2;
        cx.lineCap = "round";
        cx.beginPath();
        for (let y = 6; y < height - 6; y += 8) {
          cx.moveTo(width / 2, y);
          cx.lineTo(width / 2, Math.min(y + 4, height - 6));
        }
        cx.stroke();
      }}
    />
  );
}
