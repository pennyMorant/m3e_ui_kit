// A form: its fields, a slider and the button that saves it.
import { signal, View } from "nsh";
import {
  M3EAmountField,
  M3ECheckbox,
  M3EConfirmButton,
  M3EFormCard,
  M3EInputField,
  M3EPillSegmentedControl,
  M3ESearchBar,
  M3ESlider,
  M3EStepSliderCard,
} from "m3e-ui-kit";
import { Section } from "./Section";

export function Forms() {
  const query = signal("");
  const kind = signal("expense");
  const note = signal("");
  const amount = signal("12");
  const saving = signal(false);
  const shared = signal(true);
  const budget = signal(500);
  const balance = signal(0.3);
  const volume = signal(0.4);
  const wrong = () => (Number(amount()) > 0 ? null : "Enter an amount greater than 0.");
  return (
    <>
      <M3ESearchBar query={query()} onChange={query.set} />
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
          <M3EAmountField label="Amount" value={amount()} onChange={amount.set} error={wrong()} />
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
      <Section title="Sliders">
        <M3ESlider accessibilityLabel="Balance" centered min={-1} value={balance()} onChange={balance.set} />
        <M3ESlider accessibilityLabel="Large" trackSize={40} value={volume()} onChange={volume.set} />
        <View style={{ height: 160 }}>
          <M3ESlider accessibilityLabel="Volume" vertical value={volume()} onChange={volume.set} />
        </View>
      </Section>
    </>
  );
}
