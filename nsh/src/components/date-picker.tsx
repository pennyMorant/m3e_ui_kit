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
  createAnimatedValue,
  effect,
  type JSX,
  reduceMotion,
  Scroll,
  type ScrollRef,
  signal,
  untracked,
  View,
  type ViewStyle,
} from "nsh";
import { Button } from "nsh/base";
import { direction } from "../primitives/direction";
import { M3EHaptics } from "../primitives/haptics";
import { M3EIcon } from "../primitives/icons";
import { follow, stateStyles } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { m3eString } from "../theme/strings";
import { disabledContent, m3eColors, M3EMotion, stateLayer, withAlpha } from "../theme/theme";
import { type Month, monthOf, moved, today, weekdays, weeksOf, written } from "./dates";
import { M3EIconButton } from "./icon-button";
import { PickerDialog } from "./picker-dialog";

/** Which days a date picker offers. */
export interface M3EDateLimits {
  /** The first day that can be picked, an ISO date: `"2026-01-31"`. */
  min?: string;
  /** The last one. */
  max?: string;
  /** Whether a day between them can not be picked. */
  isDisabled?: (date: string) => boolean;
}

/** From one ISO date to another, both among them. */
export type M3EDateRange = readonly [start: string, end: string];

const CELL = 48;
const DAY = 40;

/** The first and the last year that can be reached: Compose's `YearRange` without limits. */
const years = (limits: M3EDateLimits): [number, number] => [
  limits.min ? monthOf(limits.min).year : 1900,
  limits.max ? monthOf(limits.max).year : 2100,
];

function Day(props: {
  date: string;
  /** Picked: the day, or an end of the range. */
  picked: boolean;
  /** Between a range's ends. */
  within: boolean;
  /** What it is in the range, for screen readers. */
  part?: string;
  disabled: boolean;
  onPick: () => void;
}): JSX.Element {
  const isToday = () => props.date === today();
  const content = () => {
    const c = m3eColors();
    if (props.disabled) return props.picked ? withAlpha(c.onPrimary, 0.38) : disabledContent();
    if (props.picked) return c.onPrimary;
    if (props.within) return c.onSecondaryContainer;
    return isToday() ? c.primary : c.onSurface;
  };
  const container = () =>
    props.picked ? (props.disabled ? withAlpha(m3eColors().primary, 0.38) : m3eColors().primary) : null;
  const label = () =>
    [
      props.part,
      isToday() ? m3eString("today") : undefined,
      written(props.date, { weekday: "long", year: "numeric", month: "long", day: "numeric" }),
    ]
      .filter(Boolean)
      .join(", ");
  return (
    <Button
      onPress={() => {
        M3EHaptics.selection();
        props.onPick();
      }}
      disabled={props.disabled}
      accessibilityLabel={label()}
      accessibilityState={{ selected: props.picked }}
      hitSlop={4}
      style={{
        width: DAY,
        height: DAY,
        borderRadius: DAY / 2,
        alignItems: "center",
        justifyContent: "center",
        borderWidth: isToday() && !props.picked ? 1 : 0,
        borderColor: m3eColors().primary,
        backgroundColor: container() ?? "transparent",
      }}
      {...stateStyles(props.picked ? m3eColors().primary : null, content())}
    >
      <M3EText role="prominentBody" color={content()}>
        {String(Number(props.date.slice(8)))}
      </M3EText>
    </Button>
  );
}

/** The band behind the days of a range: from the middle of the first to the middle of the last. */
const band = (from: boolean, to: boolean): ViewStyle => ({
  position: "absolute",
  top: (CELL - DAY) / 2,
  height: DAY,
  start: from ? "50%" : 0,
  end: to ? "50%" : 0,
  backgroundColor: m3eColors().secondaryContainer,
});

/** The months of a calendar, one at a time, and its years. A flick sideways goes to the next month. */
function Calendar(
  props: M3EDateLimits & {
    /** The day picked, or a range's ends, the second of them not yet picked perhaps. */
    start: string | null;
    end?: string | null;
    range: boolean;
    onPick: (date: string) => void;
  },
): JSX.Element {
  const clampedMonth = (month: Month): Month => {
    const [first, last] = years(props);
    if (props.min && month.year * 12 + month.month < first * 12 + monthOf(props.min).month) return monthOf(props.min);
    if (props.max && month.year * 12 + month.month > last * 12 + monthOf(props.max).month) return monthOf(props.max);
    return month;
  };
  const month = signal<Month>(untracked(() => clampedMonth(monthOf(props.start ?? today()))));
  const choosing = signal(false);
  const { rtl, probe } = direction();
  const finger = createAnimatedValue(0);
  const shift = createAnimatedValue(0);
  const shown = createAnimatedValue(1);
  const can = (by: number) => {
    const next = moved(month(), by);
    const clamped = clampedMonth(next);
    const [first, last] = years(props);
    return clamped.year === next.year && clamped.month === next.month && next.year >= first && next.year <= last;
  };
  const go = (by: number) => {
    if (!can(by)) return;
    if (!reduceMotion()) {
      shift.set(by > 0 !== rtl() ? 32 : -32);
      shown.set(0);
      shift.spring(0, M3EMotion.defaultSpatial);
      shown.spring(1, M3EMotion.defaultEffects);
    }
    month.set(moved(month(), by));
  };
  const turn = follow(() => (choosing() ? 180 : 0), M3EMotion.fastSpatial);
  const disabled = (date: string) =>
    (!!props.min && date < props.min) || (!!props.max && date > props.max) || (props.isDisabled?.(date) ?? false);
  const title = () =>
    written(`${String(month().year).padStart(4, "0")}-${String(month().month).padStart(2, "0")}-01`, {
      year: "numeric",
      month: "long",
    });
  const quiet = () => m3eColors().onSurfaceVariant;
  const arrow = (by: number) => (
    <M3EIconButton
      accessibilityLabel={m3eString(by > 0 ? "nextMonth" : "previousMonth")}
      icon={(color) => (
        <View class="rtl:-scale-x-100">
          <M3EIcon name={by > 0 ? "chevronRight" : "chevronLeft"} color={color} />
        </View>
      )}
      disabled={!can(by)}
      onPress={() => go(by)}
      style={{ margin: 4 }}
    />
  );
  return (
    <View style={{ paddingHorizontal: 12 }}>
      {probe}
      <View style={{ height: 56, flexDirection: "row", alignItems: "center" }}>
        <Button
          onPress={() => {
            M3EHaptics.selection();
            choosing.update((open) => !open);
          }}
          expanded={choosing()}
          accessibilityLabel={`${title()}, ${m3eString(choosing() ? "chooseDay" : "chooseYear")}`}
          style={{
            flexDirection: "row",
            alignItems: "center",
            height: 40,
            paddingHorizontal: 12,
            borderRadius: 20,
            gap: 4,
          }}
          {...stateStyles(null, quiet())}
        >
          <M3EText role="label" color={quiet()}>
            {title()}
          </M3EText>
          <View style={{ rotate: turn }}>
            <M3EIcon name="expandMore" size={20} color={quiet()} />
          </View>
        </Button>
        <View style={{ flex: 1 }} />
        <If when={!choosing()}>
          {arrow(-1)}
          {arrow(1)}
        </If>
      </View>
      <View style={{ height: CELL * 7 }}>
        <If
          when={choosing()}
          else={
            <View
              panActivation={{ activeOffsetX: 10, failOffsetY: 12 }}
              pan={{ x: finger }}
              onPanEnd={(e) => {
                const flicked = Math.abs(e.velocity.x) > 300 || Math.abs(e.translation.x) > 80;
                if (flicked && !e.cancelled) go(e.translation.x < 0 !== rtl() ? 1 : -1);
              }}
            >
              <View
                accessible={false}
                importantForAccessibility="no-hide-descendants"
                style={{ flexDirection: "row", height: CELL }}
              >
                <Each of={weekdays()} key={(_, index) => index}>
                  {(day) => (
                    <View style={{ flex: 1, alignItems: "center", justifyContent: "center" }}>
                      <M3EText role="prominentBody">{day().narrow}</M3EText>
                    </View>
                  )}
                </Each>
              </View>
              <View style={{ opacity: shown, translate: [shift, 0] }}>
                <Each of={weeksOf(month())} key={(_, index) => index}>
                  {(week) => (
                    <View style={{ flexDirection: "row", height: CELL }}>
                      <Each of={week()} key={(_, index) => index}>
                        {(date) => {
                          const first = () => date() !== null && date() === props.start;
                          const last = () => date() !== null && date() === (props.end ?? null);
                          const ranged = () => props.range && !!props.start && !!props.end && props.start !== props.end;
                          const inside = () => ranged() && !!date() && date()! >= props.start! && date()! <= props.end!;
                          return (
                            <View style={{ flex: 1, alignItems: "center", justifyContent: "center" }}>
                              <If when={inside()}>
                                <View style={band(first(), last())} />
                              </If>
                              <If when={date()}>
                                <Day
                                  date={date() ?? "2000-01-01"}
                                  picked={first() || last()}
                                  within={inside()}
                                  part={
                                    !props.range
                                      ? undefined
                                      : first()
                                        ? m3eString("startDate")
                                        : last()
                                          ? m3eString("endDate")
                                          : inside()
                                            ? m3eString("inRange")
                                            : undefined
                                  }
                                  disabled={disabled(date() ?? "2000-01-01")}
                                  onPick={() => props.onPick(date()!)}
                                />
                              </If>
                            </View>
                          );
                        }}
                      </Each>
                    </View>
                  )}
                </Each>
              </View>
            </View>
          }
        >
          <Years
            range={years(props)}
            year={month().year}
            onPick={(year) => {
              month.set(clampedMonth({ year, month: month().month }));
              choosing.set(false);
            }}
          />
        </If>
      </View>
    </View>
  );
}

const YEAR_ROW = 52;

/** The years, three in a row, from a little before the one shown. */
function Years(props: { range: [number, number]; year: number; onPick: (year: number) => void }): JSX.Element {
  const [first, last] = untracked(() => props.range);
  const rows = Array.from({ length: Math.ceil((last - first + 1) / 3) }, (_, row) =>
    [0, 1, 2].map((column) => first + row * 3 + column),
  );
  let scroller: ScrollRef | undefined;
  const ready = signal(false);
  effect(() => {
    if (!ready()) return;
    const row = Math.floor((untracked(() => props.year) - first) / 3);
    scroller?.scrollTo({ y: Math.max(0, (row - 2) * YEAR_ROW), animated: false });
  });
  // Only the rows near the ones that show: two centuries of them are slow to make.
  const top = signal(untracked(() => Math.max(0, Math.floor((props.year - first) / 3) - 2)));
  return (
    <Scroll ref={scroller} style={{ flex: 1 }} onScroll={({ offset }) => top.set(Math.floor(offset.y / YEAR_ROW))}>
      <View onLayout={() => ready.set(true)} style={{ height: rows.length * YEAR_ROW }}>
        <Each of={rows.slice(Math.max(0, top() - 6), top() + 14).map((row) => row)} key={(row) => row[0]!}>
          {(row) => (
            <View
              style={{
                position: "absolute",
                left: 0,
                right: 0,
                top: ((row()[0]! - first) / 3) * YEAR_ROW,
                height: YEAR_ROW,
                flexDirection: "row",
                alignItems: "center",
                justifyContent: "space-around",
              }}
            >
              <Each of={row()} key={(year) => year}>
                {(year) => {
                  const picked = () => year() === props.year;
                  const current = () => year() === monthOf(today()).year;
                  const color = () =>
                    picked() ? m3eColors().onPrimary : current() ? m3eColors().primary : m3eColors().onSurfaceVariant;
                  return (
                    <If when={year() <= last} else={<View style={{ width: 72 }} />}>
                      <Button
                        accessibilityState={{ selected: picked() }}
                        onPress={() => {
                          M3EHaptics.selection();
                          props.onPick(year());
                        }}
                        hitSlop={{ top: 6, bottom: 6 }}
                        style={{
                          width: 72,
                          height: 36,
                          borderRadius: 18,
                          alignItems: "center",
                          justifyContent: "center",
                          borderWidth: current() && !picked() ? 1 : 0,
                          borderColor: m3eColors().primary,
                          backgroundColor: picked() ? m3eColors().primary : "transparent",
                        }}
                        {...stateStyles(picked() ? m3eColors().primary : null, color())}
                      >
                        <M3EText role="prominentBody" color={color()}>
                          {String(year())}
                        </M3EText>
                      </Button>
                    </If>
                  );
                }}
              </Each>
            </View>
          )}
        </Each>
      </View>
    </Scroll>
  );
}

/** A month of days to pick one from, on the page itself. */
export function M3EDatePicker(
  props: M3EDateLimits & {
    /** An ISO date: `"2026-12-31"`. */
    value: string | null;
    onChange: (value: string) => void;
  },
): JSX.Element {
  return (
    <Calendar
      range={false}
      start={props.value}
      onPick={props.onChange}
      min={props.min}
      max={props.max}
      isDisabled={props.isDisabled}
    />
  );
}

/** The dialog's title, and what is picked in large type. */
function Header(props: { title: string; headline: string; small?: boolean }): JSX.Element {
  return (
    <View style={{ paddingTop: 16, borderBottomWidth: 1, borderColor: m3eColors().outlineVariant }}>
      <M3EText role="label" color={m3eColors().onSurfaceVariant} style={{ paddingStart: 24, paddingEnd: 12 }}>
        {props.title}
      </M3EText>
      <M3EText
        heading
        lines={1}
        color={m3eColors().onSurfaceVariant}
        style={{
          fontSize: props.small ? 22 : 32,
          lineHeight: props.small ? 28 : 40,
          fontWeight: 400,
          paddingTop: props.small ? 24 : 32,
          paddingStart: 24,
          paddingEnd: 12,
          paddingBottom: 12,
        }}
      >
        {props.headline}
      </M3EText>
    </View>
  );
}

const short = (date: string) => written(date, { year: "numeric", month: "short", day: "numeric" });

/**
 * Material's date picker in a dialog: Compose's `DatePickerDialog`. What is
 * picked counts once OK is pressed. Dates are ISO ones, `"2026-12-31"`.
 */
export function M3EDatePickerDialog(
  props: M3EDateLimits & {
    open: boolean;
    onOpenChange: (open: boolean) => void;
    value: string | null;
    onChange: (value: string) => void;
    /** "Select date" in the app's language by default. */
    title?: string;
  },
): JSX.Element {
  const picked = signal<string | null>(null);
  effect(() => {
    if (props.open) picked.set(untracked(() => props.value));
  });
  const title = () => props.title ?? m3eString("selectDate");
  return (
    <PickerDialog
      open={props.open}
      onOpenChange={props.onOpenChange}
      label={title()}
      complete={!!picked()}
      onConfirm={() => props.onChange(picked()!)}
    >
      <Scroll style={{ flexGrow: 0, flexShrink: 1 }}>
        <Header title={title()} headline={picked() ? short(picked()!) : m3eString("selectedDate")} />
        <M3EDatePicker
          value={picked()}
          onChange={picked.set}
          min={props.min}
          max={props.max}
          isDisabled={props.isDisabled}
        />
      </Scroll>
    </PickerDialog>
  );
}

/**
 * Material's date range picker in a dialog: the first press picks the first
 * day, and the second the last. What is picked counts once OK is pressed.
 */
export function M3EDateRangePickerDialog(
  props: M3EDateLimits & {
    open: boolean;
    onOpenChange: (open: boolean) => void;
    value: M3EDateRange | null;
    onChange: (value: M3EDateRange) => void;
    /** "Select dates" in the app's language by default. */
    title?: string;
  },
): JSX.Element {
  const start = signal<string | null>(null);
  const end = signal<string | null>(null);
  effect(() => {
    if (!props.open) return;
    const value = untracked(() => props.value);
    start.set(value?.[0] ?? null);
    end.set(value?.[1] ?? null);
  });
  const pick = (date: string) => {
    // A day before the first starts anew, as with a whole range.
    if (!start() || end() || date < start()!) {
      start.set(date);
      end.set(null);
    } else end.set(date);
  };
  const title = () => props.title ?? m3eString("selectDates");
  const headline = () =>
    `${start() ? short(start()!) : m3eString("startDate")} – ${end() ? short(end()!) : m3eString("endDate")}`;
  return (
    <PickerDialog
      open={props.open}
      onOpenChange={props.onOpenChange}
      label={title()}
      complete={!!start() && !!end()}
      onConfirm={() => props.onChange([start()!, end()!])}
    >
      <Scroll style={{ flexGrow: 0, flexShrink: 1 }}>
        <Header small title={title()} headline={headline()} />
        <Calendar
          range
          start={start()}
          end={end()}
          onPick={pick}
          min={props.min}
          max={props.max}
          isDisabled={props.isDisabled}
        />
      </Scroll>
    </PickerDialog>
  );
}
