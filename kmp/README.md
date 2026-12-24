# M3E UI Kit (Kotlin Multiplatform / Compose Multiplatform)

A Material 3 Expressive UI Kit skeleton for **Android (minSdk 33 / Android 13+)** and **iOS**, ported 1:1 from our Flutter M3E design system.

## Modules

- `:m3e-uikit` — Reusable Compose Multiplatform UI Kit library:
  - `color/` — `seedColorScheme` / `M3ESchemeVariant`: the seed-generated scheme (iOS, or dynamic color off), from Google's own Kotlin Material Color Utilities (spec 2025), vendored in `color/mcu/`
  - `theme/` — `M3ETheme`, `M3EExtendedColors` (4-tier surface ladder + HSL-harmonized `negativeAccent`), `M3ETypography` (18 semantic roles + `tnum`), `M3ERadius`, `M3EMetricTone`
  - `platform/` — `expect`/`actual` bridges for Android 13+ Dynamic Color, 55ms throttled native haptics (`VibrationEffect.Composition` / `UIFeedbackGenerator`), and Reduced Motion detection
  - `shell/` — `M3ENavBar` (`M3ENavBarVariant.Floating` for the kit's own bar or `Standard` for the official Material `NavigationBar`), `M3EShellNavBar` (floating capsule + drag/spring pill + `0.6.dp` outline), `M3ESpringSlideTabStack` (`stiffness=340, damping=30` unbounded spring + lazy keep-alive), `M3EShellAppBar`, `M3ESecondaryAppBar`, `M3EExpandableFab`
  - `primitives/` — `M3ECurrencyText`, `M3EGappedLinearProgress`, `M3EAnimatedRingProgress`, `M3EPulseBox`, `M3EPageSkeleton`, `M3EAppLoadingScreen`, `M3EScallopedShape`, `M3ECloverShape`, `M3EIconBadge`, `M3EScallopedBadge`
  - `components/` — `M3EPillSegmentedControl`, `M3ESegmentedCardList`, `M3EConfirmDialog`, `M3EConfirmButton`, `M3ESelectablePillGroup`, `M3EEmptyStateCard`, `M3EErrorStateCard`
- `:sample` — 3-Tab interactive Showcase App for Android & iOS.

## Build & Verify

```bash
# Android Debug APK (minSdk = 33)
./gradlew :sample:assembleDebug

# iOS Simulator Arm64 Kotlin compilation check
./gradlew :m3e-uikit:compileKotlinIosSimulatorArm64 :sample:compileKotlinIosSimulatorArm64
```
