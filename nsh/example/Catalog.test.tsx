// What the example shows beside the components the other files test: each is used once.
import { type App, expect, open, test } from "nsh/test";

const at = async (page: string, options: Parameters<typeof open>[1] = {}): Promise<App> => {
  const app = await open("./App.tsx", { colorScheme: "light", reducedMotion: true, height: 4800, ...options });
  if (page !== "Buttons") await app.press(`role:tab[${page}]`);
  return app;
};

test("a pill by itself is chosen", async () => {
  const app = await at("Buttons");
  await app.press("role:radio[2026]");
  await app.waitUntil(() => app.accessibility("role:radio[2026]")?.checked === "true");
});

test("the bottom sheet opens, works and closes", async () => {
  const app = await at("Lists");
  await app.press("role:button[Filter the entries]");
  await app.waitFor("What the list shows");
  await app.press("role:switch[Only this month]");
  await app.waitUntil(() => app.accessibility("role:switch[Only this month]")?.checked === "false");
  await app.press("text:Done");
  await app.waitFor("What the list shows", { state: "gone" });
});

test("a day is chosen in the page's own calendar", async () => {
  const app = await at("Forms", { locale: "en-US" });
  await app.press("Show a calendar in the page");
  await app.press("role:button[Wednesday, June 18, 2025]");
  await app.waitFor("In the page: 2025-06-18");
});

test("the pressable card counts its presses", async () => {
  const app = await at("Display");
  await app.press("text:Budget");
  await app.press("text:Budget");
  await app.waitFor("Pressed 2 times");
});

test("the rail widens in its place", async () => {
  const app = await at("Navigation");
  const narrow = app.layout("role:button[Expand the rail]")!;
  await app.press("role:button[Expand the rail]");
  await app.waitFor("role:button[Collapse the rail]");
  expect(app.layout("role:button[Collapse the rail]")!.y).toBe(narrow.y);
  await app.press("role:tab[Sent]");
  await app.waitUntil(() => app.accessibility("role:tab[Sent]")?.selected === true);
});

for (const size of ["Medium", "Large"]) {
  test(`the ${size.toLowerCase()} app bar's page opens over the app and closes`, async () => {
    const app = await at("Navigation");
    await app.press(`role:button[${size}]`);
    await app.waitFor("Message 1");
    await app.press("role:button[Back] >> nth=1");
    await app.waitFor("Message 1", { state: "gone" });
  });
}

test("Android's back closes the flexible app bar's page, not the app", async () => {
  const app = await at("Navigation", { platform: "android" });
  await app.press("role:button[Large]");
  await app.waitFor("Message 1");
  await app.back();
  await app.waitFor("Message 1", { state: "gone" });
  expect(app.shows("Flexible app bars")).toBe(true);
});

test("a button at a field's end clears it", async () => {
  const app = await at("Forms", { width: 412 });
  await app.type("label:Note", "Fuel");
  await app.press("role:button[Clear the note]");
  await app.waitFor("role:button[Clear the note]", { state: "gone" });
});

test("a scrolling segmented control keeps its labels whole and changes the choice", async () => {
  const app = await at("Forms", { width: 412 });
  const last = app.layout("role:tab[Gift card]")!;
  expect(last.x + last.width).toBeGreaterThan(412);
  await app.press("role:tab[Debit card]");
  await app.waitUntil(() => app.accessibility("role:tab[Debit card]")?.selected === true);
});
