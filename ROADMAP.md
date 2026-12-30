# Roadmap

The goal: a mature Material 3 Expressive UI kit for Flutter, Compose
Multiplatform, SwiftUI and NSH, in which the same component looks and behaves
the way each platform's users expect. Every step below ends in something that
can be checked.

## 1. Every component can be seen

Each kit's example app shows every public component.

- [x] Flutter and KMP: a Catalog tab, page for page the same in both
- [ ] SwiftUI: the components missing from the gallery
- [ ] NSH: the components missing from the example

## 2. Every component has been used

Each page of the examples operated on a device or emulator: touch, back
button, dark theme, 1.8× text, a tablet, right to left. What is found gets a
test first, then the fix.

- [x] Flutter and KMP Catalog, on an Android 15 emulator: touch, back, dark
      theme with 1.8× text
- [ ] The same on a tablet and right to left
- [ ] SwiftUI and NSH, on iOS and Android
- [ ] A real phone of each platform

## 3. The documentation shows what it describes

- [ ] Screenshots, light and dark, taken by a script, in the READMEs and the
      guide
- [ ] The guide split by family, one page each, as a site with search

## 4. The project is ready for others

- [ ] A security policy and a code of conduct
- [ ] What each kit has and lacks, as a table that a script keeps right

## 5. Release 0.1.0

- [ ] CI green on every kit
- [ ] pub.dev, Maven Central and a tag for the Swift package

## Known differences

- Flutter: with large text, Material's own buttons keep their height and give
  up their side padding, where Compose's grow.
- NSH: the date pickers show one month at a time, and pull to refresh is
  NSH's own.

## Not planned

- The navigation drawer: Material deprecated it for the expanded rail.
- Desktop and web for NSH; an NSGo kit before its API is stable.
