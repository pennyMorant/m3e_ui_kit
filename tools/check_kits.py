#!/usr/bin/env python3
# Copyright 2026 pennyMorant
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
"""Checks what must stay the same across languages but cannot share code.

- The haptic each style plays on Android. The KMP kit plays them in
  `M3EPlatform.android.kt`; the Flutter kit's Android plugin plays them in
  `Haptics.kt`. Both must use the same `VibrationEffect` primitive and scale,
  and fall back to the same `HapticFeedbackConstants` value.
- The Flutter kit's Dart code and its Android plugin: the plugin class
  pubspec.yaml registers, the channels and methods both use, and the haptic
  style names Dart sends. A mismatch fails no Dart test: Dart catches the
  MissingPluginException and quietly falls back.
- The kit's own default labels (`M3EString`): the same entries, in the same
  order, with the same English and Chinese text in both kits.

Run from anywhere: `python3 tools/check_kits.py`. Exits 0 when the kits
agree, 2 with a message for each difference otherwise.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
KMP = ROOT / "kmp/m3e-uikit/src/androidMain/kotlin/com/m3e/uikit/platform/M3EPlatform.android.kt"
PLUGIN = ROOT / "flutter/android/src/main/kotlin/com/m3e/uikit/flutter/Haptics.kt"
PLUGIN_CLASS = ROOT / "flutter/android/src/main/kotlin/com/m3e/uikit/flutter/M3EUiKitPlugin.kt"
PUBSPEC = ROOT / "flutter/pubspec.yaml"
DART_HAPTICS = ROOT / "flutter/lib/src/platform/m3e_haptics.dart"
DART_COLOR = ROOT / "flutter/lib/src/theme/m3e_dynamic_color.dart"
KMP_STRINGS = ROOT / "kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/platform/M3EStrings.kt"
DART_STRINGS = ROOT / "flutter/lib/src/platform/m3e_strings.dart"
STYLES = ("selection", "light", "medium", "heavy")


def kmp_haptics(text):
    primitives = {
        m[1].lower(): (m[2], float(m[3]))
        for m in re.finditer(
            r"M3EHapticStyle\.(\w+) -> VibrationEffect\.Composition\.(PRIMITIVE_\w+) to ([\d.]+)f",
            text,
        )
    }
    fallbacks = {
        m[1].lower(): m[2]
        for m in re.finditer(r"M3EHapticStyle\.(\w+) -> HapticFeedbackConstants\.(\w+)", text)
    }
    return {
        style: (*primitives[style], fallbacks[style])
        for style in primitives
        if style in fallbacks
    }


def plugin_haptics(text):
    return {
        m[1]: (m[2], float(m[3]), m[4])
        for m in re.finditer(
            r'"(\w+)" -> HapticSpec\(\s*VibrationEffect\.Composition\.(PRIMITIVE_\w+),'
            r"\s*([\d.]+)f,\s*HapticFeedbackConstants\.(\w+),",
            text,
        )
    }


def plugin_contract_errors():
    errors = []
    pubspec = PUBSPEC.read_text()
    package = re.search(r"^\s*package:\s*([\w.]+)", pubspec, re.M)
    plugin_class = re.search(r"^\s*pluginClass:\s*(\w+)", pubspec, re.M)
    kotlin = PLUGIN_CLASS.read_text()
    if not package or not plugin_class:
        return ["pubspec.yaml names no android package and pluginClass"]
    if not re.search(rf"^package {re.escape(package[1])}$", kotlin, re.M) or not re.search(
        rf"^class {plugin_class[1]}\b", kotlin, re.M
    ):
        errors.append(
            f"pubspec.yaml registers {package[1]}.{plugin_class[1]}, which "
            f"{PLUGIN_CLASS.relative_to(ROOT)} does not declare"
        )
    kotlin_channels = set(re.findall(r'_CHANNEL = "([^"]+)"', kotlin))
    kotlin_methods = set(re.findall(r'^\s*"(\w+)" ->', kotlin, re.M))
    for path in (DART_HAPTICS, DART_COLOR):
        dart = path.read_text()
        for channel in re.findall(r"MethodChannel\(\s*'([^']+)'", dart):
            if channel not in kotlin_channels:
                errors.append(f"{path.name} uses channel '{channel}', the plugin has {sorted(kotlin_channels)}")
        for method in re.findall(r"invoke\w*Method<[^>]*>\(\s*'(\w+)'", dart):
            if method not in kotlin_methods:
                errors.append(f"{path.name} calls '{method}', the plugin answers {sorted(kotlin_methods)}")
    styles = re.search(r"enum M3EHapticStyle \{([^}]*)\}", DART_HAPTICS.read_text())
    # The values, without their doc comments.
    values = re.sub(r"//[^\n]*", "", styles[1]) if styles else ""
    dart_styles = {name.strip() for name in values.split(",") if name.strip()}
    plugin_styles = set(plugin_haptics(PLUGIN.read_text()))
    if dart_styles != plugin_styles:
        errors.append(f"Dart's M3EHapticStyle is {sorted(dart_styles)}, the plugin plays {sorted(plugin_styles)}")
    return errors


def strings(text, quote):
    """(entry, english, simplified, traditional) for each M3EString entry."""
    q = re.escape(quote)
    lit = rf"{q}((?:[^{q}\\]|\\.)*){q}"
    return [
        (name[0].lower() + name[1:], a, b, c)
        for name, a, b, c in re.findall(rf"^\s*(\w+)\(\s*{lit},\s*{lit},\s*{lit},?\s*\)", text, re.M)
    ]


def string_errors():
    kmp = strings(KMP_STRINGS.read_text(), '"')
    dart = strings(DART_STRINGS.read_text(), "'")
    if not kmp or not dart:
        return [f"read no M3EString entries (KMP {len(kmp)}, Dart {len(dart)}); has the table's form changed?"]
    if kmp != dart:
        return [f"M3EString differs: KMP {kmp}, Dart {dart}"]
    return []


def main():
    kmp = kmp_haptics(KMP.read_text())
    plugin = plugin_haptics(PLUGIN.read_text())
    errors = plugin_contract_errors() + string_errors()
    for name, table, path in (("KMP", kmp, KMP), ("plugin", plugin, PLUGIN)):
        if set(table) != set(STYLES):
            errors.append(
                f"{name}: read styles {sorted(table)} from {path.relative_to(ROOT)}, "
                f"expected {list(STYLES)}; has the table's form changed?"
            )
    for style in STYLES:
        if style in kmp and style in plugin and kmp[style] != plugin[style]:
            errors.append(f"haptic '{style}': KMP plays {kmp[style]}, the Flutter plugin {plugin[style]}")
    if errors:
        for error in errors:
            print(f"check_kits: {error}", file=sys.stderr)
        sys.exit(2)
    print(
        f"check_kits: haptics agree ({len(STYLES)} styles); the plugin and Dart agree; "
        f"the default labels agree ({len(strings(DART_STRINGS.read_text(), chr(39)))})"
    )


if __name__ == "__main__":
    main()
