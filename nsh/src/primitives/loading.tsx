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

import {
  type AnimatedNode,
  Canvas,
  cleanup,
  createAnimatedValue,
  effect,
  type JSX,
  reduceMotion,
  untracked,
} from "nsh";
import { M3ETabActive } from "../navigation/tabs";
import { m3eColors, withAlpha } from "../theme/theme";
import { loadingRadii } from "./shapes.g";

/** How long each shape is shown, and one turn: Compose's `LoadingIndicator`. */
const MORPH = 650;
const TURN = 4666;
const SPRING = { stiffness: 200, damping: 2 * 0.6 * Math.sqrt(200) } as const;
const COUNT = loadingRadii.length;
const DIRECTIONS = loadingRadii[0]!.length;
/** The phases a shape is at, from the last one before the first to the one after the last: a spring passes its end. */
const PHASES = Array.from({ length: COUNT + 2 }, (_, index) => index - 1);

/** Material 3 Expressive's loading indicator: a shape that turns and changes into the next, for a wait of a few seconds. */
export function M3ELoadingIndicator(props: {
  /** 48 by default. */
  size?: number;
  /** On a round container of its own. */
  contained?: boolean;
  /** What is loading, for screen readers. */
  accessibilityLabel?: string;
}): JSX.Element {
  const size = () => props.size ?? 48;
  const active = M3ETabActive();
  const phase = createAnimatedValue(0);
  const quarter = createAnimatedValue(0);
  const turn = createAnimatedValue(0);
  effect(() => {
    if (reduceMotion() || !active()) return;
    let at = 0;
    let turns = 0;
    phase.set(0);
    quarter.set(0);
    turn.keyframes([0, 360], { duration: TURN, easing: "linear", iterations: "infinite" });
    const id = setInterval(() => {
      if (at === COUNT) {
        at = 0;
        phase.set(0);
      }
      at += 1;
      turns += 1;
      phase.spring(at, SPRING);
      quarter.spring(turns * 90, SPRING);
    }, MORPH);
    cleanup(() => {
      clearInterval(id);
      turn.stop();
    });
  });
  const radii: AnimatedNode[] = untracked(() =>
    Array.from({ length: DIRECTIONS }, (_, direction) =>
      phase.interpolate({
        inputRange: PHASES,
        outputRange: PHASES.map((at) => loadingRadii[(at + COUNT) % COUNT]![direction]!),
      }),
    ),
  );
  return (
    <Canvas
      role="progressbar"
      accessibilityLabel={props.accessibilityLabel}
      style={{
        width: size(),
        height: size(),
        borderRadius: size() / 2,
        backgroundColor: props.contained ? m3eColors().primaryContainer : withAlpha(m3eColors().primaryContainer, 0),
      }}
      draw={(cx, { width, height }) => {
        // 38 of 48.
        const radius = (Math.min(width, height) * 38) / 48 / 2;
        cx.translate(width / 2, height / 2);
        cx.rotate(turn.add(quarter).mul(Math.PI / 180));
        cx.beginPath();
        radii.forEach((r, direction) => {
          const angle = (direction * 2 * Math.PI) / DIRECTIONS;
          const x = r.mul(radius * Math.cos(angle));
          const y = r.mul(radius * Math.sin(angle));
          if (direction === 0) cx.moveTo(x, y);
          else cx.lineTo(x, y);
        });
        cx.closePath();
        cx.fillStyle = props.contained ? m3eColors().onPrimaryContainer : m3eColors().primary;
        cx.fill();
      }}
    />
  );
}
