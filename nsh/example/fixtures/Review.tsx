// Cases the example app has no page for, from right to left when its button is pressed.
import { mount, signal, Text, View } from "nsh";
import { Window } from "nsh/desktop";
import {
  M3EBottomSheetScaffold,
  M3EButton,
  M3EExpandablePillTile,
  M3EIconBadge,
  M3EModalWideNavigationRail,
  M3ENavBar,
  M3EOptionSheet,
  M3EPressableCard,
  M3ERichTooltip,
  M3ESpringSlideTabStack,
  M3ESwipeToDismissBox,
  M3ETabRow,
} from "m3e-ui-kit";

const icon = (name: string) => (color: string) => <Text style={{ color }}>{name}</Text>;
const months = ["January", "February", "March", "April", "May", "June", "July", "August"];

function App() {
  const rtl = signal(false);
  const did = signal("nothing");
  const month = signal(0);
  const page = signal(0);
  const tip = signal(false);
  const rail = signal(false);
  const currency = signal("USD");
  const choosing = signal(false);
  return (
    <View style={{ flex: 1, direction: rtl() ? "rtl" : "ltr" }}>
      <M3EBottomSheetScaffold
        expanded={false}
        onExpandedChange={() => did.set("asked")}
        sheet={<View style={{ height: 300 }} />}
      >
        <View style={{ gap: 8 }}>
          <M3EButton label="Turn around" onPress={() => rtl.set(!rtl())} />
          <Text>{`Did ${did()}`}</Text>
          <M3ESwipeToDismissBox
            start={{ label: "Archive", icon: icon("start icon"), dismisses: false, onAction: () => did.set("start") }}
            end={{ label: "Delete", icon: icon("end icon"), dismisses: false, onAction: () => did.set("end") }}
          >
            <View style={{ height: 56, backgroundColor: "#ffffff" }}>
              <Text>Row</Text>
            </View>
          </M3ESwipeToDismissBox>
          <M3ETabRow scrollable tabs={months.map((label) => ({ label }))} index={month()} onSelect={month.set} />
          <M3EButton label="Last month" onPress={() => month.set(months.length - 1)} />
          <M3ERichTooltip text="A tip from the app" open={tip()} onOpenChange={tip.set}>
            <Text>Tip here</Text>
          </M3ERichTooltip>
          <M3EButton label="Show the tip" onPress={() => tip.set(true)} />
          <M3EExpandablePillTile
            title="Currency"
            icon={icon("c")}
            choices={["USD", "EUR"].map((value) => ({ value, label: value }))}
            value={currency()}
            onChange={currency.set}
          />
          <M3EPressableCard accessibilityLabel="Short" color="#abc" style={{ height: 24 }} onPress={() => {}} />
          <M3EIconBadge icon={icon("named")} tint="tomato" />
          <M3EButton label="Choose a number" onPress={() => choosing.set(true)} />
          <M3EOptionSheet
            open={choosing()}
            onOpenChange={choosing.set}
            title="A number"
            options={Array.from({ length: 40 }, (_, value) => ({ value, label: `Number ${value}` }))}
            value={30}
            onChange={() => {}}
          />
          <M3EButton label="Open the rail" onPress={() => rail.set(true)} />
          <M3EModalWideNavigationRail
            open={rail()}
            onOpenChange={rail.set}
            accessibilityLabel="Places"
            destinations={[
              { label: "One", icon: icon("1") },
              { label: "Two", icon: icon("2") },
            ]}
            index={page()}
            onSelect={page.set}
          />
          <M3ENavBar
            floatingStyle={{
              containerColor: "#101010",
              indicatorColor: "#ffd54f",
              selectedContentColor: "#201000",
              unselectedContentColor: "#eeeeee",
              elevation: 0,
              minHeight: 72,
              contentPadding: 6,
              itemSpacing: 0,
              enableDrag: false,
              showSelectedLabel: false,
            }}
            destinations={["Home", "Find", "Me"].map((label) => ({ label, icon: icon(label[0]!) }))}
            index={page()}
            onSelect={page.set}
          />
          <View style={{ height: 60 }}>
            <M3ESpringSlideTabStack
              index={page()}
              pages={[() => <Text>First page</Text>, () => <Text>Second page</Text>]}
            />
          </View>
        </View>
      </M3EBottomSheetScaffold>
    </View>
  );
}

mount(() => <Window id="main">{App}</Window>);
