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
"""Checks what the two kits must keep the same but cannot share as code.

Today: the haptic each style plays on Android. The KMP kit plays them in
`M3EPlatform.android.kt`; the Flutter kit's Android plugin plays them in
`Haptics.kt`. Both must use the same `VibrationEffect` primitive and scale,
and fall back to the same `HapticFeedbackConstants` value.

Run from anywhere: `python3 tools/check_kits.py`. Exits 0 when the kits
agree, 2 with a message for each difference otherwise.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
KMP = ROOT / "kmp/m3e-uikit/src/androidMain/kotlin/com/m3e/uikit/platform/M3EPlatform.android.kt"
PLUGIN = ROOT / "flutter/android/src/main/kotlin/com/m3e/uikit/flutter/Haptics.kt"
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


def main():
    kmp = kmp_haptics(KMP.read_text())
    plugin = plugin_haptics(PLUGIN.read_text())
    errors = []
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
    print(f"check_kits: haptics agree ({len(STYLES)} styles)")


if __name__ == "__main__":
    main()
