// What reviews of the kit have found, so that it stays found.
import { type App, expect, open, test } from "nsh/test";
import { brandScheme } from "../src/theme/scheme.g";

const start = (options: Parameters<typeof open>[1] = {}): Promise<App> =>
  open("./fixtures/Review.tsx", {
    platform: "ios",
    colorScheme: "light",
    reducedMotion: true,
    width: 412,
    height: 1000,
    ...options,
  });

test("a swipe does what shows at the edge it uncovers, in both directions", async () => {
  const app = await start();
  await app.drag("text:Row", { x: 150, y: 0 });
  await app.waitFor("Did start");
  await app.drag("text:Row", { x: -150, y: 0 });
  await app.waitFor("Did end");
  await app.press("Turn around");
  await app.drag("text:Row", { x: -150, y: 0 });
  await app.waitFor("Did start");
  await app.drag("text:Row", { x: 150, y: 0 });
  await app.waitFor("Did end");
  expect(app.layout("text:start icon")!.x).toBeGreaterThan(app.layout("text:end icon")!.x);
});

test("the modal rail comes from the start side", async () => {
  const app = await start();
  await app.press("Open the rail");
  await app.waitFor("role:tab[Two]");
  expect(app.layout("role:tab[Two]")!.x).toBeLessThan(100);
  await app.press("role:tab[Two]");
  await app.waitFor("Second page");
  await app.press("Turn around");
  await app.press("Open the rail");
  await app.waitFor("role:tab[Two]");
  const two = app.layout("role:tab[Two]")!;
  expect(two.x + two.width).toBeGreaterThan(312);
});

test("a sheet the app keeps where it is goes back", async () => {
  const app = await start();
  const handle = "role:button[Drag handle]";
  const before = app.layout(handle)!.y;
  await app.drag(handle, { x: 0, y: -120 });
  await app.waitFor("Did asked");
  await app.wait(100);
  expect(app.layout(handle)!.y).toBe(before);
  // Within reach still.
  await app.press(handle);
});

test("a scrollable tab row brings the selected tab to the middle", async () => {
  const app = await start();
  await app.press("Last month");
  await app.wait(300);
  const tab = app.layout("role:tab[August]")!;
  expect(tab.x).toBeGreaterThan(0);
  expect(tab.x + tab.width).toBeLessThan(413);
  expect(tab.width).toBeGreaterThan(89);
});

test("a tooltip the app has opened goes after a moment", async () => {
  const app = await start();
  await app.press("Show the tip");
  await app.waitFor("A tip from the app");
  await app.waitFor("A tip from the app", { state: "gone" });
});

test("the selected pill closes its tile too", async () => {
  const app = await start();
  await app.press("text:Currency");
  await app.press("role:radio[USD]");
  await app.waitFor("role:radio[EUR]", { state: "gone" });
});

test("colours in CSS's other forms work", async () => {
  const app = await start();
  expect(app.viewStyle("role:button[Short]")?.backgroundColor).toBe("#aabbccff");
  expect(app.spanStyle("text:named").color).toBe("#ff6347ff");
});

test("a sheet's list scrolls in a window too low for it", async () => {
  const app = await open("./App.tsx", { reducedMotion: true, width: 800, height: 240 });
  await app.press("role:tab[Lists]");
  await app.press("Sort by");
  await app.waitFor("How the entries are ordered");
  expect(app.layout("How the entries are ordered")!.y).toBeGreaterThan(0);
  // Fails where there is nothing to scroll.
  await app.scroll("role:radio[Amount]", 40);
  await app.press("role:radio[Amount]");
  await app.waitFor("How the entries are ordered", { state: "gone" });
});

test("tabs have Compose's sizes and colours", async () => {
  const app = await start();
  expect(app.layout("role:tab[March]")!.height).toBe(48);
  expect(app.spanStyle("text:March").color).toBe(`${brandScheme.light.primary}ff`);
});

test("the floating bar takes a style of its own", async () => {
  const app = await start();
  const tab = (name: string) => app.layout(`role:tab[${name}]`)!;
  // 72 less the padding, the items with no space between them, and no label.
  expect(tab("Home").height).toBeGreaterThan(57);
  expect(tab("Find").x - tab("Home").x).toBe(48);
  expect(app.shows("text:Home")).toBe(false);
  expect(app.spanStyle("role:tab[Home] >> text:H").color).toBe("#201000ff");
  expect(app.spanStyle("role:tab[Find] >> text:F").color).toBe("#eeeeeeff");
  await app.drag("role:tab[Home]", { x: 50, y: 0 });
  expect(app.accessibility("role:tab[Home]")?.selected).toBe(true);
  await app.press("role:tab[Find]");
  await app.waitUntil(() => app.accessibility("role:tab[Find]")?.selected === true);
  expect(app.spanStyle("role:tab[Find] >> text:F").color).toBe("#201000ff");
});

test("a sheet's list scrolls once the sheet is expanded, and stays in it", async () => {
  const app = await open("./fixtures/Sheet.tsx", { width: 412, height: 800 });
  await app.press("role:button[Drag handle]");
  await app.waitFor("Sheet expanded");
  await app.wait(700);
  await app.scroll("text:Track 1", 400);
  await app.press("role:button[Drag handle]");
  await app.waitFor("Sheet peeking");
});

test("a long list of options opens at the chosen one", async () => {
  const app = await start();
  for (let again = 0; again < 2; again++) {
    await app.press("Choose a number");
    await app.waitFor("Number 30");
    await app.wait(100);
    // Fails at the top, where there is nothing to scroll back.
    await app.scroll("role:radio[Number 30]", -1000);
    await app.press("role:radio[Number 30]");
    await app.waitFor("Number 30", { state: "gone" });
  }
});

test("a slider is moved along itself, or by a tap, and not by a drag across it", async () => {
  const app = await open("./App.tsx", { reducedMotion: true, height: 2400, width: 412 });
  await app.press("role:tab[Forms]");
  const slider = "label:Monthly budget";
  await app.drag(slider, { x: 6, y: -120 });
  await app.wait(300);
  expect(app.shows("$500")).toBe(true);
  await app.drag(slider, { x: 80, y: 6 });
  await app.waitFor("$700");
  // The first of the page's: a tap near its start.
  await app.press("id:m3e-slider >> nth=0", { position: { x: 40, y: 24 } });
  await app.waitFor("$100");
});
