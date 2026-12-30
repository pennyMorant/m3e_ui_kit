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

import { locale, localeSettings } from "nsh";

// Dates are ISO ones, "2026-12-31", which compare as text: no time of day,
// and so no time zone, comes into it.

export interface Month {
  readonly year: number;
  /** From 1. */
  readonly month: number;
}

const pad = (value: number, length = 2) => String(value).padStart(length, "0");

export const isoOf = (year: number, month: number, day: number): string => `${pad(year, 4)}-${pad(month)}-${pad(day)}`;

/** The month of an ISO date. */
export function monthOf(date: string): Month {
  const [year, month] = date.split("-").map(Number);
  return { year: year!, month: month! };
}

/** Today, where the phone is. */
export function today(): string {
  const now = new Date();
  return isoOf(now.getFullYear(), now.getMonth() + 1, now.getDate());
}

export function moved({ year, month }: Month, by: number): Month {
  const index = year * 12 + month - 1 + by;
  return { year: Math.floor(index / 12), month: (((index % 12) + 12) % 12) + 1 };
}

const utc = (year: number, month: number, day: number): Date => {
  const date = new Date(0);
  // A year before 100 is not taken for one of the last century.
  date.setUTCFullYear(year, month - 1, day);
  return date;
};

/** The days of a month in its weeks, from the first day of the week; `null` where the month has not begun or is over. */
export function weeksOf({ year, month }: Month): (string | null)[][] {
  const first = (utc(year, month, 1).getUTCDay() - weekStart() + 7) % 7;
  const count = utc(year, month + 1, 0).getUTCDate();
  return Array.from({ length: 6 }, (_, week) =>
    Array.from({ length: 7 }, (_, weekday) => {
      const day = week * 7 + weekday - first + 1;
      return day >= 1 && day <= count ? isoOf(year, month, day) : null;
    }),
  );
}

/** The day the weeks start on where the phone is, from 0 for Sunday. */
export const weekStart = (): number => localeSettings().firstDayOfWeek % 7;

/** An ISO date written in the app's language. */
export function written(date: string, options: Intl.DateTimeFormatOptions): string {
  const [year, month, day] = date.split("-").map(Number);
  return new Intl.DateTimeFormat(locale(), { ...options, timeZone: "UTC" }).format(utc(year!, month!, day!));
}

/** The weekdays from the first of the week: narrow, and as a screen reader says them. */
export function weekdays(): { narrow: string; long: string }[] {
  // The 2nd of January 2000 was a Sunday.
  return Array.from({ length: 7 }, (_, index) => {
    const date = isoOf(2000, 1, 2 + ((weekStart() + index) % 7));
    return { narrow: written(date, { weekday: "narrow" }), long: written(date, { weekday: "long" }) };
  });
}

/** The zeros of the digits that phones' keyboards have, beside ours: Arabic, Persian, Hindi, Bengali and full-width ones. */
const ZEROS = [0x660, 0x6f0, 0x966, 0x9e6, 0xff10];

/** The digits of what is typed, whatever the keyboard's, as ours. */
export const digitsIn = (text: string): string =>
  text
    .replace(/\p{Nd}/gu, (digit) => {
      const code = digit.codePointAt(0)!;
      const zero = ZEROS.find((from) => code >= from && code < from + 10);
      return zero === undefined ? digit : String(code - zero);
    })
    .replace(/[^0-9]/g, "");

/** How a date is typed: two digits of the day and the month, four of the year, in the order the app's language has. */
export interface DateFormat {
  /** `"MM/DD/YYYY"`. */
  readonly pattern: string;
  /** Typed digits with the marks between them: `"1231"` is `"12/31"`. */
  readonly spaced: (digits: string) => string;
  readonly digitsOf: (date: string) => string;
  /** The ISO date of eight digits; `null` if there is no such day. */
  readonly read: (digits: string) => string | null;
}

/** Compose's `datePatternAsInputFormat`. */
export function dateFormat(): DateFormat {
  const parts = new Intl.DateTimeFormat(locale(), {
    calendar: "gregory",
    numberingSystem: "latn",
    year: "numeric",
    month: "numeric",
    day: "numeric",
    timeZone: "UTC",
  }).formatToParts(utc(2026, 12, 31));
  let order = parts.map(({ type }) => type).filter((type) => type === "year" || type === "month" || type === "day");
  if (new Set(order).size !== 3 || order.length !== 3) order = ["year", "month", "day"];
  const mark =
    parts
      .filter(({ type }) => type === "literal")
      .map(({ value }) => /[/.-]/.exec(value)?.[0])
      .find(Boolean) ?? "/";
  const length = (part: string) => (part === "year" ? 4 : 2);
  const cut = (digits: string) => {
    let from = 0;
    return order.map((part) => digits.slice(from, (from += length(part))));
  };
  return {
    pattern: order.map((part) => ({ year: "YYYY", month: "MM", day: "DD" })[part as "year"]).join(mark),
    // The mark comes with the digit after it, so that it can be deleted.
    spaced: (digits) => cut(digits).filter(Boolean).join(mark),
    digitsOf: (date) => {
      const [year, month, day] = date.split("-");
      return order.map((part) => ({ year, month, day })[part as "year"]).join("");
    },
    read: (digits) => {
      if (!/^\d{8}$/.test(digits)) return null;
      const found = cut(digits);
      const [year, month, day] = ["year", "month", "day"].map((part) => Number(found[order.indexOf(part as "year")]));
      const date = utc(year!, month!, day!);
      const real = month! >= 1 && date.getUTCMonth() === month! - 1 && date.getUTCDate() === day;
      return real ? isoOf(year!, month!, day!) : null;
    },
  };
}
