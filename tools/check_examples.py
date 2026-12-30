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
"""Checks that each kit's example app shows every public component of the kit.

A component is a Flutter widget, a composable, a SwiftUI view or `View`
modifier, or an NSH component, whose name starts with `M3E` (`m3e` for a
modifier). It is shown when the example app's sources name it.

Run from anywhere: `python3 tools/check_examples.py`. Exits 0 when nothing is
missing, 2 with a message for each component that is.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# Shown by way of another component, or with nothing of their own to show.
NOT_BY_NAME = {
    "Flutter": {
        "M3EFloatingSnackBar": "what M3ESnackBarHost shows",
        "M3ELegacyMaterialBridge": "for apps on package:flutter's own Material",
        "M3EShortNavigationBar": "M3ENavBar's standard variant",
        "M3EShortNavigationBarItem": "M3EShortNavigationBar's items",
        "M3EFabMenu": "M3EExpandableFab's menu",
        "M3EFabMenuItem": "M3EFabMenu's items",
        "M3EToggleFab": "M3EExpandableFab's button",
        "M3EAppBarOverflowIndicator": "M3EAppBarRow's own menu button",
        "M3EAppBarColumn": "M3EAppBarRow, upright",
        "M3EVerticalFloatingToolbar": "M3EHorizontalFloatingToolbar, upright",
    },
    "KMP": {"M3EFloatingSnackBar": "what M3ESnackBarHost shows"},
    "SwiftUI": {"M3ENavBar": "M3EShellNavBar's tab bar, of either kind"},
    "NSH": {
        "M3EShellNavBar": "M3ENavigationSuiteScaffold's bar",
        "M3ENavBar": "M3ENavigationSuiteScaffold's bar, of either kind",
        "M3EFloatingSnackBar": "what showM3ESnackBar shows",
        "M3ESwitch": "M3EToggleRow's switch",
    },
}


def text(folder: str, *suffixes: str) -> str:
    """Every source under [folder] with one of [suffixes], joined."""
    files = (f for f in sorted((ROOT / folder).rglob("*")) if f.suffix in suffixes and "build" not in f.parts)
    return "\n".join(f.read_text(encoding="utf-8") for f in files)


def flutter() -> tuple[set[str], str]:
    api = (ROOT / "flutter/api/m3e_ui_kit.api").read_text(encoding="utf-8")
    widgets = re.findall(r"^class (M3E\w+)(?:<.*?>)? extends (?:Stateless|Stateful)Widget", api, re.M)
    return set(widgets), text("flutter/example/lib", ".dart")


def kmp() -> tuple[set[str], str]:
    source = text("kmp/m3e-uikit/src/commonMain", ".kt")
    composable = r"@Composable\n(?:@.*\n)*(?:public )?fun (?:<.*?> )?(?:\w+\.)?(M3E\w+)\("
    return set(re.findall(composable, source)), text("kmp/sample/src/commonMain", ".kt")


def swiftui() -> tuple[set[str], str]:
    source = text("swift/Sources", ".swift")
    views = re.findall(r"^public struct (M3E\w+)(?:<.*>)?: View\b", source, re.M)
    modifiers = re.findall(r"^    public func (m3e\w+)(?:<.*>)?\(", source, re.M)
    return {*views, *modifiers}, text("swift/Gallery", ".swift")


def nsh() -> tuple[set[str], str]:
    exported = set(re.findall(r"\bM3E\w+", (ROOT / "nsh/src/index.tsx").read_text(encoding="utf-8")))
    components = set(re.findall(r"^export function (M3E\w+)", text("nsh/src", ".tsx"), re.M))
    example = (ROOT / "nsh/example/App.tsx").read_text(encoding="utf-8") + text("nsh/example/pages", ".tsx")
    return components & exported, example


def main() -> int:
    missing = 0
    counts = []
    for kit, read in {"Flutter": flutter, "KMP": kmp, "SwiftUI": swiftui, "NSH": nsh}.items():
        components, example = read()
        if len(components) < 20:
            print(f"{kit}: found only {len(components)} components; has the source moved?", file=sys.stderr)
            missing += 1
        for name in sorted(components - NOT_BY_NAME[kit].keys()):
            if not re.search(rf"\b{name}\b", example):
                print(f"{kit}: the example app does not show {name}", file=sys.stderr)
                missing += 1
        for name in sorted(NOT_BY_NAME[kit].keys() - components):
            print(f"{kit}: NOT_BY_NAME lists {name}, which is no component", file=sys.stderr)
            missing += 1
        counts.append(f"{len(components)} in {kit}")
    if missing:
        return 2
    print(f"check_examples: every component is shown ({', '.join(counts)})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
