// The chips, the range slider and the pickers, in the example app and by themselves.
import { type App, expect, open, test } from "nsh/test";
import { brandScheme } from "../src/theme/scheme.g";

const colors = brandScheme.light;
const start = async (page: string, options: Parameters<typeof open>[1] = {}): Promise<App> => {
  const app = await open("./App.tsx", {
    colorScheme: "light",
    reducedMotion: true,
    locale: "en-US",
    height: 3200,
    localeSettings: { hourCycle: "h12", firstDayOfWeek: 7 },
    ...options,
  });
  await app.press(`role:tab[${page}]`);
  return app;
};
/** A finger's tap at a place in a view. */
const tap = (app: App, target: string, x: number, y: number) =>
  app.touch([{ id: 1, actions: [{ type: "down", target, position: { x, y } }, { type: "up" }] }]);
const day = (date: string) => `role:button[${date}]`;

test("a filter chip that is on is a pill with a check", async () => {
  const app = await start("Buttons");
  const chip = "role:checkbox[Travel]";
  expect(app.layout(chip)!.height).toBe(32);
  expect(app.viewStyle(chip)?.cornerRadii).toEqual([12, 12, 12, 12]);
  const before = app.layout(chip)!.width;
  await app.press(chip);
  await app.waitUntil(() => app.accessibility(chip)?.checked === "true");
  expect(app.viewStyle(chip)?.cornerRadii).toEqual([16, 16, 16, 16]);
  // 8, 18 and 8 before the label, where there were 16.
  expect(app.layout(chip)!.width).toBe(before + 18);
});

test("an input chip's cross takes it out, and nothing else does", async () => {
  const app = await start("Buttons");
  await app.press("role:button[Ann]");
  expect(app.shows("role:button[Ann]")).toBe(true);
  await app.press("role:button[Ann] >> id:m3e-chip-remove");
  await app.waitFor("role:button[Ann]", { state: "gone" });
  expect(app.shows("role:button[Ben]")).toBe(true);
});

test("an extended FAB closes to its icon, named still", async () => {
  const app = await start("Buttons");
  expect(app.layout("role:button[Compose]")!.height).toBe(56);
  await app.press("role:button[Compose]");
  await app.waitUntil(() => app.layout("role:button[Compose]")!.width === 56);
});

test("a date is picked once OK is pressed", async () => {
  const app = await start("Forms");
  await app.press("text:Due");
  await app.waitFor("Dec 31, 2026");
  await app.press(day("Tuesday, December 15, 2026"));
  await app.waitFor("Dec 15, 2026");
  // Opened again it is at its value's month, not where it was left, nor at today's.
  await app.press("role:button[Change to previous month]");
  await app.press("role:button[Change to previous month]");
  await app.press(day("Thursday, October 15, 2026"));
  await app.press("role:button[Cancel]");
  await app.waitFor("Oct 15, 2026", { state: "gone" });
  expect(app.shows("2026-12-31")).toBe(true);
  await app.press("text:Due");
  await app.waitFor("Dec 31, 2026");
  await app.press("role:button[Change to previous month]");
  await app.press(day("Sunday, November 1, 2026"));
  await app.press("role:button[OK]");
  await app.waitFor("2026-11-01");
});

test("a year is picked from the years", async () => {
  const app = await start("Forms");
  await app.press("text:Due");
  await app.press("role:button[December 2026, Activate to change the year]");
  await app.press("role:button[2028]");
  // A leap year's February.
  for (let month = 0; month < 10; month++) await app.press("role:button[Change to previous month]");
  await app.press(day("Tuesday, February 29, 2028"));
  await app.press("role:button[OK]");
  await app.waitFor("2028-02-29");
});

test("a range goes from the first press to the second", async () => {
  const app = await start("Forms");
  await app.press("text:Trip");
  await app.press(day("In range, Tuesday, December 15, 2026"));
  await app.waitFor("Dec 15, 2026 – End date");
  expect(app.enabled("role:button[OK]")).toBe(false);
  await app.press(day("Friday, December 18, 2026"));
  await app.waitFor("Dec 15, 2026 – Dec 18, 2026");
  expect(app.shows(day("In range, Wednesday, December 16, 2026"))).toBe(true);
  await app.press("role:button[OK]");
  await app.waitFor("2026-12-15 – 2026-12-18");
});

test("the dial sets the hour, and then the minutes", async () => {
  const app = await start("Forms");
  await app.press("text:Reminder at");
  const dial = "role:adjustable[Select hour]";
  // Three o'clock, in the afternoon still.
  await tap(app, dial, 229, 128);
  await app.waitFor("role:adjustable[Select minutes]");
  expect(app.shows("role:radio[Select hour, 3]")).toBe(true);
  await tap(app, "role:adjustable[Select minutes]", 128, 227);
  await app.press("role:radio[AM]");
  await app.press("role:button[OK]");
  await app.waitFor("03:30");
});

test("a clock of 24 hours has its second half within", async () => {
  const app = await start("Forms", { localeSettings: { hourCycle: "h23" } });
  await app.press("text:Reminder at");
  expect(app.shows("role:radio[AM]")).toBe(false);
  expect(app.shows("role:radio[Select hour, 18]")).toBe(true);
  // The inner ring's 15.
  await tap(app, "role:adjustable[Select hour]", 197, 128);
  await app.press("role:button[OK]");
  await app.waitFor("15:30");
});

test("a time can be typed, and a wrong one not taken", async () => {
  const app = await start("Forms");
  await app.press("text:Reminder at");
  await app.press("role:button[Switch to text input mode]");
  await app.clear("label:Hour");
  await app.type("label:Hour", "13");
  expect(app.enabled("role:button[OK]")).toBe(false);
  await app.clear("label:Hour");
  await app.type("label:Hour", "9");
  await app.clear("label:Minute");
  await app.type("label:Minute", "05");
  await app.waitUntil(() => app.enabled("role:button[OK]") === true);
  await app.press("role:button[OK]");
  await app.waitFor("21:05");
});

test("a range slider's handles are named, and move by themselves", async () => {
  const app = await start("Forms");
  const low = "label:Price, Range start";
  const before = app.layout(low)!.x;
  const high = app.layout("label:Price, Range end")!.x;
  await app.drag(low, { x: 60, y: 0 });
  await app.waitUntil(() => app.layout(low)!.x > before);
  expect(app.layout("label:Price, Range end")!.x).toBe(high);
});

test("cards have their surfaces", async () => {
  const app = await start("Display");
  expect(app.viewStyle("role:button[Elevated]")?.backgroundColor).toBe(`${colors.surfaceContainerLow}ff`);
  expect(app.viewStyle("role:button[Outlined]")?.backgroundColor).toBe(`${colors.surface}ff`);
});

test("dates are in the app's language", async () => {
  const app = await start("Forms", { locale: "zh-CN", localeSettings: { firstDayOfWeek: 1 } });
  await app.press("text:Due");
  await app.waitFor("2026年12月31日");
  // The week starts on a Monday there.
  const x = (date: string) => app.layout(day(date))!.x;
  expect(x("2026年12月7日星期一")).toBeLessThan(x("2026年12月13日星期日"));
});

test("a date can be typed, and a wrong one is said to be", async () => {
  const app = await start("Forms");
  await app.press("text:Due");
  await app.press("role:button[Switch to text input mode]");
  const field = "label:Date";
  expect(app.value(field)).toBe("12/31/2026");
  await app.clear(field);
  await app.type(field, "0229");
  expect(app.value(field)).toBe("02/29");
  expect(app.enabled("role:button[OK]")).toBe(false);
  await app.clear(field);
  await app.type(field, "02292027");
  await app.waitFor("Date does not match expected pattern: MM/DD/YYYY");
  await app.clear(field);
  await app.type(field, "02292228");
  await app.waitFor("Date out of expected year range 1900 - 2100");
  await app.clear(field);
  await app.type(field, "02292028");
  await app.waitFor("Feb 29, 2028");
  await app.press("role:button[OK]");
  await app.waitFor("2028-02-29");
});

test("a typed range has its days in order", async () => {
  const app = await start("Forms");
  await app.press("text:Trip");
  await app.press("role:button[Switch to text input mode]");
  await app.clear("label:Start date");
  await app.type("label:Start date", "12242026");
  await app.waitFor("Invalid date range input");
  expect(app.enabled("role:button[OK]")).toBe(false);
  await app.clear("label:End date");
  await app.type("label:End date", "01022027");
  await app.waitFor("Invalid date range input", { state: "gone" });
  await app.press("role:button[OK]");
  await app.waitFor("2026-12-24 – 2027-01-02");
});

test("a date is typed in the order of the app's language", async () => {
  const app = await start("Forms", { locale: "zh-CN" });
  await app.press("text:Due");
  await app.press("role:button[切换到文本字段输入模式]");
  expect(app.value("label:日期")).toBe("2026/12/31");
});

test("a date is typed with the digits of any keyboard", async () => {
  const app = await start("Forms");
  await app.press("text:Due");
  await app.press("role:button[Switch to text input mode]");
  await app.clear("label:Date");
  await app.type("label:Date", "٠١١٥２０２７");
  await app.waitFor("Jan 15, 2027");
  expect(app.value("label:Date")).toBe("01/15/2027");
});
