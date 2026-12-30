// The carousels: their sizes against Compose's, and in the example app.
import { type App, expect, open, test } from "nsh/test";
import { hero, multiBrowse, shownOf, strategyOf, uncontained } from "../src/components/keylines";

const start = async (options: Parameters<typeof open>[1] = {}): Promise<App> => {
  const app = await open("./App.tsx", {
    colorScheme: "light",
    reducedMotion: true,
    locale: "en-US",
    height: 3200,
    ...options,
  });
  await app.press("role:tab[Lists]");
  return app;
};

// What Compose's own code gives (material3 1.5.0): where it is scrolled to,
// the item, how much of it shows, and how far it is moved.
const compose: {
  variant: "multiBrowse" | "hero" | "uncontained";
  space: number;
  spacing: number;
  padding: number;
  width: number;
  count: number;
  size: number;
  at: number[][];
}[] = [
  {
    variant: "multiBrowse",
    space: 380,
    spacing: 8,
    padding: 0,
    width: 186,
    count: 10,
    size: 186.0,
    at: [
      [0.0, 3, 10.0, -282.0],
      [129.33, 0, 68.67, 58.67],
      [129.33, 7, 10.0, -864.0],
      [258.67, 4, 25.33, -231.0],
      [388.0, 1, 10.0, 88.0],
      [388.0, 8, 10.0, -805.8],
      [517.33, 5, 40.67, -180.0],
      [646.67, 2, 10.0, 146.2],
    ],
  },
  {
    variant: "multiBrowse",
    space: 412,
    spacing: 8,
    padding: 16,
    width: 186,
    count: 5,
    size: 178.0,
    at: [
      [0.0, 3, 4.67, -224.67],
      [85.0, 0, 101.23, 38.39],
      [127.5, 2, 134.6, -21.7],
      [170.0, 4, 10.0, -236.4],
      [255.0, 1, 115.68, 31.16],
      [297.5, 3, 122.73, -27.64],
      [382.5, 0, 9.59, 261.32],
      [425.0, 2, 122.95, 25.48],
    ],
  },
  {
    variant: "hero",
    space: 380,
    spacing: 8,
    padding: 0,
    width: 0,
    count: 5,
    size: 284.0,
    at: [
      [0.0, 3, 10.0, -625.0],
      [178.67, 0, 105.33, 89.33],
      [268.0, 2, 60.05, -111.97],
      [357.33, 4, 10.0, -541.8],
      [536.0, 1, 40.0, 122.0],
      [625.33, 3, 114.65, -84.68],
      [804.0, 0, 10.0, 622.2],
      [893.33, 2, 40.0, 187.33],
    ],
  },
  {
    variant: "hero",
    space: 600,
    spacing: 0,
    padding: 16,
    width: 250,
    count: 10,
    size: 250.0,
    at: [
      [0.0, 3, 46.0, -298.0],
      [158.33, 0, 90.83, 82.08],
      [158.33, 7, 9.17, -1030.27],
      [316.67, 4, 28.67, -217.33],
      [475.0, 1, 46.0, 122.0],
      [475.0, 8, 10.0, -972.5],
      [633.33, 5, 39.33, -158.67],
      [791.67, 2, 35.33, 180.67],
    ],
  },
  {
    variant: "uncontained",
    space: 361,
    spacing: 8,
    padding: 0,
    width: 186,
    count: 5,
    size: 194.0,
    at: [
      [0.0, 3, 10.0, -273.8],
      [106.83, 0, 142.7, 25.65],
      [160.25, 2, 155.97, -19.01],
      [213.67, 4, 10.0, -263.3],
      [320.5, 1, 137.1, 28.45],
      [373.92, 3, 166.6, -13.7],
      [480.75, 0, 97.0, 324.38],
      [534.17, 2, 131.49, 31.25],
    ],
  },
];

test("the items are where Compose has them", () => {
  for (const { variant, space, spacing, padding, width, count, size, at } of compose) {
    const lines = {
      multiBrowse: () => multiBrowse(space, spacing, width, count),
      hero: () => hero(space, spacing, width || null, count),
      uncontained: () => uncontained(space, spacing, width),
    }[variant]();
    const strategy = strategyOf(lines, space, spacing, padding, count)!;
    expect(Math.abs(strategy.itemSize - size)).toBeLessThan(0.05);
    for (const [scroll, index, shown, shift] of at) {
      const item = strategy.at(index!, scroll!);
      expect(Math.abs(item.size - shown!)).toBeLessThan(0.1);
      expect(Math.abs(item.shift - shift!)).toBeLessThan(0.1);
    }
  }
});

test("an item's caption fades as it narrows, and stays where all are the same size", () => {
  const browse = strategyOf(multiBrowse(380, 8, 186, 10), 380, 8, 0, 10)!;
  expect(shownOf(browse, browse.itemSize)).toBe(1);
  expect(shownOf(browse, browse.smallest)).toBe(0);
  const same = strategyOf(uncontained(380, 8, 186), 380, 8, 0, 10)!;
  expect(shownOf(same, 186)).toBe(1);
});

test("no room and no items are no carousel", () => {
  expect(strategyOf(multiBrowse(0, 8, 186, 5), 0, 8, 0, 5)).toBe(null);
  expect(strategyOf(hero(380, 8, null, 0), 380, 8, 0, 0)).toBe(null);
});

test("a carousel's items are named and pressed", async () => {
  const app = await start();
  await app.press("role:button[Coast, multiBrowse]");
  await app.waitFor("Album Coast, pressed Coast");
});

test("a carousel stays with its item as its items and its width change", async () => {
  const app = await open("./fixtures/Extras.tsx", {
    colorScheme: "light",
    reducedMotion: true,
    locale: "en-US",
    width: 400,
    height: 900,
  });
  await app.waitFor("Results");
  await app.press("role:button[Back]");
  await app.waitFor("Results", { state: "gone" });
  await app.drag("role:button[Hero 0]", { x: -150, y: 0 });
  await app.waitFor("At 1, pressed none");
  // The second and last of two is at the end: 380 wide, its 332 shows whole.
  await app.press("role:button[Two]");
  await app.waitUntil(() => app.layout("Item 1")!.x === 48);
  await app.press("role:button[None]");
  await app.waitFor("Item 1", { state: "gone" });
  await app.press("role:button[Eight]");
  await app.waitFor("Item 1");
  const wide = app.layout("Item 1")!;
  expect(wide.x).toBe(96 - 48);
  await app.press("role:button[Narrow]");
  await app.waitUntil(() => app.layout("Item 1")!.width === 204);
  expect(app.layout("Item 1")!.x).toBe(48);
});
