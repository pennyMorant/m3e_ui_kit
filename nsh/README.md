# M3E UI Kit for NSH

The kit's components in TSX, for [Native Shell](https://nsh.dev) apps:
Material 3 Expressive on iOS and Android, phones and tablets alike,
drawn by each platform's own views. Its colours, sizes and springs are the
[KMP kit](../kmp/README.md)'s, which on Android is Jetpack Compose's.

It has the components of the Flutter and KMP kits, and NSH is before 1.0:
this version works with NSH 0.11.1 and later 0.11 releases. The example app
has been worked and looked at on iOS (a simulator, iOS 27) and Android (an
emulator, Android 15), not on a real phone yet. NSH runs on desktops and the
web as well, but the kit is neither made for them nor tested there.

## Install

In the app's folder:

```sh
nsh add github:pennyMorant/m3e_ui_kit
```

The package is TSX alone, so the app needs no Rust. `nsh.lock` records the
commit; `nsh update m3e-ui-kit` moves to the newest.

```tsx
import { mount, signal, View } from "nsh";
import { Window } from "nsh/desktop";
import { M3EButton, m3eColors, M3ESegmentedCardList, M3ESettingRow, M3EToggleRow } from "m3e-ui-kit";

function App() {
  const reminder = signal(true);
  return (
    <View style={{ flex: 1, padding: 16, gap: 16, backgroundColor: m3eColors().surface }}>
      <M3ESegmentedCardList>
        <M3ESettingRow title="Currency" value="USD" onPress={() => {}} />
        <M3EToggleRow title="Daily reminder" checked={reminder()} onChange={reminder.set} />
      </M3ESegmentedCardList>
      <M3EButton label="Done" onPress={() => {}} />
    </View>
  );
}

mount(() => <Window id="main">{App}</Window>);
```

## Components

| | |
|---|---|
| Buttons | `M3EButton` (filled, tonal, elevated, outlined, text), `M3EConfirmButton`, `M3EIconButton`, `M3EToggleButton`, `M3EButtonGroup`, `M3ESplitButton`, `M3EFab` (three sizes, and with a label), `M3EAddFab`, `M3EDropdownMenu` |
| Selection | `M3EChip` (assist, filter, input, suggestion), `M3ESwitch`, `M3ECheckbox`, `M3ERadioGroup`, `M3EPillSegmentedControl` (sharing the width, or scrolling), `M3ESelectablePillGroup`, `M3EExpandablePillTile`, `M3ESlider` (centred, vertical, five sizes), `M3ERangeSlider`, `M3EStepSliderCard` |
| Lists | `M3ESegmentedCardList` with `M3ESettingRow` and `M3EToggleRow`, `M3EListItem`, `M3ESegmentedList`, `M3ESwipeToDismissBox` |
| Forms | `M3EFormCard`, `M3EInputField` (with icons at its ends), `M3EAmountField`, `M3ESearchBar`, `M3ESearchView` (opens into a search of its own) |
| Dates and times | `M3EDatePickerDialog`, `M3EDateRangePickerDialog`, `M3EDatePicker` (on the page), `M3ETimePickerDialog`: picked, or typed |
| Navigation | `M3ENavigationSuiteScaffold`, `M3ENavBar` (`M3EShellNavBar`, `M3EShortNavigationBar`), `M3EWideNavigationRail`, `M3EModalWideNavigationRail`, `M3ESpringSlideTabStack`, `M3ETabRow`, `M3EExpandableFab`, `M3EFloatingToolbar`, `M3EVerticalDragHandle` |
| App bars | `M3EShellAppBar`, `M3ESecondaryAppBar`, `M3ETopAppBar`, `M3EFlexibleAppBarPage` (medium and large), `M3EAppBarActions` |
| Overlays | `M3EConfirmDialog`, `M3EBottomSheet`, `M3EOptionSheet`, `M3EBottomSheetScaffold`, `M3ESnackBarHost` with `showM3ESnackBar`, `M3ERichTooltip` |
| Cards and figures | `M3ECard` (filled, elevated, outlined), `M3ECarousel` (multi-browse, hero, uncontained), `M3ECurrencyText`, `M3EStatBentoCard`, `M3ECapsuleBarChart`, `M3EPressableCard` |
| Progress and states | `M3ELinearProgress`, `M3ERingProgress`, `M3ELinearWavyProgress`, `M3ECircularWavyProgress`, `M3ELoadingIndicator`, `M3EPageSkeleton`, `M3EPulseBox`, `M3EAppLoadingScreen`, `M3EStaggeredEntrance`, `M3EEmptyStateCard`, `M3EErrorStateCard`, `M3EInlineErrorCard` |
| Parts | `M3EText` (the kit's text styles), `M3EIcon`, `M3EIconBadge`, `M3EExpressiveBadge` and `M3EShape` (Material's 35 shapes and the kit's), `M3EDashedVerticalLine`, `M3EHaptics` |

Differences from the other kits:

- Pull to refresh is the platform's own: `onRefresh` and `refreshing` on
  NSH's `Scroll`.
- In `M3EBottomSheetScaffold` a list shares its drags with the sheet once it
  takes what `sheet` is given: `sheet={(list) => <Scroll {...list}>…</Scroll>}`.
  A drag that expands the sheet ends there: the list scrolls with the next one.
- The date pickers show a month at a time.
- There is no navigation drawer: Material 3 Expressive has the expanded rail
  in its place, `M3EModalWideNavigationRail`.
- A flexible app bar is part of a page that scrolls, `M3EFlexibleAppBarPage`.

They follow the light and the dark appearance, right-to-left layouts and
reduced motion, and have their own words in English and Chinese.

On phones the kit's own components play haptics, as in the other kits: the
confirm button, the pills, the setting rows, the floating bar and so on.
Material's components play none, as in Compose; give an `M3EButton` one with
`haptic`, or call `M3EHaptics.selection()` where you want it.
**An app with its own haptics setting must pass it on:
`M3EHaptics.enabled = hapticsOn`**, at the start and at each change.
An icon is a function of the colour it should have, so that it dims with
its control: `icon={(color) => <MyIcon color={color} />}`.

Around a form, give NSH's `Scroll` `keyboardShouldPersistTaps="handled"`: without
it the first press while a phone's keyboard is up only puts the keyboard away.

`M3EShellNavBarStyle`, the `style` of the floating bar (`floatingStyle` of
`M3ENavBar` and `M3ENavigationSuiteScaffold`), changes its colours, sizes and
shadow, and turns off its drag, its haptics or its label.

Dates are ISO ones, `"2026-12-31"`, and times of 24 hours, `"18:30"`. The
pickers write them in the app's language, whose names of months NSH takes
along when the app's `nsh.json` lists it: `"locales": ["zh-CN", "zh-TW"]`.

A carousel's `item` makes the content of one, which is as wide as a large
item and shows its middle while it is narrow. A caption stays in sight with
the `mask` it is given:

```tsx
<M3ECarousel
  accessibilityLabel="Albums"
  count={albums().length}
  height={200}
  onPress={(index) => show(albums()[index]!)}
  itemLabel={(index) => albums()[index]!.name}
  item={(index, mask) => (
    <View style={{ flex: 1, justifyContent: "flex-end", padding: 16, backgroundColor: m3eColors().primaryContainer }}>
      <View style={{ opacity: mask.shown(), translate: [mask.inset(), 0] }}>
        <M3EText role="cardTitle">{albums()[index]!.name}</M3EText>
      </View>
    </View>
  )}
/>
```

All its items are made at once: for a long list take NSH's `List`.

`M3ESearchView` is Material's search bar closed. Open, it is a page of its own
on a phone, and in a wide window its results drop down from the bar:

```tsx
<M3ESearchView open={open()} onOpenChange={open.set} query={query()} onChange={query.set}>
  <Scroll style={{ flex: 1 }} keyboardShouldPersistTaps="handled">{/* what has been found */}</Scroll>
</M3ESearchView>
```

Beside the table: `M3ESelectablePillChip` is one pill of a group,
`M3EFloatingSnackBar` the snack bar without its host, and
`dismissM3ESnackBar()` puts away the one that shows. Call `animateM3ERail()`
or `animateM3EToolbar()` right before changing `expanded`, for the change to
spring. In a page of `M3ESpringSlideTabStack`, `M3ETabActive()` gives a
function that says whether the page is the one shown, to stop an animation of
your own.

[`example/`](example/App.tsx) shows them all: `nsh run` in that folder.

## Theme

The components take their colours from `m3eColors()`, which is reactive:
read it in JSX. `M3ETypography`, `M3ERadius` and `M3EMotion` (Material's
expressive springs) are there for an app's own components, with
`m3eTransition(property, spring)` to animate a style.

On Android 12 and later they are the system's dynamic colours, from the
wallpaper, and follow it while the app runs, as in the other kits. NSH tells
only their primary, so the kit works out the rest as Android does for its
default style; on a phone set to a more, or less, colourful style they are
near the system's. `setM3EDynamicColor(false)` keeps to the app's own.

On iOS and older Androids they are the kit's, or the app's own: make a scheme
from a colour with the Flutter kit's tool, in `flutter/`, and set it before
`mount`:

```sh
dart run tool/nsh_scheme.dart '#6750A4' > my-app/scheme.ts
```

```tsx
import { setM3EScheme } from "m3e-ui-kit";
import { scheme } from "./scheme";

setM3EScheme(scheme);
```

[`theme.json`](theme.json) has the kit's colours as NSH's own tokens
(`bg-primary`, `text-muted-foreground`): copy it into the app and name it in
`nsh.json` as `"theme"` for other packages and the app's classes to match.

## Working on it

```sh
cd nsh/example
nsh check && nsh build && nsh test
nsh test Device.test.tsx --target ios --headless      # or android
nsh test Phone.test.tsx --target ios --headless
```

The package's manifest is `nsh.json` at the repository's root, where NSH
looks for it. `src/theme/tokens.g.ts` comes from `tools/gen_tokens.py`;
`src/theme/scheme.g.ts` and `theme.json` from `dart run tool/nsh_scheme.dart`
in `flutter/`, with the same colour algorithm as the other kits; and
`src/primitives/shapes.g.ts` from `flutter/test/nsh_shapes_test.dart`. The
sources are formatted with Prettier, 120 columns wide.
