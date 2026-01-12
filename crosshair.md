# Crosshair System - Development Plan

A modular, GUI frame-based crosshair system for Roblox FPS.

## System Architecture

### Overview
- Core Controller manages active crosshair and update loop.
- Crosshair Modules define visuals and behavior.
- Player Customization Data overrides visual properties.

### Data Flow
Weapon System -> ApplyCrosshair(crosshairName, weaponData, player)
-> CrosshairController (Core)
-> Velocity Input + Recoil Input + Customization
-> Crosshair Module
-> GUI Frame Update

### Folder Structure
CrosshairSystem/
├── CrosshairController.lua (Core controller)
├── Types.lua (Type definitions)
├── Crosshairs/
│   ├── Default.lua (Default crosshair module)
│   ├── Sniper.lua (Sniper crosshair module)
│   └── Shotgun.lua (Shotgun crosshair module example)
└── UI/
    └── CrosshairFrames.lua (GUI frame builders)

## Core Components

### CrosshairController (Core)
Handles:
- Applying/removing crosshairs
- Update loop (RenderStepped)
- Recoil events from weapons
- Player velocity
- Passing data to active crosshair module

API:
- CrosshairController:ApplyCrosshair(crosshairName: string, weaponData: WeaponData, player: Player)
- CrosshairController:RemoveCrosshair()
- CrosshairController:OnRecoil(recoilData: RecoilData)
- CrosshairController:SetCustomization(customizationData: CustomizationData)

### Crosshair Modules
Each module defines:
- GUI frame hierarchy
- Velocity response (sensitivity, min/max spread)
- Recoil response (expansion, recovery)
- Default visual properties

Module interface:
```lua
local CrosshairModule = {}

CrosshairModule.Config = {
	velocitySensitivity = 0.1,
	velocityMinSpread = 0.5,
	velocityMaxSpread = 1.5,
	recoilRecoverySpeed = 5,
	baseScale = 0.5,
}

function CrosshairModule:Update(dt, state) -- state: velocity, currentRecoil, weaponData, customization
end

function CrosshairModule:OnRecoil(recoilData)
end

function CrosshairModule:CreateFrame()
end

return CrosshairModule
```

## Data Types

### WeaponData
```lua
type WeaponData = {
	spreadX: number,
	spreadY: number,
	recoilMultiplier: number,
}
```

### RecoilData
```lua
type RecoilData = {
	amount: number,
}
```

### CrosshairState
```lua
type CrosshairState = {
	velocity: Vector3,
	speed: number,
	currentRecoil: number,
	weaponData: WeaponData,
	customization: CustomizationData,
	dt: number,
}
```

### CustomizationData
```lua
type CustomizationData = {
	showDot: boolean,
	showTopLine: boolean,
	showBottomLine: boolean,
	showLeftLine: boolean,
	showRightLine: boolean,
	lineThickness: number,
	lineLength: number,
	gapFromCenter: number,
	dotSize: number,
	rotation: number,
	cornerRadius: number,
	mainColor: Color3,
	outlineColor: Color3,
	outlineThickness: number,
	opacity: number,
	dynamicSpreadEnabled: boolean,
}
```

## Spread and Recoil Logic

### Velocity-Based Spread
```lua
local horizontalSpeed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
local velocitySpread = math.clamp(
	horizontalSpeed * self.Config.velocitySensitivity,
	self.Config.velocityMinSpread,
	self.Config.velocityMaxSpread
)
```

### Recoil Spread and Recovery
```lua
self.currentRecoil = self.currentRecoil + recoilData.amount * weaponData.recoilMultiplier
self.currentRecoil = math.lerp(self.currentRecoil, 0, dt * self.Config.recoilRecoverySpeed)
```

### Final Scale
```lua
local finalScale = self.Config.baseScale + velocitySpread + self.currentRecoil
uiScale.Scale = finalScale
```

## Task Breakdown

### Phase 1: Core Foundation
- Create Types.lua with type definitions
- Create CrosshairController module structure
- Implement ApplyCrosshair
- Implement RemoveCrosshair
- Set up RenderStepped update loop
- Implement velocity reading from player character

### Phase 2: Default Crosshair Module
- Create Default.lua module
- Build GUI frame hierarchy
- Implement velocity-based spread
- Implement recoil expansion
- Implement recoil recovery
- Test with mock player data

### Phase 3: Recoil Integration
- Implement OnRecoil in controller
- Connect recoil data flow to active module
- Test recoil -> spread -> recovery

### Phase 4: Customization System
- Define CustomizationData structure
- Implement SetCustomization
- Apply customization to frame properties (colors, sizes, toggles)
- Handle visibility toggles for each element
- Handle dimension changes (thickness, length, gap)
- Handle style changes (rotation, corner radius, stroke)

### Phase 5: Additional Crosshairs
- Create Sniper.lua
- Create Shotgun.lua (if needed)
- Add other weapon-specific crosshairs as needed

### Phase 6: Polish and Edge Cases
- Handle character respawn (re-acquire HumanoidRootPart)
- Handle weapon switching smoothly
- Add ADS transition (scale to match weapon spread)
- Performance optimization

## Implementation Notes

### Spreading the Lines Frame
Scale the "Lines" parent frame using UIScale. Anchor points on each line
(Top, Bottom, Left, Right) spread outward from center when the parent scales.

### Mock Data for Testing
```lua
local mockWeaponData = {
	spreadX = 2,
	spreadY = 2,
	recoilMultiplier = 1.5,
}

local mockCustomization = {
	showDot = true,
	showTopLine = true,
	showBottomLine = true,
	showLeftLine = true,
	showRightLine = true,
	lineThickness = 2,
	lineLength = 10,
	gapFromCenter = 5,
	dotSize = 2,
	rotation = 0,
	cornerRadius = 0,
	mainColor = Color3.fromRGB(255, 255, 255),
	outlineColor = Color3.fromRGB(0, 0, 0),
	outlineThickness = 1,
	opacity = 1,
	dynamicSpreadEnabled = true,
}
```

### Fusion Considerations
If using Fusion for state management, consider Value objects for reactive properties:
```lua
local currentScale = Value(0.5)
local currentRecoil = Value(0)
```

## Open Questions
- Should ADS hide the crosshair or show a different style?
- Do different crosshair modules need different GUI structures or just config?
- Should customization persist between sessions (DataStore)?
