local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CoreUI = require(ReplicatedStorage.CoreUI)
local PlayerDataTable = require(ReplicatedStorage.PlayerDataTable)
local Remotes = require(ReplicatedStorage.Remotes)
local KitController = require(ReplicatedStorage.KitSystem.KitController)

local ClientInit = {}

function ClientInit.start(screenGui)
	print("[ClientInit] Starting with ScreenGui:", screenGui.Name)

	PlayerDataTable.init()
	print("[ClientInit] PlayerDataTable initialized")

	local ui = CoreUI.new(screenGui)
	print("[ClientInit] CoreUI created")

	ui:init()
	print("[ClientInit] CoreUI initialized")

	local kitController = KitController.new(Players.LocalPlayer, ui)
	kitController:init()
	ui._kitController = kitController

	ui:on("EquipKitRequest", function(kitId)
		if ui._kitController then
			ui._kitController:requestEquipKit(kitId)
		end
	end)

	Remotes.StartMatch.OnClientEvent:Connect(function(matchData)
		print("[ClientInit] StartMatch received from server")

		local mapModule = ui:getModule("Map")
		if mapModule then
			mapModule:setRoundData(matchData)
		end

		ui:hide("Start")
		ui:show("Map")
	end)

	ui:on("LoadoutComplete", function(data)
		print("[ClientInit] Player ready to spawn!")
		print("[ClientInit] Map:", data.mapId)
		print("[ClientInit] Loadout:", data.loadout)

		ui:show("HUD")
	end)

	print("[ClientInit] Waiting for match...")

	return ui
end

return ClientInit
