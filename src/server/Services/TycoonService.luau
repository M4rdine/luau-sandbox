--[[
	TycoonService
	Core tycoon logic: manages building placement and tycoon state per player.
	Spawns tycoon items (droppers, collectors, decorations) on the plot.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Signal = require(ReplicatedStorage.Packages.Signal)
local Constants = require(ReplicatedStorage.Shared.Constants)

local DataService
local PlotService

local TycoonService = {}
TycoonService._tycoons = {} -- { [userId] = { items: {}, plotModel: Model } }
TycoonService.ItemPlaced = Signal.new()

function TycoonService:Init()
	DataService = require(script.Parent.DataService)
	PlotService = require(script.Parent.PlotService)
end

function TycoonService:Start()
	PlotService.PlotClaimed:Connect(function(player, plotId, plotModel)
		self:_initTycoon(player, plotModel)
	end)

	PlotService.PlotReleased:Connect(function(player, plotId)
		self:_cleanupTycoon(player)
	end)
end

function TycoonService:_initTycoon(player: Player, plotModel: Model)
	local data = DataService:GetData(player)
	if not data then
		return
	end

	self._tycoons[player.UserId] = {
		items = {},
		plotModel = plotModel,
	}

	-- Restore previously unlocked items
	for itemId, unlocked in data.UnlockedItems do
		if unlocked then
			self:_spawnItem(player, itemId)
		end
	end
end

function TycoonService:_cleanupTycoon(player: Player)
	local tycoon = self._tycoons[player.UserId]
	if not tycoon then
		return
	end

	-- Remove all spawned items from the plot
	for _, model in tycoon.items do
		if model and model.Parent then
			model:Destroy()
		end
	end

	self._tycoons[player.UserId] = nil
end

function TycoonService:_spawnItem(player: Player, itemId: string)
	local tycoon = self._tycoons[player.UserId]
	if not tycoon then
		return
	end

	-- Look for item template in ServerStorage.Assets
	local assets = ServerStorage:FindFirstChild("Assets")
	if not assets then
		return
	end

	local template = assets:FindFirstChild(itemId)
	if not template then
		warn("[TycoonService] Missing asset template for: " .. itemId)
		return
	end

	local clone = template:Clone()
	clone.Name = itemId
	clone.Parent = tycoon.plotModel

	tycoon.items[itemId] = clone
	self.ItemPlaced:Fire(player, itemId, clone)
end

function TycoonService:UnlockItem(player: Player, itemId: string): boolean
	local data = DataService:GetData(player)
	if not data then
		return false
	end

	-- Check if already unlocked
	if data.UnlockedItems[itemId] then
		return false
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
		return false
	end

	-- Check prerequisites
	if itemConfig.Prerequisites then
		for _, prereqId in itemConfig.Prerequisites do
			if not data.UnlockedItems[prereqId] then
				return false
			end
		end
	end

	-- Mark as unlocked in data
	data.UnlockedItems[itemId] = true

	-- Spawn the item on the plot
	self:_spawnItem(player, itemId)

	return true
end

function TycoonService:GetTycoon(player: Player)
	return self._tycoons[player.UserId]
end

return TycoonService
