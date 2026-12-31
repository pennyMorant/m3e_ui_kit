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
