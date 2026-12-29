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

import { hct, hueAndChroma } from "./hct";
import type { M3EColors, M3EScheme } from "./scheme";

/**
 * Android's dynamic scheme, as Compose's `dynamicLightColorScheme` and
 * `dynamicDarkColorScheme` have it, from its primary alone, which is all that
 * NSH tells of it. The other palettes are those of the system's default
 * style, TonalSpot: on a phone set to another style they are less, or more,
 * colourful than the system's own.
 */
export function dynamicScheme(accent: string): M3EScheme {
  const { hue, chroma } = hueAndChroma(accent);
  // TonalSpot's 36, which a light tone of some hues falls short of.
  const vivid = chroma > 28 && chroma < 38 ? 36 : chroma;
  // A black and white style has no colour in its other palettes either.
  const share = chroma < 4 ? 0 : 1;
  const primary = (tone: number) => hct(hue, vivid, tone);
  const secondary = (tone: number) => hct(hue, 16 * share, tone);
  const tertiary = (tone: number) => hct(hue + 60, 24 * share, tone);
  const neutral = (tone: number) => hct(hue, 6 * share, tone);
  const variant = (tone: number) => hct(hue, 8 * share, tone);
  const shared = {
    primaryFixed: primary(90),
    primaryFixedDim: primary(80),
    onPrimaryFixed: primary(10),
    onPrimaryFixedVariant: primary(30),
    tertiaryFixed: tertiary(90),
    onTertiaryFixed: tertiary(10),
    shadow: "#000000",
    scrim: "#000000",
  };
  const light: M3EColors = {
    ...shared,
    primary: primary(40),
    onPrimary: primary(100),
    primaryContainer: primary(90),
    onPrimaryContainer: primary(10),
    inversePrimary: primary(80),
    secondary: secondary(40),
    onSecondary: secondary(100),
    secondaryContainer: secondary(90),
    onSecondaryContainer: secondary(10),
    tertiary: tertiary(40),
    onTertiary: tertiary(100),
    tertiaryContainer: tertiary(90),
    onTertiaryContainer: tertiary(10),
    ...ERROR.light,
    surface: neutral(98),
    onSurface: neutral(10),
    onSurfaceVariant: variant(30),
    surfaceDim: neutral(87),
    surfaceBright: neutral(98),
    surfaceContainerLowest: neutral(100),
    surfaceContainerLow: neutral(96),
    surfaceContainer: neutral(94),
    surfaceContainerHigh: neutral(92),
    surfaceContainerHighest: neutral(90),
    // As Compose, the dark scheme's own.
    inverseSurface: neutral(6),
    inverseOnSurface: neutral(90),
    outline: variant(50),
    outlineVariant: variant(80),
    ...negative(primary(40), "light"),
  };
  const dark: M3EColors = {
    ...shared,
    primary: primary(80),
    onPrimary: primary(20),
    primaryContainer: primary(30),
    onPrimaryContainer: primary(90),
    inversePrimary: primary(40),
    secondary: secondary(80),
    onSecondary: secondary(20),
    secondaryContainer: secondary(30),
    onSecondaryContainer: secondary(90),
    tertiary: tertiary(80),
    onTertiary: tertiary(20),
    tertiaryContainer: tertiary(30),
    onTertiaryContainer: tertiary(90),
    ...ERROR.dark,
    surface: neutral(6),
    onSurface: neutral(90),
    onSurfaceVariant: variant(80),
    surfaceDim: neutral(6),
    surfaceBright: neutral(24),
    surfaceContainerLowest: neutral(4),
    surfaceContainerLow: neutral(10),
    surfaceContainer: neutral(12),
    surfaceContainerHigh: neutral(17),
    surfaceContainerHighest: neutral(22),
    inverseSurface: neutral(98),
    inverseOnSurface: neutral(10),
    outline: variant(60),
    outlineVariant: variant(30),
    ...negative(primary(80), "dark"),
  };
  return { light, dark };
}

/** Compose's baseline ones: the system's scheme sets none. */
const ERROR = {
  light: { error: "#b3261e", onError: "#ffffff", errorContainer: "#f9dedc", onErrorContainer: "#410e0b" },
  dark: { error: "#f2b8b5", onError: "#601410", errorContainer: "#8c1d18", onErrorContainer: "#f9dedc" },
} as const;

/** The kit's colour for deficits: `Blend.harmonize` turns the error's hue towards the primary's, 15 degrees at most. */
function negative(primary: string, appearance: "light" | "dark") {
  const error = hueAndChroma(ERROR[appearance].error);
  const away = ((hueAndChroma(primary).hue - error.hue + 540) % 360) - 180;
  const hue = error.hue + Math.sign(away) * Math.min(Math.abs(away) / 2, 15);
  const tone = (to: number) => hct(hue, error.chroma, to);
  return appearance === "light"
    ? { negativeAccent: tone(40), onNegativeAccent: tone(100) }
    : { negativeAccent: tone(80), onNegativeAccent: tone(20) };
}
