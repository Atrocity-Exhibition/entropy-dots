# settings.qml — Unified Settings Specification

`settings.qml` mirrors iNiR's `ii` Material 3 Expressive two-pane Settings layout, controls, switches, segmented button groups, thick M3 sliders, tonal `PageBadge` navigation tiles, and `SettingsHome` layout—stripped of shell-family switching (`iRiS`/`Waffle`/`Nihil`), `Mascot`, `Hub`, `Arrange`, and `Control Panel`.

Navigation, categories, search topics, and all 21 pages live in `quickshell/settings/SettingsPageRegistry.qml` and render inside `quickshell/settings/SettingsWindow.qml`.

---

## 1. Visual & Layout Parity with iNiR (`ii` / M3 Expressive)

- **Chrome (`SettingsWindow.qml`)**: `1240x820` two-pane window (`280px` left rail + scrollable page host with hidden scrollbars, pill search bar with `Ctrl+F` keycaps, `Up/Down/Enter` search navigation, and tonal category `PageBadge` circles).
- **Segmented Tiles (`quickshell/settings/ui/`)**:
  - `SectionCard` — subheader above a `2px`-spaced contiguous stack of tiles (`20px` outer corners, `4px` inner joints).
  - `SettingSwitch` — full M3 `52x32 @ 0.7` pill switch with morphing thumb (`check` / `close` glyphs inside thumb) and hover halo.
  - `SettingChoice` — connected segmented pill group (`SelectionGroupButton` styling where the active item morphs to full pill `height / 2` in `colPrimary`).
  - `SettingSlider` — thick `16px` M3 track (`colPrimary` / `colSecondaryContainer`), `4px` gap cut around the vertical pill handle, stop dot, and tonal readout pill.
  - `SettingAction`, `SettingText`, `SettingRow` — uniform M3 tiles (`minHeight: 48`, `paddingX: 16`).

---

## 2. Navigation Layout (`SettingsPageRegistry.qml`)

### Essentials
- **Home** (`home` — `HomePage.qml`) — Wallpaper hero with `Change wallpaper` (`wallpaperSwitcher` IPC) & `shuffle` (`wallpaper.random` IPC), stacked **Mode** (`Light`/`Dark`) and **Color** (`5`-role palette strip + `Match wallpaper`/`Color preset`) cards, **Every day** 4-up morphing M3 tiles (`Do not disturb`, `Keep awake`, `Lock on sleep`, `Shell blur`), and quick bar style selector.

### Appearance
- **Themes** (`themes` — `ThemesPage.qml`) — 30 Gogh presets, wallpaper color matching (`entropy-theme`), typography & scale.
- **Effects** (`effects` — `EffectsPage.qml`) — Animations, blur/transparency opacity, rounding, low-power policy.
- **Wallpaper** (`wallpapers` — `WallpapersPage.qml`) — Folders, skew switcher geometry, `awww` transition type & duration.
- **Widgets** (`widgets` — `WidgetsPage.qml`) — Desktop clock widget toggles.

### Shell
- **Bar** (`bars` — `BarsPage.qml`) — Classic, Island, Notch (`iRiS`), Pill, clock & modules.
- **Orbit** (`orbit` — `OrbitPage.qml`) — Orbital/stage mode, hot corner, geometry, scrim/blur.
- **Shell Layout** (`shell-layout` — `ShellLayoutPage.qml`) — Persistent surface layout summary & quick positions.
- **Panels** (`panels` — `PanelsPage.qml`) — Enable/timeout controls for overview, notifications, OSD, clipboard, tools.
- **Dock** (`dock` — `DockPage.qml`) — Style, position, auto-hide, icon size, monochrome icons, pinned apps, screen filter.
- **Sidebars** (`sidebars` — `SidebarsPage.qml`) — Left/right widths, window list, allowed screens, right sidebar widget toggles.
- **Dashboard** (`dashboard` — `DashboardPage.qml`) — Dashboard greeting, hub header, width, quick power actions.
- **Workspace Strip** (`workspace-strip` — `WorkspaceStripPage.qml`) — Edge position, size, auto-hide.

### System
- **System** (`system` — `SystemPage.qml`) — Audio safety max/step, `lockBeforeSleep`, `closeConfirm`.
- **Services** (`services` — `ServicesPage.qml`) — Notifications DND/clear IPC & **Idle & Sleep** timers (`caffeine`, `screenOffMinutes`, `lockMinutes`, `suspendMinutes`).
- **Tools** (`tools` — `ToolsPage.qml`) — Screen recording directory, screenshots, OCR, color picker.
- **Compositor** (`compositor` — `CompositorPage.qml`) — Niri IPC status, config reload & modular `config.d/*.kdl` launchers.
- **Advanced** (`advanced` — `AdvancedPage.qml`) — Color generation targets (`foot`, `gtk`, `nvim`, `niri`, `fastfetch`) & paths.
- **Autostart** (`autostart` — `AutostartPage.qml`) — Niri startup entries (`50-startup.kdl`).

### Reference
- **Shortcuts** (`shortcuts` — `ShortcutsPage.qml`) — Cheatsheet overlay options + searchable `70-binds.kdl` keybinding viewer/editor.
- **About** (`about` — `AboutPage.qml`) — Active theme & Niri IPC status summary.
