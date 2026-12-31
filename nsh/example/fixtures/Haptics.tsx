// Pressable cards and choice tiles, with and without their haptics, and how many haptics have played.
import { mount, signal, Text, View } from "nsh";
import { Window } from "nsh/desktop";
import { Haptics } from "nsh/mobile";
import {
  M3EButton,
  M3EConfirmButton,
  M3EExpandablePillTile,
  M3EHaptics,
  M3EIconButton,
  M3EListItem,
  M3EPressableCard,
  M3EToggleRow,
} from "m3e-ui-kit";

function App() {
  const played = signal(0);
  const pressed = signal(0);
  const enabled = signal(true);
  Haptics.selection = () => played.update((count) => count + 1);
  Haptics.impact = () => played.update((count) => count + 1);
  const choice = signal("a");
  const choices = [
    { value: "a", label: "Alpha" },
    { value: "b", label: "Beta" },
  ];
  const press = () => pressed.update((count) => count + 1);
  return (
    <View>
      <M3EToggleRow
        title="Haptics"
        checked={enabled()}
        onChange={(on) => {
          M3EHaptics.enabled = on;
          enabled.set(on);
          played.set(0);
        }}
      />
      <M3EPressableCard onPress={press}>
        <Text>With</Text>
      </M3EPressableCard>
      <M3EPressableCard enableHaptics={false} style={{ padding: 16 }} onPress={press}>
        <Text>Without</Text>
      </M3EPressableCard>
      <M3EExpandablePillTile
        title="Loud"
        icon={() => <View />}
        choices={choices}
        value={choice()}
        onChange={choice.set}
      />
      <M3EExpandablePillTile
        title="Quiet"
        icon={() => <View />}
        choices={choices}
        value={choice()}
        onChange={choice.set}
        enableHaptics={false}
      />
      <M3EButton label="Button" onPress={press} />
      <M3EIconButton accessibilityLabel="Icon" icon={() => <View />} onPress={press} />
      <M3EListItem title="Item" onPress={press} />
      <M3EConfirmButton label="Confirm" onPress={press} />
      <Text>{`played ${played()}, pressed ${pressed()}`}</Text>
    </View>
  );
}

mount(() => <Window id="main">{App}</Window>);
