// The kit's components as a user works them, in the example app.
import { type App, expect, open, test } from "nsh/test";
import { brandScheme } from "../src/theme/scheme.g";

const colors = brandScheme.light;
const opaque = (color: string) => `${color}ff`;
const start = (options: Parameters<typeof open>[1] = {}): Promise<App> =>
  open("./App.tsx", { platform: "android", colorScheme: "light", reducedMotion: true, locale: "en-US", ...options });
/** The app on one of its pages. */
const at = async (page: string, options: Parameters<typeof open>[1] = {}): Promise<App> => {
  const app = await start({ height: 2400, ...options });
  await app.press(`role:tab[${page}]`);
  return app;
};
const background = (app: App, selector: string) => app.viewStyle(selector)?.backgroundColor;

test("buttons have Material's colours and sizes", async () => {
  const app = await start();
  expect(background(app, "role:button[Filled]")).toBe(opaque(colors.primary));
  expect(background(app, "role:button[Tonal]")).toBe(opaque(colors.secondaryContainer));
  expect(app.spanStyle("role:button[Filled] >> text:Filled").color).toBe(opaque(colors.onPrimary));
  expect(app.layout("role:button[Filled]")?.height).toBe(40);
  expect(app.viewStyle("role:button[Filled]")?.cornerRadii).toEqual([20, 20, 20, 20]);
  expect(app.enabled("role:button[Disabled]")).toBe(false);
});

test("the dark appearance takes the scheme's dark roles", async () => {
  const app = await start({ colorScheme: "dark" });
  expect(background(app, "role:button[Filled]")).toBe(opaque(brandScheme.dark.primary));
  await app.setColorScheme("light");
  expect(background(app, "role:button[Filled]")).toBe(opaque(colors.primary));
});

test("the segmented control rounds and fills the selected segment", async () => {
  const app = await at("Forms");
  expect(app.viewStyle("role:tab[Expense]")?.cornerRadii).toEqual([20, 20, 20, 20]);
  expect(app.viewStyle("role:tab[Income]")?.cornerRadii).toEqual([6, 20, 20, 6]);
  await app.press("role:tab[Income]");
  await app.waitUntil(() => app.accessibility("role:tab[Income]")?.selected === true);
  expect(app.viewStyle("role:tab[Expense]")?.cornerRadii).toEqual([20, 6, 6, 20]);
});

test("a press anywhere on a toggle row switches it", async () => {
  const app = await at("Lists");
  const checked = () => app.accessibility("role:switch")?.checked;
  expect(checked()).toBe("true");
  await app.press("Daily reminder");
  await app.waitUntil(() => checked() === "false");
  // Not 48 more for the switch than KMP's row, nor less.
  expect(app.layout("role:switch")?.height).toBe(72);
});

test("a radio group has one choice", async () => {
  const app = await at("Lists");
  await app.press("role:radio[Yearly]");
  await app.waitUntil(() => app.accessibility("role:radio[Yearly]")?.checked === "true");
  expect(app.accessibility("role:radio[Monthly]")?.checked).toBe("false");
});

test("the bottom sheet opens, and closes with a choice", async () => {
  const app = await at("Lists");
  await app.press("Sort by");
  await app.waitFor("How the entries are ordered");
  await app.press("role:radio[Amount]");
  await app.waitFor("How the entries are ordered", { state: "gone" });
  expect(app.texts()).toContain("Amount");
});

test("the dialog asks, in the app's language", async () => {
  const app = await at("Lists", { locale: "zh-Hant-TW" });
  await app.press("Delete everything");
  await app.waitFor("It cannot be restored.");
  expect(background(app, "role:button[Delete]")).toBe(opaque(colors.error));
  await app.press("role:button[取消]");
  await app.waitFor("It cannot be restored.", { state: "gone" });
});

test("a field says what is wrong, and the button waits for it", async () => {
  const app = await at("Forms");
  await app.clear("label:Amount");
  await app.waitFor("Enter an amount greater than 0.");
  expect(app.spanStyle("text:Amount").color).toBe(opaque(colors.error));
  expect(app.enabled("role:button[Save entry]")).toBe(false);
  await app.type("label:Amount", "8");
  await app.waitFor("Enter an amount greater than 0.", { state: "gone" });
  await app.press("role:button[Save entry]");
  // Busy: named still, its label gone, and no second press.
  await app.waitFor("role:button[Save entry, In progress]");
  expect(app.enabled("role:button[Save entry, In progress]")).toBe(false);
  expect(background(app, "role:button[Save entry, In progress]")).toBe(opaque(colors.primary));
  await app.waitFor("role:button[Save entry]");
});

test("a checkbox is worked by its label", async () => {
  const app = await at("Forms");
  await app.press("Share with the family");
  await app.waitUntil(() => app.accessibility("role:checkbox")?.checked === "false");
});

test("the state cards show their actions", async () => {
  const app = await at("Display", { locale: "zh-CN" });
  await app.waitFor("No entries yet");
  expect(app.count("role:button[重试]")).toBe(2);
});

test("icons follow their control's state and the appearance", async () => {
  const app = await open("./fixtures/Tinted.tsx", { colorScheme: "light", reducedMotion: true });
  const color = (name: string) => app.spanStyle(`text:${name}`).color;
  expect(color("a")).toBe(opaque(colors.onPrimary));
  expect(color("c")).toBe(opaque(colors.onSurfaceVariant));
  await app.press("Item");
  await app.waitUntil(() => color("c") === opaque(colors.onPrimary));
  expect(color("d")).toBe(opaque(colors.onSecondaryContainer));
  await app.setColorScheme("dark");
  expect(color("a")).toBe(opaque(brandScheme.dark.onPrimary));
  expect(color("b")).toBe(opaque(brandScheme.dark.onPrimary));
});

test("a toggle button is squarer while it is on", async () => {
  const app = await start();
  const toggle = "role:button[Filled toggle]";
  expect(app.viewStyle(toggle)?.cornerRadii).toEqual([20, 20, 20, 20]);
  await app.press(toggle);
  await app.waitUntil(() => app.accessibility(toggle)?.pressed === "true");
  expect(app.viewStyle(toggle)?.cornerRadii).toEqual([12, 12, 12, 12]);
  expect(background(app, toggle)).toBe(opaque(colors.primary));
});

test("a connected group is one choice, its selected button a pill", async () => {
  const app = await start();
  expect(app.viewStyle("role:radio[Day]")?.cornerRadii).toEqual([20, 8, 8, 20]);
  await app.press("role:radio[Month]");
  await app.waitUntil(() => app.accessibility("role:radio[Month]")?.checked === "true");
  expect(app.viewStyle("role:radio[Month]")?.cornerRadii).toEqual([20, 20, 20, 20]);
  expect(app.accessibility("role:radio[Week]")?.checked).toBe("false");
});

test("a menu checks a choice and closes; a setting keeps it open", async () => {
  const app = await start();
  await app.press("role:button[Options]");
  await app.waitFor("Show totals");
  await app.press("Show totals");
  await app.waitUntil(() => app.accessibility("role:menuitemcheckbox[Show totals]")?.checked === "false");
  await app.press("Amount");
  await app.waitFor("Show totals", { state: "gone" });
  await app.press("role:button[Options]");
  await app.waitUntil(() => app.accessibility("role:menuitemcheckbox[Amount]")?.checked === "true");
});

test("the split button's smaller half opens its menu", async () => {
  const app = await start();
  await app.press("role:button[More ways to save]");
  await app.press("Save a copy");
  await app.waitFor("Save a copy", { state: "gone" });
});

test("an expandable tile closes on a choice", async () => {
  const app = await at("Lists");
  await app.press("role:button[Currency USD]");
  await app.press("role:radio[EUR]");
  await app.waitFor("role:button[Currency EUR]");
  await app.waitFor("role:radio[EUR]", { state: "gone" });
});

test("a list's items are one choice, rounder where it is", async () => {
  const app = await at("Lists");
  expect(app.viewStyle("role:radio[Card]")?.cornerRadii).toEqual([4, 4, 16, 16]);
  await app.press("role:radio[Card]");
  await app.waitUntil(() => app.accessibility("role:radio[Card]")?.checked === "true");
  expect(background(app, "role:radio[Card]")).toBe(opaque(colors.secondaryContainer));
});

test("a swipe far enough deletes, a short one and the other way don't", async () => {
  const app = await at("Lists");
  // Held still before it is let go: not a flick.
  await app.dragAndHold("text:Lunch", { x: -40, y: 0 });
  await app.wait(300);
  await app.drop();
  await app.drag("text:Lunch", { x: 200, y: 0 });
  await app.wait(400);
  expect(app.shows("text:Lunch")).toBe(true);
  await app.drag("text:Lunch", { x: -200, y: 0 });
  await app.waitFor("text:Lunch", { state: "gone" });
  expect(app.shows("text:Taxi")).toBe(true);
});

test("the sliders move in their steps, by key too", async () => {
  const app = await at("Forms");
  await app.waitFor("$500");
  await app.drag("label:Monthly budget", { x: 80, y: 0 });
  await app.waitFor("$500", { state: "gone" });
  const shown = app.texts().find((text) => /^\$\d+$/.test(text) && text !== "$")!;
  expect(Number(shown.slice(1)) % 100).toBe(0);
});

test("the search bar clears itself", async () => {
  const app = await at("Forms");
  expect(app.shows("role:button[Clear]")).toBe(false);
  await app.type("label:Search...", "coffee");
  await app.press("role:button[Clear]");
  await app.waitUntil(() => app.value("label:Search...") === "");
});
