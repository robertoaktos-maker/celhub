"""Aplica o preset CelHub (celhub-lgk500-preset.json) no agente local via PUT /api/settings."""

from __future__ import annotations

import json
import urllib.request
from pathlib import Path

API_BASE = "http://127.0.0.1:8765"
PRESET_PATH = Path(__file__).resolve().parent.parent / "presets" / "celhub-lgk500-preset.json"


def main() -> None:
    preset = json.loads(PRESET_PATH.read_text(encoding="utf-8"))
    with urllib.request.urlopen(f"{API_BASE}/api/settings", timeout=5) as resp:
        cfg = json.loads(resp.read().decode("utf-8"))

    for section in ("display", "windowsSession", "charge", "antigravity", "claude"):
        cfg.setdefault(section, {}).update(preset.get(section, {}))

    cfg["libreHardwareMonitorPort"] = preset.get("libreHardwareMonitorPort", 8085)
    cfg["nvidiaSmi"] = preset.get("nvidiaSmi", True)

    pages = cfg.setdefault("pages", [])
    existing_pages = {p.get("id") for p in pages}
    for idx, page in enumerate(preset.get("pages", []), start=1):
        if page["id"] not in existing_pages:
            pages.insert(idx, page)

    rules = cfg.setdefault("rules", [])
    existing_rules = {r.get("id") for r in rules}
    for rule in preset.get("rules", []):
        if rule["id"] not in existing_rules:
            rules.append(rule)

    req = urllib.request.Request(
        f"{API_BASE}/api/settings",
        data=json.dumps(cfg, ensure_ascii=False, indent=2).encode("utf-8"),
        headers={"Content-Type": "application/json"},
        method="PUT",
    )
    with urllib.request.urlopen(req, timeout=5) as resp:
        print(f"OK ({resp.status}): preset CelHub aplicado com sucesso.")


if __name__ == "__main__":
    main()
