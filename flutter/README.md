# m3e_ui_kit

A standalone Material 3 Expressive UI kit for Flutter, built on Flutter's
official [`material_ui`](https://pub.dev/packages/material_ui) package (no
other third-party dependencies).

<table>
<tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/pennyMorant/m3e_ui_kit/main/docs/images/stat_bento-material-dark.webp"><img src="https://raw.githubusercontent.com/pennyMorant/m3e_ui_kit/main/docs/images/stat_bento-material-light.webp" width="260" alt="Stat cards, Material"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/pennyMorant/m3e_ui_kit/main/docs/images/capsule_bar_chart-material-dark.webp"><img src="https://raw.githubusercontent.com/pennyMorant/m3e_ui_kit/main/docs/images/capsule_bar_chart-material-light.webp" width="260" alt="Bar chart, Material"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/pennyMorant/m3e_ui_kit/main/docs/images/form-material-dark.webp"><img src="https://raw.githubusercontent.com/pennyMorant/m3e_ui_kit/main/docs/images/form-material-light.webp" width="260" alt="Form, Material"></picture></td></tr>
<tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/pennyMorant/m3e_ui_kit/main/docs/images/option_sheet-material-dark.webp"><img src="https://raw.githubusercontent.com/pennyMorant/m3e_ui_kit/main/docs/images/option_sheet-material-light.webp" width="260" alt="Option sheet, Material"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/pennyMorant/m3e_ui_kit/main/docs/images/nav_bar-material-dark.webp"><img src="https://raw.githubusercontent.com/pennyMorant/m3e_ui_kit/main/docs/images/nav_bar-material-light.webp" width="260" alt="Bottom navigation, Material"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/pennyMorant/m3e_ui_kit/main/docs/images/confirm_dialog-material-dark.webp"><img src="https://raw.githubusercontent.com/pennyMorant/m3e_ui_kit/main/docs/images/confirm_dialog-material-light.webp" width="260" alt="Confirm dialog, Material"></picture></td></tr>
</table>

## Requirements

- Flutter `>=3.50.0` (Dart `^3.14.0`)
- `material_ui` `^1.14.0`

Since Flutter 3.47, `package:flutter/material.dart` is deprecated in favor of
`package:material_ui/material_ui.dart`. The two libraries define separate
`ThemeData`, `Theme` and `Material` types, so the app that uses this kit
should import `material_ui` as well. To migrate an existing app, run:

```sh
dart fix --apply --code=migrate_design_widgets
```

If parts of your app (or its dependencies) still import
`package:flutter/material.dart`, wrap them in `MaterialUiCompatibilityBridge`
(from `material_ui`) so they resolve the same theme.

An app that cannot migrate yet can still take the kit page by page, with
`M3ELegacyMaterialBridge` (from `package:m3e_ui_kit/legacy_material.dart`);
leave `material_ui` out of its pubspec.

## Before you start

- **An app still on `package:flutter/material.dart` must put
  `M3ELegacyMaterialBridge` in its `MaterialApp.builder`**, and so must its
  widget tests that pump a page alone. Without it the kit's widgets do not
  find the app's colours and language. See
  [An app still on `flutter/material.dart`](https://github.com/pennyMorant/m3e_ui_kit/blob/main/docs/theming.md#an-app-still-on-fluttermaterialdart).
- **An app with its own haptics setting must pass it on:
  `M3EHaptics.enabled = hapticsOn;`**, at the start and at each change. The
  kit plays haptics by itself, and cannot know of the app's setting.

## What's Included

- **Theme & Tokens**: `M3ETheme.build/light/dark`, `M3EDynamicColor` (the system's dynamic colours on Android 12+, read the way Jetpack Compose's `dynamicLightColorScheme`/`dynamicDarkColorScheme` read them), `M3EColorSchemeX` (`insetSurfaceColor`, `heroSurface`, `accentCardSurface`), `M3ETypography` (`context.m3eTypography`), `M3ETextTheme` (the kit's type scale, as the KMP kit's `M3EBaseTypography`), `M3ERadius`, `M3EShape`, `M3EColorTween` (colour animation in Oklab, as Compose's), `m3eReducedMotionOf` (Android's Remove animations or iOS's Reduce Motion). Material's own widgets take Compose material3 1.5.0's colours, shapes and sizes by default; where a Flutter default differs (ripple, app bar height, button, dialog, slider, snackbar and tooltip details), the theme sets Compose's. Their text takes the kit's type scale (0 letter spacing, for mixed CJK and Latin text), in both kits.
- **Expressive Primitives**: `M3EScallopedBadge` (in one of Material's `MaterialShapes`), `M3EGappedLinearProgress` (a port of Compose's `LinearProgressIndicator`: gap and stop dot), `M3ECurrencyText`, `M3EPageSkeleton`, `M3EIconBadge`.
- **Haptics**: `M3EHaptics` (selection, light, medium, heavy; 55ms throttle). On Android the plugin plays them as the KMP kit does, as `VibrationEffect.Composition` primitives; the plugin's manifest declares `VIBRATE`.
- **Controls**: `M3EConfirmButton` (the KMP kit's 52dp pill with its loading spinner; a drawn checkmark on success is a Flutter extra), `M3EPillSegmentedControl`, `M3ESelectablePillGroup`, `M3ESegmentedCardList`, `M3EAddFab`, `M3EExpandablePillTile`.
- **Compose's Expressive components, ported from its source**: the toggle buttons (`M3EToggleButton`, `M3EElevatedToggleButton`, `M3EFilledTonalToggleButton`, `M3EOutlinedToggleButton`), `M3EButtonGroup`, `M3ESplitButtonLayout`, `M3EHorizontalFloatingToolbar` and `M3EVerticalFloatingToolbar`, `M3ETopAppBar`, `M3EMediumFlexibleTopAppBar` and `M3ELargeFlexibleTopAppBar` with `M3EAppBarRow` and `M3EAppBarColumn`, `M3EWideNavigationRail` and `M3EModalWideNavigationRail`, `M3EVerticalDragHandle`, `M3ELinearWavyProgressIndicator` and `M3ECircularWavyProgressIndicator`, `M3EListItem` and `M3ESegmentedListItem`, `M3EDropdownMenu` with its groups and items, `M3ETabRow`, `M3EPullToRefreshBox`, `M3ERadioButton`, `M3ESwipeToDismissBox`, `M3ESlider` (centred and vertical), `M3ERichTooltip`, `M3EBottomSheetScaffold`, `M3ESearchView`, `M3ECarousel`.
- **Large screens**: `M3ENavigationSuiteScaffold` picks the navigation for the window as Compose's `NavigationSuiteScaffold` does: the floating bar (or Material's) on a phone, the wide navigation rail on a tablet or desktop.
- **Navigation**: `M3ENavBar` (pick `M3ENavBarVariant.floating` for the kit's own bar or `.standard` for the official Material 3 Expressive bar, `M3EShortNavigationBar`, a port of Compose's `ShortNavigationBar`), `M3EShellNavBar` (draggable liquid-pill indicator with release-to-commit switching), `M3EExpandableFab` (the kit's FAB menu, as the KMP kit's `M3EExpandableFab`; built on `M3EFabMenu`, `M3EFabMenuItem` and `M3EToggleFab`, ports of Compose's `FloatingActionButtonMenu`, `FloatingActionButtonMenuItem` and `ToggleFloatingActionButton`), `M3EShellAppBar`, `M3ESecondaryAppBar`, `M3ESpringSlideTabStack` (the KMP kit's `M3ESpringSlideTabStack`; hidden tabs get `M3ETabActivationScope` false, and the kit's continuous animations stop there).
- **Surfaces & States**: `M3EFormCard`, `M3EInputField`, `M3EAmountField`, `M3EInputDecoration`, `M3EEmptyStateCard`, `M3EErrorStateCard`, `M3EInlineErrorCard`, `showM3EConfirmDialog`, `showM3EBottomSheet`, `showM3EOptionSheet`, `M3EFloatingSnackBar`, `M3ESnackBarHost` with `showM3ESnackBar`.
- **Decorative shapes**: from the app the kit came from, also in the KMP kit (as Compose `Shape`s there): `M3EExpressiveShapes`, `M3EExpressiveBadge`, `M3ESoftPolygonBorder`, `M3EScallopedStampPillBorder`, `M3ETicketNotchBorder`, `M3EWaveFillClipper`, `M3EBottomWaveFillClipper`, `M3EDashedVerticalLine`.

## Quick Start

Add it from GitHub:

```yaml
dependencies:
  material_ui: ^1.14.0
  m3e_ui_kit:
    git:
      url: https://github.com/pennyMorant/m3e_ui_kit.git
      path: flutter   # the package sits in the repository's flutter/ folder
      ref: main       # or a tag or commit, to pin a version
```

`pubspec.lock` records the exact commit; `flutter pub upgrade m3e_ui_kit`
moves it to the newest one on `ref`. The kit needs Dart 3.14 and Flutter
3.50 or later; its Android plugin registers itself, as any plugin's does.
For a local checkout, use `path: ../m3e_ui_kit/flutter` instead of `git:`.

```dart
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await M3EDynamicColor.load(); // system dynamic colours; no-op off Android
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: M3ETheme.light(seedColor: const Color(0xFF0B6C7E)),
      darkTheme: M3ETheme.dark(seedColor: const Color(0xFF0B6C7E)),
      home: const HomePage(),
    );
  }
}
```

Colours follow the KMP kit's `M3ETheme`: on Android 12+ the system's dynamic
colours are used by default (pass `useDynamicColor: false` to turn them off);
otherwise, and on other platforms, the scheme is generated from `seedColor`
(`seedColorScheme`): the kit's Dart port of the Material Color Utilities
the KMP kit vendors from Google (spec 2025), tested colour for colour against
the KMP kit's output. It replaces `ColorScheme.fromSeed`, whose bundled
algorithm is an older revision.
The dynamic colours come from the kit's Android plugin code, which copies
Compose material3's mapping, so a Flutter app and a Compose app on the same
device get the same colours. `example/` shows them.

For theming and every component, with examples, see
[the guide](https://github.com/pennyMorant/m3e_ui_kit/blob/main/docs/README.md)
in the repository.

## License

Copyright 2026 pennyMorant. Licensed under the [Apache License, Version 2.0](LICENSE).
Files ported from Google's, the Android Open Source Project's and fdlibm's
code keep their original copyright headers.
