// The kit's messages, sheets, figures and progress, in the example app.
import { type App, expect, open, test } from "nsh/test";
import { brandScheme } from "../src/theme/scheme.g";

const start = (options: Parameters<typeof open>[1] = {}): Promise<App> =>
  open("./App.tsx", { colorScheme: "light", reducedMotion: true, height: 3200, ...options });
const at = async (page: string, options: Parameters<typeof open>[1] = {}): Promise<App> => {
  const app = await start(options);
  await app.press(`role:tab[${page}]`);
  return app;
};

test("a snack bar answers with its action", async () => {
  const app = await start();
  await app.press("Show a snack bar");
  await app.waitFor("role:button[Undo]");
  await app.press("role:button[Undo]");
  await app.waitFor("action");
  expect(app.shows("Entry deleted")).toBe(false);
});

test("a snack bar goes by itself, and the next one follows", async () => {
  const app = await start({ clock: {} });
  const clock = app.clock!;
  await app.press("Show a snack bar");
  await app.press("Show a snack bar");
  await app.waitFor("Entry deleted");
  expect(app.count("Entry deleted")).toBe(1);
  await clock.runFor(8300);
  await app.waitFor("dismissed");
  await app.waitFor("Entry deleted");
  expect(app.count("Entry deleted")).toBe(1);
  await clock.runFor(8300);
  await app.waitFor("Entry deleted", { state: "gone" });
});

test("a tooltip with an action stays until it is pressed, or a press elsewhere", async () => {
  const app = await start();
  await app.press("role:button[About the budget]");
  await app.waitFor("role:button[Got it]");
  await app.press("role:button[Got it]");
  await app.waitFor("Budget left", { state: "gone" });
  await app.press("role:button[About the budget]");
  await app.waitFor("Budget left");
  await app.back();
  await app.waitFor("Budget left", { state: "gone" });
});

test("under a mouse, a tooltip shows by itself", async () => {
  const app = await start({ platform: "macos" });
  await app.hover("role:button[About the budget]");
  await app.waitFor("Budget left");
});

test("the staying sheet opens by its handle, and by a drag", async () => {
  const app = await at("Lists");
  const top = () => app.layout("role:button[Drag handle]")!.y;
  const peeking = top();
  await app.press("role:button[Drag handle]");
  await app.waitUntil(() => app.accessibility("role:button[Drag handle]")?.expanded === true);
  await app.wait(100);
  await app.drag("role:button[Drag handle]", { x: 0, y: 150 });
  await app.waitUntil(() => app.accessibility("role:button[Drag handle]")?.expanded === false);
  expect(top()).toBe(peeking);
});

test("a chart's bar is its heading", async () => {
  const app = await at("Display");
  expect(app.shows("$410.00")).toBe(true);
  await app.press("role:radio[Feb, $340.00]");
  await app.waitFor("$340.00");
  expect(app.accessibility("role:radio[Feb, $340.00]")?.checked).toBe("true");
});

test("progress is said as a share, and what has none is not", async () => {
  const app = await at("Display");
  const named = (name: string) => app.accessibility(`role:progressbar[${name}]`);
  expect(named("Budget used")).not.toBe(null);
  expect(named("Connecting")).not.toBe(null);
  expect(app.shows("60%")).toBe(true);
  await app.press("More progress");
  await app.waitFor("80%");
});

test("an amount dims its cents", async () => {
  const app = await at("Display");
  expect(app.spanStyle("text:$1000").color).toBe(`${brandScheme.light.onSurface}ff`);
  expect(app.spanStyle("text:.75").color).not.toBe(`${brandScheme.light.onSurface}ff`);
  await app.press("Left");
  await app.waitFor("$1001.75");
});

test("everything animates and settles without an error", async () => {
  const app = await at("Display", { reducedMotion: false });
  await app.wait(3000);
  await app.press("More progress");
  await app.press("role:tab[Forms]");
  await app.wait(1000);
  await app.press("role:tab[Display]");
  await app.wait(1000);
  expect(app.shows("80%")).toBe(true);
});
