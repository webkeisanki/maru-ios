#!/usr/bin/env python3
"""Generate the AltStore source.json for the latest release."""
import datetime
import json
import os
import pathlib

repo = os.environ["GITHUB_REPOSITORY"]
base = f"https://github.com/{repo}/releases/download/latest"
size = pathlib.Path("Maru.ipa").stat().st_size
source = {
    "name": "マル",
    "identifier": "com.maru.maruapp.altstore",
    "sourceURL": f"{base}/source.json",
    "subtitle": "ロック画面とダイナミックアイランドにマルがおる",
    "description": "マルを起こすと、ロック画面とダイナミックアイランドに最大8時間マルが常駐します。ロック画面ウィジェット付き。インストール時に拡張機能は残してください。",
    "iconURL": f"{base}/icon.png",
    "website": f"https://github.com/{repo}",
    "tintColor": "FF9500",
    "apps": [{
        "name": "マル",
        "bundleIdentifier": "com.maru.maruapp",
        "developerName": "Maru",
        "subtitle": "ロック画面にマルがおる",
        "localizedDescription": "「マルを起こす」を押すと、ロック画面にマルのカード、ダイナミックアイランドに小さいマルが出ます（最大8時間）。時間帯で姿と一言が変わります。ロック画面・ホーム画面ウィジェット付き。インストール時に拡張機能を残すのを選択してください。",
        "iconURL": f"{base}/icon.png",
        "tintColor": "FF9500",
        "category": "entertainment",
        "screenshotURLs": [],
        "versions": [{
            "version": "1.0.0",
            "buildVersion": "1",
            "date": datetime.date.today().isoformat(),
            "localizedDescription": "最初の版。マルを起こす/寝かせる、Live Activity、ウィジェット。",
            "downloadURL": f"{base}/Maru.ipa",
            "size": size,
            "minOSVersion": "18.0",
        }],
    }],
    "news": [],
}
pathlib.Path("source.json").write_text(
    json.dumps(source, ensure_ascii=False, indent=2) + "\n")
print(pathlib.Path("source.json").read_text())
