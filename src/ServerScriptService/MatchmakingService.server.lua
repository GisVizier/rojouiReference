local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = require(ReplicatedStorage.Remotes)
local KitService = require(ReplicatedStorage.KitSystem.KitService).new():start()

local REQUIRED_PLAYERS = 2
local CHECK_INTERVAL = 0.5

local queue = {}
local inMatch = {}

local duelsBlock = workspace:WaitForChild("Duels", 10)
if not duelsBlock then
	warn("[MatchmakingService] Duels block not found in Workspace")
	return
end

local overlapParams = OverlapParams.new()
overlapParams.FilterType = Enum.RaycastFilterType.Exclude
overlapParams.FilterDescendantsInstances = {duelsBlock}

local function isInMatch(player)
	return inMatch[player] == true
end

local function startMatch(players)
	local matchData = {
		players = {},
		teams = {
			team1 = {},
			team2 = {},
		},
		gamemodeId = "Duels",
		matchCreatedTime = os.time(),
	}

	for i, player in ipairs(players) do
		table.insert(matchData.players, player.UserId)
		inMatch[player] = true

		if i == 1 then
			table.insert(matchData.teams.team1, player.UserId)
		else
			table.insert(matchData.teams.team2, player.UserId)
		end
	end

	for _, player in ipairs(players) do
		Remotes.StartMatch:FireClient(player, matchData)
	end

	print("[MatchmakingService] Match started with", #players, "players")
end

local function getPlayersInZone()
	local playersInZone = {}
	local parts = workspace:GetPartsInPart(duelsBlock, overlapParams)

	for _, part in ipairs(parts) do
		local character = part.Parent
		if character then
			local player = Players:GetPlayerFromCharacter(character)
			if player and not playersInZone[player] and not isInMatch(player) then
				playersInZone[player] = true
			end
		end
	end

	local result = {}
	for player in pairs(playersInZone) do
		table.insert(result, player)
	end

	return result
end

local function checkZone()
	local playersInZone = getPlayersInZone()

	if #playersInZone >= REQUIRED_PLAYERS then
		local matchPlayers = {}
		for i = 1, REQUIRED_PLAYERS do
			table.insert(matchPlayers, playersInZone[i])
		end
		startMatch(matchPlayers)
	end
end

task.spawn(function()
	while true do
		checkZone()
		task.wait(CHECK_INTERVAL)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	inMatch[player] = nil
end)

print("[MatchmakingService] Ready - checking for players inside Duels block")
