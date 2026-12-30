// Every component of the kit, a page for each kind, in the kit's own frame: the NSH counterpart of the other kits' samples.
import { type JSX, mount, safeArea, Scroll, signal, View } from "nsh";
import { Window } from "nsh/desktop";
import {
  M3EExpandableFab,
  M3EIcon,
  type M3EIconName,
  M3ENavigationSuiteScaffold,
  M3EShellAppBar,
  M3ESnackBarHost,
  M3ESpringSlideTabStack,
} from "m3e-ui-kit";
import { Buttons } from "./pages/Buttons";
import { Display } from "./pages/Display";
import { FlexiblePage } from "./pages/Flexible";
import { Forms } from "./pages/Forms";
import { Lists } from "./pages/Lists";
import { Navigation } from "./pages/Navigation";

const pages: { label: string; icon: M3EIconName; page: () => JSX.Element }[] = [
  { label: "Buttons", icon: "add", page: () => <Buttons /> },
  { label: "Lists", icon: "menu", page: () => <Lists /> },
  { label: "Forms", icon: "check", page: () => <Forms /> },
  { label: "Navigation", icon: "chevronRight", page: () => <Navigation /> },
  { label: "Display", icon: "inbox", page: () => <Display /> },
];

export function App() {
  const index = signal(0);
  const open = signal(false);
  return (
    <M3ESnackBarHost>
      <M3ENavigationSuiteScaffold
        destinations={pages.map(({ label, icon }) => ({
          label,
          icon: (color) => <M3EIcon name={icon} color={color} />,
        }))}
        index={index()}
        onSelect={index.set}
      >
        <M3EShellAppBar title={pages[index()]!.label} />
        <M3ESpringSlideTabStack
          index={index()}
          pages={pages.map(({ page }) => () => (
            <Scroll style={{ flex: 1 }} keyboardShouldPersistTaps="handled">
              <View style={{ padding: 16, paddingBottom: 112 + safeArea().bottom, gap: 20 }}>{page()}</View>
            </Scroll>
          ))}
        />
        <View style={{ position: "absolute", end: 16, bottom: 96 + safeArea().bottom }}>
          <M3EExpandableFab
            expanded={open()}
            onToggle={() => open.update((shown) => !shown)}
            actions={[
              {
                label: "New entry",
                icon: (color) => <M3EIcon name="add" color={color} />,
                onPress: () => open.set(false),
              },
              {
                label: "Find",
                icon: (color) => <M3EIcon name="search" color={color} />,
                onPress: () => open.set(false),
              },
            ]}
          />
        </View>
      </M3ENavigationSuiteScaffold>
      <FlexiblePage />
    </M3ESnackBarHost>
  );
}

mount(() => <Window id="main">{App}</Window>);
