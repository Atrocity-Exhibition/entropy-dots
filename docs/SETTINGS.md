# settings.qml — Rearranged iNiR Settings

`quickshell/settings.qml` (`modules/ii/settings/`) replicates the upstream iNiR `ii` **Classic (`v2.33`) Editorial** Settings UI (`JetBrainsMono Nerd Font`, hairline header, `Search settings`, ALL-CAPS section headers, sliding spring indicator, M3 switches/sliders/segment controls) with **26 kept pages** rearranged into 5 groups.

Removed pages: `waffle-style`, `iris` (family), `mascot`, `arrange`, `hub`.

---

## Navigation Groups (`SettingsPageRegistry.qml`)

### Essentials
- **Home** (`quick` — `QuickConfig.qml`) — Wallpaper hero, Light/Dark & Color palette picker, 10 Global Styles (default `editorial`), Every-day quick tiles, expandable More sections.

### Appearance
- **Themes** (`themes` — `ThemesConfig.qml`) — Preset & Gogh themes, custom palette editor, wallpaper color pipeline, fonts & scaling (`JetBrainsMono Nerd Font`).
- **Effects** (`effects` — `EffectsConfig.qml`) — Blur backend, per-area glass/blur overrides, animations & low-power policy.
- **Wallpaper** (`wallpaper` — `BackgroundConfig.qml`) — Wallpaper folders, multi-monitor & backdrop wallpapers, desktop visual effects.
- **Panels** (`panels` — `GeneralConfig.qml`) — General panel timeouts, notifications, OSD, session, battery & close confirm.
- **Bar** (`bar` — `BarConfig.qml`) — `Classic`, `Islands`, `Scenic`, `Frame`, `Pill` (with Ricelin Pill settings under **Bar › Pill**), and **Notch (`iRiS`)** (`iris.bar.notch`) styles, positioning, clock, workspace indicator & module order.
- **Widgets** (`widgets` — `DesktopWidgetsConfig.qml`) — Desktop widgets & clock/weather/media faces (mascot removed).

### Shell
- **Ricelin** (`ricelin` — `RicelinConfig.qml`) — Shared Editorial/Angel/Aurora/Liquid/Regalia/ZZZ island surface styles (Pill bar settings live under **Bar › Pill**).
- **Shell Layout** (`shell-layout` — `ShellLayoutConfig.qml`) — Move/resize persistent shell surfaces on screen.
- **Orbit** (`orbit` — `OrbitConfig.qml`) — Enabled by default; orbital/stage overview, hot corner, layout, Trail & Stash.
- **Dock** (`dock` — `DockConfig.qml`) — Dock style, height, pinned apps, auto-hide & indicators.
- **Sidebars** (`sidebars` — `SidebarsConfig.qml`) — Left & right sidebar tabs, widths & widgets.
- **Dashboard** (`dashboard` — `DashboardConfig.qml`) — Dashboard columns, GitHub contributions, calendar/todo & widgets.
- **Modules** (`modules` — `ModulesConfig.qml`) — Enable/disable shell panels, scale factors & skew wallpaper selector behavior.
- **Workspace Strip** (`workspace-strip` — `WorkspaceStripConfig.qml`) — Edge-hover workspace preview strip.

### System
- **System** (`system` — `InterfaceConfig.qml`) — Core interface, audio safety, lock & session options.
- **AI** (`ai` — `AiConfig.qml`) — Providers, models, prompts & voice input.
- **Services** (`services` — `ServicesConfig.qml`) — Network, Bluetooth, Idle timers, audio/MPRIS & background services (`ShellUpdates` hidden).
- **Tools** (`tools` — `ToolsConfig.qml`) — Screen capture, OCR (`Japanese study assistant` hidden), clipboard & color picker.
- **Compositor** (`compositor` / `compositor-in-use` — `NiriConfig.qml` / `CompositorPage.qml`) — Niri displays, layout, input & rules.
- **Monitors** (`monitors` — `MonitorVisibilityConfig.qml`) — Per-monitor visibility for bars, dock, sidebars, popups & widgets.
- **Advanced** (`advanced` — `AdvancedConfig.qml`) — Performance tuning, paths & debug options.
- **Autostart** (`autostart` — `AutostartConfig.qml`) — Startup apps.

### Reference
- **Shortcuts** (`shortcuts` — `CheatsheetConfig.qml`) — Cheatsheet & keybindings viewer.
- **About** (`about` — `About.qml`) — Version, repo & system summary.
