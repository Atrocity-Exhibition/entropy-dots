# settings.qml — Unified Settings Specification

`settings.qml` provides a single, unified settings UI in the `ii`/Material visual style. Navigation, search, and all 22 pages are defined in `quickshell/settings/SettingsPageRegistry.qml` and rendered by `SettingsWindow.qml` (standalone via `entropy settings` or `qs -p quickshell/settings.qml`).

---

## 1. Core Goals

1. **One unified UI**: No separate settings apps or hidden family/plugin pages (`WaffleConfig`, `IrisConfig`, `HubConfig`, `ArrangeConfig`, `MascotConfig` are removed).
2. **Domain-based grouping**: Every setting lives on the page for the thing it controls—no `RicelinConfig` splitting pill bar settings away from `Bars`, and no `ModulesConfig` / `MonitorVisibilityConfig` forcing users to jump across unrelated pages.
3. **Standalone-safe IPC**: Actions that mutate live shell state (wallpapers skew switcher, notifications DND/clear, compositor actions) invoke `entropy ipc ...` rather than mutating standalone-process singletons.
4. **Single search index**: Live search across section/page names, keys, and descriptions jumps straight to any page.

---

## 2. Implemented Navigation (`SettingsPageRegistry.qml`)

### Appearance
- **Home** (`home` — `HomePage.qml`) — Wallpaper preview & skew switcher trigger, dark/light toggle, active theme summary.
- **Themes** (`themes` — `ThemesPage.qml`) — 30 Gogh presets, wallpaper color matching (`entropy-theme`), typography/scale.
- **Bars** (`bars` — `BarsPage.qml`) — Style (`classic` / `island` / `notch` / `pill`), position, height, auto-hide, screen filter, clock/module toggles.
- **Effects** (`effects` — `EffectsPage.qml`) — Animations, blur/transparency opacity, rounding, low-power policy.
- **Wallpapers** (`wallpapers` — `WallpapersPage.qml`) — Folder paths, skew switcher geometry, `awww` transition type/duration.
- **Panels** (`panels` — `PanelsPage.qml`) — Enable/timeout controls for `overview`, `notifications`, `osd`, `clipboard`, and floating `tools`.
- **Widgets** (`widgets` — `WidgetsPage.qml`) — Desktop clock widget placement & toggles.

### Shell
- **Sidebars** (`sidebars` — `SidebarsPage.qml`) — Left/right widths, window list, allowed screens, right sidebar widget toggles (`controls`, `media`).
- **Shell Layout** (`shell-layout` — `ShellLayoutPage.qml`) — Summary of active surface reservations and layout state.
- **Dock** (`dock` — `DockPage.qml`) — Style (`classic` / `notch` / `island`), position, auto-hide, icon size, monochrome icons, pinned apps, screen filter.
- **Dashboard** (`dashboard` — `DashboardPage.qml`) — Dashboard greeting, hub header, width, quick power actions.
- **Orbit** (`orbit` — `OrbitPage.qml`) — Orbital/stage mode, hot corner, geometry, scrim/blur.
- **Workspace Strip** (`workspace-strip` — `WorkspaceStripPage.qml`) — Edge position, size, auto-hide.

### System
- **System** (`system` — `SystemPage.qml`) — Audio safety max/step, `lockBeforeSleep` security toggle, and `closeConfirm` toggle.
- **Services** (`services` — `ServicesPage.qml`) — Notifications DND/clear IPC controls and **Idle & Sleep** timers (`caffeine`, `screenOffMinutes`, `lockMinutes`, `suspendMinutes`).
- **Tools** (`tools` — `ToolsPage.qml`) — Screen recording directory, screenshots, OCR, and color picker options.
- **Compositor** (`compositor` — `CompositorPage.qml`) — Niri IPC actions (overview, reload) and quick-edit launchers for `config.d/*.kdl`.
- **Advanced** (`advanced` — `AdvancedPage.qml`) — Color generation target toggles (`foot`, `gtk`, `nvim`, `niri`, `fastfetch`) and custom output paths.
- **Autostart** (`autostart` — `AutostartPage.qml`) — View/manage Niri session startup entries (`50-startup.kdl`).

### Shortcuts
- **About** (`about` — `AboutPage.qml`) — Repo/shell summary, active theme, and runtime info.
- **Edit** (`edit` — `ShortcutsEditPage.qml`) — Search and edit Niri keybindings in `70-binds.kdl`.
- **Overlay** (`overlay` — `ShortcutsOverlayPage.qml`) — Cheatsheet overlay options.

---

## 3. Mapping from iNiR

| Page | Consolidates / Replaces in iNiR |
| --- | --- |
| `Appearance > Home` | `QuickConfig.qml`, `SettingsHome.qml` |
| `Appearance > Themes` | `ThemesConfig.qml`, `CustomThemeEditor.qml` |
| `Appearance > Bars` | `BarConfig.qml`, `RicelinConfig.qml`, `PillOptionsEditor.qml`, `IrisConfig.qml` (bar parts), `MonitorVisibilityConfig.qml` (bar screens) |
| `Appearance > Effects` | `EffectsConfig.qml` |
| `Appearance > Wallpapers` | `BackgroundConfig.qml` (wallpaper parts), `ModulesConfig.qml` (wallpaper switcher) |
| `Appearance > Panels` | `InterfaceConfig.qml` (overlays/OSD/notifs), `ModulesConfig.qml` |
| `Appearance > Widgets` | `DesktopWidgetsConfig.qml` |
| `Shell > Sidebars` | `SidebarsConfig.qml` + sidebar toggles/screens |
| `Shell > Shell Layout` | `ShellLayoutConfig.qml` |
| `Shell > Dock` | `DockConfig.qml` + dock screen filter |
| `Shell > Dashboard` | `DashboardConfig.qml` |
| `Shell > Orbit` | `OrbitConfig.qml`, `OrbitShelfEditor.qml` |
| `Shell > Workspace Strip` | `WorkspaceStripConfig.qml` |
| `System > System` | `GeneralConfig.qml` |
| `System > Services` | `ServicesConfig.qml` (Notifications + Idle/Sleep) |
| `System > Tools` | `ToolsConfig.qml` |
| `System > Compositor` | `NiriConfig.qml`, `NiriAnimationPresetGrid.qml` |
| `System > Advanced` | `AdvancedConfig.qml` |
| `System > Autostart` | `AutostartConfig.qml` |
| `Shortcuts > About / Edit / Overlay` | `About.qml`, `CheatsheetConfig.qml` |
| **Deferred** | `AiConfig.qml` (`AI` page deferred until AI chat sidebar is added) |
| **Removed** | `WaffleConfig.qml`, `MascotConfig.qml`, `HubConfig.qml`, `ArrangeConfig.qml`, `MonitorVisibilityConfig.qml`, `ModulesConfig.qml` |
