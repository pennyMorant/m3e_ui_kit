// The navigation components that the app's own frame does not show.
import { signal, View } from "nsh";
import {
  animateM3ERail,
  animateM3EToolbar,
  type M3EAppBarAction,
  M3EAppBarActions,
  M3EButton,
  type M3EDestination,
  M3EFloatingToolbar,
  M3EIcon,
  M3EIconButton,
  type M3EIconName,
  M3EModalWideNavigationRail,
  M3ESecondaryAppBar,
  M3EShortNavigationBar,
  M3ETabRow,
  M3EText,
  M3ETopAppBar,
  M3EVerticalDragHandle,
  M3EWideNavigationRail,
  m3eColors,
} from "m3e-ui-kit";
import { flexible } from "./Flexible";
import { Section } from "./Section";

const icon = (name: M3EIconName) => (color: string) => <M3EIcon name={name} color={color} />;
const places: M3EDestination[] = [
  { label: "Home", icon: icon("inbox") },
  { label: "Search", icon: icon("search"), badge: 3 },
  { label: "Alerts", icon: icon("errorOutline"), badge: true },
];
const boxes: M3EDestination[] = [
  { label: "Received", icon: icon("inbox") },
  { label: "Sent", icon: icon("check"), badge: 3 },
  { label: "Junk", icon: icon("errorOutline") },
];

export function Navigation() {
  const primary = signal(0);
  const secondary = signal(1);
  const place = signal(0);
  const railOpen = signal(false);
  const railWide = signal(false);
  const box = signal(0);
  const toolbarOpen = signal(true);
  const split = signal(120);
  let from = 120;
  const pressed = signal("nothing");
  const actions: M3EAppBarAction[] = (["search", "check", "add", "close"] as const).map((name) => ({
    label: `Do ${name}`,
    icon: icon(name),
    onPress: () => pressed.set(name),
  }));
  return (
    <>
      <Section title="App bars">
        <M3ETopAppBar
          inset={false}
          title="Entries"
          subtitle={`Pressed ${pressed()}`}
          actions={actions}
          navigationIcon={
            <M3EIconButton accessibilityLabel="Open the rail" icon={icon("menu")} onPress={() => railOpen.set(true)} />
          }
        />
        <M3ESecondaryAppBar inset={false} title="An entry" onBack={() => pressed.set("back")} />
        <View style={{ width: 144, flexDirection: "row" }}>
          <M3EAppBarActions actions={actions.map((action) => ({ ...action, label: `${action.label} here` }))} />
        </View>
      </Section>
      <Section title="Flexible app bars">
        <View style={{ flexDirection: "row", gap: 8 }}>
          <M3EButton variant="tonal" label="Medium" onPress={() => flexible.set("medium")} />
          <M3EButton variant="tonal" label="Large" onPress={() => flexible.set("large")} />
        </View>
      </Section>
      <Section title="Tabs">
        <M3ETabRow
          accessibilityLabel="Kind"
          index={primary()}
          onSelect={primary.set}
          tabs={["Expenses", "Income", "Transfers"].map((label) => ({ label }))}
        />
        <M3ETabRow
          accessibilityLabel="Month"
          secondary
          scrollable
          index={secondary()}
          onSelect={secondary.set}
          tabs={["January", "February", "March", "April", "May"].map((label) => ({ label }))}
        />
      </Section>
      <Section title="Material's short bar">
        <M3EShortNavigationBar destinations={places} index={place()} onSelect={place.set} />
      </Section>
      <Section title="Navigation rail">
        <View style={{ flexDirection: "row", height: 360, borderRadius: 16, overflow: "hidden" }}>
          <M3EWideNavigationRail
            expanded={railWide()}
            header={
              <M3EIconButton
                accessibilityLabel={railWide() ? "Collapse the rail" : "Expand the rail"}
                icon={icon("menu")}
                onPress={() => {
                  animateM3ERail();
                  railWide.update((wide) => !wide);
                }}
              />
            }
            destinations={boxes}
            index={box()}
            onSelect={box.set}
          />
        </View>
      </Section>
      <Section title="Floating toolbar">
        <M3EFloatingToolbar
          accessibilityLabel="Text tools"
          expanded={toolbarOpen()}
          items={[
            { label: "Find", icon: icon("search"), onPress: () => {} },
            { label: "Done", icon: icon("check"), selected: true, onPress: () => {} },
            { label: "Erase", icon: icon("close"), secondary: true, onPress: () => {} },
          ]}
          fab={{ label: "Insert", icon: icon("add"), onPress: () => {} }}
        />
        <M3EFloatingToolbar
          accessibilityLabel="More tools"
          vibrant
          items={[
            { label: "Find again", icon: icon("search"), onPress: () => {} },
            { label: "Done again", icon: icon("check"), selected: true, onPress: () => {} },
          ]}
        />
        <M3EButton
          variant="tonal"
          label={toolbarOpen() ? "Collapse the toolbar" : "Expand the toolbar"}
          onPress={() => {
            animateM3EToolbar();
            toolbarOpen.update((open) => !open);
          }}
        />
      </Section>
      <Section title="Drag handle">
        <View style={{ flexDirection: "row", height: 96 }}>
          <View style={{ width: split(), borderRadius: 16, backgroundColor: m3eColors().surfaceContainer }} />
          <M3EVerticalDragHandle
            accessibilityLabel="Resize the panes"
            onDragStart={() => (from = split())}
            onDrag={(distance) => split.set(Math.min(240, Math.max(60, from + distance)))}
            onPress={() => split.set(split() === 120 ? 200 : 120)}
          />
          <View style={{ flex: 1, borderRadius: 16, backgroundColor: m3eColors().surfaceContainer }} />
        </View>
      </Section>
      <M3EModalWideNavigationRail
        open={railOpen()}
        onOpenChange={railOpen.set}
        accessibilityLabel="Places"
        header={<M3EText role="sectionTitle">Places</M3EText>}
        destinations={places}
        index={place()}
        onSelect={place.set}
      />
    </>
  );
}
