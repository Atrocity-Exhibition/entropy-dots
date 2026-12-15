#!/usr/bin/env python3
"""Self-check for scripts/entropy-theme preset, variant flip, targets, and seed rendering."""

import json
import os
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
            capture_output=True, text=True, check=True,
        )
        assert json.loads(res.stdout)["id"] == "gruvbox-dark"
        for name in ("palette.json", "foot.ini", "gtk.css", "nvim.lua", "niri.kdl", "fastfetch.jsonc"):
            content = (out / name).read_text()
            assert "{{" not in content and "}}" not in content, f"Unresolved token in {name}"
        assert "282828" in (out / "foot.ini").read_text()

        # Verify --light flips gruvbox-dark to gruvbox-light
        flip_out = Path(tmp) / "flip"
        res_flip = subprocess.run(
            [sys.executable, str(SCRIPT), "--preset", "gruvbox-dark", "--light", "--out-dir", str(flip_out)],
            capture_output=True, text=True, check=True,
        )
        assert json.loads(res_flip.stdout)["variant"] == "light"

        # Verify --targets + --apply writes gtk.css @import & fastfetch colors
        cfg_dir = Path(tmp) / "cfg"
        for sub in ("foot", "gtk-3.0", "gtk-4.0", "fastfetch"):
            (cfg_dir / sub).mkdir(parents=True, exist_ok=True)
        (cfg_dir / "fastfetch" / "config.jsonc").write_text('{"display": {"separator": "  "}}\n')
        env = os.environ.copy()
        env["XDG_CONFIG_HOME"] = str(cfg_dir)
        subprocess.run(
            [sys.executable, str(SCRIPT), "--preset", "nord", "--out-dir", str(Path(tmp) / "nord"), "--apply", "--targets", "gtk,fastfetch"],
            env=env, capture_output=True, text=True, check=True,
        )
        assert (cfg_dir / "gtk-3.0" / "entropy-colors.css").exists()
        assert "entropy-colors.css" in (cfg_dir / "gtk-3.0" / "gtk.css").read_text()
        assert not (cfg_dir / "foot" / "entropy-colors.ini").exists()
        ff_data = json.loads((Path(tmp) / "nord" / "fastfetch-merged.jsonc").read_text())
        assert ff_data["display"]["color"]["keys"].startswith("38;2;")

        seed_out = Path(tmp) / "seed"
        subprocess.run(
            [sys.executable, str(SCRIPT), "--seed", "#89b4fa", "--out-dir", str(seed_out)],
            capture_output=True, text=True, check=True,
        )
        pal = json.loads((seed_out / "palette.json").read_text())
        assert pal["variant"] == "dark" and len(pal["terminal"]["palette"]) == 16
    print("test_entropy_theme: OK")


if __name__ == "__main__":
    main()
