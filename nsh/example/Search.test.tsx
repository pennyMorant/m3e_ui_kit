// The search that opens from its bar, in the example app.
import { type App, expect, open, test } from "nsh/test";

const start = async (options: Parameters<typeof open>[1] = {}): Promise<App> => {
  const app = await open("./App.tsx", {
    colorScheme: "light",
    reducedMotion: true,
    locale: "en-US",
    ...options,
  });
  await app.press("role:tab[Forms]");
  return app;
};
const field = "role:dialog[Search places] >> label:Search places";

test("the search opens at the window's top, and closes on a choice", async () => {
  const app = await start();
  await app.press("role:search[Search places]");
  await app.waitFor("Vienna");
  await app.type(field, "ber");
  await app.waitFor("Vienna", { state: "gone" });
  expect(app.shows("Bern")).toBe(true);
  await app.press("role:button[Berlin]");
  await app.waitFor("Bern", { state: "gone" });
  expect(app.shows("role:search[Search places, Berlin]")).toBe(true);
});

test("back closes the search, whose words stay", async () => {
  const app = await start();
  await app.press("role:search[Search places]");
  await app.waitFor("Vienna");
  await app.type(field, "ro");
  await app.waitFor("Vienna", { state: "gone" });
  await app.press("role:button[Clear]");
  await app.waitFor("Vienna");
  await app.type(field, "ro");
  await app.press("role:button[Back]");
  await app.waitFor("Rome", { state: "gone" });
  expect(app.shows("role:search[Search places, ro]")).toBe(true);
});

test("in a wide window the results drop down from the bar", async () => {
  const app = await start({ width: 1000, height: 900 });
  const bar = app.layout("role:search[Search places]")!;
  await app.press("role:search[Search places]");
  await app.waitFor("Vienna");
  expect(app.layout("Amsterdam")!.y).toBeGreaterThan(bar.y + 56);
  expect(app.layout(field)!.y).toBe(bar.y);
});
