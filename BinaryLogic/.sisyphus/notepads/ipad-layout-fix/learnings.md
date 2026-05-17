
## Codebase Search Results — iPad Compatibility Mode Layout Overflow (2026-05-14)

### Architecture Pattern
- All UI values (sizes, spacing, fonts, radii, opacities) are externalised into `GameSettings.plist`
- `Core_ConfigReader` reads the plist and exposes `cgFloat(for:)`, `double(for:)`, `int(for:)`, `bool(for:)` accessors
- Views receive `config: Core_ConfigReader` as a plain `let` parameter (dependency injection, no @EnvironmentObject)
- There are NO existing size-class branches, NO `@Environment(\.horizontalSizeClass)`, NO `userInterfaceIdiom` checks — the codebase is intentionally device-agnostic via config-driven values

### Layout Containment Strategy (existing convention)
- **`game.ui.width.max = 620`** — primary max-width cap applied to both `UI_MenuView` (line 110) and `UI_GameView` (line 139) content columns via `.frame(maxWidth: config.cgFloat(for: "game.ui.width.max"))`
- Pattern is always double-framed: first `.frame(maxWidth: maxWidth)` then `.frame(maxWidth: .infinity)` to centre the constrained column
- **`game.ui.width.dialog = 420`** — max-width for `UI_ResultDialog` (UI_Components.swift line 196) and `UI_SettingsView` (line 250)
- `GeometryReader` exists in `UI_RootView` (line 18) only to pin the root ZStack to `geometry.size` (line 41); it is NOT used to branch layout logic

### Root Cause of iPad Overflow (inferred)
- On iPad in compatibility mode the window is phone-sized (375 pt wide), so `game.ui.width.max = 620` is never the constraint — `.infinity` wins; this is fine
- The overflow comes from fixed-size children that exceed the actual viewport width:
  - `UI_InputSlotsView`: `game.ui.tile.slot = 34` × N slots — with 7 bits (max difficulty) = 7×34 + 6×6(gaps) = 274 pt; OK for phone widths
  - `UI_TilePadView`: two `game.ui.tile.button = 78` tiles + undo button (78) + 2 × `game.ui.gap.large = 22` = 78+78+78+44 = 278 pt; tight on 320 pt safe area
  - `game.ui.scene.height = 340` is a fixed height that may push the VStack beyond the available vertical space on small-screen iPad compatibility mode
  - The outer `VStack` in `UI_GameView` has no `.frame(maxWidth:)` anchor at the ZStack level — only the inner VStack at line 139 is capped, but the ZStack itself is unconstrained
  - `UI_GameView`'s outer `ZStack` (line 123) has no padding or width constraint itself; the padding is only on the inner VStack (line 138)

### Key Config Keys to Adjust for iPad Fix
All of these should remain in `GameSettings.plist`; no code changes needed if only sizing:
| Key | Current | Notes |
|-----|---------|-------|
| `game.ui.scene.height` | 340 | Drives SceneKit view height; too tall for compact vertical viewport |
| `game.ui.tile.button` | 78 | Three tiles in a row — may overflow at 320 pt safe width |
| `game.ui.tile.slot` | 34 | Seven slots = ~274 pt; acceptable |
| `game.ui.width.max` | 620 | Correct — already caps wide layouts |
| `game.ui.padding.screen` | 18 | Screen padding on GameView — reduces inner width to available−36 |
| `game.ui.gap.large` | 22 | Gap between tile pad buttons |

### Recommendations for Fix
1. **Config-only fix (preferred — zero code change)**: Reduce `game.ui.scene.height` from 340 → 260 and `game.ui.tile.button` from 78 → 64 to handle the compressed viewport
2. **Code fix if adaptive sizing is needed**: Follow the existing `GeometryReader` in `UI_RootView` (line 18) — `geometry.size` is already available; pass `geometry.size.height` down to `UI_GameView` and compute `sceneHeight = geometry.size.height * 0.32` instead of the fixed config value
3. **Missing constraint**: `UI_GameView`'s outer `ZStack` (UI_RootView.swift line 123) should add `.frame(maxWidth: config.cgFloat(for: "game.ui.width.max")).frame(maxWidth: .infinity)` mirroring the inner VStack; currently only the VStack is capped but not the ZStack that contains the overlay dialog
4. **`UI_ResultDialog` / `UI_SettingsView`**: both correctly use `game.ui.width.dialog = 420` + `game.ui.padding.screen` wrapper; no changes needed there

### Convention to Follow for Any Code Fix
- Do NOT introduce `UIDevice.current.userInterfaceIdiom` — not used anywhere
- Do NOT introduce `@Environment(\.horizontalSizeClass)` — not used anywhere  
- Follow config-driven pattern: new adaptive values go in `GameSettings.plist`, read via `config.cgFloat(for:)`
- If geometry-responsive sizing is needed, use the existing `GeometryReader` in `UI_RootView` and pass `geo.size` as a parameter through the view hierarchy (consistent with the established dependency-injection style)
