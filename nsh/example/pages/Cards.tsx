// What a page puts its content on and beside: cards, badges, shapes, placeholders.
import { signal, View } from "nsh";
import {
  M3EAppLoadingScreen,
  M3EDashedVerticalLine,
  M3EIcon,
  M3EIconBadge,
  M3EPressableCard,
  M3EPulseBox,
  M3EShape,
  M3EText,
  m3eColors,
} from "m3e-ui-kit";
import { Section } from "./Section";

export function Cards() {
  const presses = signal(0);
  return (
    <Section title="More cards">
      <M3EPressableCard style={{ padding: 16 }} onPress={() => presses.update((count) => count + 1)}>
        <M3EText role="cardTitle">Budget</M3EText>
        <M3EText role="supporting">{`Pressed ${presses()} times`}</M3EText>
      </M3EPressableCard>
      <View style={{ flexDirection: "row", gap: 12 }}>
        <M3EIconBadge tint={m3eColors().primary} icon={(color) => <M3EIcon name="inbox" color={color} />} />
        <M3EIconBadge tint={m3eColors().tertiary} icon={(color) => <M3EIcon name="search" color={color} />} />
        <M3EIconBadge tint={m3eColors().error} icon={(color) => <M3EIcon name="errorOutline" color={color} />} />
      </View>
      <View style={{ height: 72, flexDirection: "row", alignItems: "center" }}>
        <M3EShape shape="ticketNotch" color={m3eColors().tertiaryContainer} />
        <View style={{ flex: 1, alignItems: "center" }}>
          <M3EText color={m3eColors().onTertiaryContainer}>Ticket</M3EText>
        </View>
        <M3EDashedVerticalLine color={m3eColors().onTertiaryContainer} />
        <View style={{ flex: 1, alignItems: "center" }}>
          <M3EText color={m3eColors().onTertiaryContainer}>Gate 7</M3EText>
        </View>
      </View>
      <M3EPulseBox height={72} />
      <View style={{ height: 240, borderRadius: 24, overflow: "hidden" }}>
        <M3EAppLoadingScreen
          accessibilityLabel="Starting the app"
          icon={(color) => <M3EIcon name="inbox" size={32} color={color} />}
        />
      </View>
    </Section>
  );
}
