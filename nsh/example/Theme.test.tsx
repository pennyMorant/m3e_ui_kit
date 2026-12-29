// The kit's colours from Android's.
import { expect, test } from "nsh/test";
import { dynamicScheme } from "../src/theme/dynamic";
import { systemSchemes } from "./fixtures/system";

const apart = (a: string, b: string): number =>
  Math.max(
    ...[1, 3, 5].map((at) =>
      Math.abs(Number.parseInt(a.slice(at, at + 2), 16) - Number.parseInt(b.slice(at, at + 2), 16)),
    ),
  );

for (const [name, system] of Object.entries(systemSchemes)) {
  test(`the dynamic scheme of #${name} is the system's, from either appearance`, async () => {
    for (const accent of system.accent) {
      const scheme = dynamicScheme(accent);
      for (const appearance of ["light", "dark"] as const) {
        for (const [role, color] of Object.entries(system[appearance])) {
          const mine = scheme[appearance][role as keyof typeof scheme.light];
          // An accent of 8 bits a channel does not say its hue exactly.
          expect(`${role} ${apart(mine, color) <= 2}`).toBe(`${role} true`);
        }
      }
    }
  });
}

test("a phone without colour gets none", async () => {
  const { light } = dynamicScheme("#5e5e5e");
  for (const color of [light.primary, light.secondary, light.tertiary, light.surface]) {
    expect(apart(`#${color.slice(1, 3).repeat(3)}`, color) <= 1).toBe(true);
  }
});
