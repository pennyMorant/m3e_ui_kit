// A sheet that stays, with a list longer than itself.
import { mount, Scroll, signal, Text, View } from "nsh";
import { Window } from "nsh/desktop";
import { M3EBottomSheetScaffold, M3EListItem } from "m3e-ui-kit";

function App() {
  const expanded = signal(false);
  const pressed = signal("none");
  return (
    <M3EBottomSheetScaffold
      expanded={expanded()}
      onExpandedChange={expanded.set}
      peekHeight={200}
      sheet={(list) => (
        <Scroll {...list}>
          <Each of={Array.from({ length: 40 }, (_, index) => `Track ${index + 1}`)}>
            {(track) => <M3EListItem title={track()} onPress={() => pressed.set(track())} />}
          </Each>
        </Scroll>
      )}
    >
      <View style={{ paddingTop: 80, paddingHorizontal: 16 }}>
        <Text>{expanded() ? "Sheet expanded" : "Sheet peeking"}</Text>
        <Text>{`Pressed ${pressed()}`}</Text>
      </View>
    </M3EBottomSheetScaffold>
  );
}

mount(() => <Window id="main">{App}</Window>);
