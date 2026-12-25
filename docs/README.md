# M3E UI Kit guide

How to use the two kits: the Flutter kit (`flutter/`) and the Kotlin
Multiplatform kit (`kmp/`). For how to add a kit to an app, see the
[Flutter README](../flutter/README.md) or the [KMP README](../kmp/README.md).

- [Theming](theming.md): setting up the theme, colours (dynamic and from a
  seed), the kit's extra colour roles, type, corner radii, motion and
  haptics.
- [Components](components.md): every component of both kits, with an example
  in each, and a table of which kit has what under which name.

## API reference

Every public declaration of both kits has a doc comment, and every
parameter of the KMP kit's functions an `@param`: read them in your IDE, or
generate HTML with `dart doc` in `flutter/`. CI checks that none is missing:
`flutter analyze` (the Flutter kit's `analysis_options.yaml` turns on
`public_member_api_docs` and `comment_references`) and
`python3 tools/check_docs.py` (the KMP kit).

## The examples are tests

Each example in these pages is copied from a test that compiles it, renders
it and works it once:
`kmp/m3e-uikit/src/commonTest/kotlin/com/m3e/uikit/docs/DocSnippets.kt`
(rendered by `DocSnippetsUiTest`, on Android and the iOS simulator) and
`flutter/test/docs/doc_snippets.dart` (rendered by
`doc_snippets_test.dart`). To change an example, edit it there, between its
`// [START name]` and `// [END name]`, then run
`python3 tools/check_docs.py --fix` to copy it into the page. CI fails when
a page and its source differ.
