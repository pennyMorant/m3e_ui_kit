// A form: its fields, a slider and the button that saves it.
import { safeArea, Scroll, signal, View } from "nsh";
import {
  M3EAmountField,
  M3EButton,
  M3ECheckbox,
  M3EConfirmButton,
  M3EDatePicker,
  M3EDatePickerDialog,
  type M3EDateRange,
  M3EDateRangePickerDialog,
  M3EFormCard,
  M3EIcon,
  M3EIconButton,
  M3EInputField,
  M3EPillSegmentedControl,
  M3ERangeSlider,
  M3ESearchBar,
  M3ESearchView,
  M3ESegmentedCardList,
  M3ESegmentedList,
  M3ESettingRow,
  M3ESlider,
  M3EStepSliderCard,
  M3EText,
  M3ETimePickerDialog,
} from "m3e-ui-kit";
import { Section } from "./Section";

const cities = ["Amsterdam", "Berlin", "Bern", "Lisbon", "Paris", "Rome", "Vienna"];

export function Forms() {
  const query = signal("");
  const place = signal("");
  const searching = signal(false);
  const found = () => cities.filter((city) => city.toLowerCase().includes(place().toLowerCase()));
  const kind = signal("expense");
  const note = signal("");
  const paid = signal("Cash");
  const amount = signal("12");
  const saving = signal(false);
  const shared = signal(true);
  const budget = signal(500);
  const balance = signal(0.3);
  const volume = signal(0.4);
  const price = signal<[number, number]>([100, 350]);
  const picking = signal<"due" | "trip" | "at" | null>(null);
  const due = signal<string | null>("2026-12-31");
  const trip = signal<M3EDateRange | null>(["2026-12-10", "2026-12-23"]);
  const at = signal("18:30");
  const day = signal("2025-06-10");
  const calendar = signal(false);
  const wrong = () => (Number(amount()) > 0 ? null : "Enter an amount greater than 0.");
  return (
    <>
      <M3ESearchBar query={query()} onChange={query.set} />
      <M3ESearchView
        open={searching()}
        onOpenChange={searching.set}
        query={place()}
        onChange={place.set}
        placeholder="Search places"
      >
        <Scroll style={{ flex: 1 }} keyboardShouldPersistTaps="handled">
          <View style={{ padding: 16, paddingBottom: 16 + safeArea().bottom }}>
            <M3ESegmentedList
              items={found().map((city) => ({
                title: city,
                onPress: () => {
                  place.set(city);
                  searching.set(false);
                },
              }))}
            />
          </View>
        </Scroll>
      </M3ESearchView>
      <M3EFormCard title="New entry">
        <View style={{ gap: 12 }}>
          <M3EPillSegmentedControl
            accessibilityLabel="Kind"
            choices={[
              { value: "expense", label: "Expense" },
              { value: "income", label: "Income" },
            ]}
            value={kind()}
            onChange={kind.set}
          />
          <M3EPillSegmentedControl
            scrollable
            accessibilityLabel="Paid with"
            choices={["Cash", "Debit card", "Credit card", "Bank transfer", "Gift card"].map((label) => ({
              value: label,
              label,
            }))}
            value={paid()}
            onChange={paid.set}
          />
          <M3EAmountField label="Amount" value={amount()} onChange={amount.set} error={wrong()} />
          <M3EInputField
            label="Note"
            value={note()}
            onChange={note.set}
            placeholder="Fuel or supplies"
            help="Only you see it."
            leadingIcon={(color) => <M3EIcon name="keyboard" color={color} />}
            trailingIcon={(color) =>
              note() ? (
                <M3EIconButton
                  accessibilityLabel="Clear the note"
                  icon={() => <M3EIcon name="close" color={color} />}
                  onPress={() => note.set("")}
                />
              ) : (
                <View />
              )
            }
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
      <M3EStepSliderCard
        title="Monthly budget"
        subtitle="In steps of 100"
        value={budget()}
        onChange={budget.set}
        min={0}
        max={1000}
        divisions={10}
        format={(value) => `$${Math.round(value)}`}
      />
      <Section title="Dates and times">
        <M3ESegmentedCardList>
          <M3ESettingRow title="Due" value={due() ?? "None"} onPress={() => picking.set("due")} />
          <M3ESettingRow title="Trip" value={trip()?.join(" – ") ?? "None"} onPress={() => picking.set("trip")} />
          <M3ESettingRow title="Reminder at" value={at()} onPress={() => picking.set("at")} />
        </M3ESegmentedCardList>
        <M3EDatePickerDialog
          open={picking() === "due"}
          onOpenChange={() => picking.set(null)}
          value={due()}
          onChange={due.set}
        />
        <M3EDateRangePickerDialog
          open={picking() === "trip"}
          onOpenChange={() => picking.set(null)}
          value={trip()}
          onChange={trip.set}
        />
        <M3ETimePickerDialog
          open={picking() === "at"}
          onOpenChange={() => picking.set(null)}
          value={at()}
          onChange={at.set}
        />
        <M3EButton
          variant="tonal"
          label={calendar() ? "Hide the calendar" : "Show a calendar in the page"}
          onPress={() => calendar.update((shown) => !shown)}
        />
        <If when={calendar()}>
          <M3EText role="supporting">{`In the page: ${day()}`}</M3EText>
          <M3EDatePicker value={day()} onChange={day.set} />
        </If>
      </Section>
      <Section title="Sliders">
        <M3ERangeSlider accessibilityLabel="Price" max={500} divisions={10} value={price()} onChange={price.set} />
        <M3ESlider accessibilityLabel="Balance" centered min={-1} value={balance()} onChange={balance.set} />
        <M3ESlider accessibilityLabel="Large" trackSize={40} value={volume()} onChange={volume.set} />
        <View style={{ height: 160 }}>
          <M3ESlider accessibilityLabel="Volume" vertical value={volume()} onChange={volume.set} />
        </View>
      </Section>
    </>
  );
}
