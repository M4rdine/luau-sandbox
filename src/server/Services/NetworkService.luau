--[[
	NetworkService
	Creates and manages RemoteEvents/RemoteFunctions for client-server communication.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)

local NetworkService = {}
NetworkService._remotes = {}

function NetworkService:Init()
	local remotesFolder = Instance.new("Folder")
	remotesFolder.Name = "Remotes"
	remotesFolder.Parent = ReplicatedStorage

	for name, _ in Constants.REMOTES do
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = remotesFolder
		self._remotes[name] = remote
	end
end

function NetworkService:Start() end

function NetworkService:GetRemote(name: string): RemoteEvent
	return self._remotes[name]
end

function NetworkService:FireClient(player: Player, remoteName: string, ...: any)
	local remote = self._remotes[remoteName]
	if remote then
		remote:FireClient(player, ...)
	end
end

function NetworkService:FireAllClients(remoteName: string, ...: any)
	local remote = self._remotes[remoteName]
	if remote then
		remote:FireAllClients(...)
	end
end

function NetworkService:OnServerEvent(remoteName: string, callback: (Player, ...any) -> ())
	local remote = self._remotes[remoteName]
	if remote then
		remote.OnServerEvent:Connect(callback)
	end
end

return NetworkService
