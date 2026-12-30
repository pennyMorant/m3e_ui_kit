#!/bin/zsh
# The SwiftUI kit's gallery app (swift/Gallery), for the iOS Simulator.
#
#   tools/swift_gallery.sh build
#       Builds .build/gallery/M3EGallery.app against the kit's public API.
#       Needs no simulator.
#   tools/swift_gallery.sh shoot UDID OUTDIR [PAGE...]
#       Installs the app on the booted simulator UDID and screenshots each
#       page (all by default) in light, dark and at an accessibility text
#       size, into OUTDIR as PAGE-light.png, PAGE-dark.png, PAGE-ax.png.
#       It sets that simulator's appearance and text size as it goes, and
#       puts them back to light and the standard size: use a simulator of
#       your own for it.
set -euo pipefail

root=${0:A:h:h}
out=$root/.build/gallery
app=$out/M3EGallery.app
target=arm64-apple-ios26.0-simulator

build() {
  rm -rf $out && mkdir -p $app
  local sources=(${(f)"$(find $root/swift/Sources/M3EUIKit -name '*.swift' | sort)"})
  xcrun --sdk iphonesimulator swiftc -target $target -swift-version 6 \
    -module-name M3EUIKit -parse-as-library -emit-library -static \
    -emit-module -emit-module-path $out/M3EUIKit.swiftmodule \
    -o $out/libM3EUIKit.a $sources
  xcrun --sdk iphonesimulator swiftc -target $target -swift-version 6 \
    -module-name M3EGallery -parse-as-library -I $out -L $out -lM3EUIKit \
    -o $app/M3EGallery $root/swift/Gallery/*.swift \
    $root/swift/Tests/M3EUIKitTests/Docs/Doc{Examples,Snippets,SnippetsDisplay,SnippetsShell}.swift
  cp $root/swift/Gallery/Info.plist $app/
  codesign --sign - --force $app >/dev/null 2>&1
  echo "Built $app"
}

shoot() {
  local udid=$1 dir=$2
  shift 2
  local pages=("$@")
  if (( ${#pages} == 0 )); then
    pages=(${(f)"$(sed -n '/static let names = \[/,/\]/p' $root/swift/Gallery/GalleryPages.swift | grep -o '"[^"]*"' | tr -d '"')"})
  fi
  [[ -d $app ]] || build
  mkdir -p $dir
  xcrun simctl install $udid $app
  local variant
  for variant in light dark ax; do
    case $variant in
      light) xcrun simctl ui $udid appearance light; xcrun simctl ui $udid content_size large ;;
      dark) xcrun simctl ui $udid appearance dark; xcrun simctl ui $udid content_size large ;;
      ax) xcrun simctl ui $udid appearance light; xcrun simctl ui $udid content_size accessibility-extra-large ;;
    esac
    local page
    for page in $pages; do
      xcrun simctl launch --terminate-running-process $udid io.github.pennymorant.m3e.gallery -page $page >/dev/null
      sleep 3
      xcrun simctl io $udid screenshot $dir/$page-$variant.png >/dev/null 2>&1
    done
  done
  xcrun simctl terminate $udid io.github.pennymorant.m3e.gallery >/dev/null 2>&1 || true
  xcrun simctl ui $udid appearance light
  xcrun simctl ui $udid content_size large
  echo "Shot ${#pages} pages into $dir"
}

case ${1:-} in
  build) build ;;
  shoot) shift; (( $# >= 2 )) || { echo "usage: $0 shoot UDID OUTDIR [PAGE...]" >&2; exit 2; }; shoot "$@" ;;
  *) echo "usage: $0 build | shoot UDID OUTDIR [PAGE...]" >&2; exit 2 ;;
esac
