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
  type AnimatedValue,
  Canvas,
  cleanup,
  createAnimatedValue,
  effect,
  type JSX,
  reduceMotion,
  signal,
  View,
} from "nsh";
import { M3ETabActive } from "../navigation/tabs";
import { m3eColors } from "../theme/theme";

/** Compose's `ProgressIndicatorDefaults.ProgressAnimationSpec`: a spring that does not overshoot. */
const PROGRESS = { stiffness: 50, damping: 2 * Math.sqrt(50) } as const;
const GAP = 4;
const clamped = (value: number) => (Number.isFinite(value) ? Math.min(1, Math.max(0, value)) : 0);

/** `progress`, springing to each new value. */
function animated(progress: () => number): AnimatedValue {
  const value = createAnimatedValue(clamped(progress()));
  effect(() => {
    const next = clamped(progress());
    if (reduceMotion()) value.set(next);
    else value.spring(next, PROGRESS);
  });
  return value;
}

/** A value that runs from 0 to 1 again and again, each time in `duration`; still under reduced motion and on a hidden tab. */
function loop(duration: number, running: () => boolean = () => true): AnimatedValue {
  const active = M3ETabActive();
  const value = createAnimatedValue(0);
  effect(() => {
    if (reduceMotion() || !active() || !running()) return;
    value.keyframes([0, 1], { duration, easing: "linear", iterations: "infinite" });
    cleanup(() => value.stop());
  });
  return value;
}

/** `node` from `from` to `to` as it goes from 0 to 1. */
const between = (node: AnimatedNode, from: number, to: number) =>
  node.interpolate({ inputRange: [0, 1], outputRange: [from, to] });

interface ProgressProps {
  /** From 0 to 1. */
  progress: number;
  /** What is in progress, for screen readers. */
  accessibilityLabel?: string;
}

const said = (progress: number | undefined) =>
  progress === undefined ? { min: 0, max: 100 } : { min: 0, max: 100, now: Math.round(clamped(progress) * 100) };

/** Material's linear progress indicator: a gap before the track, and a dot at its end. */
export function M3ELinearProgress(
  props: ProgressProps & { height?: number; color?: string; trackColor?: string },
): JSX.Element {
  const value = animated(() => props.progress);
  const height = () => props.height ?? 8;
  return (
    <Canvas
      role="progressbar"
      accessibilityLabel={props.accessibilityLabel}
      accessibilityValue={said(props.progress)}
      class="rtl:-scale-x-100"
      style={{ height: height(), alignSelf: "stretch" }}
      draw={(cx, { width, height }) => {
        const r = height / 2;
        if (width <= height) return;
        const color = props.color ?? m3eColors().primary;
        cx.lineCap = "round";
        cx.lineWidth = height;
        // The round ends reach past the line's: the track starts a gap and two of them on.
        const start = value.interpolate({
          inputRange: [0, Math.max(0.0001, (width - GAP - height) / width)],
          outputRange: [r + GAP, width - r],
        });
        cx.strokeStyle = props.trackColor ?? m3eColors().secondaryContainer;
        cx.beginPath();
        cx.moveTo(start, r);
        cx.lineTo(width - r, r);
        cx.stroke();
        cx.fillStyle = color;
        cx.beginPath();
        cx.arc(width - r, r, Math.min(2, r), 0, Math.PI * 2);
        cx.fill();
        cx.save();
        // Nothing at 0.
        cx.beginPath();
        cx.rect(0, 0, value.mul(width), height);
        cx.clip();
        cx.strokeStyle = color;
        cx.beginPath();
        cx.moveTo(r, r);
        cx.lineTo(value.interpolate({ inputRange: [0, height / width, 1], outputRange: [r, r, width - r] }), r);
        cx.stroke();
        cx.restore();
      }}
    />
  );
}

/** A thick ring that fills, with whatever is in its middle. */
export function M3ERingProgress(
  props: ProgressProps & {
    /** 158 by default. */
    size?: number;
    /** 26 by default. */
    strokeWidth?: number;
    color?: string;
    trackColor?: string;
    children?: JSX.Element;
  },
): JSX.Element {
  const value = animated(() => props.progress);
  const size = () => props.size ?? 158;
  return (
    <View
      role="progressbar"
      accessibilityLabel={props.accessibilityLabel}
      accessibilityValue={said(props.progress)}
      style={{ width: size(), height: size(), alignItems: "center", justifyContent: "center" }}
    >
      <Canvas
        accessible={false}
        style={{ position: "absolute", left: 0, right: 0, top: 0, bottom: 0 }}
        draw={(cx, { width }) => {
          const stroke = props.strokeWidth ?? 26;
          const radius = (width - stroke) / 2;
          const middle = width / 2;
          const top = -Math.PI / 2;
          const full = Math.PI * 2;
          // The gap, and the two round ends in it.
          const gap = (GAP + stroke) / radius;
          cx.lineWidth = stroke;
          cx.lineCap = "round";
          const edge = Math.max(0.0001, Math.min(1, 1 - (gap * 2) / full));
          cx.strokeStyle = props.trackColor ?? m3eColors().secondaryContainer;
          cx.globalAlpha = value.interpolate({ inputRange: [edge - 0.0001, edge], outputRange: [1, 0] });
          cx.beginPath();
          cx.arc(
            middle,
            middle,
            radius,
            value.interpolate({
              inputRange: [0, 0.02, 1],
              outputRange: [top, top + gap + 0.02 * full, top + gap + full],
            }),
            value.interpolate({
              inputRange: [0, 0.02, 1],
              outputRange: [top + full, top + full - gap, top + full - gap],
            }),
          );
          cx.stroke();
          cx.globalAlpha = value.interpolate({ inputRange: [0, 0.0001], outputRange: [0, 1] });
          cx.strokeStyle = props.color ?? m3eColors().primary;
          cx.beginPath();
          cx.arc(middle, middle, radius, top, between(value, top, top + full));
          cx.stroke();
        }}
      />
      {props.children}
    </View>
  );
}

/** A sine wave's samples over one wavelength: what a node of its phase is interpolated through. */
const SAMPLES = 24;
const PHASE = Array.from({ length: SAMPLES + 1 }, (_, index) => index / SAMPLES);
const sine = (phase: AnimatedNode, base: number, amplitude: number) =>
  phase.interpolate({
    inputRange: PHASE,
    outputRange: PHASE.map((at) => base + amplitude * Math.sin(at * Math.PI * 2)),
  });

/** The wave is flat at both ends of the way: Compose's `WavyProgressIndicatorDefaults.indicatorAmplitude`. */
const waving = (progress: number | undefined) => progress === undefined || (progress > 0.1 && progress < 0.95);

/** Where an indeterminate linear indicator's two bars are over its 1750 milliseconds: Compose's. */
const BARS = {
  duration: 1750,
  heads: [
    [0, 1000],
    [650, 850],
  ],
  tails: [
    [250, 1000],
    [900, 850],
  ],
} as const;

/**
 * Material 3 Expressive's wavy linear progress indicator. Without
 * `progress` it shows that something is going on, and not how far.
 */
export function M3ELinearWavyProgress(props: {
  /** From 0 to 1. */
  progress?: number;
  accessibilityLabel?: string;
  color?: string;
  trackColor?: string;
}): JSX.Element {
  const value = animated(() => props.progress ?? 0);
  const amplitude = signal(waving(props.progress) ? 3 : 0);
  effect(() => amplitude.set(waving(props.progress) ? 3 : 0));
  const travel = loop(1000);
  const cycle = loop(BARS.duration, () => props.progress === undefined);
  const wavelength = () => (props.progress === undefined ? 20 : 40);
  const bar = ([delay, duration]: readonly [number, number]) =>
    cycle.interpolate({
      inputRange: [delay / BARS.duration, (delay + duration) / BARS.duration],
      outputRange: [0, 1],
      easing: "easeInOut",
    });
  return (
    <Canvas
      role="progressbar"
      accessibilityLabel={props.accessibilityLabel}
      accessibilityValue={said(props.progress)}
      class="rtl:-scale-x-100"
      style={{ height: 10, alignSelf: "stretch" }}
      draw={(cx, { width, height }) => {
        if (width <= 4) return;
        const middle = height / 2;
        const color = props.color ?? m3eColors().primary;
        const track = props.trackColor ?? m3eColors().secondaryContainer;
        const length = wavelength();
        const high = amplitude();
        const step = length / SAMPLES;
        cx.lineCap = "round";
        cx.lineJoin = "round";
        cx.lineWidth = 4;
        const line = (from: AnimatedNode | number, to: AnimatedNode | number) => {
          cx.strokeStyle = track;
          cx.beginPath();
          cx.moveTo(from, middle);
          cx.lineTo(to, middle);
          cx.stroke();
        };
        // The wave from `from` to `to`, with its ends round: heights repeat every wavelength.
        const heights = Array.from({ length: SAMPLES }, (_, index) =>
          sine(
            travel
              .mul(-1)
              .add(index / SAMPLES)
              .mod(1),
            middle,
            high,
          ),
        );
        const wave = (from: AnimatedNode, to: AnimatedNode) => {
          cx.save();
          cx.beginPath();
          cx.rect(from, 0, to.sub(from), height);
          cx.clip();
          cx.strokeStyle = color;
          cx.beginPath();
          for (let index = 0; index * step <= width; index++) {
            const y = heights[index % SAMPLES]!;
            if (index) cx.lineTo(index * step, y);
            else cx.moveTo(0, y);
          }
          cx.stroke();
          cx.restore();
          cx.fillStyle = color;
          for (const end of [from, to]) {
            cx.beginPath();
            cx.arc(end, sine(end.div(length).sub(travel).mod(1), middle, high), 2, 0, Math.PI * 2);
            cx.fill();
          }
        };
        const inner = width - 4;
        const at = (node: AnimatedNode) => node.mul(inner).add(2);
        if (props.progress === undefined) {
          line(2, width - 2);
          BARS.heads.forEach((head, index) => {
            const shown = bar(BARS.tails[index]!);
            cx.save();
            // Nothing before it starts and after it is through.
            cx.globalAlpha = bar(head)
              .sub(shown)
              .interpolate({ inputRange: [0, 0.01], outputRange: [0, 1] });
            // The track stays a gap away from the bar.
            cx.lineWidth = 4;
            wave(at(shown), at(bar(head)));
            cx.restore();
          });
          return;
        }
        line(
          value.interpolate({ inputRange: [0, (inner - GAP - 4) / inner], outputRange: [2 + GAP, width - 2] }),
          width - 2,
        );
        cx.fillStyle = color;
        cx.beginPath();
        cx.arc(width - 2, middle, 2, 0, Math.PI * 2);
        cx.fill();
        cx.save();
        cx.globalAlpha = value.interpolate({ inputRange: [0, 0.001], outputRange: [0, 1] });
        wave(value.mul(0).add(2), at(value));
        cx.restore();
      }}
    />
  );
}

/**
 * Material 3 Expressive's wavy circular progress indicator, 48 points.
 * Without `progress` it shows that something is going on, and not how far.
 */
export function M3ECircularWavyProgress(props: {
  /** From 0 to 1. */
  progress?: number;
  accessibilityLabel?: string;
  /** 48 by default. */
  size?: number;
  color?: string;
  trackColor?: string;
}): JSX.Element {
  const size = () => props.size ?? 48;
  const determinate = animated(() => props.progress ?? 0);
  const travel = loop(1000);
  const breath = loop(6000, () => props.progress === undefined);
  return (
    <Canvas
      role="progressbar"
      accessibilityLabel={props.accessibilityLabel}
      accessibilityValue={said(props.progress)}
      style={{ width: size(), height: size() }}
      draw={(cx, { width, height }) => {
        const scale = Math.min(width, height) / 48;
        const high = waving(props.progress) ? 1.6 : 0;
        const radius = 24 - 2 - 1.6;
        const waves = Math.max(5, Math.floor((2 * Math.PI * radius) / 15));
        const value: AnimatedNode =
          props.progress === undefined
            ? breath.interpolate({ inputRange: [0, 0.5, 1], outputRange: [0.1, 0.87, 0.1], easing: "easeInOut" })
            : determinate;
        const full = Math.PI * 2;
        // The gap, and the two round ends in it.
        const gap = (GAP + 4) / radius;
        cx.translate(width / 2, height / 2);
        cx.scale(scale, scale);
        cx.rotate(-Math.PI / 2);
        // Three turns in the time it grows and shrinks once.
        if (props.progress === undefined) cx.rotate(breath.mul(full * 3));
        cx.lineWidth = 4;
        cx.lineCap = "round";
        cx.lineJoin = "round";
        const edge = Math.max(0.0001, 1 - (gap * 2) / full);
        cx.save();
        cx.strokeStyle = props.trackColor ?? m3eColors().secondaryContainer;
        cx.globalAlpha = value.interpolate({ inputRange: [edge - 0.0001, edge], outputRange: [1, 0] });
        cx.beginPath();
        cx.arc(
          0,
          0,
          radius,
          value.interpolate({ inputRange: [0, 0.02, 1], outputRange: [0, gap + 0.02 * full, gap + full] }),
          value.interpolate({ inputRange: [0, 0.02, 1], outputRange: [full, full - gap, full - gap] }),
        );
        cx.stroke();
        cx.restore();
        const color = props.color ?? m3eColors().primary;
        const around = (at: AnimatedNode) => sine(at.mul(waves).sub(travel).mod(1), radius, high);
        cx.save();
        cx.globalAlpha = value.interpolate({ inputRange: [0, 0.001], outputRange: [0, 1] });
        // The whole wavy circle, as much of it as is done.
        cx.save();
        cx.beginPath();
        cx.moveTo(0, 0);
        cx.arc(0, 0, 40, 0, value.mul(full));
        cx.closePath();
        cx.clip();
        const radii = Array.from({ length: SAMPLES }, (_, index) =>
          sine(
            travel
              .mul(-1)
              .add(index / SAMPLES)
              .mod(1),
            radius,
            high,
          ),
        );
        cx.strokeStyle = color;
        cx.beginPath();
        for (let index = 0; index <= waves * SAMPLES; index++) {
          const angle = (index / (waves * SAMPLES)) * full;
          const r = radii[index % SAMPLES]!;
          const [x, y] = [r.mul(Math.cos(angle)), r.mul(Math.sin(angle))];
          if (index) cx.lineTo(x, y);
          else cx.moveTo(x, y);
        }
        cx.stroke();
        cx.restore();
        cx.fillStyle = color;
        for (const end of [value.mul(0), value]) {
          cx.save();
          cx.rotate(end.mul(full));
          cx.beginPath();
          cx.arc(around(end), 0, 2, 0, full);
          cx.fill();
          cx.restore();
        }
        cx.restore();
      }}
    />
  );
}
