// The kit's haptics: a card's own switch, and the one for the whole kit.
import { open, test } from "nsh/test";

test("a card without its haptic, and a kit without any", async () => {
  const app = await open("./fixtures/Haptics.tsx", { platform: "ios", reducedMotion: true });
  await app.press("With");
  await app.waitFor("played 1, pressed 1");
  // Past the time in which a second haptic is dropped anyway.
  await app.wait(100);
  await app.press("Without");
  await app.waitFor("played 1, pressed 2");
  await app.press("role:switch[Haptics]");
  await app.wait(100);
  await app.press("With");
  await app.waitFor("played 0, pressed 3");
});

test("a tile's row and a choice each play one, the choice it has does not", async () => {
  const app = await open("./fixtures/Haptics.tsx", { platform: "ios", reducedMotion: true });
  await app.press("Loud");
  await app.waitFor("played 1, pressed 0");
  await app.wait(100);
  await app.press("role:radio[Alpha]");
  await app.waitFor("role:radio[Alpha]", { state: "gone" });
  await app.waitFor("played 1, pressed 0");
  await app.press("Loud");
  await app.waitFor("played 2, pressed 0");
  await app.wait(100);
  await app.press("role:radio[Beta]");
  await app.waitFor("played 3, pressed 0");
});

test("a tile without its haptics plays none", async () => {
  const app = await open("./fixtures/Haptics.tsx", { platform: "ios", reducedMotion: true });
  await app.press("Quiet");
  await app.wait(100);
  await app.press("role:radio[Beta]");
  await app.waitFor("role:radio[Beta]", { state: "gone" });
  await app.waitFor("played 0, pressed 0");
});

test("Material's components play none, the kit's own do", async () => {
  const app = await open("./fixtures/Haptics.tsx", { platform: "ios" });
  await app.press("Button");
  await app.press("Icon");
  await app.press("Item");
  await app.waitFor("played 0, pressed 3");
  await app.press("Confirm");
  await app.waitFor("played 1, pressed 4");
});
