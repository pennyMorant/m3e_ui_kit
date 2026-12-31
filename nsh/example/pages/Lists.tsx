// Rows, list items and choices, with the overlays they open.
import { Scroll, signal, View } from "nsh";
import {
  M3EBottomSheet,
  M3EBottomSheetScaffold,
  M3EButton,
  M3EConfirmDialog,
  M3EExpandablePillTile,
  M3EIcon,
  M3EListItem,
  M3EOptionSheet,
  M3ERadioGroup,
  M3ESegmentedCardList,
  M3ESegmentedList,
  M3ESettingRow,
  M3ESwipeToDismissBox,
  M3EText,
  M3EToggleRow,
} from "m3e-ui-kit";
import { Carousels } from "./Carousels";
import { Section } from "./Section";

export function Lists() {
  const period = signal("Monthly");
  const reminder = signal(true);
  const deleting = signal(false);
  const sorting = signal(false);
  const sort = signal("Date");
  const currency = signal("USD");
  const account = signal(0);
  const queue = signal(false);
  const filtering = signal(false);
  const month = signal(true);
  const entries = signal(["Coffee", "Lunch", "Taxi"]);
  return (
    <>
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
          <M3EExpandablePillTile
            title="Currency"
            icon={(color) => <M3EIcon name="inbox" size={22} color={color} />}
            choices={["USD", "EUR", "JPY"].map((label) => ({ value: label, label }))}
            value={currency()}
            onChange={currency.set}
          />
          <M3ESettingRow title="Delete everything" onPress={() => deleting.set(true)} />
          <M3ESettingRow title="Version" value="1.0.0" />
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
      <Section title="List items">
        <M3ESegmentedList
          choiceLabel="Account"
          items={["Cash", "Bank", "Card"].map((title, index) => ({
            title,
            supportingText: index === 1 ? "Everyday account" : undefined,
            leading: (color) => <M3EIcon name="inbox" color={color} />,
            trailing: account() === index ? (color) => <M3EIcon name="check" color={color} /> : undefined,
            selected: account() === index,
            onPress: () => account.set(index),
          }))}
        />
      </Section>
      <Section title="Swipe to delete">
        <Each of={entries()}>
          {(entry) => (
            <M3ESwipeToDismissBox
              end={{
                label: "Delete",
                icon: (color) => <M3EIcon name="close" color={color} />,
                onAction: () => entries.update((all) => all.filter((one) => one !== entry())),
              }}
            >
              <M3EListItem title={entry()} />
            </M3ESwipeToDismissBox>
          )}
        </Each>
      </Section>
      <Section title="A bottom sheet">
        <M3EButton variant="tonal" label="Filter the entries" onPress={() => filtering.set(true)} />
        <M3EBottomSheet open={filtering()} onOpenChange={filtering.set} title="Filter" subtitle="What the list shows">
          <M3ESegmentedCardList>
            <M3EToggleRow title="Only this month" checked={month()} onChange={month.set} />
            <M3ESettingRow title="Done" onPress={() => filtering.set(false)} />
          </M3ESegmentedCardList>
        </M3EBottomSheet>
      </Section>
      <Section title="A bottom sheet that stays">
        <View style={{ height: 320, borderRadius: 16, overflow: "hidden" }}>
          <M3EBottomSheetScaffold
            peekHeight={104}
            expanded={queue()}
            onExpandedChange={queue.set}
            sheet={(list) => (
              <Scroll {...list}>
                <Each of={["Track 1", "Track 2", "Track 3"]}>
                  {(track) => <M3EListItem title={track()} containerColor="transparent" />}
                </Each>
              </Scroll>
            )}
          >
            <M3EText style={{ margin: 16 }}>Drag the sheet up</M3EText>
          </M3EBottomSheetScaffold>
        </View>
      </Section>
      <Carousels />
      <M3EOptionSheet
        open={sorting()}
        onOpenChange={sorting.set}
        title="Sort by"
        subtitle="How the entries are ordered"
        value={sort()}
        onChange={sort.set}
        options={[
          { value: "Date", label: "Date", supportingText: "The newest first" },
          { value: "Amount", label: "Amount" },
        ]}
      />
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
