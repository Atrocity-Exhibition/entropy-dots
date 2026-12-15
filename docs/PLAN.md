# entropy-dots — Rebuild Plan & Architecture

`entropy-dots` is a clean rebuild of iNiR dotfiles and Quickshell modules—not a folder reshuffle. Every feature lives at a predictable path with a unified schema and explicit IPC/service boundaries.

---

## 1. Design Principles

- **Single shell, no family switching**: Built around the `ii`/Material visual system. No `panelFamily` switching (`material` / `waffle` / `iris` / `nihil`), no `FamilyTransitionOverlay`, and no multi-family `Plugins` loader machinery.
- **Modular boundaries**: Core state/services live in `core/` + `services/`. Every shell surface (bars, dock, sidebars, dashboard, overview/orbit, wallpaper-switcher, settings) is self-contained and registers via clear state/IPC contracts.
- **Easy navigation**: Predictable directory names matching the feature (`bars/ii/`, `bars/pill/`, `bars/iris/`, `widgets/clock/`, `wallpaper-switcher/`).
- **Lean config & IPC**: Clean schema keys under `~/.config/entropy-dots/config.json` (array keys replace wholesale on deep-merge with `defaults/config.json`, while deleted user keys fall back to defaults).
- **Symlink-safe repo resolution**: `install.sh` records `$XDG_CONFIG_HOME/entropy-dots/repo_path`, allowing both `entropy run` (`ENTROPY_QS_DIR`) and `qs -c entropy-dots` to resolve `defaults/` and `scripts/` reliably.

---

## 2. Implemented Scope vs. Deferred / Dropped

### Implemented
- **Shell core**: `shell.qml` (single `ShellRoot`, tiered startup, `IpcHandler` targets), `core/` (`Config`, `GlobalStates`, `Appearance`), `services/` (`NiriService`, `Audio`, `Notifications`, `MprisService`, `Battery`, `IdleService` using `Quickshell.Wayland` `IdleMonitor` + lock-before-suspend, `Wallpapers`, `ThemeService`).
- **Bars (`quickshell/bars/`)**:
  - `ii/` — classic & islands bar (`IiBar.qml`).
  - `pill/` — morphing pill bar (`PillBar.qml`).
  - `iris/` — standalone notch/island bar (`IrisBar.qml`).
- **Primary shell surfaces**:
  - `background/` — fallback background layer (`Background.qml`), while `awww-daemon` + `awww-daemon --namespace backdrop` render the active desktop and Niri overview backdrop wallpapers (matched in `80-layer-rules.kdl`).
  - `dock/` — dock (`classic` / `notch` / `island`).
  - `sidebars/ii/` — left & right sidebars (quick toggles, media, notepad, calendar/week, open windows).
  - `dashboard/` — centered hub panel.
  - `overview/` — launcher/search + **Orbit** (`orbital` / `stage`, hot corner, workspace previews).
  - `wallpaper-switcher/` — **skew-only** (`WallpaperSwitcher.qml`, wired directly to IPC/hotkeys).
  - `workspace-strip/` — edge workspace navigation strip.
  - `widgets/clock/` — desktop clock widget (`DesktopWidgets.qml`, `ClockWidget.qml`).
  - `settings.qml` + `settings/` — unified `ii`/Material settings UI (see [SETTINGS.md](./SETTINGS.md)).
- **Overlays (`quickshell/overlays/`)**:
  - `LockScreen.qml`, `PolkitDialog.qml`, `Osd.qml` (volume, mic, brightness), `NotificationPopups.qml`, `SessionScreen.qml`, `CloseConfirm.qml`, `ToolsOverlay.qml`, `RegionSelector.qml`, `ClipboardPanel.qml`, `Cheatsheet.qml`, `MediaControls.qml`, `AltSwitcher.qml`.
- **Tooling, installer & dotfiles**:
  - `scripts/` — `entropy` CLI/IPC wrapper (with brightness OSD sync and `float-toggle`), `entropy-theme` (Gogh + image color pipeline), `niri-float-toggle`, `tests/test_entropy_theme.py`.
  - `defaults/` — `config.json`, `themes.json` (30 Gogh presets with synthesized light/dark pairs), and target templates in `defaults/colors/templates/` (`foot.ini`, `gtk.css`, `nvim.lua`, `niri.kdl`, `fastfetch.jsonc`).
  - `install.sh`, `pkglist.txt`, `requirements.txt` — Arch Linux package install and dotfile symlinking (`fish`, `foot`, `fastfetch`, `niri`, `quickshell/entropy-dots`, `~/.local/bin/entropy`, `~/.local/bin/niri-float-toggle`).

### Deferred
- **Unbuilt optional services/widgets**: Dedicated `network`, `bluetooth`, and `power-profiles` service singletons; `weather` and `media` desktop widgets; AI chat sidebar / `AiPage` configuration.

### Dropped
- **Shell-family switching**: `waffle/`, `nihil/`, full `iris/` family shell, `FamilyPartLoader`, `FamilyTransitionOverlay`, and `Plugins` family-management boilerplate.
- **Mascot & Control Panel**: Mascot sprites/companion/widgets and `controlPanel/` (`iiControlPanel`) — toggles/media live in `sidebars/ii/` and `dashboard/`.
- **Misc bloat**: `Hub` store, `Arrange` nav-editor, `japaneseLookup`, `rest` screen, and non-skew wallpaper picker modes (`grid` / `gallery` / `launcher`).

---

## 3. Repository Layout

```text
entropy-dots/
├── install.sh                         # Arch pkglist + dotfile symlink installer
├── pkglist.txt                        # Pacman package list
├── requirements.txt                   # System & tool requirements reference
├── docs/
│   ├── PLAN.md
│   └── SETTINGS.md
├── quickshell/
│   ├── shell.qml                      # Single ShellRoot, IPC targets, IdleService wiring
│   ├── settings.qml                   # Standalone settings window entrypoint
│   ├── core/                          # Config, GlobalStates, Appearance
│   ├── services/                      # NiriService, Audio, Notifications, MprisService, Battery, IdleService, Wallpapers, ThemeService
│   ├── bars/
│   │   ├── common/                    # StatusCluster, Workspaces, MediaChip, Tray helpers
│   │   ├── ii/                        # Classic & islands bar
│   │   ├── pill/                      # Morphing pill bar
│   │   └── iris/                      # Standalone notch bar
│   ├── background/                    # Fallback background layer
│   ├── dock/                          # Dock surface
│   ├── sidebars/ii/                   # Left & right sidebars
│   ├── dashboard/                     # Hub dashboard
│   ├── overview/                      # Overview search + Orbit
│   ├── wallpaper-switcher/            # Skew-only wallpaper switcher
│   ├── workspace-strip/               # Edge workspace strip
│   ├── widgets/clock/                 # DesktopWidgets host + ClockWidget
│   ├── overlays/                      # Osd, LockScreen, SessionScreen, NotificationPopups, etc.
│   └── settings/                      # Unified Settings chrome, ui components & 22 pages
├── scripts/                           # entropy, entropy-theme, niri-float-toggle, tests/
├── defaults/                          # config.json, themes.json, colors/templates/
└── .config/
    ├── fish/
    ├── foot/
    ├── fastfetch/
    └── niri/
        ├── config.kdl
        └── config.d/                  # 00-env .. 95-entropy-colors
```
