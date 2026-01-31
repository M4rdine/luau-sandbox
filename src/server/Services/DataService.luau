--[[
	DataService
	Manages player data persistence using ProfileService.
	Handles loading, saving, and session locking.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ServerStorage = game:GetService("ServerStorage")
local ProfileService = require(ServerStorage.ServerPackages.ProfileService)
local Signal = require(ReplicatedStorage.Packages.Signal)
local Constants = require(ReplicatedStorage.Shared.Constants)

local DataService = {}
DataService._profiles = {}
DataService.PlayerDataLoaded = Signal.new()
DataService.PlayerDataRemoving = Signal.new()

local DATASTORE_NAME = "TycoonPlayerData_v1"
local ProfileStore = ProfileService.GetProfileStore(DATASTORE_NAME, Constants.DEFAULT_PLAYER_DATA)

function DataService:Init()
	-- Nothing to init before start
end

function DataService:Start()
	Players.PlayerAdded:Connect(function(player)
		self:_loadProfile(player)
	end)

	Players.PlayerRemoving:Connect(function(player)
		self:_releaseProfile(player)
	end)

	-- Handle players that joined before this service started
	for _, player in Players:GetPlayers() do
		task.spawn(function()
			self:_loadProfile(player)
		end)
	end
end

function DataService:_loadProfile(player: Player)
	local profile = ProfileStore:LoadProfileAsync("Player_" .. player.UserId)

	if not profile then
		player:Kick("Failed to load your data. Please rejoin.")
		return
	end

	profile:AddUserId(player.UserId)
	profile:Reconcile() -- Fill in missing fields with defaults

	profile:ListenToRelease(function()
		self._profiles[player] = nil
		self.PlayerDataRemoving:Fire(player)
		player:Kick("Your data was loaded on another server. Please rejoin.")
	end)

	if not player:IsDescendantOf(Players) then
		profile:Release()
		return
	end

	self._profiles[player] = profile
	self.PlayerDataLoaded:Fire(player, profile.Data)
end

function DataService:_releaseProfile(player: Player)
	local profile = self._profiles[player]
	if profile then
		self.PlayerDataRemoving:Fire(player)
		profile:Release()
		self._profiles[player] = nil
	end
end

function DataService:GetData(player: Player): Constants.DEFAULT_PLAYER_DATA?
	local profile = self._profiles[player]
	if profile then
		return profile.Data
	end
	return nil
end

function DataService:GetProfile(player: Player)
	return self._profiles[player]
end

function DataService:UpdateData(player: Player, callback: (data: any) -> ())
	local profile = self._profiles[player]
	if profile then
		callback(profile.Data)
	end
end

return DataService
