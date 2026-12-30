// A bar with one badge that counts.
import { mount, Text } from "nsh";
import { Window } from "nsh/desktop";
import { M3EShortNavigationBar } from "m3e-ui-kit";

const icon = (name: string) => (color: string) => <Text style={{ color }}>{name}</Text>;

function App() {
  return (
    <M3EShortNavigationBar
      destinations={[
        { label: "Home", icon: icon("home") },
        { label: "Alerts", icon: icon("bell"), badge: 12 },
      ]}
      index={0}
      onSelect={() => {}}
    />
  );
}

mount(() => <Window id="main">{App}</Window>);
