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
const places = "role:dialog[Search places] >> label:Search places";

test("the search opens at the window's top, and closes on a choice", async () => {
  const app = await start();
  await app.press("role:search[Search places]");
  await app.waitFor("Vienna");
  await app.type(places, "ber");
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
  await app.type(places, "ro");
  await app.waitFor("Vienna", { state: "gone" });
  await app.press("role:button[Clear]");
  await app.waitFor("Vienna");
  await app.type(places, "ro");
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
  expect(app.layout(places)!.y).toBe(bar.y);
});

const field = "role:dialog[Search...] >> label:Search...";

test("a search open from the start, and opened again on its way out, is at the top", async () => {
  const app = await open("./fixtures/Extras.tsx", { colorScheme: "light", locale: "en-US" });
  await app.waitFor("Results");
  await app.wait(600);
  const place = app.layout(field)!;
  expect(place.x).toBe(64);
  await app.press("role:button[Back]");
  await app.waitFor("Results", { state: "gone" });
  await app.press("role:button[Open, close and open]");
  await app.wait(1600);
  expect(app.shows("Results")).toBe(true);
  expect(app.layout(field)!.x).toBe(place.x);
  expect(app.layout(field)!.y).toBe(place.y);
});
