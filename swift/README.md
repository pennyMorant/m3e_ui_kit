# M3EUIKit for SwiftUI

The kit's iOS side, in SwiftUI: the same components as the Flutter and KMP
kits — the same names, what each is for, its parts and states, its spacing,
and the moments it plays a haptic or moves — drawn in iOS's own style.

| | Flutter and KMP (Android) | SwiftUI (iOS) |
|---|---|---|
| Colour | a Material scheme from the system or the brand seed | iOS's semantic colours; the brand colour is the tint |
| Text | Material's type scale | Dynamic Type text styles, under the kit's role names |
| Corners | Material's rounded corners | the same radii, continuous |
| Surfaces | tonal elevation | grouped backgrounds; Liquid Glass |
| Icons | Material Symbols | SF Symbols |
| Motion | Material's springs | iOS's springs, at the same moments |
| Haptics | Android's vibration primitives | UIKit's feedback generators, the same four strengths |

<table>
<tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../docs/images/stat_bento-ios-dark.webp"><img src="../docs/images/stat_bento-ios-light.webp" width="260" alt="Stat cards, SwiftUI"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../docs/images/capsule_bar_chart-ios-dark.webp"><img src="../docs/images/capsule_bar_chart-ios-light.webp" width="260" alt="Bar chart, SwiftUI"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../docs/images/form-ios-dark.webp"><img src="../docs/images/form-ios-light.webp" width="260" alt="Form, SwiftUI"></picture></td></tr>
<tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../docs/images/option_sheet-ios-dark.webp"><img src="../docs/images/option_sheet-ios-light.webp" width="260" alt="Option sheet, SwiftUI"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../docs/images/nav_bar-ios-dark.webp"><img src="../docs/images/nav_bar-ios-light.webp" width="260" alt="Bottom navigation, SwiftUI"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../docs/images/confirm_dialog-ios-dark.webp"><img src="../docs/images/confirm_dialog-ios-light.webp" width="260" alt="Confirm dialog, SwiftUI"></picture></td></tr>
</table>

## Install

Swift Package Manager, from the repository (the manifest is at its root):

```swift
.package(url: "https://github.com/pennyMorant/m3e_ui_kit.git", from: "0.1.0")
```

and `M3EUIKit` as the target's dependency. iOS 26 or later, as the kit is
drawn in Liquid Glass; Xcode 26 or later.

```swift
import M3EUIKit

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .m3eTheme() // the brand tint, light or dark as the system is
        }
    }
}
```

`m3eTheme(themeMode:tint:typography:)` sets the tint and the colour scheme,
and puts the kit's type roles (`M3ETypography`) and colours
(`M3EExtendedColors`) in the environment:

```swift
@Environment(\.m3eTypography) private var type
@Environment(\.m3eColors) private var colors

Text("1,240.00").font(type.heroMetric).foregroundStyle(colors.onHeroSurface)
```

## Components on iOS

Each component keeps its name from the other kits. Its parameters follow
SwiftUI's idiom: a `Binding` for what it changes, an `action` for what it
does, `@ViewBuilder` content, SF Symbol names for icons.

| Component | On iOS |
|---|---|
| `M3EShellNavBar`, `M3ENavBar` | the system tab bar (`TabView`): Liquid Glass, floating |
| `M3ENavigationSuiteScaffold` | a `TabView` that becomes a sidebar on iPad (`.sidebarAdaptable`) |
| `M3EShellAppBar`, `M3ESecondaryAppBar` | the navigation bar: a large title, or an inline one with a back button |
| `M3EAddFab`, `M3EExpandableFab` | a round glass button over the content; its actions in a menu |
| `M3EBottomSheet` | a sheet with detents |
| `M3EOptionSheet` | a sheet of rows, a checkmark after the selected one |
| `M3EConfirmDialog` | an alert, its confirming action destructive when asked |
| `M3EFloatingSnackBar` | a glass capsule at the bottom that leaves by itself |
| `M3ESearchBar` | iOS's search field |
| `M3EFormCard`, `M3ESegmentedCardList` | inset grouped sections |
| `M3ESettingRow`, `M3EToggleRow`, `M3EExpandablePillTile` | grouped rows: a value and a chevron, a switch, a disclosure |
| `M3EInputField`, `M3EAmountField` | text fields in a grouped row; the amount in a large rounded figure |
| `M3EStepSliderCard` | a slider that stops on its steps |
| `M3ERangeSlider` | iOS's slider with two knobs, which iOS has not |
| `M3ECarousel` | items that grow into their place, in a paging scroll view |
| `M3EPillSegmentedControl` | a capsule segmented control |
| `M3ESelectablePillChip` | a capsule chip, tinted when selected |
| `M3EConfirmButton` | a prominent button that shows progress while it works |
| `M3EEmptyStateCard`, `M3EErrorStateCard`, `M3EInlineErrorCard` | iOS's unavailable-content layout, in a card or a row |
| `M3EStatBentoCard`, `M3EPressableCard` | cards that press down slightly |
| `M3ECapsuleBarChart` | a Swift Charts bar chart with capsule bars |
| `M3EAnimatedRingProgress`, `M3EGappedLinearProgress` | a ring and a bar in the tint |
| `M3ECurrencyText` | a figure whose digits roll as it changes |
| `M3EIconBadge` | an SF Symbol on a rounded tinted square, as in Settings |
| `M3EPageSkeleton`, `M3EPulseBox`, `M3EAppLoadingScreen` | redacted placeholders that pulse |
| `M3EStaggeredEntrance` | content that fades and rises in, one item after another |

Material's own shapes (the scalloped badge, the soft polygons, the ticket
notch) belong to Material's look and stay in the other two kits.

## Haptics and labels

`M3EHaptics.shared` plays the kit's haptics (`selection`, `light`,
`medium`, `heavy`), at most one every 55 milliseconds, and nothing while
`isEnabled` is false. **An app with its own haptics setting must pass it on:
`M3EHaptics.shared.isEnabled = hapticsOn`**, at the start and at each change.
The few labels the kit supplies itself (Back, Retry,
Cancel, …) are in English and in simplified or traditional Chinese, as in
the other kits; `tools/check_kits.py` keeps the three tables, and the iOS
haptics of this kit and the KMP kit's iOS side, alike.

## Development

```bash
swift build && swift test             # on the Mac, no simulator
xcodebuild -scheme M3EUIKit -destination 'generic/platform=iOS Simulator' build
python3 tools/gen_tokens.py           # Theme/M3ETokens.g.swift, from tokens/m3e-tokens.json
tools/swift_gallery.sh build          # the gallery app, for the iOS Simulator
tools/swift_gallery.sh shoot UDID OUT # its pages on a booted simulator: light, dark, large text
```

The kit also builds for the Mac so its tests run there; the look it
draws is iOS's. Glass, separators, sheets and text sizes are worth a look
on a simulator: [`Gallery/`](Gallery/) is a small app of the kit's
components, a list of pages to try each one in, built against the kit's
public API alone. Give
`shoot` a simulator of your own: it changes that simulator's appearance
and text size as it goes, and sets them back after.
