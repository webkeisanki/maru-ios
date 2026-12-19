#!/usr/bin/env python3
"""Decode base64 image assets into asset catalogs.

Images are stored as UTF-8 base64 text in assets-b64/ so the whole
repository stays text-only; CI materialises the PNGs before building.
"""
import base64
import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
B64 = ROOT / "assets-b64"
INFO = {"author": "xcode", "version": 1}


def write_json(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2) + "\n")


def decode(name):
    return base64.b64decode((B64 / f"{name}.png.b64").read_text())


for catalog in (ROOT / "SharedAssets.xcassets", ROOT / "App" / "Assets.xcassets"):
    write_json(catalog / "Contents.json", {"info": INFO})

for name in ("maru-book", "maru-study", "maru-kotatsu", "maru-sleep"):
    imageset = ROOT / "SharedAssets.xcassets" / f"{name}.imageset"
    imageset.mkdir(parents=True, exist_ok=True)
    (imageset / f"{name}.png").write_bytes(decode(name))
    write_json(imageset / "Contents.json", {
        "images": [{"filename": f"{name}.png", "idiom": "universal"}],
        "info": INFO,
    })

iconset = ROOT / "App" / "Assets.xcassets" / "AppIcon.appiconset"
iconset.mkdir(parents=True, exist_ok=True)
(iconset / "icon.png").write_bytes(decode("icon"))
write_json(iconset / "Contents.json", {
    "images": [{"filename": "icon.png", "idiom": "universal",
                "platform": "ios", "size": "1024x1024"}],
    "info": INFO,
})
(ROOT / "icon.png").write_bytes(decode("icon"))
print("assets ready")
