#!/usr/bin/env python3
"""Self-check for scripts/entropy-theme preset and seed rendering."""

import json
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCRIPT = ROOT / "scripts" / "entropy-theme"


def main() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp) / "preset"
        res = subprocess.run(
            [sys.executable, str(SCRIPT), "--preset", "gruvbox-dark", "--out-dir", str(out)],
            capture_output=True,
            text=True,
            check=True,
        )
        assert json.loads(res.stdout)["id"] == "gruvbox-dark"
        for name in ("palette.json", "foot.ini", "gtk.css", "nvim.lua", "niri.kdl", "fastfetch.jsonc"):
            content = (out / name).read_text()
            assert "{{" not in content and "}}" not in content, f"Unresolved token in {name}"
        assert "282828" in (out / "foot.ini").read_text()

        seed_out = Path(tmp) / "seed"
        subprocess.run(
            [sys.executable, str(SCRIPT), "--seed", "#89b4fa", "--out-dir", str(seed_out)],
            capture_output=True,
            text=True,
            check=True,
        )
        pal = json.loads((seed_out / "palette.json").read_text())
        assert pal["variant"] == "dark" and len(pal["terminal"]["palette"]) == 16
        assert json.loads((seed_out / "fastfetch.jsonc").read_text())["display"]["color"]["keys"].startswith("38;2;")
    print("test_entropy_theme: OK")


if __name__ == "__main__":
    main()
