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
