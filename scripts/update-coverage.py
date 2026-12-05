#!/usr/bin/env python3
"""Regenerate docs/deepin-app-coverage.md from the linuxdeepin GitHub org.

The status of every upstream repository is derived from this overlay and the
current system:

  installed  package is in the overlay and installed
  overlay    package is in the overlay but not installed
  missing    no package with a matching name exists in the overlay

Set GITHUB_TOKEN to avoid the anonymous API rate limit.
"""

import json
import os
import subprocess
import sys
import time
import urllib.error
import urllib.request

ORG = "linuxdeepin"
EXTRA = {"image-center", "image-editor"}
ALIASES = {
    "deepin-anything": "deepin-anything-dkms",
}
TRANSLATIONS = {
    "EchoFlow \u58f0\u6d41\u8f93\u5165\u6cd5\u662f\u4e00\u6b3e\u9762\u5411 deepin \u7528\u6237\u7684\u79bb\u7ebf\u8bed\u97f3\u8f93\u5165\u6cd5\u3002":
        "Offline voice input method for Deepin users.",
    "wine \u7684\u76f8\u5173\u8865\u4e01": "Wine patches.",
}
NOTES = {
    "dde-dock": "DDE 25 uses dde-shell, so it is not installed.",
    "dde-kwin": "Legacy KWin fork name; this overlay packages deepin-kwin.",
    "dde-launcher": "Replaced upstream by dde-launchpad.",
    "dde-qtintegration": "Qt 5 integration; this overlay ships deepin-qt6integration.",
    "dde-settings-default": "This overlay ships a local dde-default-settings package instead.",
    "dde-wallpapers": "Base wallpaper package; the overlay ships deepin-wallpapers and a minimal dde-wallpaper.",
    "dde-wayland-config": "Merged into dde-session upstream.",
    "deepin-anything": "Provided by the deepin-anything-dkms package.",
    "deepin-devicemanager": "Not packaged: the QApt dependency is unavailable.",
    "deepin-editor": "Markdown preview pulls in QtWebEngine.",
    "deepin-face": "The SeetaFace stack was dropped from this overlay.",
    "deepin-fcitxconfigtool-plugin": "Qt 5 variant; this overlay ships deepin-fcitx5configtool-plugin.",
    "deepin-ocr": "The overlay ships deepin-ocr-plugin-manager instead.",
    "deepin-settings-default": "This overlay ships a local dde-default-settings package instead.",
    "deepin-voice-note": "Not packaged: upstream is Qt 5 / DTK 5 only.",
}


def run(cmd):
    return subprocess.run(cmd, check=True, capture_output=True, text=True).stdout


def overlay_packages(root):
    return {
        name
        for name in os.listdir(os.path.join(root, "dde-base"))
        if os.path.isdir(os.path.join(root, "dde-base", name))
    }


def installed_packages():
    try:
        lines = run(["qlist", "-IC", "dde-base"]).splitlines()
    except (FileNotFoundError, subprocess.CalledProcessError):
        return set()
    return {line.split("/", 1)[1] for line in lines if "/" in line}


def fetch_repos():
    repos = []
    page = 1
    headers = {"Accept": "application/vnd.github+json"}
    token = os.environ.get("GITHUB_TOKEN")
    if token:
        headers["Authorization"] = "Bearer " + token
    while True:
        url = f"https://api.github.com/orgs/{ORG}/repos?per_page=100&page={page}&sort=full_name"
        req = urllib.request.Request(url, headers=headers)
        for attempt in range(1, 5):
            try:
                with urllib.request.urlopen(req, timeout=60) as resp:
                    batch = json.loads(resp.read())
                break
            except (OSError, ValueError) as exc:
                if attempt == 4:
                    raise
                print(f"fetch page {page} failed ({exc}); retrying", file=sys.stderr)
                time.sleep(3 * attempt)
        if not batch:
            break
        repos.extend(batch)
        if len(batch) < 100:
            break
        page += 1
    return repos


def clean_description(repo):
    text = repo.get("description") or ""
    if text.startswith("A compatibility layer to run deepin"):
        text = "A compatibility layer for older Deepin applications."
    text = TRANSLATIONS.get(text, text)
    text = " ".join(text.split())
    return text.replace("|", "\\|")


def main():
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    overlay = overlay_packages(root)
    installed = installed_packages()
    all_repos = fetch_repos()

    selected = [
        repo
        for repo in all_repos
        if not repo["archived"]
        and (repo["name"].startswith(("dde", "deepin")) or repo["name"] in EXTRA)
    ]
    selected.sort(key=lambda repo: repo["name"])

    rows = []
    counts = {"installed": 0, "overlay": 0, "missing": 0}
    for repo in selected:
        name = repo["name"]
        package = ALIASES.get(name, name)
        if package not in overlay:
            status = "missing"
        elif package in installed:
            status = "installed"
        else:
            status = "overlay"
        counts[status] += 1

        notes = [clean_description(repo)]
        if name in NOTES:
            notes.append(NOTES[name])
        note = "; ".join(note.rstrip(".") for note in notes if note)
        rows.append(f"| {name} | {status} | {note} |")

    lines = [
        "# Deepin upstream application coverage",
        "",
        f"Source: <https://github.com/orgs/{ORG}/repositories> "
        "(regenerated by `scripts/update-coverage.py`).",
        "",
        f"- Upstream repositories in the organization: {len(all_repos)}",
        f"- DDE application repositories: {len(selected)}",
        f"- Installed from this overlay: {counts['installed']}",
        f"- Packaged in this overlay but not installed: {counts['overlay']}",
        f"- Not packaged: {counts['missing']}",
        "",
        "Scope: non-archived `dde-*` and `deepin-*` repositories, plus "
        "`image-center` and `image-editor`. Status is derived from the "
        "`dde-base/` directory of this overlay and `qlist -IC dde-base`.",
        "",
        "| Repository | Status | Notes |",
        "|---|---|---|",
        *rows,
    ]
    output = os.path.join(root, "docs", "deepin-app-coverage.md")
    with open(output, "w", encoding="utf-8") as handle:
        handle.write("\n".join(lines) + "\n")
    print(
        f"wrote {output}: {len(selected)} repos, "
        f"{counts['installed']} installed, {counts['overlay']} overlay, "
        f"{counts['missing']} missing"
    )


if __name__ == "__main__":
    sys.exit(main())
