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
"""Takes the guide's pictures, light and dark, from the guide's own examples.

    python3 tools/guide_shots.py            both looks
    python3 tools/guide_shots.py flutter    Material's, from the Flutter kit
    python3 tools/guide_shots.py swift      iOS's, from the SwiftUI kit

- flutter: flutter/test/docs/guide_shots.dart draws them, without a device.
- swift: the gallery app (swift/Gallery) shows each example on a simulator
  this script makes for itself, in a folder of its own, and deletes after:
  the simulators you have are not touched. Needs a Mac with Xcode 26 and an
  iOS 26 simulator runtime.

The pictures go into docs/images/ as NAME-material-light.webp and so on.
A page shows one where it has a line `<!-- picture: NAME -->`; the line
after it is written by `python3 tools/check_docs.py --fix`, which also
checks that no picture is missing or left over.

Needs Pillow (`pip3 install pillow`). Run it after a change to how a
component looks, and look at what changed before committing: CI does not
compare the pictures, as each machine draws text a little differently.
"""

import json
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

from PIL import Image, ImageChops

ROOT = Path(__file__).resolve().parent.parent
IMAGES = ROOT / "docs/images"
APP_ID = "io.github.pennymorant.m3e.gallery"

# The SwiftUI examples: the button to press first, and which part of the
# screen to keep. "fit" is the example and a margin; ("top", 200) the
# top 200 points of the screen below the Dynamic Island, and so on.
SWIFT = {
    "confirm_button": (None, "fit"),
    "pill_segmented_control": (None, "fit"),
    "selectable_pill_group": (None, "fit"),
    "expandable_pill_tile": ("Currency", "fit"),
    "step_slider_card": (None, "fit"),
    "range_slider": (None, "fit"),
    "add_fab": (None, ("bottom", 220)),
    "segmented_card_list": (None, "fit"),
    "form": (None, "fit"),
    "search_bar": (None, "fit"),
    "nav_bar": (None, ("bottom", 280)),
    "expandable_fab": ("Quick actions", ("bottom", 300)),
    "app_bars": (None, ("top", 120)),
    "confirm_dialog": ("Delete entry", ("middle", 420)),
    "bottom_sheet": ("Sort", ("bottom", 400)),
    "option_sheet": ("Sort by Date", ("bottom", 400)),
    "floating_snack_bar": (None, ("bottom", 220)),
    "empty_state": (None, "fit"),
    "error_state": (None, "fit"),
    "loading": (None, ("top", 480)),
    "currency_text": (None, "fit"),
    "progress": (None, "fit"),
    "stat_bento": (None, "fit"),
    "capsule_bar_chart": (None, "fit"),
    "pressable_card": (None, "fit"),
    "carousel": (None, "fit"),
    "badges": (None, "fit"),
}
ISLAND = 56  # points at the screen's top, of the status bar and the camera
MARGIN = 24  # points around a "fit" example, as in the Flutter pictures


def run(*command, **options):
    return subprocess.run([str(c) for c in command], check=True, text=True, **options)


def save(image, name, kit, scheme):
    IMAGES.mkdir(parents=True, exist_ok=True)
    # Two pixels to a point is enough for a page.
    image.convert("RGB").save(IMAGES / f"{name}-{kit}-{scheme}.webp", quality=88, method=6)


def shoot_flutter(folder):
    run("flutter", "test", "test/docs/guide_shots.dart", f"--dart-define=SHOTS={folder}", cwd=ROOT / "flutter")
    shots = sorted(folder.glob("*.png"))
    for shot in shots:
        name, _, scheme = shot.stem.split("-")
        save(Image.open(shot), name, "material", scheme)
    return len(shots)


def crop(image, part, scale):
    width, height = image.size
    if part == "fit":
        background = Image.new("RGB", image.size, image.getpixel((2, height // 2)))
        image = image.copy()
        image.paste(background.crop((0, 0, width, ISLAND * scale)))
        box = ImageChops.difference(image, background).convert("L").point(lambda v: 255 if v > 6 else 0).getbbox()
        if box is None:
            raise SystemExit("an example drew nothing")
        margin = MARGIN * scale
        return image.crop((0, max(0, box[1] - margin), width, min(height, box[3] + margin)))
    side, points = part
    kept = points * scale
    top = {"top": ISLAND * scale, "middle": (height - kept) // 2, "bottom": height - kept}[side]
    return image.crop((0, top, width, top + kept))


def shoot_swift(folder):
    run(ROOT / "tools/swift_gallery.sh", "build")
    devices = folder / "devices"
    devices.mkdir()

    def simctl(*arguments, **options):
        return run("xcrun", "simctl", "--set", devices, *arguments, **options)

    runtimes = json.loads(run("xcrun", "simctl", "list", "runtimes", "-j", capture_output=True).stdout)["runtimes"]
    runtime = [r for r in runtimes if r["isAvailable"] and r["version"].startswith("26.")][-1]["identifier"]
    phone = simctl("create", "guide-shots", "iPhone 17", runtime, capture_output=True).stdout.strip()
    try:
        simctl("boot", phone)
        simctl("bootstatus", phone, "-b", stdout=subprocess.DEVNULL)
        # SwiftUI says which buttons there are, to press them, only to an
        # assistive app.
        for key in ("AccessibilityEnabled", "ApplicationAccessibilityEnabled", "AutomationEnabled"):
            simctl("spawn", phone, "defaults", "write", "com.apple.Accessibility", key, "-bool", "true")
        simctl("install", phone, ROOT / ".build/gallery/M3EGallery.app")
        for scheme in ("light", "dark"):
            simctl("ui", phone, "appearance", scheme)
            for name, (press, part) in SWIFT.items():
                simctl("launch", "--terminate-running-process", phone, APP_ID, "-example", name,
                       *(["-press", press] if press else []), stdout=subprocess.DEVNULL)
                # A snack bar leaves after 4 seconds.
                time.sleep(3.5 if press else 2.5)
                shot = folder / f"{name}.png"
                simctl("io", phone, "screenshot", shot, stderr=subprocess.DEVNULL)
                image = crop(Image.open(shot).convert("RGB"), part, 3)
                save(image.resize((image.width * 2 // 3, image.height * 2 // 3), Image.LANCZOS), name, "ios", scheme)
    finally:
        simctl("shutdown", phone)
        simctl("delete", phone)
    return len(SWIFT) * 2


def main(kits):
    if set(kits) - {"flutter", "swift"}:
        print(__doc__)
        return 2
    folder = Path(tempfile.mkdtemp(prefix="guide-shots-"))
    try:
        if not kits or "flutter" in kits:
            print(f"{shoot_flutter(folder)} pictures from the Flutter kit")
        if not kits or "swift" in kits:
            print(f"{shoot_swift(folder)} pictures from the SwiftUI kit")
    finally:
        shutil.rmtree(folder, ignore_errors=True)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
