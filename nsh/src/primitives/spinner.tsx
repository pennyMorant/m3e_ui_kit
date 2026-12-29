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

import { Canvas, type JSX, View } from "nsh";

/** A turning arc: an indeterminate progress indicator for the inside of a control, which says that it is busy itself. */
export function Spinner(props: { size: number; strokeWidth: number; color: string }): JSX.Element {
  return (
    <View class="animate-spin" accessible={false}>
      <Canvas
        style={{ width: props.size, height: props.size }}
        draw={(cx) => {
          cx.beginPath();
          cx.arc(props.size / 2, props.size / 2, (props.size - props.strokeWidth) / 2, -Math.PI / 2, Math.PI);
          cx.strokeStyle = props.color;
          cx.lineWidth = props.strokeWidth;
          cx.lineCap = "round";
          cx.stroke();
        }}
      />
    </View>
  );
}
