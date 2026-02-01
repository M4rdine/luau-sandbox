--[[
	CollectorComponent
	Listens to Touched events on collector zones.
	Collects drops, calculates value with multipliers, and awards cash.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Component = require(ReplicatedStorage.Packages.Component)
local Constants = require(ReplicatedStorage.Shared.Constants)

local CollectorComponent = Component.new({ Tag = "Collector" })

-- Service references resolved lazily
local _DataService
local _NetworkService

local function getDataService()
	if not _DataService then
		local ServerScriptService = game:GetService("ServerScriptService")
		_DataService = require(ServerScriptService.Server.Services.DataService)
	end
	return _DataService
end

local function getNetworkService()
	if not _NetworkService then
		local ServerScriptService = game:GetService("ServerScriptService")
		_NetworkService = require(ServerScriptService.Server.Services.NetworkService)
	end
	return _NetworkService
end

function CollectorComponent:Construct()
	self._processedDrops = {} -- debounce set
end

function CollectorComponent:Start()
	local zone = self.Instance :: BasePart

	zone.Touched:Connect(function(hit)
		self:_onTouched(hit)
	end)
end

function CollectorComponent:_onTouched(hit: BasePart)
	-- Check if it's a drop
	local dropValue = hit:GetAttribute("DropValue")
	local ownerId = hit:GetAttribute("OwnerId")

	if not dropValue or not ownerId then
		return
	end

	-- Debounce: don't process same drop twice
	if self._processedDrops[hit] then
		return
	end
	self._processedDrops[hit] = true

	-- Find the player
	local player = Players:GetPlayerByUserId(ownerId)
	if not player then
		hit:Destroy()
		return
	end

	-- Verify the collector belongs to this player's plot
	-- The collector's parent model should have OwnerId attribute
	local model = self.Instance.Parent
	if model then
		local modelOwner = model:GetAttribute("OwnerId")
		if modelOwner and modelOwner ~= ownerId then
			self._processedDrops[hit] = nil
			return
		end
	end

	-- Calculate final value with multipliers
	local finalValue = self:_calculateValue(player, dropValue)

	-- Award cash
	local DataService = getDataService()
	local NetworkService = getNetworkService()

	DataService:UpdateData(player, function(d)
		d.Cookies += finalValue
		d.TotalCookiesBaked += finalValue
	end)

	local data = DataService:GetData(player)
	if data then
		NetworkService:FireClient(player, "PlayerDataUpdate", { Cookies = data.Cookies, TotalCookiesBaked = data.TotalCookiesBaked })
	end

	-- Destroy the drop
	hit:Destroy()

	-- Clean up debounce entry
	self._processedDrops[hit] = nil
end

function CollectorComponent:_calculateValue(player: Player, baseValue: number): number
	local DataService = getDataService()
	local data = DataService:GetData(player)
	if not data then
		return baseValue
	end

	local multiplier = 1

	-- Apply upgrade multipliers from repeatable upgrades
	for _, upgrade in Constants.UPGRADES do
		if upgrade.Effect == "IncomeMultiplier" then
			local level = data.Upgrades[upgrade.Id] or 0
			multiplier += level * upgrade.EffectPerLevel
		end
	end

	-- Apply item multipliers (upgrade_speed, upgrade_value, etc.)
	for _, item in Constants.TYCOON_ITEMS do
		if data.UnlockedItems[item.Id] and item.IncomeMultiplier then
			multiplier *= item.IncomeMultiplier
		end
	end

	-- Apply rebirth multiplier
	local rebirthMultiplier = 1 + (data.Rebirths * Constants.REBIRTH_MULTIPLIER_BONUS)
	multiplier *= rebirthMultiplier

	return math.floor(baseValue * multiplier)
end

function CollectorComponent:Stop()
	self._processedDrops = {}
end

return CollectorComponent
