// Every component of the kit, in one scrolling page: the NSH counterpart of the other kits' samples.
import { type JSX, mount, safeArea, Scroll, signal, View } from "nsh";
import { Window } from "nsh/desktop";
import {
  M3EBottomSheet,
  M3EButton,
  type M3EButtonVariant,
  M3ECheckbox,
  M3EConfirmButton,
  M3EConfirmDialog,
  m3eColors,
  M3EEmptyStateCard,
  M3EErrorStateCard,
  M3EFormCard,
  M3EIcon,
  M3EInlineErrorCard,
  M3EInputField,
  M3EPillSegmentedControl,
  M3ERadioGroup,
  M3ESegmentedCardList,
  M3ESettingRow,
  M3EText,
  M3EToggleRow,
} from "m3e-ui-kit";

const pages = [
  { value: "controls", label: "Controls" },
  { value: "forms", label: "Forms" },
  { value: "states", label: "States" },
] as const;
const variants: M3EButtonVariant[] = ["filled", "tonal", "elevated", "outlined", "text"];

function Section(props: { title: string; children?: JSX.Element }) {
  return (
    <View style={{ gap: 12 }}>
      <M3EText role="cardTitle" heading>
        {props.title}
      </M3EText>
      {props.children}
    </View>
  );
}

function Controls() {
  const period = signal("Monthly");
  const reminder = signal(true);
  const deleting = signal(false);
  const sorting = signal(false);
  const sort = signal("Date");
  return (
    <>
      <Section title="Buttons">
        <View style={{ flexDirection: "row", flexWrap: "wrap", gap: 8 }}>
          <Each of={variants}>
            {(variant) => (
              <M3EButton
                variant={variant()}
                label={variant()[0]!.toUpperCase() + variant().slice(1)}
                onPress={() => {}}
              />
            )}
          </Each>
          <M3EButton label="Disabled" disabled onPress={() => {}} />
        </View>
      </Section>
      <Section title="Rows">
        <M3ESegmentedCardList>
          <M3ESettingRow
            title="Sort by"
            subtitle="Opens a bottom sheet"
            value={sort()}
            icon={(color) => <M3EIcon name="inbox" size={22} color={color} />}
            onPress={() => sorting.set(true)}
          />
          <M3EToggleRow
            title="Daily reminder"
            subtitle="At nine in the evening"
            checked={reminder()}
            onChange={reminder.set}
          />
          <M3ESettingRow title="Delete everything" onPress={() => deleting.set(true)} />
        </M3ESegmentedCardList>
      </Section>
      <Section title="Radio Buttons">
        <M3ERadioGroup
          accessibilityLabel="Period"
          choices={["Weekly", "Monthly", "Yearly"].map((label) => ({ value: label, label }))}
          value={period()}
          onChange={period.set}
        />
      </Section>
      <M3EBottomSheet open={sorting()} onOpenChange={sorting.set} title="Sort by" subtitle="How the entries are ordered">
        <M3ERadioGroup
          accessibilityLabel="Sort by"
          choices={["Date", "Amount"].map((label) => ({ value: label, label }))}
          value={sort()}
          onChange={(value) => {
            sort.set(value);
            sorting.set(false);
          }}
        />
      </M3EBottomSheet>
      <M3EConfirmDialog
        open={deleting()}
        onOpenChange={deleting.set}
        title="Delete everything?"
        message="It cannot be restored."
        confirmLabel="Delete"
        destructive
        icon={(color) => <M3EIcon name="errorOutline" color={color} />}
        onConfirm={() => {}}
      />
    </>
  );
}

function Forms() {
  const note = signal("");
  const amount = signal("12");
  const saving = signal(false);
  const shared = signal(true);
  const wrong = () => (Number(amount()) > 0 ? null : "Enter an amount greater than 0.");
  return (
    <M3EFormCard title="New entry">
      <View style={{ gap: 12 }}>
        <M3EInputField
          label="Amount"
          value={amount()}
          onChange={amount.set}
          keyboardType="decimal-pad"
          error={wrong()}
        />
        <M3EInputField
          label="Note"
          value={note()}
          onChange={note.set}
          placeholder="Fuel or supplies"
          help="Only you see it."
        />
        <M3ECheckbox label="Share with the family" checked={shared()} onChange={shared.set} />
        <M3EConfirmButton
          label="Save entry"
          disabled={!!wrong()}
          loading={saving()}
          onPress={() => {
            saving.set(true);
            setTimeout(() => saving.set(false), 1500);
          }}
        />
      </View>
    </M3EFormCard>
  );
}

function States() {
  return (
    <>
      <M3EEmptyStateCard title="No entries yet" message="What you add shows here." actionLabel="Add one" onAction={() => {}} />
      <M3EErrorStateCard title="Couldn't sync" message="Check the connection and try again." onRetry={() => {}} />
      <M3EInlineErrorCard message="The rates are out of date." onRetry={() => {}} />
    </>
  );
}

export function App() {
  const page = signal<(typeof pages)[number]["value"]>("controls");
  return (
    <Scroll style={{ flex: 1, backgroundColor: m3eColors().surface }}>
      <View style={{ padding: 16, paddingTop: 16 + safeArea().top, paddingBottom: 16 + safeArea().bottom, gap: 20 }}>
        <M3EText role="pageTitle" heading>
          M3E UI Kit
        </M3EText>
        <M3EPillSegmentedControl accessibilityLabel="Page" choices={pages} value={page()} onChange={page.set} />
        <If when={page() === "controls"}>
          <Controls />
        </If>
        <If when={page() === "forms"}>
          <Forms />
        </If>
        <If when={page() === "states"}>
          <States />
        </If>
      </View>
    </Scroll>
  );
}

mount(() => <Window id="main">{App}</Window>);
