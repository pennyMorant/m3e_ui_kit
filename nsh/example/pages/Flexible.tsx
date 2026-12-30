// A page of its own over the app, under Material's flexible app bar.
import { signal, View } from "nsh";
import { BackHandler } from "nsh/mobile";
import { M3EFlexibleAppBarPage, M3EIcon, M3EIconButton, M3EListItem } from "m3e-ui-kit";

/** Which size of it is open. */
export const flexible = signal<"medium" | "large" | null>(null);

const rows = Array.from({ length: 30 }, (_, index) => `Message ${index + 1}`);

function Page(props: { size: "medium" | "large" }) {
  BackHandler.on("press", () => {
    flexible.set(null);
    return true;
  });
  return (
    <View style={{ position: "absolute", left: 0, right: 0, top: 0, bottom: 0 }}>
      <M3EFlexibleAppBarPage
        size={props.size}
        title="Inbox"
        subtitle="3 unread"
        navigationIcon={
          <M3EIconButton
            accessibilityLabel="Back"
            icon={(color) => <M3EIcon name="arrowBack" color={color} />}
            onPress={() => flexible.set(null)}
          />
        }
      >
        <Each of={rows}>{(row) => <M3EListItem title={row()} />}</Each>
      </M3EFlexibleAppBarPage>
    </View>
  );
}

export const FlexiblePage = () => <If when={flexible()}>{(size) => <Page size={size()} />}</If>;
