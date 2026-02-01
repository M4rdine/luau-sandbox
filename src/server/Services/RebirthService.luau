--[[
	RebirthService
	Handles the rebirth (prestige) mechanic.
	Resets player progress in exchange for permanent multiplier bonuses.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)

local DataService
local TycoonService
local PlotService
local NetworkService

local RebirthService = {}

function RebirthService:Init()
	DataService = require(script.Parent.DataService)
	TycoonService = require(script.Parent.TycoonService)
	PlotService = require(script.Parent.PlotService)
	NetworkService = require(script.Parent.NetworkService)
end

function RebirthService:Start()
	NetworkService:OnServerEvent("Rebirth", function(player)
		self:_handleRebirth(player)
	end)
end

function RebirthService:_handleRebirth(player: Player)
	local data = DataService:GetData(player)
	if not data then
		return
	end

	local rebirthCost = self:GetRebirthCost(data.Rebirths)

	if data.TotalCookiesBaked < rebirthCost then
		return
	end

	-- Perform rebirth: reset progress, increment rebirth counter
	DataService:UpdateData(player, function(d)
		d.Cookies = 0
		d.TotalCookiesBaked = 0
		d.CookiesPerClick = Constants.BASE_COOKIES_PER_CLICK
		d.UnlockedItems = {}
		d.BuildingCounts = {}
		d.Upgrades = {}
		d.Rebirths += 1
		d.RebirthMultiplier = 1 + (d.Rebirths * Constants.REBIRTH_MULTIPLIER_BONUS)
	end)

	-- Cleanup and rebuild tycoon
	local plotId, plotModel = PlotService:GetPlayerPlot(player)
	if plotId and plotModel then
		TycoonService:_cleanupTycoon(player)
		TycoonService:_initTycoon(player, plotModel)
	end

	-- Notify client of full data reset
	NetworkService:FireClient(player, "PlayerDataUpdate", DataService:GetData(player))
end

function RebirthService:GetRebirthCost(currentRebirths: number): number
	return math.floor(Constants.REBIRTH_COST_BASE * (Constants.REBIRTH_COST_MULTIPLIER ^ currentRebirths))
end

return RebirthService
