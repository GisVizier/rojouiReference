# Repository Guidelines

## Overview
This repository is a Roblox UI framework built around CoreUI and synced to ReplicatedStorage via Rojo. It contains client-side UI modules, config tables, and a mock data table for settings and inventory. Runtime UI instances (ScreenGui and descendants) are expected to exist in the game and are bound to modules by name.

## Project Structure & Rojo Mapping
- `default.project.json` maps `src/ReplicatedStorage` to `ReplicatedStorage` only. There is no server or StarterGui mapping in this repo.
- `src/ReplicatedStorage/CoreUI/`: framework entrypoint and utilities.
- `src/ReplicatedStorage/CoreUI/Modules/`: UI modules. Module names must match UI instance names (CoreUI finds by name via `screenGui:FindFirstChild(name, true)`).
- `src/ReplicatedStorage/Configs/`: config modules and settings behavior.
- `src/ReplicatedStorage/PlayerDataTable.lua`: mock data store and settings binding.
- `*.meta.json`: Rojo metadata for class names/ignore rules (keep adjacent to the instance it configures).

### Module Layout Patterns
- Simple modules live as single ModuleScripts, e.g. `CoreUI/Modules/Start.lua`, `Party.lua`, `Kits.lua`, `Actions.lua`, `Black.lua`, `TallFade.lua`, `Catgory.lua`.
- Complex modules use a folder with `init.lua`, e.g. `CoreUI/Modules/Map/init.lua`, `Loadout/init.lua`, `Settings/init.lua`. Extra files in the folder become children of the ModuleScript (e.g., `TweenConfig.lua`) and are required via `require(script.TweenConfig)`.

## CoreUI Framework
`CoreUI` (`src/ReplicatedStorage/CoreUI/init.lua`) is the central controller that discovers modules, binds them to UI, captures original UI properties, and provides an event bus.

### Module Discovery and UI Binding
- ModuleScripts are discovered from `CoreUI/Modules`.
- For each module name `X`, CoreUI looks for a UI instance named `X` anywhere under the provided ScreenGui.
- If UI is missing or `require` fails, CoreUI logs a warning and skips the module.

### Module Lifecycle
1) `CoreUI.new(screenGui)` constructs the controller.
2) `CoreUI:init()` discovers modules, captures UI originals, and calls each module's `start(export, ui)` once.
3) `CoreUI:show(name)` sets state and calls `module.show` asynchronously (`task.spawn`).
4) `CoreUI:hide(name)` calls `module.hide` synchronously. If it returns `true` or `nil`, CoreUI cleans up and resets module state. Return `false` only if you plan to manage cleanup manually.
5) After hide, CoreUI calls `module:_cleanup()` if present and always cleans the module's connections.

### Export API (passed to modules)
`export` provides:
- `tween`: `TweenLibrary` instance.
- `connections`: per-module `ConnectionManager`.
- `emit(eventName, ...)` / `on(eventName, callback)` for cross-module events.
- `getModule(name)` / `isOpen(name?)` / `show(name?, force?)` / `hide(name?)`.
- `setModuleState(name?, state)` if you need to override open/closed state.
- `getOriginals(path)` / `getOriginalsRaw(path)`.
- `resetToOriginals(path, tweenInfo)` / `resetGroupToOriginals(prefix, tweenInfo)` / `resetModuleToOriginals(tweenInfo)`.
- `updateOriginals(path, properties)` / `recaptureOriginals(path)`.
- `applyToElement(path, properties, tweenInfo)` / `getInstance(path)`.

### Originals Capture and Paths
CoreUI captures originals for GUI elements and UI-related instances:
- `GuiObject`: `Size`, `Position`, `Rotation`, `AnchorPoint`, `Visible`, `BackgroundTransparency`, `BackgroundColor3`.
- `CanvasGroup`: `GroupTransparency`, `GroupColor3`.
- `ImageLabel`/`ImageButton`: `ImageTransparency`, `ImageColor3`.
- `TextLabel`/`TextButton`: `TextTransparency`, `TextColor3`.
- `UIScale`: `Scale`.
- `UIStroke`: `Transparency`, `Color`, `Thickness`.
- `UIGradient`: `Offset`, `Rotation`.
- `ScrollingFrame`: `CanvasPosition`, `ScrollBarImageTransparency`.
`Visible` and `AnchorPoint` are applied immediately (non-tweenable) when resetting.

Paths are dot-separated and scoped to the module. Example:
- `self._export:getOriginals("Actions.Play.CanvasGroup")`
- `self._export:resetToOriginals("LineBg", TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))`

### Built-in Events
CoreUI emits:
- `Show<ModuleName>` and `Hide<ModuleName>` events via `emit`.
- Signals: `onModuleReady`, `onModuleShow`, `onModuleHide`.

Existing modules also emit events such as `PartyMemberAdded`, `PartyMemberRemoved`, and `KickPartyMember`.

## Utility Modules
- `Signal` (`CoreUI/Signal.lua`): lightweight event system with `connect`, `once`, `wait`, `disconnectAll`.
- `ConnectionManager` (`CoreUI/ConnectionManager.lua`): tracks `RBXScriptConnection` and other disposable objects, supports `add`, `track`, `cleanupGroup`, `cleanupAll`.
- `TweenLibrary` (`CoreUI/TweenLibrary.lua`): helper wrappers around TweenService. Key helpers: `tween`, `tweenSequence`, `fadeIn`, `fadeOut`, `fadeGroup`, `slideIn`, `slideOut`, `scaleIn`, `scaleOut`, `bounce`, `flash`, `scrollTo`, `scrollToChild`. It tracks active tweens and can cancel all.

## Configuration & Data
- `Configs/init.lua` requires and clones all direct child modules into a single table.
- `SettingsConfig` (`Configs/SettingsConfig/init.lua`):
  - Defines categories, settings, options, defaults, and UI templates.
  - Templates are loaded from `ReplicatedFirst/Templates` during `SettingsConfig.init()` and referenced by type.
  - Use `getSettingsList` to retrieve ordered settings.
- `SettingsCallbacks` (`Configs/SettingsCallbacks.lua`): applies changes to Lighting, SoundService, UserInputService, and other systems. Register new behavior with `SettingsCallbacks.register`.
- `PlayerDataTable` (`PlayerDataTable.lua`): mock data store with deep-clone safety, settings accessors, and change callbacks. It fires `SettingsCallbacks` on updates and provides helpers like `getBind`/`setBind` and `getConflicts`.
- Other config tables: `MapConfig.lua`, `GamemodeConfig.lua`, `LoadoutConfig.lua`, `KitsConfig.lua`, `LobbyData.lua`, `ActionsIcon.lua`. Keep IDs, display names, and image IDs consistent with UI expectations.

## Build, Test, and Development Commands
```bash
# Install toolchain (Aftman)
aftman install

# Start Rojo live sync for Studio
rojo serve

# Build a place file
rojo build -o "Uitesze.rbxlx"
```
Rojo is pinned in `aftman.toml` as `rojo-rbx/rojo@7.7.0-rc.1`.

## Coding Style & Naming Conventions
- Indentation: tabs (match existing files).
- Variables and functions: camelCase.
- Module names and type aliases: PascalCase.
- Constants: SCREAMING_SNAKE (e.g., `TWEEN_SHOW`, `ACTION_ORDER`).
- Private fields: prefix with `_` (e.g., `_ui`, `_connections`, `_initialized`).
- No comments in code. Keep logic readable and self-explanatory.
- Cancel active tweens before starting new ones. Track tweens by key for cleanup.
- When using `CanvasGroup`, tween the group once; do not also tween the children's transparency in parallel.
- Always use `ConnectionManager` with group names and clean up on hide.
- Guard one-time setup with `_initialized`.
- Validate inputs and handle missing UI safely; prefer `pcall` for API calls that can error.

## Module Authoring Checklist
- Create a ModuleScript (or folder with `init.lua`) under `CoreUI/Modules` with a name that matches a UI instance in the ScreenGui.
- Implement `start(export, ui)` and return the module instance.
- Use `_init` for one-time setup; call it from `show`.
- Use `export.connections:track` with group names (`"buttons"`, `"hover"`, `"template_<id>"`) and clean them in `_cleanup`.
- Use `export:getOriginals` or `export:resetToOriginals` for UI animation baselines.
- Cancel or clean up tweens in `_cleanup` and on repeated interactions.
- If you add helper configs (e.g., `TweenConfig.lua`), place them in the module folder and require via `script`.

Example skeleton:
```lua
local module = {}
module.__index = module

function module.start(export, ui)
	local self = setmetatable({}, module)
	self._export = export
	self._ui = ui
	self._connections = export.connections
	self._tween = export.tween
	self._initialized = false
	return self
end

function module:_init()
	if self._initialized then
		return
	end
	self._initialized = true
end

function module:show()
	self._ui.Visible = true
	self:_init()
	return true
end

function module:hide()
	self._ui.Visible = false
	return true
end

function module:_cleanup()
	self._initialized = false
	self._connections:cleanupAll()
end

return module
```

## Testing Guidelines
There are no automated tests. Validate changes manually in Roblox Studio using `rojo serve`:
- Show/hide each module and confirm transitions match expected positions and transparencies.
- Verify `emit`/`on` flows (e.g., Party member add/remove events).
- Ensure hover/click handlers are cleaned up after hide.
- Confirm tweens are canceled before re-triggering to avoid stacking.
- Check `PlayerDataTable` and `SettingsCallbacks` changes propagate to UI and services.

## Commit & Pull Request Guidelines
There is no established commit history. Use short, imperative messages:
- `Add map vote hover scaling`
- `Fix settings slider defaults`

PRs should include:
- Clear description of UI behavior changes.
- Manual test steps and modules exercised.
- Screenshots or a short clip for visible UI changes.
- Any new UI names or required ScreenGui changes.

## Agent Notes
`CLAUDE.md` is authoritative for code standards and the CoreUI lifecycle. Keep this guide aligned with `CLAUDE.md` if patterns change.
