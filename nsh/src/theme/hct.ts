/*
 * Copyright 2025 Google LLC
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Modified for m3e-ui-kit: translated to TypeScript, and shortened, from the
 * kit's Dart copy (flutter/lib/src/color/mcu/hct/), itself from
 * material-color-utilities e7dd2e6b54aa: Cam16, ViewingConditions and
 * HctSolver, for the default viewing conditions alone.
 */

type Triple = readonly [number, number, number];

const SCALED_DISCOUNT_FROM_LINRGB: readonly Triple[] = [
  [0.001200833568784504, 0.002389694492170889, 0.0002795742885861124],
  [0.0005891086651375999, 0.0029785502573438758, 0.0003270666104008398],
  [0.00010146692491640572, 0.0005364214359186694, 0.0032979401770712076],
];
const LINRGB_FROM_SCALED_DISCOUNT: readonly Triple[] = [
  [1373.2198709594231, -1100.4251190754821, -7.278681089101213],
  [-271.815969077903, 559.6580465940733, -32.46047482791194],
  [1.9622899599665666, -57.173814538844006, 308.7233197812385],
];
const Y_FROM_LINRGB: Triple = [0.2126, 0.7152, 0.0722];

// ViewingConditions.DEFAULT.
const N = 0.18418651851244416;
const AW = 29.981000900040315;
const NBB = 1.0169191804458755;
const CZ = 0.69 * 1.909169568483652;
const T_INNER = (1.64 - 0.29 ** N) ** 0.73;

const times = (v: Triple, m: readonly Triple[]): Triple =>
  m.map((row) => row[0] * v[0] + row[1] * v[1] + row[2] * v[2]) as unknown as Triple;

/** An sRGB channel from 0 to 255 as light from 0 to 100, and back. */
const linearized = (channel: number): number => {
  const c = channel / 255;
  return 100 * (c <= 0.040449936 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4);
};
const delinearized = (light: number): number => {
  const c = light / 100;
  return 255 * (c <= 0.0031308 ? c * 12.92 : 1.055 * c ** (1 / 2.4) - 0.055);
};

const hexOf = (linrgb: Triple): string =>
  `#${linrgb
    .map((light) =>
      Math.min(255, Math.max(0, Math.round(delinearized(light))))
        .toString(16)
        .padStart(2, "0"),
    )
    .join("")}`;

const adapted = (component: number): number => {
  const af = Math.abs(component) ** 0.42;
  return (Math.sign(component) * 400 * af) / (af + 27.13);
};
const unadapted = (value: number): number => {
  const size = Math.abs(value);
  return Math.sign(value) * Math.max(0, (27.13 * size) / (400 - size)) ** (1 / 0.42);
};

/** The hue's part of `t` for a hue in radians. */
const p1Of = (hue: number): number => 0.25 * (Math.cos(hue + 2) + 3.8) * (50000 / 13) * NBB;

/** The red-green and yellow-blue sides of a colour, and the adapted channels. */
function opponents(linrgb: Triple) {
  const [r, g, b] = times(linrgb, SCALED_DISCOUNT_FROM_LINRGB).map(adapted) as [number, number, number];
  return { r, g, b, red: (11 * r - 12 * g + b) / 11, yellow: (r + g - 2 * b) / 9 };
}

/** CAM16's hue, in degrees, and chroma of `#rrggbb`. */
export function hueAndChroma(color: string): { hue: number; chroma: number } {
  const linrgb = [1, 3, 5].map((at) => linearized(Number.parseInt(color.slice(at, at + 2), 16))) as unknown as Triple;
  const { r, g, b, red, yellow } = opponents(linrgb);
  const hue = ((((Math.atan2(yellow, red) * 180) / Math.PI) % 360) + 360) % 360;
  const j = 100 * ((((40 * r + 20 * g + b) / 20) * NBB) / AW) ** CZ;
  const prime = hue < 20.14 ? hue + 360 : hue;
  const t = (p1Of((prime * Math.PI) / 180) * Math.hypot(red, yellow)) / ((20 * r + 20 * g + 21 * b) / 20 + 0.305);
  return { hue, chroma: t ** 0.9 * T_INNER * Math.sqrt(j / 100) };
}

const sanitized = (angle: number): number => (angle + Math.PI * 8) % (Math.PI * 2);
const inOrder = (a: number, b: number, c: number): boolean => sanitized(b - a) < sanitized(c - a);
const hueOf = (linrgb: Triple): number => {
  const { red, yellow } = opponents(linrgb);
  return Math.atan2(yellow, red);
};

/** The light at which a channel rounds from `plane` to the next one. */
const criticalPlane = (plane: number): number => linearized(plane + 0.5);

/** Where the plane of luminance `y` meets the cube's `n`th edge. */
function vertex(y: number, n: number): Triple | null {
  const [kR, kG, kB] = Y_FROM_LINRGB;
  const a = n % 4 <= 1 ? 0 : 100;
  const b = n % 2 === 0 ? 0 : 100;
  const at: Triple =
    n < 4
      ? [(y - a * kG - b * kB) / kR, a, b]
      : n < 8
        ? [b, (y - b * kR - a * kB) / kG, a]
        : [a, b, (y - a * kR - b * kG) / kB];
  return at.every((light) => light >= 0 && light <= 100) ? at : null;
}

/** The most colourful colour of a hue, in radians, and a luminance. */
function atLimit(y: number, hue: number): Triple {
  let left: Triple | null = null;
  let right: Triple | null = null;
  let leftHue = 0;
  let rightHue = 0;
  let uncut = true;
  for (let n = 0; n < 12; n++) {
    const mid = vertex(y, n);
    if (!mid) continue;
    const midHue = hueOf(mid);
    if (!left) {
      left = right = mid;
      leftHue = rightHue = midHue;
    } else if (uncut || inOrder(leftHue, midHue, rightHue)) {
      uncut = false;
      if (inOrder(leftHue, hue, midHue)) [right, rightHue] = [mid, midHue];
      else [left, leftHue] = [mid, midHue];
    }
  }
  let [from, to] = [left!, right!];
  for (let axis = 0; axis < 3; axis++) {
    if (from[axis] === to[axis]) continue;
    const up = from[axis]! < to[axis]!;
    const below = (light: number) => Math.floor(delinearized(light) - 0.5);
    const above = (light: number) => Math.ceil(delinearized(light) - 0.5);
    let low = up ? below(from[axis]!) : above(from[axis]!);
    let high = up ? above(to[axis]!) : below(to[axis]!);
    for (let i = 0; i < 8 && Math.abs(high - low) > 1; i++) {
      const plane = Math.floor((low + high) / 2);
      const t = (criticalPlane(plane) - from[axis]!) / (to[axis]! - from[axis]!);
      const mid = from.map((light, at) => light + (to[at]! - light) * t) as unknown as Triple;
      const midHue = hueOf(mid);
      if (inOrder(leftHue, hue, midHue)) [to, high] = [mid, plane];
      else [from, leftHue, low] = [mid, midHue, plane];
    }
  }
  return from.map((light, at) => (light + to[at]!) / 2) as unknown as Triple;
}

/** The colour of that hue, chroma and luminance, when there is one. */
function exact(hue: number, chroma: number, y: number): Triple | null {
  const [sin, cos, p1] = [Math.sin(hue), Math.cos(hue), p1Of(hue)];
  let j = Math.sqrt(y) * 11;
  for (let round = 0; round < 5; round++) {
    const alpha = chroma === 0 || j === 0 ? 0 : chroma / Math.sqrt(j / 100);
    const t = (alpha / T_INNER) ** (1 / 0.9);
    const p2 = (AW * (j / 100) ** (1 / CZ)) / NBB;
    const gamma = (23 * (p2 + 0.305) * t) / (23 * p1 + 11 * t * cos + 108 * t * sin);
    const [a, b] = [gamma * cos, gamma * sin];
    const scaled: Triple = [
      unadapted((460 * p2 + 451 * a + 288 * b) / 1403),
      unadapted((460 * p2 - 891 * a - 261 * b) / 1403),
      unadapted((460 * p2 - 220 * a - 6300 * b) / 1403),
    ];
    const linrgb = times(scaled, LINRGB_FROM_SCALED_DISCOUNT);
    if (linrgb.some((light) => light < 0)) return null;
    const found = linrgb[0] * Y_FROM_LINRGB[0] + linrgb[1] * Y_FROM_LINRGB[1] + linrgb[2] * Y_FROM_LINRGB[2];
    if (found <= 0) return null;
    if (round === 4 || Math.abs(found - y) < 0.002) return linrgb.some((light) => light > 100.01) ? null : linrgb;
    j -= ((found - y) * j) / (2 * found);
  }
  return null;
}

/** The colour of a hue, in degrees, a chroma and a tone, as `#rrggbb`; with less chroma where there is none so colourful. */
export function hct(hue: number, chroma: number, tone: number): string {
  const y = tone > 8 ? 100 * ((tone + 16) / 116) ** 3 : (100 * tone) / (24389 / 27);
  if (chroma < 0.0001 || tone < 0.0001 || tone > 99.9999) return hexOf([y, y, y]);
  const radians = ((((hue % 360) + 360) % 360) * Math.PI) / 180;
  return hexOf(exact(radians, chroma, y) ?? atLimit(y, radians));
}
