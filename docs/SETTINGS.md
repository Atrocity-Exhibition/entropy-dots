# settings.qml — Unified Settings Specification

`settings.qml` provides a single, unified settings UI in the `ii`/Material visual style. Both the in-shell overlay and the standalone window share one navigation registry, one chrome, and the same pages.

---

## 1. Core Goals

1. **One unified UI**: No separate settings apps or hidden family/plugin pages (`WaffleConfig`, `IrisConfig`, `HubConfig`, `ArrangeConfig`, `MascotConfig` are removed).
2. **Domain-based grouping**: Every setting lives on the page for the thing it controls—no `RicelinConfig` splitting pill bar settings away from `Bars`, and no `ModulesConfig` / `MonitorVisibilityConfig` forcing users to jump across unrelated pages.
3. **Cross-referenced shared controls**: Controls that affect multiple areas (e.g., wallpaper switcher location/hotkey/folder, bar toast/OSD takeover) appear on their primary page and link/reference cleanly from related pages rather than duplicating divergent toggles.
4. **Single search index**: Live + static search across all 4 sections jumps straight to the target page and section.

---

## 2. Navigation Layout

### Appearance
- **Home** — Quick dashboard: current wallpaper preview, dark/light mode toggle, active theme/color palette summary, quick style presets.
- **Themes**
  - **Colors**: Match-wallpaper toggle (Matugen), preset color schemes, custom accent/surface overrides.
  - **Styles**: `ii`/Material visual styles, transparency/surface tuning, typography & UI scaling.
- **Bars**
  - Bar type selector: `classic` | `island` | `notch` (`iris`) | `pill` (`ricelin`) *(plus `m3` / vertical bar options if kept in rebuild)*.
  - Unified bar settings: position, height/margins, per-monitor screen list, auto-hide, module order/visibility, visualizer, tray, and active style-specific options inline (e.g., pill toast/OSD takeover, iris notch curve/shape).
- **Effects** — Compositor & shell blur, animations/motion curves, corner rounding, glass/scrim policy, low-power/performance toggles.
- **Wallpapers** — Wallpaper folder(s), skew switcher behavior, transitions, backdrop blur/parallax, multi-monitor wallpaper mode. *(Cross-references theme color-matching.)*
- **Panels** — Enable/configure overlays & popups: `overview`, `notifications`, `osd`, `overlay` (floating tools), `clipboard`, `media-controls`, `alt-switcher`, `region-selector`. *(No `controlPanel`.)*
- **Widgets** — Desktop widget placement, style/look, and per-widget config (`clock`, `weather`, `media`, etc.).

### Shell
- **Sidebars** — Left & right sidebar layout, width, screen list, quick toggles, quick launch apps, sidebar widgets, notepad/AI sidebar behavior. *(Includes all sidebar-related settings that were previously split.)*
- **Shell Layout** — Interactive/numeric positioning, margins, and screen reservations for persistent shell surfaces.
- **Dock** — Enable, style (`classic` / `notch` / `island`), position, auto-hide, icon size, previews, pinned/running separation, screen list.
- **Dashboard** — Layout columns/cards, greeting/header, GitHub handle, density, keep-loaded behavior.
- **Orbit** — Stage mode (`orbital` / `stage`), hot corner, shelf modules, studio/pocket toggles, scrim & blur, workspace previews, scroll/keyboard navigation.
- **Workspace Strip** — Enable, edge position, size, indicators, auto-hide.

### System
- **System** — Grouped tabs/sections for `audio`, `power` (battery/idle/profiles), `locale` (language/time/weather units), `security` (lockscreen/polkit), and `input` (keyboard/mouse/OSK).
- **AI** — Providers, models, prompts, sidebar chat behavior, voice input.
- **Services** — Weather, media/MPRIS, calendar sync, screen time, updates, default apps.
- **Tools** — Screen recording, crosshair, FPS cap, floating tools (`overlay/`), region selector & screenshot paths.
- **Compositor** — Niri settings (`config.d/` integration: display/outputs, input/touchpad, layout/gaps/borders, animations, window rules).
- **Advanced** — Matugen/color generation pipeline, target apps (`foot`, `gtk`, `qt`, `cava`), rendering/cache/debug options.
- **Autostart** — Startup entries (`niri` / systemd-managed apps).

### Shortcuts
- **About** — Version, repo info, runtime diagnostics.
- **Edit** — Keybind viewer/editor (`niri/config.d/70-binds.kdl` + shell IPC actions).
- **Overlay** — Cheatsheet overlay appearance & toggle settings.

---

## 3. Mapping from iNiR (`SettingsPageRegistry`)

| New Page | Replaces / Consolidates in iNiR |
| --- | --- |
| `Appearance > Home` | `QuickConfig.qml`, `SettingsHome.qml` |
| `Appearance > Themes` | `ThemesConfig.qml`, `CustomThemeEditor.qml`, style editors |
| `Appearance > Bars` | `BarConfig.qml`, `RicelinConfig.qml`, `PillOptionsEditor.qml`, `RicelinIslandEditor.qml`, `IrisConfig.qml` (bar parts), bar screen list from `MonitorVisibilityConfig.qml` |
| `Appearance > Effects` | `EffectsConfig.qml` |
| `Appearance > Wallpapers` | `BackgroundConfig.qml` (wallpaper parts), `ModulesConfig.qml` (wallpaper selector options) |
| `Appearance > Panels` | `InterfaceConfig.qml` (overview/osd/notifs/alt-switcher), `ModulesConfig.qml` (panel enables) |
| `Appearance > Widgets` | `DesktopWidgetsConfig.qml` |
| `Shell > Sidebars` | `SidebarsConfig.qml` + sidebar toggles/screens from `InterfaceConfig.qml` / `MonitorVisibilityConfig.qml` |
| `Shell > Shell Layout` | `ShellLayoutConfig.qml` |
| `Shell > Dock` | `DockConfig.qml` + dock screen list |
| `Shell > Dashboard` | `DashboardConfig.qml` |
| `Shell > Orbit` | `OrbitConfig.qml`, `OrbitShelfEditor.qml` |
| `Shell > Workspace Strip` | `WorkspaceStripConfig.qml` |
| `System > System` | `GeneralConfig.qml` |
| `System > AI` | `AiConfig.qml` |
| `System > Services` | `ServicesConfig.qml` |
| `System > Tools` | `ToolsConfig.qml` |
| `System > Compositor` | `NiriConfig.qml`, `NiriAnimationPresetGrid.qml` |
| `System > Advanced` | `AdvancedConfig.qml` |
| `System > Autostart` | `AutostartConfig.qml` |
| `Shortcuts > About / Edit / Overlay` | `About.qml`, `CheatsheetConfig.qml` |
| **Removed** | `WaffleConfig.qml`, `MascotConfig.qml`, `HubConfig.qml`, `ArrangeConfig.qml`, `MonitorVisibilityConfig.qml` (distributed), `ModulesConfig.qml` (distributed) |
