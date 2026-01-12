# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build Commands

```bash
# Build the Roblox place file
rojo build -o "Uitesze.rbxlx"

# Start live sync server for development
rojo serve
```

Rojo 7.7.0-rc.1 is managed via Aftman (see `../aftman.toml`).

## Architecture

This is a Roblox UI framework project using Rojo for file sync. The project syncs to `ReplicatedStorage` only.

### CoreUI Framework

The main framework in `src/ReplicatedStorage/CoreUI/` provides:

- **CoreUI (init.lua)**: Central controller that auto-discovers UI modules, manages show/hide lifecycle, captures/restores original UI properties for animations, and provides an event system. Modules are discovered from `CoreUI/Modules/` and paired with matching UI elements in the ScreenGui.

- **Module Pattern**: Each module in `Modules/` exports a `start(export, ui)` function that receives an API object (`export`) and the UI instance. Modules implement optional `show()` and `hide()` methods for lifecycle hooks.

- **Export API**: Passed to modules, provides:
  - `tween` - TweenLibrary instance for animations
  - `connections` - Per-module ConnectionManager
  - `emit(eventName, ...)` / `on(eventName, callback)` - Event system
  - `show(moduleName)` / `hide(moduleName)` - Module visibility control
  - `getOriginals(path)` / `resetToOriginals(path, tweenInfo)` - Property restoration for animations

### Utility Classes

- **Signal.lua**: Simple event/signal implementation with `connect`, `fire`, `once`, `wait`, `disconnectAll`
- **ConnectionManager.lua**: Groups Roblox connections for batch cleanup; supports grouped and ungrouped connections
- **TweenLibrary.lua**: Wrapper around TweenService with common animation helpers (`fadeIn`, `fadeOut`, `slideIn`, `slideOut`, `scaleIn`, `scaleOut`, etc.)

### Module Configuration

Modules can have `.meta.json` files to configure Rojo behavior (e.g., specifying class names or ignoring unknown children).


## CODE STANDARDS
- Use camelCase for all variables and functions
- No comments in code
- Production-ready: handle edge cases, validate inputs
- Cancel active tweens before starting new ones
- Track all connections with group names for cleanup
- Use `_initialized` flag to prevent duplicate setup
- Store originals before tweening for proper revert

## FRAMEWORK ARCHITECTURE

### File Structure

### Module Lifecycle
1. `start(export, ui)` → Called once when CoreUI initializes, returns self
2. `show()` → Called via `CoreUI:show(name)`, animate in, call `_init()`
3. `hide()` → Called via `CoreUI:hide(name)`, animate out, return true
4. `_cleanup()` → Called after hide returns true, reset state

### Export Object (passed to start)
```lua
export.tween              -- TweenLibrary instance
export.connections        -- ConnectionManager for this module
export:emit(event, ...)   -- Fire event to other modules
export:on(event, cb)      -- Listen for events
export:getModule(name)    -- Get another module's instance
export:isOpen(name?)      -- Check if module is open
export:show(name?, force?) -- Show module (force bypasses state check)
export:hide(name?)        -- Hide module
export:getOriginals(path) -- Get captured original properties
export:getOriginalsRaw(path) -- Get without module prefix
export:setModuleState(name?, state) -- Manually set active state

-- Track with group name for batch cleanup
self._connections:track(button, "Activated", callback, "groupName")

-- Cleanup specific group
self._connections:cleanupGroup("groupName")

-- Cleanup all
self._connections:cleanupAll()

local currentTweens = {}

-- Before tweening, cancel existing
if currentTweens["tweenKey"] then
    for _, tween in currentTweens["tweenKey"] do
        tween:Cancel()
    end
end

-- Create and track new tweens
local tween = TweenService:Create(instance, tweenInfo, properties)
tween:Play()
currentTweens["tweenKey"] = {tween}

function module:_setupHover(element, userId)
    local groupName = "hover_" .. userId
    local isHovering = false
    
    -- Capture originals
    local originalColor = element.BackgroundColor3
    
    local function onHoverStart()
        if isHovering then return end
        isHovering = true
        
        -- Cancel existing tweens
        -- Create hover tweens
    end
    
    local function onHoverEnd()
        if not isHovering then return end
        isHovering = false
        
        -- Cancel existing tweens
        -- Revert to originals
    end
    
    self._connections:track(element, "MouseEnter", onHoverStart, groupName)
    self._connections:track(element, "MouseLeave", onHoverEnd, groupName)
    self._connections:track(element, "SelectionGained", onHoverStart, groupName)
    self._connections:track(element, "SelectionLost", onHoverEnd, groupName)
end
function module:_init()
    if self._initialized then
        -- Only refresh data, don't re-setup connections
        return
    end
    
    self._initialized = true
    
    -- Setup connections here (only runs once)
    self:_setupButtons()
    self:_setupEventListeners()
end
-- Emitting (in Party module)
self._export:emit("PartyMemberAdded", {
    userId = userId,
    displayName = "Name",
})

-- Listening (in Start module)
function module:_setupEventListeners()
    self._export:on("PartyMemberAdded", function(data)
        self:createTemplate(data.userId)
    end)
end
-- Emitting (in Party module)
self._export:emit("PartyMemberAdded", {
    userId = userId,
    displayName = "Name",
})

-- Listening (in Start module)
function module:_setupEventListeners()
    self._export:on("PartyMemberAdded", function(data)
        self:createTemplate(data.userId)
    end)
end
function module:createTemplate(userId)
    if self._templateData[userId] then
        return self._templateData[userId].template
    end
    
    local template = self._templateSource:Clone()
    template.Name = "Template_" .. userId
    template.Parent = self._container
    
    -- Store data
    self._templateData[userId] = {
        template = template,
        userId = userId,
        originalColor = template.BackgroundColor3,
    }
    
    -- Fetch async data
    task.spawn(function()
        local success, content = pcall(function()
            return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
        end)
        -- Apply content
    end)
    
    -- Setup interactions
    self:_setupTemplateHover(template, userId)
    self:_setupTemplateClick(template, userId)
    
    return template
end

function module:removeTemplate(userId, skipEmit)
    local data = self._templateData[userId]
    if not data then return false end
    
    -- Cleanup connections
    self._connections:cleanupGroup("template_" .. userId)
    
    -- Animate out then destroy
    local uiScale = data.template:FindFirstChild("UIScale")
    if uiScale then
        local tween = TweenService:Create(uiScale, TWEEN_SCALE_OUT, {Scale = 0})
        tween:Play()
        tween.Completed:Once(function()
            data.template:Destroy()
        end)
    end
    
    self._templateData[userId] = nil
    
    if not skipEmit then
        self._export:emit("TemplateRemoved", userId)
    end
    
    return true
end
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local module = {}
module.__index = module

-- Types go here

-- Constants
local TWEEN_SHOW = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_HIDE = TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

local currentTweens = {}

function module.start(export, ui)
    local self = setmetatable({}, module)
    
    self._export = export
    self._ui = ui
    self._tween = export.tween
    self._connections = export.connections
    self._initialized = false
    self._originalPosition = ui.Position
    
    return self
end

function module:_init()
    if self._initialized then
        return
    end
    
    self._initialized = true
    
    self:_setupButtons()
    self:_setupEventListeners()
end

function module:show()
    self._ui.Visible = true
    
    -- Set initial state
    self._ui.GroupTransparency = 1
    self._ui.Position = UDim2.new(
        self._originalPosition.X.Scale,
        self._originalPosition.X.Offset,
        self._originalPosition.Y.Scale - 0.05,
        self._originalPosition.Y.Offset
    )
    
    -- Cancel existing
    if currentTweens["main"] then
        for _, tween in currentTweens["main"] do
            tween:Cancel()
        end
    end
    
    -- Animate in
    local fadeTween = TweenService:Create(self._ui, TWEEN_SHOW, {
        GroupTransparency = 0,
        Position = self._originalPosition,
    })
    fadeTween:Play()
    
    currentTweens["main"] = {fadeTween}
    
    self:_init()
    
    return true
end

function module:hide()
    if currentTweens["main"] then
        for _, tween in currentTweens["main"] do
            tween:Cancel()
        end
    end
    
    local fadeTween = TweenService:Create(self._ui, TWEEN_HIDE, {
        GroupTransparency = 1,
        Position = UDim2.new(
            self._originalPosition.X.Scale,
            self._originalPosition.X.Offset,
            self._originalPosition.Y.Scale - 0.05,
            self._originalPosition.Y.Offset
        ),
    })
    fadeTween:Play()
    
    currentTweens["main"] = {fadeTween}
    
    fadeTween.Completed:Wait()
    self._ui.Visible = false
    
    return true
end

function module:_setupButtons()
    -- Setup button connections
end

function module:_setupEventListeners()
    -- Setup cross-module event listeners
end

function module:_cleanup()
    self._initialized = false
    
    self._connections:cleanupGroup("buttons")
    self._connections:cleanupGroup("hover")
    
    for key, tweens in currentTweens do
        for _, tween in tweens do
            tween:Cancel()
        end
    end
    table.clear(currentTweens)
end

return module