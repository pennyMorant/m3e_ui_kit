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

/** The colour roles of Material 3, as Compose's `ColorScheme` names them, in one appearance. */
export interface M3EColors {
  readonly primary: string;
  readonly onPrimary: string;
  readonly primaryContainer: string;
  readonly onPrimaryContainer: string;
  readonly inversePrimary: string;
  readonly primaryFixed: string;
  readonly primaryFixedDim: string;
  readonly onPrimaryFixed: string;
  readonly onPrimaryFixedVariant: string;
  readonly secondary: string;
  readonly onSecondary: string;
  readonly secondaryContainer: string;
  readonly onSecondaryContainer: string;
  readonly tertiary: string;
  readonly onTertiary: string;
  readonly tertiaryContainer: string;
  readonly onTertiaryContainer: string;
  readonly tertiaryFixed: string;
  readonly onTertiaryFixed: string;
  readonly error: string;
  readonly onError: string;
  readonly errorContainer: string;
  readonly onErrorContainer: string;
  readonly surface: string;
  readonly onSurface: string;
  readonly onSurfaceVariant: string;
  readonly surfaceDim: string;
  readonly surfaceBright: string;
  readonly surfaceContainerLowest: string;
  readonly surfaceContainerLow: string;
  readonly surfaceContainer: string;
  readonly surfaceContainerHigh: string;
  readonly surfaceContainerHighest: string;
  readonly inverseSurface: string;
  readonly inverseOnSurface: string;
  readonly outline: string;
  readonly outlineVariant: string;
  readonly shadow: string;
  readonly scrim: string;
  /** The kit's colour for deficits: `error`, its hue turned towards `primary`. */
  readonly negativeAccent: string;
  readonly onNegativeAccent: string;
}

/** A colour scheme: the roles in the light and in the dark appearance, each `#rrggbb`. */
export interface M3EScheme {
  readonly light: M3EColors;
  readonly dark: M3EColors;
}
