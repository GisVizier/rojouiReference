local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

print("[Main] PlayerGui found, looking for ScreenGui...")

for _, child in playerGui:GetChildren() do
	print("[Main] Found in PlayerGui:", child.Name, child.ClassName)
end

local screenGui = playerGui:WaitForChild("Gui", 10)

if not screenGui then
	warn("[Main] Gui not found! Check the name of your ScreenGui in StarterGui.")
	return
end

print("[Main] Gui found:", screenGui.Name)

local ClientInit = require(ReplicatedStorage.CoreUI.ClientInit)
ClientInit.start(screenGui)
