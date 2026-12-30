// Figures, progress, and what a page shows in place of its content.
import { signal, View } from "nsh";
import {
  M3ECard,
  M3EButton,
  M3ECapsuleBarChart,
  M3ECircularWavyProgress,
  M3ECurrencyText,
  M3EEmptyStateCard,
  M3EErrorStateCard,
  M3EExpressiveBadge,
  type M3EExpressiveShape,
  M3EIcon,
  M3EInlineErrorCard,
  M3ELinearProgress,
  M3ELinearWavyProgress,
  M3ELoadingIndicator,
  M3EPageSkeleton,
  M3ERingProgress,
  M3EStaggeredEntrance,
  M3EStatBentoCard,
  M3EText,
} from "m3e-ui-kit";
import { Cards } from "./Cards";
import { Section } from "./Section";

const months = [120, 340, 260, 90, 410, 300].map((value, index) => ({
  label: ["Jan", "Feb", "Mar", "Apr", "May", "Jun"][index]!,
  value,
  formatted: `$${value}.00`,
}));
const shapes: M3EExpressiveShape[] = [
  "scallopedCookie",
  "clover",
  "softHexagon",
  "sunny",
  "heart",
  "gem",
  "scallopedStamp",
  "ticketNotch",
  "beveledOctagon",
  "flatBaseArch",
];

export function Display() {
  const month = signal(4);
  const progress = signal(0.6);
  const taps = signal(0);
  return (
    <>
      <View style={{ flexDirection: "row", gap: 12 }}>
        <Each of={[0, 1]}>
          {(index) => (
            <View style={{ flex: 1 }}>
              <M3EStaggeredEntrance index={index()}>
                <M3EStatBentoCard
                  label={index() ? "Spent" : "Left"}
                  value={index() ? "$1,284.50" : "$715.25"}
                  tone={index() ? "neutral" : "primary"}
                  trend={index() ? "+12%" : "-4%"}
                  negativeTrend={index() === 1}
                  icon={(color) => <M3EIcon name="inbox" size={22} color={color} />}
                  onPress={() => taps.update((count) => count + 1)}
                />
              </M3EStaggeredEntrance>
            </View>
          )}
        </Each>
      </View>
      <M3ECapsuleBarChart accessibilityLabel="Month" data={months} index={month()} onSelect={month.set} />
      <Section title="Cards">
        <View style={{ flexDirection: "row", flexWrap: "wrap", gap: 8 }}>
          <M3ECard style={{ flexGrow: 1, padding: 16 }}>
            <M3EText role="listTitle">Filled</M3EText>
          </M3ECard>
          <M3ECard variant="elevated" onPress={() => {}} style={{ flexGrow: 1, padding: 16 }}>
            <M3EText role="listTitle">Elevated</M3EText>
          </M3ECard>
          <M3ECard variant="outlined" onPress={() => {}} style={{ flexGrow: 1, padding: 16 }}>
            <M3EText role="listTitle">Outlined</M3EText>
          </M3ECard>
        </View>
      </Section>
      <Cards />
      <Section title="Progress">
        <M3ELinearProgress accessibilityLabel="Budget used" progress={progress()} />
        <M3ELinearWavyProgress accessibilityLabel="Download" progress={progress()} />
        <M3ELinearWavyProgress accessibilityLabel="Connecting" />
        <View style={{ flexDirection: "row", flexWrap: "wrap", alignItems: "center", gap: 20 }}>
          <M3ERingProgress accessibilityLabel="Savings" progress={progress()} size={120} strokeWidth={20}>
            <M3EText role="compactMetric">{`${Math.round(progress() * 100)}%`}</M3EText>
          </M3ERingProgress>
          <M3ECircularWavyProgress accessibilityLabel="Upload" progress={progress()} />
          <M3ECircularWavyProgress accessibilityLabel="Working" />
          <M3ELoadingIndicator accessibilityLabel="Loading" />
          <M3ELoadingIndicator contained accessibilityLabel="Loading more" />
        </View>
        <M3EButton
          variant="tonal"
          label="More progress"
          onPress={() => progress.update((value) => (value >= 1 ? 0 : Math.min(1, value + 0.2)))}
        />
      </Section>
      <Section title="Amounts and shapes">
        <M3ECurrencyText role="heroMetric" formatted={`$${1000 + taps()}.75`} />
        <View style={{ flexDirection: "row", flexWrap: "wrap", gap: 12 }}>
          <Each of={shapes}>
            {(shape) => (
              <M3EExpressiveBadge
                shape={shape()}
                size={56}
                pulseKey={taps()}
                icon={(color) => <M3EIcon name="check" color={color} />}
              />
            )}
          </Each>
        </View>
      </Section>
      <Section title="States">
        <M3EEmptyStateCard
          title="No entries yet"
          message="What you add shows here."
          actionLabel="Add one"
          onAction={() => {}}
        />
        <M3EErrorStateCard title="Couldn't sync" message="Check the connection and try again." onRetry={() => {}} />
        <M3EInlineErrorCard message="The rates are out of date." onRetry={() => {}} />
        <M3EPageSkeleton accessibilityLabel="Loading the page" />
      </Section>
    </>
  );
}
