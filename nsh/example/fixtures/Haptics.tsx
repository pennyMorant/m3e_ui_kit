// Two pressable cards, one without its haptic, with the haptics they play counted.
import { mount, signal, Text, View } from "nsh";
import { Window } from "nsh/desktop";
import { Haptics } from "nsh/mobile";
import { M3EHaptics, M3EPressableCard, M3EToggleRow } from "m3e-ui-kit";

function App() {
  const played = signal(0);
  const pressed = signal(0);
  const enabled = signal(true);
  Haptics.selection = () => played.update((count) => count + 1);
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
      <Text>{`played ${played()}, pressed ${pressed()}`}</Text>
    </View>
  );
}

mount(() => <Window id="main">{App}</Window>);
