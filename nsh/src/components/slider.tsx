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

import { Canvas, type CanvasRenderingContext2D, type JSX, PanResponder, signal, View } from "nsh";
import { direction } from "../primitives/direction";
import { Slider } from "nsh/base";
import { M3EHaptics } from "../primitives/haptics";
import { isolatedFigure } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { m3eString } from "../theme/strings";
import { blend, m3eColors, M3ERadius, withAlpha } from "../theme/theme";

const THUMB = 4;
const GAP = 6;
const INSIDE = 2;
const DOT = 2;

interface TrackLook {
  /** Where the value is, from 0 to 1. */
  fraction: number;
  divisions: number;
  centered: boolean;
  /** The track's height, for a horizontal slider. */
  size: number;
  /** The slider's length and depth. */
  length: number;
  across: number;
  handle: number;
  narrow: boolean;
  active: string;
  inactive: string;
  thumb: string;
}

/** Compose's `SliderDefaults.Track`, `CenteredTrack` and `Thumb`, from the value's low end. */
function drawTrack(cx: CanvasRenderingContext2D, look: TrackLook): void {
  const track = look.length - THUMB;
  if (track <= 0) return;
  const corner = look.size / 2;
  const middle = look.across / 2;
  const ticks = look.divisions > 1;
  const value =
    ticks && look.fraction > 0 && look.fraction < 1
      ? (track - corner * 2) * look.fraction + corner
      : track * look.fraction;
  const half = track / 2;
  const x0 = THUMB / 2;
  const bar = (from: number, to: number, first: number, last: number, color: string) => {
    if (to - from < 1) return;
    // A part shorter than its corners has as much of them as fits.
    const fit = Math.min(1, (to - from) / (first + last));
    cx.beginPath();
    cx.roundRect(x0 + from, middle - look.size / 2, to - from, look.size, [
      first * fit,
      last * fit,
      last * fit,
      first * fit,
    ]);
    cx.fillStyle = color;
    cx.fill();
  };
  const dot = (at: number, color: string) => {
    cx.beginPath();
    cx.arc(x0 + at, middle, DOT, 0, Math.PI * 2);
    cx.fillStyle = color;
    cx.fill();
  };
  const startGap = look.centered ? (look.fraction <= 0.5 ? THUMB / 2 : 0) + GAP : 0;
  const endGap = (!look.centered || look.fraction >= 0.5 ? THUMB / 2 : 0) + GAP;
  const low = look.centered ? Math.min(value, half) : 0;
  const high = look.centered ? Math.max(value, half) : value;
  if (look.centered && low > startGap + corner) {
    bar(0, low - startGap, corner, INSIDE, look.inactive);
    dot(corner, look.active);
  }
  if (high < track - endGap - corner) {
    bar(high + endGap, track, INSIDE, corner, look.inactive);
    dot(track - corner, look.active);
  }
  const from = look.centered && low < half ? low + startGap : low;
  const to = !look.centered || high > half ? high - endGap : high;
  bar(from, to, look.centered ? INSIDE : corner, INSIDE, look.active);
  if (ticks) {
    for (let i = look.centered ? 1 : 0; i < look.divisions; i++) {
      const at = corner + ((track - corner * 2) * i) / look.divisions;
      if (Math.abs(at - value) <= THUMB / 2 + GAP || (look.centered && Math.abs(at - half) <= GAP)) continue;
      dot(at, at >= from && at <= to ? look.inactive : look.active);
    }
  }
  const width = look.narrow ? THUMB / 2 : THUMB;
  cx.beginPath();
  cx.roundRect(x0 + value - width / 2, middle - look.handle / 2, width, look.handle, width / 2);
  cx.fillStyle = look.thumb;
  cx.fill();
}

/**
 * What takes the fingers on a slider, as Compose's: a drag along it, from
 * where the finger went down, and a tap. A drag across it is the page's, to
 * scroll, where `nsh/base`'s slider would take it and change its value.
 */
function Touches(props: {
  length: number;
  vertical?: boolean;
  disabled?: boolean;
  onHold: (held: boolean) => void;
  /** Where the finger is, from 0 to 1; `first` as a drag or a tap starts. */
  onMove: (fraction: number, first: boolean) => void;
  onEnd: () => void;
}): JSX.Element {
  const { rtl, probe } = direction();
  const along = (at: number) => {
    const fraction = Math.min(1, Math.max(0, (at - THUMB / 2) / Math.max(1, props.length - THUMB)));
    return props.vertical || rtl() ? 1 - fraction : fraction;
  };
  let start = 0;
  const end = () => {
    props.onHold(false);
    props.onEnd();
  };
  const pan = PanResponder.create({
    onPanResponderGrant: (e, gesture) => {
      start = props.vertical ? e.locationY - gesture.dy : e.locationX - gesture.dx;
      props.onHold(true);
      props.onMove(along(start), true);
    },
    onPanResponderMove: (_, gesture) => props.onMove(along(start + (props.vertical ? gesture.dy : gesture.dx)), false),
    onPanResponderRelease: end,
    onPanResponderTerminate: end,
  });
  return (
    <If when={!props.disabled}>
      <View
        testID="m3e-slider"
        {...pan.panHandlers}
        panActivation={props.vertical ? { activeOffsetY: 8, failOffsetX: 16 } : { activeOffsetX: 8, failOffsetY: 16 }}
        onPressDown={() => props.onHold(true)}
        onPressUp={() => props.onHold(false)}
        onPress={(e) => {
          props.onMove(along(props.vertical ? e.position.y : e.position.x), true);
          end();
        }}
        focusable={false}
        accessible={false}
        importantForAccessibility="no"
        style={{ position: "absolute", left: 0, right: 0, top: 0, bottom: 0 }}
      >
        {probe}
      </View>
    </If>
  );
}

/** The value at a part of the way from `min` to `max`, on a step if there are any. */
function valueAt(fraction: number, min: number, span: number, divisions: number | undefined): number {
  const at = divisions ? Math.round(fraction * divisions) / divisions : fraction;
  // Without the last digits' noise: 0.1 and 0.2 are 0.3.
  return Number((min + span * at).toPrecision(12));
}

export interface M3ESliderProps {
  value: number;
  onChange: (value: number) => void;
  /** Called once a drag, a press or a key is done, with the value then. */
  onChangeEnd?: (value: number) => void;
  /** 0 by default. */
  min?: number;
  /** 1 by default. */
  max?: number;
  /** How many steps the range is in, each with a dot; none by default. */
  divisions?: number;
  /** The bar grows from the middle: for a value that goes both ways from a neutral one. */
  centered?: boolean;
  /** Up and down, with `min` at the bottom. It takes its parent's height. */
  vertical?: boolean;
  /** The track's thickness, one of Material's 16, 24, 40, 56 and 96: 16 by default. */
  trackSize?: number;
  disabled?: boolean;
  /** What it sets, for screen readers. */
  accessibilityLabel: string;
}

/** Material 3 Expressive's slider: a thick track that parts around a thin handle. */
export function M3ESlider(props: M3ESliderProps): JSX.Element {
  const box = signal({ width: 0, height: 0 });
  const held = signal(false);
  const min = () => props.min ?? 0;
  const max = () => props.max ?? 1;
  const span = () => Math.max(max() - min(), Number.MIN_VALUE);
  const fraction = () => Math.min(1, Math.max(0, (props.value - min()) / span()));
  const size = () => props.trackSize ?? 16;
  const handle = () => Math.max(44, size() + 12);
  const across = () => Math.max(48, handle());
  let last: number | null = null;
  const change = (value: number | [number, number]) => {
    const next = Array.isArray(value) ? value[1] : value;
    if (next === (last ?? props.value)) return;
    last = next;
    props.onChange(next);
  };
  const end = () => {
    props.onChangeEnd?.(last ?? props.value);
    last = null;
  };
  return (
    <View
      onLayout={({ bounds }) => box.set({ width: bounds.size.width, height: bounds.size.height })}
      style={
        props.vertical
          ? { width: across(), alignSelf: "flex-start", flexGrow: 1 }
          : { height: across(), alignSelf: "stretch" }
      }
    >
      <Canvas
        class={props.vertical ? "" : "rtl:-scale-x-100"}
        accessible={false}
        style={{ position: "absolute", left: 0, top: 0, width: box().width, height: box().height }}
        draw={(cx) => {
          const c = m3eColors();
          const { width, height } = box();
          if (!width || !height) return;
          cx.save();
          if (props.vertical) {
            // Along the canvas's x is up the slider.
            cx.translate(0, height);
            cx.rotate(-Math.PI / 2);
          }
          drawTrack(cx, {
            fraction: fraction(),
            divisions: props.divisions ?? 0,
            centered: props.centered ?? false,
            size: size(),
            length: props.vertical ? height : width,
            across: props.vertical ? width : height,
            handle: handle(),
            narrow: held(),
            active: props.disabled ? withAlpha(c.onSurface, 0.38) : c.primary,
            inactive: props.disabled ? withAlpha(c.onSurface, 0.12) : c.secondaryContainer,
            thumb: props.disabled ? blend(c.surface, c.onSurface, 0.38) : c.primary,
          });
          cx.restore();
        }}
      />
      {/* What takes the keys and the screen reader: it draws only its focus. */}
      <Slider
        value={props.value}
        min={min()}
        max={max()}
        step={props.divisions ? span() / props.divisions : 0}
        axis={props.vertical ? "vertical" : "horizontal"}
        disabled={props.disabled}
        accessibilityLabel={props.accessibilityLabel}
        onChange={({ value }) => change(value)}
        onChangeEnd={end}
        style={{ position: "absolute", left: 0, right: 0, top: 0, bottom: 0, pointerEvents: "none" }}
        trackStyle={
          props.vertical
            ? { flex: 1, alignItems: "center", paddingVertical: THUMB / 2 }
            : { height: "100%", justifyContent: "center", paddingHorizontal: THUMB / 2 }
        }
        indicatorStyle={props.vertical ? { width: size(), height: "100%" } : { height: size(), width: "100%" }}
        thumbStyle={
          props.vertical
            ? { width: handle(), height: 12, borderRadius: 6 }
            : { width: 12, height: handle(), borderRadius: 6 }
        }
        thumbClass="focus-visible:bg-ring/30"
      />
      <Touches
        length={props.vertical ? box().height : box().width}
        vertical={props.vertical}
        disabled={props.disabled}
        onHold={held.set}
        onMove={(fraction) => change(valueAt(fraction, min(), span(), props.divisions))}
        onEnd={end}
      />
    </View>
  );
}

/** The track and the two handles of a range: Compose's `RangeSlider`. */
function drawRange(
  cx: CanvasRenderingContext2D,
  look: Pick<TrackLook, "divisions" | "length" | "across" | "active" | "inactive" | "thumb"> & {
    from: number;
    to: number;
    held: readonly [boolean, boolean];
  },
): void {
  const track = look.length - THUMB;
  if (track <= 0) return;
  const [size, corner, middle, x0] = [16, 8, look.across / 2, THUMB / 2];
  const ticks = look.divisions > 1;
  const at = (fraction: number) =>
    ticks && fraction > 0 && fraction < 1 ? (track - corner * 2) * fraction + corner : track * fraction;
  const [low, high] = [at(look.from), at(look.to)];
  const space = THUMB / 2 + GAP;
  const bar = (from: number, to: number, first: number, last: number, color: string) => {
    if (to <= from) return;
    cx.beginPath();
    cx.roundRect(x0 + from, middle - size / 2, to - from, size, [first, last, last, first]);
    cx.fillStyle = color;
    cx.fill();
  };
  const dot = (x: number, color: string) => {
    cx.beginPath();
    cx.arc(x0 + x, middle, DOT, 0, Math.PI * 2);
    cx.fillStyle = color;
    cx.fill();
  };
  if (low > space + corner) {
    bar(0, low - space, corner, INSIDE, look.inactive);
    dot(corner, look.active);
  }
  if (high < track - space - corner) {
    bar(high + space, track, INSIDE, corner, look.inactive);
    dot(track - corner, look.active);
  }
  bar(low + space, high - space, INSIDE, INSIDE, look.active);
  if (ticks) {
    for (let i = 0; i <= look.divisions; i++) {
      const x = corner + ((track - corner * 2) * i) / look.divisions;
      if (Math.abs(x - low) <= space || Math.abs(x - high) <= space) continue;
      dot(x, x > low && x < high ? look.inactive : look.active);
    }
  }
  [low, high].forEach((x, index) => {
    const width = look.held[index] ? THUMB / 2 : THUMB;
    cx.beginPath();
    cx.roundRect(x0 + x - width / 2, middle - 22, width, 44, width / 2);
    cx.fillStyle = look.thumb;
    cx.fill();
  });
}

/** Material 3 Expressive's slider with two handles, for a range: from the lower value to the higher one. */
export function M3ERangeSlider(props: {
  value: readonly [number, number];
  onChange: (value: [number, number]) => void;
  /** Called once a drag, a press or a key is done, with the range then. */
  onChangeEnd?: (value: [number, number]) => void;
  /** 0 by default. */
  min?: number;
  /** 1 by default. */
  max?: number;
  /** How many steps the range is in, each with a dot; none by default. */
  divisions?: number;
  disabled?: boolean;
  /** What it sets, for screen readers, which add which end each handle is. */
  accessibilityLabel: string;
}): JSX.Element {
  const box = signal({ width: 0, height: 0 });
  const held = signal<readonly [boolean, boolean]>([false, false]);
  const min = () => props.min ?? 0;
  const max = () => props.max ?? 1;
  const span = () => Math.max(max() - min(), Number.MIN_VALUE);
  const fraction = (value: number) => Math.min(1, Math.max(0, (value - min()) / span()));
  let last: [number, number] | null = null;
  let lower = false;
  const end = () => {
    props.onChangeEnd?.(last ?? [props.value[0], props.value[1]]);
    last = null;
  };
  const change = (next: [number, number]) => {
    const before = last ?? props.value;
    if (next[0] === before[0] && next[1] === before[1]) return;
    last = next;
    props.onChange(next);
  };
  return (
    <View
      onLayout={({ bounds }) => box.set({ width: bounds.size.width, height: bounds.size.height })}
      style={{ height: 48, alignSelf: "stretch" }}
    >
      <Canvas
        class="rtl:-scale-x-100"
        accessible={false}
        style={{ position: "absolute", left: 0, top: 0, width: box().width, height: box().height }}
        draw={(cx) => {
          const c = m3eColors();
          if (!box().width) return;
          drawRange(cx, {
            from: fraction(props.value[0]),
            to: fraction(props.value[1]),
            held: held(),
            divisions: props.divisions ?? 0,
            length: box().width,
            across: box().height,
            active: props.disabled ? withAlpha(c.onSurface, 0.38) : c.primary,
            inactive: props.disabled ? withAlpha(c.onSurface, 0.12) : c.secondaryContainer,
            thumb: props.disabled ? blend(c.surface, c.onSurface, 0.38) : c.primary,
          });
        }}
      />
      <Slider
        value={[props.value[0], props.value[1]]}
        min={min()}
        max={max()}
        step={props.divisions ? span() / props.divisions : 0}
        disabled={props.disabled}
        startAccessibilityLabel={`${props.accessibilityLabel}, ${m3eString("rangeStart")}`}
        accessibilityLabel={`${props.accessibilityLabel}, ${m3eString("rangeEnd")}`}
        onChange={({ value }) => {
          if (Array.isArray(value)) change([value[0], value[1]]);
        }}
        onChangeEnd={end}
        style={{ position: "absolute", left: 0, right: 0, top: 0, bottom: 0, pointerEvents: "none" }}
        trackStyle={{ height: "100%", justifyContent: "center", paddingHorizontal: THUMB / 2 }}
        indicatorStyle={{ height: 16, width: "100%" }}
        thumbStyle={{ width: 12, height: 44, borderRadius: 6 }}
        thumbClass="focus-visible:bg-ring/30"
      />
      <Touches
        length={box().width}
        disabled={props.disabled}
        onHold={(on) => held.set(on ? held() : [false, false])}
        onMove={(at, first) => {
          const now = last ?? props.value;
          if (first) {
            const [low, high] = [fraction(now[0]), fraction(now[1])];
            // The nearer handle; of two in one place, the one that can go that way.
            const [toLow, toHigh] = [Math.abs(at - low), Math.abs(at - high)];
            lower = toLow === toHigh ? at < low : toLow < toHigh;
            held.set([lower, !lower]);
          }
          const value = valueAt(at, min(), span(), props.divisions);
          change(lower ? [Math.min(value, now[1]), now[1]] : [now[0], Math.max(value, now[0])]);
        }}
        onEnd={end}
      />
    </View>
  );
}

/** A card with a title, the value as text and a slider in steps, with a haptic at each. */
export function M3EStepSliderCard(props: {
  title: string;
  subtitle?: string;
  value: number;
  onChange: (value: number) => void;
  min: number;
  max: number;
  divisions: number;
  /** The value as text: `(value) => `$${value}``. */
  format: (value: number) => string;
  disabled?: boolean;
}): JSX.Element {
  return (
    <View
      style={{
        borderRadius: M3ERadius.card,
        paddingHorizontal: 18,
        paddingVertical: 16,
        gap: 8,
        backgroundColor: m3eColors().surfaceContainer,
      }}
    >
      <View style={{ flexDirection: "row", alignItems: "center" }}>
        <View style={{ flex: 1 }}>
          {/* The slider says it, as its name. */}
          <View accessible={false} importantForAccessibility="no-hide-descendants">
            <M3EText role="cardTitle">{props.title}</M3EText>
          </View>
          <If when={props.subtitle}>
            <M3EText role="supporting" color={m3eColors().onSurfaceVariant}>
              {props.subtitle}
            </M3EText>
          </If>
        </View>
        <M3EText role="compactMetric" color={m3eColors().primary}>
          {isolatedFigure(props.format(props.value))}
        </M3EText>
      </View>
      <M3ESlider
        value={props.value}
        onChange={(value) => {
          M3EHaptics.selection();
          props.onChange(value);
        }}
        min={props.min}
        max={props.max}
        divisions={props.divisions}
        disabled={props.disabled}
        accessibilityLabel={props.title}
      />
    </View>
  );
}
