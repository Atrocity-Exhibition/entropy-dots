# settings.qml — Unified Settings Specification

`settings.qml` mirrors the user's active iNiR `ii` **Classic (`v2.33`)** Settings layout (`SettingsChrome` classic header, slim ALL-CAPS rail with sliding spring pill, bordered content panel with hairline header, bordered `SectionCard`s, `StyledSwitch` pill toggles, `SelectionGroupButton` segmented bars, thick M3 `SettingSlider`s, and `SettingsHome`)—stripped of shell-family switching (`iRiS`/`Waffle`/`Nihil`), `Mascot`, `Hub`, `Arrange`, and `AI`.

Navigation, categories, search topics, and all 21 pages live in `quickshell/settings/SettingsPageRegistry.qml` and render inside `quickshell/settings/SettingsWindow.qml`.

---

## 1. Visual & Layout Parity with iNiR (`ii` / M3 Expressive)

- **Chrome (`SettingsWindow.qml`)**: `1240x820` Classic window: `52px` top header (`Settings` + username left, centered `Search settings` pill with `Ctrl+F` keycaps, theme/reload/lock icon actions right), `192px` slim rail (`ALL-CAPS` accent section headers + `34px` rows with sliding spring pill indicator), and a full-height bordered content panel (`48px` icon-chip header + hairline divider).
- **Controls (`quickshell/settings/ui/`)**:
  - `SectionCard` — bordered `colLayer1` card (`12px` radius) with accent icon header and plain hoverable rows inside.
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
