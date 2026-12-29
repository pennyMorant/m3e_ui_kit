// The kit's components as a user works them, in the example app.
import { type App, expect, open, test } from "nsh/test";
import { brandScheme } from "../src/theme/scheme.g";

const colors = brandScheme.light;
const opaque = (color: string) => `${color}ff`;
const start = (options: Parameters<typeof open>[1] = {}): Promise<App> =>
  open("./App.tsx", { colorScheme: "light", reducedMotion: true, locale: "en-US", ...options });
const background = (app: App, selector: string) => app.viewStyle(selector)?.backgroundColor;

test("buttons have Material's colours and sizes", async () => {
  const app = await start();
  expect(background(app, "role:button[Filled]")).toBe(opaque(colors.primary));
  expect(background(app, "role:button[Tonal]")).toBe(opaque(colors.secondaryContainer));
  expect(app.spanStyle("text:Filled").color).toBe(opaque(colors.onPrimary));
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
  const app = await start();
  expect(app.viewStyle("role:tab[Forms]")?.cornerRadii).toEqual([6, 6, 6, 6]);
  expect(app.viewStyle("role:tab[States]")?.cornerRadii).toEqual([6, 20, 20, 6]);
  await app.press("role:tab[Forms]");
  await app.waitFor("New entry");
  expect(app.viewStyle("role:tab[Forms]")?.cornerRadii).toEqual([20, 20, 20, 20]);
  expect(app.accessibility("role:tab[Forms]")?.selected).toBe(true);
});

test("a press anywhere on a toggle row switches it", async () => {
  const app = await start();
  const checked = () => app.accessibility("role:switch")?.checked;
  expect(checked()).toBe("true");
  await app.press("Daily reminder");
  await app.waitUntil(() => checked() === "false");
  // Not 48 more for the switch than KMP's row, nor less.
  expect(app.layout("role:switch")?.height).toBe(72);
});

test("a radio group has one choice", async () => {
  const app = await start();
  await app.press("role:radio[Yearly]");
  await app.waitUntil(() => app.accessibility("role:radio[Yearly]")?.checked === "true");
  expect(app.accessibility("role:radio[Monthly]")?.checked).toBe("false");
});

test("the bottom sheet opens, and closes with a choice", async () => {
  const app = await start();
  await app.press("Sort by");
  await app.waitFor("How the entries are ordered");
  await app.press("role:radio[Amount]");
  await app.waitFor("How the entries are ordered", { state: "gone" });
  expect(app.texts()).toContain("Amount");
});

test("the dialog asks, in the app's language", async () => {
  const app = await start({ locale: "zh-Hant-TW" });
  await app.press("Delete everything");
  await app.waitFor("It cannot be restored.");
  expect(background(app, "role:button[Delete]")).toBe(opaque(colors.error));
  await app.press("role:button[取消]");
  await app.waitFor("It cannot be restored.", { state: "gone" });
});

test("a field says what is wrong, and the button waits for it", async () => {
  const app = await start();
  await app.press("role:tab[Forms]");
  await app.clear("label:Amount");
  await app.waitFor("Enter an amount greater than 0.");
  expect(app.viewStyle("label:Amount")?.borderColors?.[0]).toBe(opaque(colors.error));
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
  const app = await start();
  await app.press("role:tab[Forms]");
  await app.press("Share with the family");
  await app.waitUntil(() => app.accessibility("role:checkbox")?.checked === "false");
});

test("the state cards show their actions", async () => {
  const app = await start({ locale: "zh-CN" });
  await app.press("role:tab[States]");
  await app.waitFor("No entries yet");
  expect(app.count("role:button[重试]")).toBe(2);
});
