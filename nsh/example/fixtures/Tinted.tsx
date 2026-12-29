// Controls whose icon is a text, whose colour a test can read.
import { mount, signal, Text, View } from "nsh";
import { Window } from "nsh/desktop";
import { M3EButton, M3EListItem, M3ESplitButton, M3EToggleButton } from "m3e-ui-kit";

const icon = (name: string) => (color: string) => <Text style={{ color }}>{name}</Text>;

function App() {
  const on = signal(false);
  return (
    <View style={{ gap: 8 }}>
      <M3EButton label="Button" icon={icon("a")} onPress={() => {}} />
      <M3ESplitButton label="Split" icon={icon("b")} menuLabel="More" menu={[]} onPress={() => {}} />
      <M3EToggleButton label="Toggle" icon={icon("c")} on={on()} onChange={on.set} />
      <M3EListItem title="Item" leading={icon("d")} selected={on()} onPress={() => on.set(true)} />
    </View>
  );
}

mount(() => <Window id="main">{App}</Window>);
