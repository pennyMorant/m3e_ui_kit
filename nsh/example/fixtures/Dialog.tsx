// A dialog whose action gets a longer name while it is open, over a button whose label wraps and that starts loading.
import { mount, signal, View } from "nsh";
import { Window } from "nsh/desktop";
import { M3EConfirmButton, M3EConfirmDialog } from "m3e-ui-kit";

const label = signal("Yes");
const busy = signal(false);

function App() {
  setTimeout(() => {
    label.set("Delete permanently now");
    busy.set(true);
  }, 1000);
  return (
    <View style={{ width: 200, paddingTop: 80 }}>
      <M3EConfirmButton label="Split this with everyone who was there" loading={busy()} onPress={() => {}} />
      <M3EConfirmDialog
        open
        onOpenChange={() => {}}
        title="Delete?"
        message="It cannot be restored."
        cancelLabel="No"
        confirmLabel={label()}
        onConfirm={() => {}}
      />
    </View>
  );
}

mount(() => <Window id="main">{App}</Window>);
