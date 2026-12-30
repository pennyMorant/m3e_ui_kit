// The carousel and the search on a page that changes under them.
import { mount, signal, View } from "nsh";
import { Window } from "nsh/desktop";
import { M3EButton, M3ECarousel, M3ESearchView, M3EText, m3eColors } from "m3e-ui-kit";

function App() {
  const count = signal(8);
  const wide = signal(true);
  const rtl = signal(false);
  const index = signal(0);
  const pressed = signal("none");
  const open = signal(true);
  const query = signal("");
  return (
    <View style={{ flex: 1, gap: 12, direction: rtl() ? "rtl" : "ltr", backgroundColor: m3eColors().surface }}>
      <M3ESearchView open={open()} onOpenChange={open.set} query={query()} onChange={query.set}>
        <M3EText>Results</M3EText>
      </M3ESearchView>
      <View style={{ width: wide() ? 380 : 300 }}>
        <M3ECarousel
          variant="hero"
          accessibilityLabel="Heroes"
          count={count()}
          height={120}
          itemLabel={(at) => `Hero ${at}`}
          onIndexChange={index.set}
          onPress={(at) => pressed.set(`hero ${at}`)}
          item={(at) => <M3EText>{`Item ${at}`}</M3EText>}
        />
      </View>
      <M3EText>{`At ${index()}, pressed ${pressed()}`}</M3EText>
      <M3EButton label="None" onPress={() => count.set(0)} />
      <M3EButton label="Two" onPress={() => count.set(2)} />
      <M3EButton label="Eight" onPress={() => count.set(8)} />
      <M3EButton label="Narrow" onPress={() => wide.set(!wide())} />
      <M3EButton label="Turn around" onPress={() => rtl.set(!rtl())} />
      <M3EButton
        label="Open, close and open"
        onPress={() => {
          open.set(true);
          setTimeout(() => open.set(false), 700);
          setTimeout(() => open.set(true), 800);
        }}
      />
    </View>
  );
}

mount(() => <Window id="main">{App}</Window>);
