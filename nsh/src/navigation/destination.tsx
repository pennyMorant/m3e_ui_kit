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
import type { M3ETinted } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { m3eColors } from "../theme/theme";

/** A place in the app, for the navigation bars and the rail. */
export interface M3EDestination {
  readonly label: string;
  /** A 24-point icon, drawn in the colour it is given. */
  readonly icon: M3ETinted;
  /** The icon while it is the current one: a filled one, say. */
  readonly selectedIcon?: M3ETinted;
  /** A count, or `true` for a dot, on the icon. */
  readonly badge?: number | true;
}

/** What the bars and the rail take. */
export interface M3ENavigationProps {
  destinations: readonly M3EDestination[];
  /** The current destination's index. */
  index: number;
  onSelect: (index: number) => void;
}

/** A destination's icon, with Material's badge at its corner. */
export function DestinationIcon(props: { destination: M3EDestination; selected: boolean; color: string }): JSX.Element {
  const badge = () => props.destination.badge;
  return (
    <View>
      {((props.selected && props.destination.selectedIcon) || props.destination.icon)(props.color)}
      <If when={badge() === true}>
        <View
          style={{
            position: "absolute",
            end: 0,
            top: 0,
            width: 6,
            height: 6,
            borderRadius: 3,
            backgroundColor: m3eColors().error,
          }}
        />
      </If>
      <If when={typeof badge() === "number"}>
        <View
          style={{
            position: "absolute",
            start: 12,
            top: -2,
            minWidth: 16,
            minHeight: 16,
            paddingHorizontal: 4,
            borderRadius: 999,
            alignItems: "center",
            justifyContent: "center",
            backgroundColor: m3eColors().error,
          }}
        >
          <M3EText role="chipLabel" color={m3eColors().onError}>
            {Number(badge()) > 999 ? "999+" : String(badge())}
          </M3EText>
        </View>
      </If>
    </View>
  );
}
