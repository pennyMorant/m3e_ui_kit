// The example app worked as on a phone, whose screen has the size it has: also with `--target ios` and `--target android`.
import { type App, expect, open, test } from "nsh/test";

const start = (options: Parameters<typeof open>[1] = {}): Promise<App> =>
  open("./App.tsx", { colorScheme: "light", locale: "en-US", ...options });

/** Scrolls the page until `selector` is clear of the bars at its top and bottom, and of the FAB. */
async function reach(app: App, selector: string, page: string): Promise<void> {
  const fab = app.layout("role:button[Quick actions]")!.y;
  for (let turn = 0; turn < 24; turn++) {
    const at = app.layout(selector);
    const middle = at ? at.y + at.height / 2 : Number.POSITIVE_INFINITY;
    if (middle > 160 && middle < fab - 8) return;
    // To the middle of what is clear, at most half a screen at once.
    await app.scroll(page, Math.max(-400, Math.min(400, middle - (160 + fab) / 2)));
  }
  throw new Error(`${selector} is not within reach`);
}

const at = async (name: string): Promise<App> => {
  const app = await start();
  await app.press(`role:tab[${name}]`);
  await app.wait(900);
  return app;
};

test("buttons, a menu and a message", async () => {
  const app = await start();
  await app.press("role:button[Filled toggle]");
  await app.waitUntil(() => app.accessibility("role:button[Filled toggle]")?.pressed === "true");
  await reach(app, "role:button[Options]", "text:Buttons");
  await app.press("role:button[Options]");
  await app.waitFor("Show totals");
  await app.press("Amount");
  await app.waitFor("Show totals", { state: "gone" });
  await reach(app, "Show a snack bar", "text:Buttons");
  await app.press("Show a snack bar");
  await app.waitFor("role:button[Undo]");
  await app.press("role:button[Undo]");
  await app.waitFor("action");
});

test("rows, a sheet and a swipe", async () => {
  const app = await at("Lists");
  await app.press("Daily reminder");
  await app.waitUntil(() => app.accessibility("role:switch")?.checked === "false");
  await app.press("Sort by");
  await app.waitFor("How the entries are ordered");
  await app.wait(600);
  await app.press("role:radio[Amount]");
  await app.waitFor("How the entries are ordered", { state: "gone" });
});

test("a swipe and the staying sheet", async () => {
  const app = await at("Lists");
  await reach(app, "text:Lunch", "text:Rows");
  await app.drag("text:Lunch", { x: -200, y: 0 });
  await app.waitFor("text:Lunch", { state: "gone" });
  await reach(app, "role:button[Drag handle]", "text:Rows");
  await app.press("role:button[Drag handle]");
  await app.waitUntil(() => app.accessibility("role:button[Drag handle]")?.expanded === true);
});

test("a form", async () => {
  const app = await at("Forms");
  await app.type("label:Search...", "tea");
  await app.press("role:button[Clear]");
  await app.waitUntil(() => app.value("label:Search...") === "");
  await reach(app, "label:Monthly budget", "text:New entry");
  await app.drag("label:Monthly budget", { x: 60, y: 0 });
  await app.waitFor("$500", { state: "gone" });
});

test("the frame's own navigation", async () => {
  const app = await start();
  await app.drag("role:tab[Buttons]", { x: 110, y: 0 });
  await app.waitUntil(() => app.accessibility("role:tab[Buttons]")?.selected === false);
  await app.wait(900);
  await app.press("role:button[Quick actions]");
  await app.wait(600);
  await app.press("role:menuitem[Find]");
  await app.waitFor("role:menuitem[Find]", { state: "gone" });
  await app.press("role:tab[Navigation]");
  await app.wait(900);
  await app.press("role:button[Open the rail]");
  await app.waitFor("Places");
  await app.wait(600);
  await app.press("role:dialog[Places] >> role:tab[Search]");
  await app.waitFor("Places", { state: "gone" });
});

test("figures", async () => {
  const app = await at("Display");
  await app.press("role:radio[Feb, $340.00]");
  await app.waitFor("$340.00");
});

// By itself: each step waits long on a page whose progress never rests.
test("progress", async () => {
  const app = await at("Display");
  await reach(app, "More progress", "text:Cards");
  await app.press("More progress");
  await app.waitFor("80%");
});

test("a date and a time", async () => {
  const app = await at("Forms");
  await reach(app, "text:Due", "text:Save entry");
  await app.press("text:Due");
  await app.waitFor("role:button[OK]");
  // A flick goes a month back.
  await app.drag("role:button[Wednesday, December 16, 2026]", { x: 120, y: 0 });
  await app.waitFor("role:button[Sunday, November 15, 2026]");
  await app.wait(600);
  await app.press("role:button[Sunday, November 15, 2026]");
  await app.press("role:button[OK]");
  await app.waitFor("2026-11-15");
  await reach(app, "text:Reminder at", "text:Save entry");
  await app.press("text:Reminder at");
  await app.waitFor("Select Time");
  await app.wait(600);
  // From the middle to the right: three, in the afternoon as it was, and on to the minutes.
  await app.drag("label:Select hour", { x: 100, y: 0 });
  await app.waitFor("label:Select minutes");
  await app.press("role:button[OK]");
  await app.waitFor("15:30");
});

test("a carousel goes to the next item, and back when told to", async () => {
  const app = await at("Lists");
  await reach(app, "role:button[Coast, multiBrowse]", "text:Rows");
  await app.drag("role:button[Coast, multiBrowse]", { x: -120, y: 0 });
  await app.waitFor("Album Forest, pressed none");
  await reach(app, "First album", "text:Rows");
  await app.press("First album");
  await app.waitFor("Album Coast, pressed none");
});

test("a search from its bar", async () => {
  const app = await at("Forms");
  await app.press("role:search[Search places]");
  await app.waitFor("Vienna");
  await app.wait(900);
  await app.type("role:dialog[Search places] >> label:Search places", "ber");
  await app.waitFor("Vienna", { state: "gone" });
  await app.press("role:button[Berlin]");
  await app.waitFor("Bern", { state: "gone" });
  await app.waitFor("role:search[Search places, Berlin]");
});

test("a date that is typed", async () => {
  const app = await at("Forms");
  await reach(app, "text:Due", "text:Save entry");
  await app.press("text:Due");
  await app.waitFor("role:button[Switch to text input mode]");
  await app.wait(400);
  await app.press("role:button[Switch to text input mode]");
  await app.waitFor("label:Date");
  await app.clear("label:Date");
  for (const digits of ["01", "1", "52", "027"]) await app.type("label:Date", digits);
  await app.waitFor("Jan 15, 2027");
  expect(app.value("label:Date")).toBe("01/15/2027");
  await app.press("role:button[OK]");
  await app.waitFor("2027-01-15");
});
