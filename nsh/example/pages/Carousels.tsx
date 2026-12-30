import { signal, View } from "nsh";
import { M3EButton, M3ECarousel, M3EText, m3eColors } from "m3e-ui-kit";
import { Section } from "./Section";

const albums = ["Coast", "Forest", "Desert", "Glacier", "Canyon", "Meadow", "Harbour", "Dunes"];

export function Carousels() {
  const album = signal(0);
  const pressed = signal("none");
  const cover = (index: number) => {
    const c = m3eColors();
    return [
      { container: c.primaryContainer, content: c.onPrimaryContainer },
      { container: c.tertiaryContainer, content: c.onTertiaryContainer },
      { container: c.secondaryContainer, content: c.onSecondaryContainer },
      { container: c.surfaceContainerHighest, content: c.onSurface },
    ][index % 4]!;
  };
  return (
    <Section title="Carousels">
      <View style={{ flexDirection: "row", alignItems: "center", gap: 12 }}>
        <M3EButton variant="tonal" label="First album" onPress={() => album.set(0)} />
        <M3EText style={{ flexShrink: 1 }}>{`Album ${albums[album()]!}, pressed ${pressed()}`}</M3EText>
      </View>
      <Each of={["multiBrowse", "hero", "uncontained"] as const}>
        {(variant) => (
          <M3ECarousel
            variant={variant()}
            accessibilityLabel={`Albums, ${variant()}`}
            count={albums.length}
            height={variant() === "hero" ? 200 : 160}
            index={variant() === "multiBrowse" ? album() : undefined}
            onIndexChange={variant() === "multiBrowse" ? album.set : undefined}
            itemLabel={(index) => `${albums[index]!}, ${variant()}`}
            onPress={(index) => pressed.set(albums[index]!)}
            item={(index, mask) => (
              <View
                style={{ flex: 1, justifyContent: "flex-end", padding: 16, backgroundColor: cover(index).container }}
              >
                <View style={{ opacity: mask.shown(), translate: [mask.inset(), 0] }}>
                  <M3EText role="cardTitle" lines={1} color={cover(index).content}>
                    {albums[index]!}
                  </M3EText>
                </View>
              </View>
            )}
          />
        )}
      </Each>
    </Section>
  );
}
