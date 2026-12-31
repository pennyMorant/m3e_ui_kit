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

import { platform } from "nsh";
import { type HapticImpact, Haptics } from "nsh/mobile";
import { M3ETokens } from "../theme/tokens.g";

let last = 0;

/** Plays `haptic` on a phone, unless one has just played, as the other kits do. */
function play(haptic: () => void): void {
  if (platform.desktop || !M3EHaptics.enabled) return;
  const now = Date.now();
  if (now - last < M3ETokens.hapticsMinIntervalMs) return;
  last = now;
  haptic();
}

/** The kit's haptics: a selection changing, and a press of some weight. */
export const M3EHaptics = {
  /** Whether the kit plays haptics: give it the app's own setting. */
  enabled: true,
  selection: () => play(() => Haptics.selection()),
  impact: (weight: HapticImpact) => play(() => Haptics.impact(weight)),
};
