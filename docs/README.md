# M3E UI Kit guide

How to use the three kits: the Flutter kit (`flutter/`), the Kotlin
Multiplatform kit (`kmp/`) and the SwiftUI kit (`swift/`, iOS 26 and
later). For how to add a kit to an app, see the
[Flutter README](../flutter/README.md), the [KMP README](../kmp/README.md)
or the [SwiftUI README](../swift/README.md). The guide of the NSH kit is
[its README](../nsh/README.md).

- [Theming](theming.md): setting up the theme, colours (dynamic and from a
  seed), the kit's extra colour roles, type, corner radii, motion and
  haptics.
- [Components](components.md): every component of the three kits, a page
  for each family, with a picture and an example in each kit, and a table of which kit has what under which name.

## API reference

Every public declaration of the three kits has a doc comment, and every
parameter of the KMP kit's functions an `@param`: read them in your IDE
(for the SwiftUI kit, in Xcode's Quick Help), or generate HTML with
`dart doc` in `flutter/` and, for the SwiftUI kit, with DocC (Xcode's
Product > Build Documentation). CI checks that none is missing in the
Flutter and KMP kits: `flutter analyze` (the Flutter kit's
`analysis_options.yaml` turns on `public_member_api_docs` and
`comment_references`) and `python3 tools/check_docs.py` (the KMP kit).

## The examples are tests

Each example in these pages is copied from a test that compiles it and
renders it, and in the KMP and Flutter kits works it once:
`kmp/m3e-uikit/src/commonTest/kotlin/com/m3e/uikit/docs/DocSnippets.kt`
(rendered by `DocSnippetsUiTest`, on Android and the iOS simulator),
`flutter/test/docs/doc_snippets.dart` (rendered by
`doc_snippets_test.dart`) and
`swift/Tests/M3EUIKitTests/Docs/DocSnippets.swift` (rendered by
`DocSnippetsTests`, on the Mac, with `swift test`). To change an example,
edit it there, between its `// [START name]` and `// [END name]`, then run
`python3 tools/check_docs.py --fix` to copy it into the page. CI fails when
a page and its source differ.

## The pictures

They are the examples too, drawn light and dark: `python3
tools/guide_shots.py` takes them from the Flutter kit (which the KMP kit
matches) and, on an iOS simulator, from the SwiftUI kit. Run it after a
change to how a component looks. A page shows one where it has a line
`<!-- picture: NAME -->`, and `python3 tools/check_docs.py` checks that
every component has its picture.
