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
  createAnimatedValue,
  effect,
  type JSX,
  localeSettings,
  PanResponder,
  reduceMotion,
  signal,
  untracked,
  View,
} from "nsh";
import { Button, Input } from "nsh/base";
import { M3EHaptics } from "../primitives/haptics";
import { M3EIcon } from "../primitives/icons";
import { stateStyles } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { m3eString } from "../theme/strings";
import { m3eColors, M3EMotion } from "../theme/theme";
import { digitsIn } from "./dates";
import { M3EIconButton } from "./icon-button";
import { PickerDialog } from "./picker-dialog";

const DIAL = 256;
/** From the middle to the numbers, and to the inner ones of 24 hours. */
const OUTER = 101;
const INNER = 69;
/** Nearer to the middle than this is the inner ring. */
const BETWEEN = 74;
const HANDLE = 24;

const twoDigits = (value: number) => String(value).padStart(2, "0");
/** An hour of 24 as a clock of 12 says it. */
const onTwelve = (hour: number) => hour % 12 || 12;

const parse = (time: string | null): [number, number] => {
  const [hour, minute] = (time ?? "").split(":").map(Number);
  return [
    Number.isInteger(hour) && hour! >= 0 && hour! < 24 ? hour! : 0,
    Number.isInteger(minute) && minute! >= 0 && minute! < 60 ? minute! : 0,
  ];
};

type Part = "hour" | "minute";

/** The sine or cosine of a node in degrees. */
const TURNS = Array.from({ length: 73 }, (_, index) => index * 5);
const wave = (degrees: AnimatedNode, of: (angle: number) => number): AnimatedNode =>
  degrees.mod(360).interpolate({ inputRange: TURNS, outputRange: TURNS.map((turn) => of((turn * Math.PI) / 180)) });

/** Compose's `ClockFace`: a dial with a hand that follows the finger. */
function Dial(props: {
  hour: number;
  minute: number;
  part: Part;
  whole: boolean;
  onChange: (part: Part, value: number) => void;
  /** The finger has let go. */
  onEnd: () => void;
}): JSX.Element {
  const inner = () => props.whole && props.part === "hour" && (props.hour === 0 || props.hour > 12);
  /** Clockwise from the top. */
  const angle = () => (props.part === "hour" ? (props.hour % 12) * 30 : props.minute * 6);
  const turn = createAnimatedValue(untracked(angle));
  const reach = createAnimatedValue(untracked(() => (inner() ? INNER : OUTER)));
  let at = untracked(angle);
  let touching = false;
  effect(() => {
    const [next, ring] = [angle(), inner() ? INNER : OUTER];
    // The short way round.
    at += ((((next - at) % 360) + 540) % 360) - 180;
    if (reduceMotion() || touching) {
      turn.set(at);
      reach.set(ring);
    } else {
      turn.spring(at, M3EMotion.defaultSpatial);
      reach.spring(ring, M3EMotion.defaultSpatial);
    }
  });
  const pick = (x: number, y: number, exact: boolean) => {
    const [dx, dy] = [x - DIAL / 2, y - DIAL / 2];
    const degrees = ((Math.atan2(dx, -dy) * 180) / Math.PI + 360) % 360;
    const part = props.part;
    let value: number;
    if (part === "minute") {
      // A tap goes to one of the numbers, a drag to any minute.
      value = exact ? Math.round(degrees / 6) % 60 : (Math.round(degrees / 30) % 12) * 5;
    } else {
      value = Math.round(degrees / 30) % 12;
      if (props.whole) {
        // 1 to 12 outside, 13 to 23 and 0 within.
        const within = Math.hypot(dx, dy) < BETWEEN;
        value = within ? (value === 0 ? 0 : value + 12) : value === 0 ? 12 : value;
      } else if (props.hour >= 12) value += 12;
    }
    if (value === (part === "hour" ? props.hour : props.minute)) return;
    M3EHaptics.selection();
    props.onChange(part, value);
  };
  let start = { x: 0, y: 0 };
  const pan = PanResponder.create({
    onStartShouldSetPanResponder: () => true,
    onPanResponderGrant: (e) => {
      start = { x: e.locationX, y: e.locationY };
      pick(start.x, start.y, false);
    },
    onPanResponderMove: (_, gesture) => {
      if (!touching && Math.hypot(gesture.dx, gesture.dy) < 4) return;
      touching = true;
      pick(start.x + gesture.dx, start.y + gesture.dy, true);
    },
    onPanResponderRelease: () => {
      touching = false;
      props.onEnd();
    },
    onPanResponderTerminate: () => {
      touching = false;
    },
  });
  const spoken = () =>
    props.part === "minute" ? String(props.minute) : String(props.whole ? props.hour : onTwelve(props.hour));
  const step = (by: number) => {
    if (props.part === "minute") props.onChange("minute", (props.minute + by + 60) % 60);
    else if (props.whole) props.onChange("hour", (props.hour + by + 24) % 24);
    else props.onChange("hour", ((props.hour + by + 12) % 12) + (props.hour >= 12 ? 12 : 0));
  };
  return (
    <View
      {...pan.panHandlers}
      accessible
      role="adjustable"
      accessibilityLabel={m3eString(props.part === "hour" ? "selectHour" : "selectMinutes")}
      accessibilityValue={{ text: spoken() }}
      accessibilityActions={[{ name: "increment" }, { name: "decrement" }]}
      onAccessibilityAction={({ actionName }) => step(actionName === "increment" ? 1 : -1)}
      style={{ width: DIAL, height: DIAL, alignSelf: "center" }}
    >
      <Canvas
        accessible={false}
        style={{ width: DIAL, height: DIAL, pointerEvents: "none" }}
        draw={(cx) => {
          const c = m3eColors();
          const middle = DIAL / 2;
          const minutes = props.part === "minute";
          const numbers = (color: string) => {
            cx.fillStyle = color;
            cx.textAlign = "center";
            cx.textBaseline = "middle";
            for (let index = 0; index < 12; index++) {
              const [sin, cos] = [Math.sin((index * Math.PI) / 6), Math.cos((index * Math.PI) / 6)];
              const put = (text: string, radius: number, size: number) => {
                cx.font = `400 ${size}px system-ui`;
                cx.fillText(text, middle + radius * sin, middle - radius * cos);
              };
              put(minutes ? twoDigits(index * 5) : String(index || 12), OUTER, 16);
              if (!minutes && props.whole) put(index ? String(index + 12) : "00", INNER, 14);
            }
          };
          const x = wave(turn, Math.sin).mul(reach).add(middle);
          const y = wave(turn, Math.cos).mul(reach).mul(-1).add(middle);
          cx.fillStyle = c.surfaceContainerHighest;
          cx.beginPath();
          cx.arc(middle, middle, middle, 0, Math.PI * 2);
          cx.fill();
          numbers(c.onSurface);
          cx.strokeStyle = c.primary;
          cx.lineWidth = 2;
          cx.beginPath();
          cx.moveTo(middle, middle);
          cx.lineTo(x, y);
          cx.stroke();
          cx.fillStyle = c.primary;
          cx.beginPath();
          cx.arc(middle, middle, 4, 0, Math.PI * 2);
          cx.fill();
          cx.beginPath();
          cx.arc(x, y, HANDLE, 0, Math.PI * 2);
          cx.fill();
          // What the handle covers, in the colour that shows on it.
          cx.save();
          cx.beginPath();
          cx.arc(x, y, HANDLE, 0, Math.PI * 2);
          cx.clip();
          numbers(c.onPrimary);
          cx.restore();
          // Between two numbers, a point in the handle.
          if (minutes && props.minute % 5) {
            cx.fillStyle = c.onPrimary;
            cx.beginPath();
            cx.arc(x, y, 2, 0, Math.PI * 2);
            cx.fill();
          }
        }}
      />
    </View>
  );
}

/** AM over PM, beside the time. */
function Period(props: { after: boolean; height: number; onChange: (after: boolean) => void }): JSX.Element {
  const half = (after: boolean) => {
    const picked = () => props.after === after;
    const color = () => (picked() ? m3eColors().onTertiaryContainer : m3eColors().onSurfaceVariant);
    return (
      <Button
        role="radio"
        accessibilityState={{ checked: picked() }}
        onPress={() => {
          if (picked()) return;
          M3EHaptics.selection();
          props.onChange(after);
        }}
        hitSlop={{ left: 4, right: 4 }}
        style={{
          flex: 1,
          alignItems: "center",
          justifyContent: "center",
          backgroundColor: picked() ? m3eColors().tertiaryContainer : "transparent",
        }}
        {...stateStyles(picked() ? m3eColors().tertiaryContainer : null, color())}
      >
        <M3EText role="cardTitle" color={color()}>
          {m3eString(after ? "pm" : "am")}
        </M3EText>
      </Button>
    );
  };
  return (
    <View
      role="radiogroup"
      accessibilityLabel={m3eString("amOrPm")}
      style={{
        width: 52,
        height: props.height,
        marginStart: 12,
        borderRadius: 8,
        borderWidth: 1,
        borderColor: m3eColors().outline,
        overflow: "hidden",
      }}
    >
      {half(false)}
      <View style={{ height: 1, backgroundColor: m3eColors().outline }} />
      {half(true)}
    </View>
  );
}

const DIGITS = { fontSize: 57, lineHeight: 64, fontWeight: 400 } as const;

const Colon = (): JSX.Element => (
  <View accessible={false} importantForAccessibility="no-hide-descendants" style={{ width: 24, alignItems: "center" }}>
    <M3EText style={DIGITS}>:</M3EText>
  </View>
);

/**
 * Material's time picker in a dialog: Compose's `TimePickerDialog` with its
 * dial, and with two fields for the keyboard. What is picked counts once OK
 * is pressed.
 */
export function M3ETimePickerDialog(props: {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  /** A time of 24 hours: `"18:30"`. */
  value: string | null;
  onChange: (value: string) => void;
  /** Whether it is picked of 24 hours: as the phone is set by default. */
  is24Hour?: boolean;
  /** "Select time" in the app's language by default. */
  title?: string;
}): JSX.Element {
  const hour = signal(0);
  const minute = signal(0);
  const part = signal<Part>("hour");
  const typing = signal(false);
  const typed = signal<{ hour: string; minute: string }>({ hour: "", minute: "" });
  const whole = () => props.is24Hour ?? !["h11", "h12"].includes(localeSettings().hourCycle);
  effect(() => {
    if (!props.open) return;
    untracked(() => {
      const now = new Date();
      const [h, m] = props.value ? parse(props.value) : [now.getHours(), now.getMinutes()];
      hour.set(h);
      minute.set(m);
      part.set("hour");
      typing.set(false);
    });
  });
  const change = (of: Part, value: number) => (of === "hour" ? hour : minute).set(value);
  const setPeriod = (after: boolean) => hour.set((hour() % 12) + (after ? 12 : 0));
  const title = () => props.title ?? m3eString(typing() ? "enterTime" : "selectTime");
  const face = (of: Part) => (of === "minute" ? minute() : whole() ? hour() : onTwelve(hour()));

  /** What has been typed, as a number, or `null` for what is no hour or minute. */
  const read = (of: Part): number | null => {
    const text = typed()[of];
    if (!/^\d{1,2}$/.test(text)) return null;
    const value = Number(text);
    if (of === "minute") return value < 60 ? value : null;
    return whole() ? (value < 24 ? value : null) : value >= 1 && value <= 12 ? value : null;
  };
  const type = (of: Part, text: string) => {
    typed.update((all) => ({ ...all, [of]: digitsIn(text).slice(0, 2) }));
    const value = read(of);
    if (value === null) return;
    if (of === "minute") minute.set(value);
    else hour.set(whole() ? value : (value % 12) + (hour() >= 12 ? 12 : 0));
  };
  const box = (of: Part) => {
    const picked = () => part() === of;
    const container = () => (picked() ? m3eColors().primaryContainer : m3eColors().surfaceContainerHighest);
    const color = () => (picked() ? m3eColors().onPrimaryContainer : m3eColors().onSurface);
    return (
      <Button
        role="radio"
        accessibilityState={{ checked: picked() }}
        accessibilityLabel={`${m3eString(of === "hour" ? "selectHour" : "selectMinutes")}, ${face(of)}`}
        onPress={() => {
          if (picked()) return;
          M3EHaptics.selection();
          part.set(of);
        }}
        style={{
          width: whole() ? 114 : 96,
          height: 80,
          flexShrink: 1,
          borderRadius: 8,
          alignItems: "center",
          justifyContent: "center",
          backgroundColor: container(),
        }}
        {...stateStyles(container(), color())}
      >
        <M3EText color={color()} lines={1} style={{ ...DIGITS, fontVariant: ["tabular-nums"] }}>
          {twoDigits(face(of))}
        </M3EText>
      </Button>
    );
  };
  const field = (of: Part) => {
    const wrong = () => read(of) === null;
    return (
      <View style={{ width: 96, flexShrink: 1 }}>
        <Input
          value={typed()[of]}
          onChange={({ value }) => type(of, value)}
          keyboardType="number-pad"
          accessibilityLabel={m3eString(of)}
          accessibilityState={{ invalid: wrong() }}
          style={{
            height: 72,
            borderRadius: 8,
            borderWidth: 2,
            borderColor: wrong() ? m3eColors().error : "transparent",
            fontSize: 45,
            fontWeight: 400,
            textAlign: "center",
            color: m3eColors().onSurface,
            backgroundColor: m3eColors().surfaceContainerHighest,
            caretColor: m3eColors().primary,
          }}
          focusStyle={{
            borderColor: wrong() ? m3eColors().error : m3eColors().primary,
            color: m3eColors().onPrimaryContainer,
            backgroundColor: m3eColors().primaryContainer,
          }}
        />
        <M3EText
          role="supporting"
          color={wrong() ? m3eColors().error : m3eColors().onSurfaceVariant}
          style={{ marginTop: 7 }}
        >
          {m3eString(of)}
        </M3EText>
      </View>
    );
  };
  return (
    <PickerDialog
      open={props.open}
      onOpenChange={props.onOpenChange}
      label={title()}
      complete={!typing() || (read("hour") !== null && read("minute") !== null)}
      onConfirm={() => props.onChange(`${twoDigits(hour())}:${twoDigits(minute())}`)}
      extra={
        <M3EIconButton
          accessibilityLabel={m3eString(typing() ? "toClock" : "toText")}
          icon={(color) => <M3EIcon name={typing() ? "schedule" : "keyboard"} color={color} />}
          onPress={() => {
            typed.set({ hour: twoDigits(face("hour")), minute: twoDigits(minute()) });
            typing.update((on) => !on);
          }}
        />
      }
    >
      <View style={{ padding: 24, paddingBottom: 16 }}>
        <M3EText role="supportingLabel" heading color={m3eColors().onSurfaceVariant} style={{ marginBottom: 20 }}>
          {title()}
        </M3EText>
        {/* A time is written this way round in every language. */}
        <View style={{ direction: "ltr", flexDirection: "row", justifyContent: "center" }}>
          <If
            when={typing()}
            else={
              <>
                {box("hour")}
                <Colon />
                {box("minute")}
              </>
            }
          >
            {field("hour")}
            <Colon />
            {field("minute")}
          </If>
          <If when={!whole()}>
            <Period after={hour() >= 12} height={typing() ? 72 : 80} onChange={setPeriod} />
          </If>
        </View>
        <If when={!typing()}>
          <View style={{ marginTop: 36 }}>
            <Dial
              hour={hour()}
              minute={minute()}
              part={part()}
              whole={whole()}
              onChange={change}
              onEnd={() => {
                // From the hour on to the minutes.
                if (part() === "hour") part.set("minute");
              }}
            />
          </View>
        </If>
      </View>
    </PickerDialog>
  );
}
