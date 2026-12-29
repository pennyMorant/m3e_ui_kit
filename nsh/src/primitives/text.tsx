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

import { type JSX, Text, type TextStyle } from "nsh";
import { m3eColors, M3ETypography } from "../theme/theme";

/** Text in one of the kit's styles, `onSurface` unless `color` says otherwise. */
export function M3EText(props: {
  /** What the text is for. */
  role?: keyof typeof M3ETypography;
  color?: string;
  /** Said as a heading by screen readers. */
  heading?: boolean;
  /** The most lines, the last one cut with an ellipsis. */
  lines?: number;
  style?: TextStyle;
  children?: JSX.Element;
}): JSX.Element {
  return (
    <Text
      role={props.heading ? "header" : undefined}
      style={{
        ...M3ETypography[props.role ?? "body"],
        color: props.color ?? m3eColors().onSurface,
        numberOfLines: props.lines,
        ...props.style,
      }}
    >
      {props.children}
    </Text>
  );
}
