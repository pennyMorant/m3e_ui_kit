// The kit's navigation, worked in the example app, whose own frame it is.
import { type App, expect, open, test } from "nsh/test";

const start = (options: Parameters<typeof open>[1] = {}): Promise<App> =>
  open("./App.tsx", { platform: "android", colorScheme: "light", reducedMotion: true, height: 2400, ...options });
const selected = (app: App, tab: string) => app.accessibility(`role:tab[${tab}]`)?.selected;
const at = async (page: string): Promise<App> => {
  const app = await start();
  await app.press(`role:tab[${page}]`);
  return app;
};

test("the floating bar opens its selected item to its label", async () => {
  const app = await start();
  const narrow = app.layout("role:tab[Lists]")!.width;
  await app.press("role:tab[Lists]");
  await app.waitUntil(() => selected(app, "Lists") === true);
  expect(app.layout("role:tab[Lists]")!.width).toBeGreaterThan(narrow);
  expect(app.shows("Swipe to delete")).toBe(true);
});

test("dragging the bar's pill chooses what it is let go over", async () => {
  const app = await start();
  await app.dragAndHold("role:tab[Buttons]", { x: 110, y: 0 });
  // Nothing is chosen until then.
  expect(selected(app, "Buttons")).toBe(true);
  await app.wait(200);
  await app.drop();
  await app.waitUntil(() => selected(app, "Buttons") === false);
  expect(selected(app, "Lists") || selected(app, "Forms")).toBe(true);
});

test("a pill held still a little way off goes back; a flick goes one on", async () => {
  const app = await start();
  await app.dragAndHold("role:tab[Buttons]", { x: 20, y: 0 });
  await app.wait(300);
  await app.drop();
  await app.wait(100);
  expect(selected(app, "Buttons")).toBe(true);
  await app.drag("role:tab[Buttons]", { x: 30, y: 0 });
  await app.waitUntil(() => selected(app, "Lists") === true);
});

test("pages keep their state while others show", async () => {
  const app = await start();
  await app.press("role:radio[Q3]");
  await app.press("role:tab[Display]");
  await app.waitFor("No entries yet");
  await app.press("role:tab[Buttons]");
  await app.waitUntil(() => app.accessibility("role:radio[Q3]")?.checked === "true");
});

test("a page slides out and is gone", async () => {
  const app = await start({ reducedMotion: false });
  await app.press("role:tab[Display]");
  await app.waitFor("No entries yet");
  await app.waitFor("Toggle buttons", { state: "gone" });
});

test("a wide window has a rail in place of the bar", async () => {
  const app = await start({ width: 900, height: 900 });
  const buttons = app.layout("role:tab[Buttons]")!;
  const lists = app.layout("role:tab[Lists]")!;
  expect(lists.x).toBe(buttons.x);
  expect(lists.y).toBeGreaterThan(buttons.y);
  await app.setViewport(412, 900);
  await app.waitUntil(() => app.layout("role:tab[Lists]")!.x > app.layout("role:tab[Buttons]")!.x);
});

test("the FAB opens its actions, and closes on one", async () => {
  const app = await start();
  await app.press("role:button[Quick actions]");
  await app.press("role:menuitem[Find]");
  await app.waitFor("role:menuitem[Find]", { state: "gone" });
  expect(app.shows("role:button[Quick actions]")).toBe(true);
});

test("an app bar's actions that don't fit are in its menu", async () => {
  const app = await at("Navigation");
  expect(app.shows("role:button[Do check]")).toBe(true);
  expect(app.shows("role:button[Do add]")).toBe(false);
  await app.press("role:button[More options] >> nth=0");
  await app.press("role:menuitem[Do add]");
  await app.waitFor("Pressed add");
  // Three of 48 fit in 144: two and the menu.
  expect(app.shows("role:button[Do check here]")).toBe(true);
  expect(app.shows("role:button[Do add here]")).toBe(false);
});

test("the modal rail closes on a choice", async () => {
  const app = await at("Navigation");
  await app.press("role:button[Open the rail]");
  await app.waitFor("Places");
  await app.press("role:dialog[Places] >> role:tab[Search]");
  await app.waitFor("Places", { state: "gone" });
  expect(app.accessibility("role:tab[Search]")?.selected).toBe(true);
});

test("tabs select one another", async () => {
  const app = await at("Navigation");
  await app.press("role:tab[Income]");
  await app.waitUntil(() => selected(app, "Income") === true);
  expect(selected(app, "Expenses")).toBe(false);
});

test("a collapsed toolbar keeps its main tools", async () => {
  const app = await at("Navigation");
  expect(app.layout("role:button[Insert]")?.width).toBe(56);
  await app.press("Collapse the toolbar");
  await app.waitFor("role:button[Erase]", { state: "gone" });
  expect(app.shows("role:button[Find]")).toBe(true);
  expect(app.layout("role:button[Insert]")?.width).toBe(80);
});

test("the drag handle moves the split, and a press does too", async () => {
  const app = await at("Navigation");
  const x = () => app.layout("role:button[Resize the panes]")!.x;
  const before = x();
  await app.drag("role:button[Resize the panes]", { x: 60, y: 0 });
  await app.waitUntil(() => x() > before + 30);
  await app.press("role:button[Resize the panes]");
  await app.waitUntil(() => x() === before);
});

test("the flexible app bar is as tall as its title, over the page", async () => {
  const app = await open("./fixtures/Page.tsx", { colorScheme: "light" });
  expect(app.layout("Row 1")!.y).toBeGreaterThan(152);
  await app.scroll("Row 5", 400);
  expect(app.shows("Accounts")).toBe(true);
});

test("in a narrow window the bar cuts its label short, and every item keeps its room", async () => {
  const app = await start({ width: 330 });
  const items = () => pages.map((tab) => app.layout(`role:tab[${tab}]`)!);
  const pages = ["Buttons", "Lists", "Forms", "Navigation", "Display"];
  for (const tab of ["Navigation", "Display"]) {
    await app.press(`role:tab[${tab}]`);
    await app.waitUntil(() => selected(app, tab) === true);
    for (const { width } of items()) expect(width).toBeGreaterThanOrEqual(48);
    expect(items()[0]!.x).toBeGreaterThanOrEqual(0);
    expect(items()[4]!.x + items()[4]!.width).toBeLessThanOrEqual(330);
  }
});
