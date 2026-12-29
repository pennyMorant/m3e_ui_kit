// The drags that a sheet and its list share, on a phone alone (`--target ios`
// or `android`): headless, a drag scrolls a list that may not scroll.
import { type App, expect, open, test } from "nsh/test";

/** The app on a phone; `null` headless, where alone modules can be faked. */
const start = async (): Promise<App | null> => {
  const headless = await open("./fixtures/Sheet.tsx", { modules: { none: {} } }).then(
    () => true,
    () => false,
  );
  return headless ? null : open("./fixtures/Sheet.tsx", { colorScheme: "light" });
};
/** Where a row is, scrolled or not. */
const y = (app: App, row: string) => app.layout(`text:${row}`)?.y ?? null;

test("a drag up on the list expands the sheet first, and then scrolls", async () => {
  const app = await start();
  if (!app) return;
  await app.waitFor("Sheet peeking");
  await app.drag("text:Track 1", { x: 0, y: -150 });
  await app.waitFor("Sheet expanded");
  await app.wait(700);
  const before = y(app, "Track 5");
  await app.drag("text:Track 5", { x: 0, y: -160 });
  await app.wait(700);
  expect(y(app, "Track 5")!).toBeLessThan(before! - 100);
  // The list's own: the sheet stays.
  await app.drag("text:Track 8", { x: 0, y: 60 });
  await app.wait(700);
  expect(app.shows("Sheet expanded")).toBe(true);
});

test("a drag down at the list's top brings the sheet back", async () => {
  const app = await start();
  if (!app) return;
  await app.drag("text:Track 1", { x: 0, y: -150 });
  await app.waitFor("Sheet expanded");
  await app.wait(700);
  await app.drag("text:Track 2", { x: 0, y: 200 });
  await app.waitFor("Sheet peeking");
  await app.wait(700);
  // Its rows take their presses still.
  await app.press("text:Track 1");
  await app.waitFor("Pressed Track 1");
});
