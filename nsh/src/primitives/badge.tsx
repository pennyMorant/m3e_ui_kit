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

/** A 38-point tonal square behind a 22-point icon: `tint` at 9%. `icon` is drawn in the colour it is given. */
export function M3EIconBadge(props: {
  icon: (color: string) => JSX.Element;
  tint: string;
  surface?: string;
}): JSX.Element {
  return (
    <View
      style={{
        width: 38,
        height: 38,
        borderRadius: 12,
        flexShrink: 0,
        alignItems: "center",
        justifyContent: "center",
        overflow: "hidden",
        backgroundColor: props.surface,
      }}
    >
      <If when={!props.surface}>
        {/* Of its own, so that any of CSS's colours will do. */}
        <View
          style={{
            position: "absolute",
            left: 0,
            right: 0,
            top: 0,
            bottom: 0,
            backgroundColor: props.tint,
            opacity: 0.09,
          }}
        />
      </If>
      {props.icon(props.tint)}
    </View>
  );
}

/** The 52-point circle at the top of a dialog or a state card. */
export function CircleBadge(props: {
  container: string;
  content: string;
  icon: (color: string) => JSX.Element;
}): JSX.Element {
  return (
    <View
      style={{
        width: 52,
        height: 52,
        borderRadius: 26,
        alignItems: "center",
        justifyContent: "center",
        backgroundColor: props.container,
      }}
    >
      {props.icon(props.content)}
    </View>
  );
}
