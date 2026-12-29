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

import { type JSX, View } from "nsh";
import { m3eColors, stateLayer, withAlpha } from "../theme/theme";

/** Material's round state layer, 40 points, around the middle of a small mark of a control whose `class` is `group`. */
export function StateLayer(props: {
  /** The size of the view it is in, inside its border. */
  inside: number;
  /** 40 by default. */
  size?: number;
}): JSX.Element {
  const size = () => props.size ?? 40;
  return (
    <View
      accessible={false}
      class="opacity-0 group-hover:opacity-80 group-focus-visible:opacity-100 group-active:opacity-100 group-disabled:opacity-0"
      style={{
        pointerEvents: "none",
        position: "absolute",
        left: (props.inside - size()) / 2,
        top: (props.inside - size()) / 2,
        width: size(),
        height: size(),
        borderRadius: size() / 2,
        backgroundColor: withAlpha(m3eColors().onSurface, stateLayer.pressed),
      }}
    />
  );
}
