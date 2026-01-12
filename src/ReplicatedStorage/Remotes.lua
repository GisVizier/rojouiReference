local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = {}

local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
if not remotesFolder then
	remotesFolder = Instance.new("Folder")
	remotesFolder.Name = "Remotes"
	remotesFolder.Parent = ReplicatedStorage
end

local function getOrCreate(name, className)
	local remote = remotesFolder:FindFirstChild(name)
	if not remote then
		remote = Instance.new(className)
		remote.Name = name
		remote.Parent = remotesFolder
	end
	return remote
end

Remotes.StartMatch = getOrCreate("StartMatch", "RemoteEvent")
Remotes.KitRequest = getOrCreate("KitRequest", "RemoteEvent")
Remotes.KitState = getOrCreate("KitState", "RemoteEvent")

return Remotes
