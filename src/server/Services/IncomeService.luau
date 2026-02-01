--[[
	IncomeService
	Handles periodic cookie production from buildings.
	Dropper-category buildings earn via physical pipeline (not here).
	Other buildings with CPS values earn here.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Timer = require(ReplicatedStorage.Packages.Timer)
local Constants = require(ReplicatedStorage.Shared.Constants)

local DataService
local NetworkService

local IncomeService = {}
IncomeService._timer = nil

function IncomeService:Init()
	DataService = require(script.Parent.DataService)
	NetworkService = require(script.Parent.NetworkService)
end

function IncomeService:Start()
	self._timer = Timer.new(Constants.BASE_INCOME_TICK)
	self._timer.Tick:Connect(function()
		self:_tickAllPlayers()
	end)
	self._timer:Start()
end

function IncomeService:_tickAllPlayers()
	for _, player in Players:GetPlayers() do
		self:_tickPlayer(player)
	end
end

function IncomeService:_tickPlayer(player: Player)
	local data = DataService:GetData(player)
	if not data then
		return
	end

	local income = self:CalculateIncome(data)
	if income <= 0 then
		return
	end

	DataService:UpdateData(player, function(d)
		d.Cookies += income
		d.TotalCookiesBaked += income
	end)

	NetworkService:FireClient(player, "PlayerDataUpdate", {
		Cookies = data.Cookies,
		TotalCookiesBaked = data.TotalCookiesBaked,
	})
end

function IncomeService:CalculateIncome(data: any): number
	local baseIncome = 0

	-- Sum income from unlocked items, SKIPPING Droppers
	-- (Dropper income comes from physical pipeline: drop → conveyor → collector)
	for _, item in Constants.TYCOON_ITEMS do
		if data.UnlockedItems[item.Id] and item.IncomePerSecond and item.Category ~= "Dropper" then
			baseIncome += item.IncomePerSecond
		end
	end

	-- Apply upgrade multipliers (repeatable)
	local upgradeMultiplier = 1
	for _, upgrade in Constants.UPGRADES do
		if upgrade.Effect == "IncomeMultiplier" then
			local level = data.Upgrades[upgrade.Id] or 0
			upgradeMultiplier += level * upgrade.EffectPerLevel
		end
	end

	-- Apply income multipliers from one-time items
	local itemMultiplier = 1
	for _, item in Constants.TYCOON_ITEMS do
		if data.UnlockedItems[item.Id] and item.IncomeMultiplier then
			itemMultiplier *= item.IncomeMultiplier
		end
	end

	-- Apply rebirth multiplier
	local rebirthMultiplier = 1 + (data.Rebirths * Constants.REBIRTH_MULTIPLIER_BONUS)

	return math.floor(baseIncome * upgradeMultiplier * itemMultiplier * rebirthMultiplier)
end

return IncomeService
