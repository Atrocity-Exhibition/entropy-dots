# entropy-dots — Rebuild Plan & Architecture

`entropy-dots` is a clean rebuild of iNiR dotfiles and Quickshell modules—not a folder reshuffle. The goal is a single-shell, modular codebase where every feature lives at a predictable path and adding or editing a component does not ripple through unrelated files.

---

## 1. Design Principles

- **Single shell, no family switching**: Built around the `ii`/Material visual system. No `panelFamily` switching (`material` / `waffle` / `iris` / `nihil`), no `FamilyTransitionOverlay`, and no multi-family `Plugins` loader machinery.
- **Modular boundaries**: Core state/services live in `core/` + `services/`. Every shell surface (bars, dock, sidebars, dashboard, overview/orbit, wallpaper-switcher, settings) is self-contained and registers via clear state/IPC contracts.
- **Easy navigation**: Predictable directory names matching the feature (`bars/pill/`, `bars/ii/`, `bars/iris/`, `widgets/clock/`, `wallpaper-switcher/`).
- **Lean config & IPC**: Clean schema keys (no `material.bar.pill.*` nesting for bar styles or duplicated settings across pages).

---

## 2. Scope: Keep vs. Drop

### Kept
- **Shell core**: `shell.qml` (single `ShellRoot`, tiered boot without family-transition overhead), `core/` (`Config`, `GlobalStates`, `Appearance`, shared widgets/functions), `services/` (audio, brightness, niri, notifications, mpris, network, bluetooth, battery, wallpapers, theme/matugen, tray, idle, power, etc.).
- **Bars (`quickshell/bars/`)**:
  - `ii/` — classic & islands bar (plus optional `m3` / vertical bar if retained during rebuild).
  - `pill/` — morphing pill bar (`ricelin`), with optional toast/OSD takeover.
  - `iris/` — notch/island bar extracted cleanly without the rest of the `iris` shell family.
- **Primary shell surfaces**:
  - `background/` — wallpaper layer, backdrop, desktop widget host.
  - `dock/` — dock (`classic` / `notch` / `island`).
  - `sidebars/` — `ii/` left & right sidebars (AI, quick toggles, media, notepad, calendar/week).
  - `dashboard/` — centered hub panel.
  - `overview/` — launcher/search + **Orbit** (`OrbitOrbitalStage`, `OrbitShelf`, `OrbitStudio`, `OrbitPocket`, `OrbitFocusLens`, `OrbitTuning`).
  - `wallpaper-switcher/` — **skew-only** (`WallpaperSkewView` + chrome, wired directly to IPC/hotkeys).
  - `workspace-strip/` — edge workspace navigation strip.
  - `widgets/` — modular desktop widgets (`widgets/clock/`, `weather/`, `media/`, etc.).
  - `settings.qml` + `settings/` — unified `ii`/Material settings UI (see [SETTINGS.md](./SETTINGS.md)).
- **System overlays & utilities**:
  - `lock/`, `polkit/`, `osd/`, `notifications/`, `session/`, `close-confirm/`
  - `overlay/` (floating tools), `region-selector/` (screenshot/color picker), `clipboard/`, `cheatsheet/`, `media-controls/`, `alt-switcher/`, `screen-corners/`, `recording-osd/`
- **Tooling & dotfiles**:
  - `scripts/` & `defaults/` — CLI/IPC wrapper, `defaults/themes.json` (30 Gogh color presets with UI + 16-color terminal tokens), shared color target templates (`defaults/colors/` for Quickshell, Foot, GTK/file manager, Neovim, Fastfetch, Niri), Niri animation presets.
  - `.config/` — `fish/`, `foot/`, `fastfetch/`, `niri/` (`config.kdl` + `config.d/`).

### Dropped
- **Shell-family switching**: `waffle/`, `nihil/`, full `iris/` family shell, `FamilyPartLoader`, `FamilyTransitionOverlay`, and `Plugins` family-management boilerplate.
- **Mascot**: `MascotChaos`, `MascotMood`, `MascotCatalog`, `MascotCompanion`, mascot desktop widget, and mascot image assets.
- **Control Panel**: `controlPanel/` (`iiControlPanel`) — functionality stays in `sidebars/` and `dashboard/`.
- **Misc bloat**: `Hub` community store, `Arrange` nav-editor, `japaneseLookup`, `rest` screen, and non-skew wallpaper picker views (`grid` / `gallery` / `launcher` modes).

---

## 3. Target Repository Layout

```text
entropy-dots/
├── docs/
│   ├── PLAN.md
│   └── SETTINGS.md
├── quickshell/
│   ├── shell.qml                  # Single ShellRoot, tiered startup, IPC targets
│   ├── settings.qml               # Standalone settings window entrypoint
│   ├── core/                      # Config, GlobalStates, Appearance, shared widgets/utils
│   ├── services/                  # Singletons (Niri, Audio, Theme, Wallpapers, Notifications, etc.)
│   ├── bars/
│   │   ├── ii/                    # Classic & islands bar (and vertical if kept)
│   │   ├── pill/                  # Morphing pill bar (ricelin)
│   │   └── iris/                  # Standalone notch bar (decoupled from iris family)
│   ├── background/                # Wallpaper renderer, backdrop, desktop widget canvas
│   ├── dock/
│   ├── sidebars/
│   │   └── ii/
│   ├── dashboard/
│   ├── overview/                  # Overview search + Orbit (stage/orbital/shelf/studio/pocket)
│   ├── wallpaper-switcher/        # Skew-only wallpaper switcher
│   ├── workspace-strip/
│   ├── widgets/                   # Desktop widgets (e.g. widgets/clock/, widgets/weather/)
│   ├── overlays/                  # osd, notifications, overlay, clipboard, region-selector,
│   │                              # cheatsheet, media-controls, alt-switcher, screen-corners,
│   │                              # lock, polkit, session, close-confirm, recording-osd
│   └── settings/                  # Unified Settings chrome + pages (see SETTINGS.md)
├── scripts/                       # CLI entrypoint, accel helpers, theme/color pipeline
├── defaults/                      # Default config.json, color templates, themes, presets
└── .config/
    ├── fish/
    ├── foot/
    ├── fastfetch/
    └── niri/
        ├── config.kdl
        └── config.d/              # 10-input .. 90-user-extra
```

---

## 4. Rebuild Notes & Coupling Boundaries

1. **`bars/iris/` extraction**: In iNiR, `IrisIsland.qml` imports 11 `qs.modules.iris.*` sub-modules. During the rebuild, extract only the notch bar's required primitives (surface/shape/media/tray/control pieces) into `bars/iris/` or `core/` so it depends on nothing outside `core/`, `services/`, and `bars/iris/`.
2. **`wallpaper-switcher/` (`skew`-only)**: Do not port `WallpaperCoverflow.qml`'s multi-mode wrapper or `WallpaperSelectorContent.qml` grid view. Mount `WallpaperSkewView` directly inside the router/window with `WallpaperPickerChrome`.
3. **`overview/` + `orbit`**: Keep `Orbit` inside `overview/`, clean up unused legacy `overview` branches if superseded by Orbit, and keep both `overview` and `orbit` IPC handlers synced with `.config/niri/config.d/70-binds.kdl`.
4. **Unified config schema**: Flatten `ConfigOptions` so shared concepts don't split across `material.*` vs top-level vs plugin keys (e.g., unify bar config under `bar.*` with style-specific sub-objects `bar.ii`, `bar.pill`, `bar.iris`).
5. **Niri integration**: Update `INIR_RUNTIME_DIR` and `inir` CLI/IPC paths in `niri/config.d/50-startup.kdl` and `70-binds.kdl` once `entropy-dots/scripts/` is wired.

---

## 5. Rebuild Phases

1. **Phase 1 — Foundation (`core/`, `services/`, `scripts/`, `defaults/`)**: Set up `shell.qml`, clean `Config` schema, `GlobalStates`, `Appearance`, `ThemeService`, `NiriService`, `Audio`, `Notifications`, `Wallpapers`, and color templates.
2. **Phase 2 — Core Surfaces**: Build `background/`, `lock/`, `polkit/`, `osd/`, `notifications/`, `session/`, `close-confirm/`.
3. **Phase 3 — Bars & Primary Shell**: Build `bars/ii/`, `bars/pill/`, `bars/iris/`, `dock/`, `sidebars/ii/`, `dashboard/`, `workspace-strip/`.
4. **Phase 4 — Overview/Orbit, Wallpaper Switcher, Widgets & Overlays**: Port/rebuild `overview/` (with Orbit), `wallpaper-switcher/` (skew-only), `widgets/`, and utility overlays (`overlay/`, `clipboard/`, `region-selector/`, `cheatsheet/`, `media-controls/`, `alt-switcher/`).
5. **Phase 5 — Unified Settings & Dotfiles**: Build `settings.qml` + `settings/` per [SETTINGS.md](./SETTINGS.md), and sync `.config/{fish,foot,fastfetch,niri}`.
