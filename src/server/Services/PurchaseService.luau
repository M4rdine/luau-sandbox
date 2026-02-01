--[[
	PurchaseService
	Handles all purchases: tycoon items and repeatable upgrades.
	Validates funds, prerequisites, and applies changes atomically.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)

local DataService
local TycoonService
local NetworkService

local PurchaseService = {}

function PurchaseService:Init()
	DataService = require(script.Parent.DataService)
	TycoonService = require(script.Parent.TycoonService)
	NetworkService = require(script.Parent.NetworkService)
end

function PurchaseService:Start()
	NetworkService:OnServerEvent("PurchaseItem", function(player, itemId)
		self:_handlePurchaseItem(player, itemId)
	end)

	NetworkService:OnServerEvent("PurchaseUpgrade", function(player, upgradeId)
		self:_handlePurchaseUpgrade(player, upgradeId)
	end)
end

function PurchaseService:_handlePurchaseItem(player: Player, itemId: string)
	if type(itemId) ~= "string" then
		return
	end

	local data = DataService:GetData(player)
	if not data then
		return
	end

	-- Find item config
	local itemConfig = nil
	for _, item in Constants.TYCOON_ITEMS do
		if item.Id == itemId then
			itemConfig = item
			break
		end
	end

	if not itemConfig then
		return
	end

	-- Already owned?
	if data.UnlockedItems[itemId] then
		return
	end

	-- Can afford?
	if data.Cookies < itemConfig.Price then
		return
	end

	-- Deduct and unlock
	DataService:UpdateData(player, function(d)
		d.Cookies -= itemConfig.Price
	end)

	local success = TycoonService:UnlockItem(player, itemId)
	if not success then
		-- Refund if unlock failed
		DataService:UpdateData(player, function(d)
			d.Cookies += itemConfig.Price
		end)
		return
	end

	-- Notify client
	NetworkService:FireClient(player, "PlayerDataUpdate", {
		Cookies =data.Cookies,
		UnlockedItems = data.UnlockedItems,
	})
end

function PurchaseService:_handlePurchaseUpgrade(player: Player, upgradeId: string)
	if type(upgradeId) ~= "string" then
		return
	end

	local data = DataService:GetData(player)
	if not data then
		return
	end

	-- Find upgrade config
	local upgradeConfig = nil
	for _, upgrade in Constants.UPGRADES do
		if upgrade.Id == upgradeId then
			upgradeConfig = upgrade
			break
		end
	end

	if not upgradeConfig then
		return
	end

	local currentLevel = data.Upgrades[upgradeId] or 0

	-- Max level?
	if currentLevel >= upgradeConfig.MaxLevel then
		return
	end

	-- Calculate cost for next level
	local cost = math.floor(upgradeConfig.BaseCost * (upgradeConfig.CostMultiplier ^ currentLevel))

	-- Can afford?
	if data.Cookies < cost then
		return
	end

	-- Deduct and upgrade
	DataService:UpdateData(player, function(d)
		d.Cookies -= cost
		d.Upgrades[upgradeId] = currentLevel + 1
	end)

	-- Notify client
	NetworkService:FireClient(player, "PlayerDataUpdate", {
		Cookies =data.Cookies,
		Upgrades = data.Upgrades,
	})
end

return PurchaseService
