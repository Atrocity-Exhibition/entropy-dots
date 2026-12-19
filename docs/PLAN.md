# entropy-dots — Architecture & Port Overview

`entropy-dots` combines clean Arch/Niri/Fish/Foot/Fastfetch dotfiles with an exact replica of the **iNiR (`ii` Material)** Quickshell desktop shell and **Classic (`v2.33`) Editorial** Settings UI—trimmed of unused families/bloat while keeping full visual, control, and functional parity.

---

## 1. Key Decisions & Defaults

- **Shell UI (`ii` + `iRiS` Notch)**: Uses `modules/ii/` (`bar`, `pill`, `verticalBar`, `sidebarLeft`, `sidebarRight`, `controlPanel`, `dashboard`, `dock`, `overview` + **Orbit**) plus decoupled `modules/iris/bar/` wired directly under **Bar appearance -> Notch (`iRiS`)**.
- **Typography & Global Style**: Defaults to `globalStyle: "editorial"`, `settingsUi.design: "classic"`, `mainFont: "JetBrainsMono Nerd Font"`, `titleFont: "JetBrainsMono Nerd Font Mono"`, `monospaceFont: "JetBrainsMono Nerd Font"`.
- **Skew-Only Wallpaper Switcher**: `wallpaperSelector` (`WallpaperCoverflow.qml`) is locked to `WallpaperSkewView` (tilted parallelogram cards) across IPC, Settings, and shell buttons.
- **Palettes (`ThemePresets.qml` + `defaults/themes.json`)**: All iNiR builtin themes plus all missing Gogh palettes from `defaults/themes.json` (`gruvbox-light`, `tokyo-night-light`, `everforest-dark`, `everforest-light`, `rose-pine-moon`, `rose-pine-dawn`, `one-light`, `solarized-light`, `ayu-dark`, `ayu-mirage`, `oxocarbon-dark`), alongside standalone CLI theming via `entropy-theme`.
- **Rearranged Settings**: All 26 kept iNiR Settings pages preserved intact with all options, organized cleanly into 5 groups (`Essentials`, `Appearance`, `Shell`, `System`, `Reference`). See [SETTINGS.md](./SETTINGS.md).
- **Prebuilt native helpers**: `install.sh` verifies and installs pinned `inir` CLI (`0.2.26`) and `inir-accel` (`0.1.12`) binaries into `$XDG_DATA_HOME/inir/` alongside symlinked configs so fresh accounts work out of the box.

---

## 2. Pruned Subsystems

- **Removed shell families / bars**: `modules/waffle/`, `modules/nihil/`, `modules/ii/barM3/`, `WaffleConfig`, `IrisConfig`, and non-bar `modules/iris/` directories (`background`, `control`, `dock`, `edit`, `lock`, `notificationPopup`, `palette`, `polkit`, `preview`, `prism`, `regionSelector`, `settings`, `sidebar`, `stage`, `wallpaper`, `widgets`).
- **Removed extras**: `Mascot` (`assets/images/mascot/`, `MascotConfig`, desktop mascot instances), `Hub` (`HubConfig`), `Arrange` (`ArrangeConfig`, rail edit toggle), `japaneseLookup`, `bootGreeting`, `rest` overlay, `shellUpdate` UI/self-updater, and non-skew wallpaper pickers (`grid`, `gallery`, `launcher`).
- Minimal inert singletons remain in `services/` and `modules/common/` where shared iNiR components query status properties so zero QML bindings break.

---

## 3. Repository Layout

```text
entropy-dots/
├── install.sh                         # Pacman deps + verified inir/inir-accel + dotfile symlinks
├── pkglist.txt                        # Arch packages
├── requirements.txt                   # System requirements reference
├── .config/                           # fish, foot, fastfetch, niri modular config.d/
├── defaults/
│   ├── themes.json                    # 30 Gogh colorschemes + dark/light variants
│   └── colors/templates/              # foot, gtk, nvim, niri, fastfetch templates
├── scripts/
│   ├── entropy                        # Shell launcher, settings, brightness, IPC wrapper
│   ├── entropy-theme                  # Standalone Gogh/wallpaper theme generator
│   └── niri-float-toggle              # Niri floating window toggle & center
└── quickshell/
    ├── shell.qml                      # ShellRoot, IPC targets, lazy/tiered service startup
    ├── settings.qml                   # Standalone Settings window entrypoint
    ├── modules/common/                # ConfigOptions (fonts/orbit/skew defaults), ThemePresets, widgets
    ├── modules/ii/                    # Full Material ii shell, bars, sidebars, dashboard, dock, settings
    ├── modules/iris/bar/              # iRiS Notch bar wired via ShellIiCriticalPanels + BarConfig
    ├── modules/shared/                # Orbit, WallpaperCoverflow (skew), lock, regionSelector, overlays
    └── services/                      # Niri, Audio, MPRIS, Battery, ThemeService, Wallpapers, Idle, etc.
```
