// The buttons, the menu and the pills.
import { signal, View } from "nsh";
import {
  M3EAddFab,
  M3EButton,
  M3EButtonGroup,
  M3EChip,
  type M3EButtonVariant,
  M3EDropdownMenu,
  M3EFab,
  M3EIcon,
  M3EIconButton,
  type M3EIconButtonVariant,
  type M3EMenuGroup,
  M3ERichTooltip,
  M3ESelectablePillChip,
  M3ESelectablePillGroup,
  M3ESplitButton,
  showM3ESnackBar,
  M3EText,
  M3EToggleButton,
  type M3EToggleButtonVariant,
  m3eColors,
} from "m3e-ui-kit";
import { Section } from "./Section";

const variants: M3EButtonVariant[] = ["filled", "tonal", "elevated", "outlined", "text"];
const toggles: M3EToggleButtonVariant[] = ["filled", "tonal", "elevated", "outlined"];
const icons: M3EIconButtonVariant[] = ["standard", "filled", "tonal", "outlined"];
const title = (name: string) => name[0]!.toUpperCase() + name.slice(1);

export function Buttons() {
  const on = signal<Record<string, boolean>>({ tonal: true });
  const flip = (key: string) => on.update((all) => ({ ...all, [key]: !all[key] }));
  const sort = signal("Date");
  const totals = signal(true);
  const view = signal("Week");
  const quarter = signal("Q1");
  const year = signal("2025");
  const adding = signal(false);
  const explaining = signal(false);
  const ended = signal("");
  const menu = (): M3EMenuGroup[] => [
    {
      label: "Sort by",
      items: ["Date", "Amount"].map((label) => ({
        label,
        checked: sort() === label,
        onSelect: () => sort.set(label),
      })),
    },
    {
      items: [
        { label: "Show totals", checked: totals(), closes: false, onSelect: () => totals.update((shown) => !shown) },
        { label: "Export", trailingText: "Ctrl E", disabled: true, onSelect: () => {} },
      ],
    },
  ];
  const people = signal(["Ann", "Ben"]);
  const composing = signal(true);
  return (
    <>
      <Section title="Buttons">
        <View style={{ flexDirection: "row", flexWrap: "wrap", gap: 8 }}>
          <Each of={variants}>
            {(variant) => <M3EButton variant={variant()} label={title(variant())} onPress={() => {}} />}
          </Each>
          <M3EButton label="Disabled" disabled onPress={() => {}} />
        </View>
      </Section>
      <Section title="Toggle buttons">
        <View style={{ flexDirection: "row", flexWrap: "wrap", gap: 8 }}>
          <Each of={toggles}>
            {(variant) => (
              <M3EToggleButton
                variant={variant()}
                label={`${title(variant())} toggle`}
                on={on()[variant()] ?? false}
                onChange={() => flip(variant())}
              />
            )}
          </Each>
        </View>
      </Section>
      <Section title="Icon buttons">
        <View style={{ flexDirection: "row", gap: 8 }}>
          <Each of={icons}>
            {(variant) => (
              <M3EIconButton
                variant={variant()}
                accessibilityLabel={`Search, ${variant()}`}
                icon={(color) => <M3EIcon name="search" color={color} />}
                onPress={() => {}}
              />
            )}
          </Each>
          <M3EIconButton
            variant="tonal"
            accessibilityLabel="Pinned"
            selected={on()["pin"] ?? false}
            icon={(color) => <M3EIcon name="check" color={color} />}
            onPress={() => flip("pin")}
          />
        </View>
      </Section>
      <Section title="Button groups">
        <M3EButtonGroup
          accessibilityLabel="Text style"
          items={["Bold", "Italic", "Underline"].map((label) => ({
            label,
            on: on()[label] ?? false,
            onPress: () => flip(label),
          }))}
        />
        <M3EButtonGroup
          connected
          choice
          accessibilityLabel="View"
          items={["Day", "Week", "Month"].map((label) => ({
            label,
            on: view() === label,
            onPress: () => view.set(label),
          }))}
        />
      </Section>
      <Section title="Split button and menu">
        <View style={{ flexDirection: "row", alignItems: "center", gap: 12 }}>
          <M3ESplitButton
            label="Save"
            icon={(color) => <M3EIcon name="check" size={20} color={color} />}
            menuLabel="More ways to save"
            menu={[
              {
                items: [
                  { label: "Save a copy", onSelect: () => {} },
                  { label: "Save as template", onSelect: () => {} },
                ],
              },
            ]}
            onPress={() => {}}
          />
          <M3EDropdownMenu
            groups={menu()}
            trigger={
              <View role="button" accessibilityLabel="Options" style={{ padding: 8 }}>
                <M3EIcon name="moreVert" color={m3eColors().onSurfaceVariant} />
              </View>
            }
          />
        </View>
      </Section>
      <Section title="Messages">
        <View style={{ flexDirection: "row", flexWrap: "wrap", alignItems: "center", gap: 8 }}>
          <M3EButton
            variant="tonal"
            label="Show a snack bar"
            onPress={async () =>
              ended.set(await showM3ESnackBar({ message: "Entry deleted", actionLabel: "Undo", duration: 8000 }))
            }
          />
          <M3ERichTooltip
            persistent
            open={explaining()}
            onOpenChange={explaining.set}
            title="Budget left"
            text="What is left of this month's budget."
            action={<M3EButton variant="text" label="Got it" onPress={() => explaining.set(false)} />}
          >
            <M3EIconButton
              accessibilityLabel="About the budget"
              icon={(color) => <M3EIcon name="errorOutline" color={color} />}
              onPress={() => explaining.set(true)}
            />
          </M3ERichTooltip>
          <M3EText role="supporting">{ended()}</M3EText>
        </View>
      </Section>
      <Section title="Chips">
        <View style={{ flexDirection: "row", flexWrap: "wrap", gap: 8 }}>
          <M3EChip
            label="Assist"
            icon={(color) => <M3EIcon name="search" size={18} color={color} />}
            onPress={() => {}}
          />
          <M3EChip label="Elevated" elevated onPress={() => {}} />
          <M3EChip label="Suggestion" variant="suggestion" onPress={() => {}} />
          <M3EChip label="Off" disabled onPress={() => {}} />
          <Each of={["Food", "Travel", "Rent"]}>
            {(name) => (
              <M3EChip variant="filter" label={name()} selected={on()[name()] ?? false} onPress={() => flip(name())} />
            )}
          </Each>
          <Each of={people()} key={(name) => name}>
            {(name) => (
              <M3EChip
                variant="input"
                label={name()}
                selected={on()[name()] ?? false}
                onPress={() => flip(name())}
                onRemove={() => people.update((all) => all.filter((one) => one !== name()))}
              />
            )}
          </Each>
        </View>
      </Section>
      <Section title="Floating action buttons">
        <View style={{ flexDirection: "row", flexWrap: "wrap", alignItems: "center", gap: 12 }}>
          <M3EFab
            icon={(color) => <M3EIcon name="add" color={color} />}
            label="Compose"
            expanded={composing()}
            onPress={() => composing.update((open) => !open)}
          />
          <M3EFab
            size="medium"
            color="tertiaryContainer"
            accessibilityLabel="Add, medium"
            icon={(color) => <M3EIcon name="add" size={28} color={color} />}
            onPress={() => {}}
          />
          <M3EFab
            size="large"
            color="secondaryContainer"
            accessibilityLabel="Add, large"
            icon={(color) => <M3EIcon name="add" size={32} color={color} />}
            onPress={() => {}}
          />
        </View>
      </Section>
      <Section title="Pills and the add button">
        <M3ESelectablePillGroup
          accessibilityLabel="Quarter"
          choices={["Q1", "Q2", "Q3", "Q4"].map((label) => ({ value: label, label }))}
          value={quarter()}
          onChange={quarter.set}
        />
        <View style={{ flexDirection: "row", gap: 8 }}>
          <Each of={["2024", "2025", "2026"]}>
            {(name) => (
              <M3ESelectablePillChip
                outlined
                label={name()}
                selected={year() === name()}
                onSelect={() => year.set(name())}
              />
            )}
          </Each>
        </View>
        <M3EAddFab
          accessibilityLabel="Add an entry"
          expanded={adding()}
          onPress={() => adding.update((open) => !open)}
        />
      </Section>
    </>
  );
}
