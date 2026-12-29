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

import { type JSX, signal, View } from "nsh";

/**
 * Whether the layout runs from right to left, for what NSH does not turn
 * around by itself: drags, translations and transform origins. NSH has no
 * function that says it, so `probe`, put into the view in question, looks at
 * which of its sides is the start.
 */
export function direction(): { rtl: () => boolean; probe: JSX.Element } {
  const rtl = signal(false);
  return {
    rtl,
    probe: (
      <View
        accessible={false}
        style={{ position: "absolute", left: 0, top: 0, width: 4, height: 1, pointerEvents: "none" }}
      >
        <View
          onLayout={({ bounds }) => rtl.set(bounds.origin.x > 1)}
          style={{ position: "absolute", start: 0, width: 1, height: 1 }}
        />
      </View>
    ),
  };
}
