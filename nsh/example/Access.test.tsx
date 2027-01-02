// The example app as people with other settings have it: large text, and a language written from right to left.
import { type App, expect, open, test } from "nsh/test";

const phone = { colorScheme: "light", width: 402, height: 874 } as const;

const at = async (name: string, options: Parameters<typeof open>[1] = {}, entry = "./App.tsx"): Promise<App> => {
  const app = await open(entry, { ...phone, ...options });
  await app.press(`role:tab[${name}]`);
  await app.wait(900);
  return app;
};

test("a language written from right to left turns the app around", async () => {
  const english = await at("Display");
  const arabic = await at("Display", {}, "./fixtures/Arabic.tsx");
  const [left, right] = [english.layout("text:Left")!, arabic.layout("text:Left")!];
  expect(left.x < 100).toBe(true);
  expect(right.x + right.width > phone.width - 100).toBe(true);
  // Set apart from the direction around it, or Android would draw "12%+".
  expect(arabic.shows("\u2068+12%\u2069")).toBe(true);
});

test("large text grows a badge with its number", async () => {
  const app = await open("./fixtures/Badge.tsx", { ...phone, fontScale: 1.8 });
  // The number starts where its badge does: a badge too low for it would leave it out at the top.
  expect(app.layout("text:12")!.y).toBe(app.layout("text:bell")!.y - 2);
});

test("large text puts a row's value under its title, and a row that does nothing is no button", async () => {
  const app = await at("Lists");
  expect(app.layout("text:1.0.0")!.x).toBeGreaterThan(app.layout("text:Version")!.x + 100);
  const large = await at("Lists", { fontScale: 1.8 });
  const [title, value] = [large.layout("text:Version")!, large.layout("text:1.0.0")!];
  expect(value.x).toBe(title.x);
  expect(value.y).toBeGreaterThan(title.y);
  expect(app.accessibility("role:button[Version]")).toBe(null);
});

test("a dialog's buttons stack where a label would wrap, and a loading button keeps its size", async () => {
  const app = await open("./fixtures/Dialog.tsx", phone);
  await app.wait(500);
  const at = (name: string) => app.layout(`role:button[${name}]`)!;
  const idle = at("Split this with everyone who was there");
  expect(idle.height).toBeGreaterThan(52);
  expect(at("Yes").y).toBe(at("No").y);
  await app.waitFor("role:button[Delete permanently now]");
  await app.wait(300);
  const [above, below] = [at("Delete permanently now"), at("No")];
  expect(above.y + above.height <= below.y).toBe(true);
  expect(above.width).toBe(below.width);
  expect(at("Split this with everyone who was there, In progress").height).toBe(idle.height);
});
