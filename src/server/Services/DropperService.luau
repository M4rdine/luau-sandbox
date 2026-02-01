--[[
	DropperService
	Centralized drop spawning for all active droppers.
	Uses Timer per dropper, manages lifecycle and cleanup.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Timer = require(ReplicatedStorage.Packages.Timer)
local Constants = require(ReplicatedStorage.Shared.Constants)

local TycoonService
local PlotService

local DropperService = {}
DropperService._activeDroppers = {} -- { [userId] = { [itemId] = { timer, config } } }
DropperService._dropCounts = {} -- { [userId] = number }
DropperService._dropFolder = nil

function DropperService:Init()
	TycoonService = require(script.Parent.TycoonService)
	PlotService = require(script.Parent.PlotService)
end

function DropperService:Start()
	-- Create a folder in workspace for all drops
	self._dropFolder = Instance.new("Folder")
	self._dropFolder.Name = "Drops"
	self._dropFolder.Parent = workspace

	-- Listen for new dropper placements
	TycoonService.ItemPlaced:Connect(function(player, itemId, model)
		local itemConfig = self:_getItemConfig(itemId)
		if itemConfig and itemConfig.Category == "Dropper" then
			self:_startDropper(player, itemId, model, itemConfig)
		end
	end)

	-- Listen for tycoon cleanup
	TycoonService.TycoonCleanup:Connect(function(player)
		self:_cleanupPlayer(player)
	end)
end

function DropperService:_getItemConfig(itemId: string)
	for _, item in Constants.TYCOON_ITEMS do
		if item.Id == itemId then
			return item
		end
	end
	return nil
end

function DropperService:_startDropper(player: Player, itemId: string, model: Model, config)
	local userId = player.UserId

	if not self._activeDroppers[userId] then
		self._activeDroppers[userId] = {}
		self._dropCounts[userId] = 0
	end

	-- Find the Spout part
	local spout = model:FindFirstChild("Spout")
	if not spout then
		warn("[DropperService] No Spout found in dropper model: " .. itemId)
		return
	end

	local interval = config.DropInterval or 2
	local dropTimer = Timer.new(interval)

	dropTimer.Tick:Connect(function()
		self:_spawnDrop(player, spout, config)
	end)

	dropTimer:Start()

	self._activeDroppers[userId][itemId] = {
		timer = dropTimer,
		config = config,
	}
end

function DropperService:_spawnDrop(player: Player, spout: BasePart, config)
	local userId = player.UserId
	local count = self._dropCounts[userId] or 0

	if count >= Constants.MAX_DROPS_PER_PLOT then
		return
	end

	local drop = Instance.new("Part")
	drop.Name = "Drop"
	drop.Size = Constants.DROP_SIZE
	drop.CFrame = spout.CFrame * CFrame.new(0, -1, 0)
	drop.Material = Enum.Material.SmoothPlastic
	drop.Color = config.DropColor or Color3.fromRGB(210, 180, 120)
	drop.Shape = Enum.PartType.Cylinder
	drop.Anchored = false
	drop.CanCollide = true

	-- Attributes for collector identification
	drop:SetAttribute("DropValue", config.DropValue or 1)
	drop:SetAttribute("OwnerId", userId)

	drop.Parent = self._dropFolder

	self._dropCounts[userId] = count + 1

	-- Auto-cleanup on destroy
	drop.Destroying:Connect(function()
		local c = self._dropCounts[userId]
		if c and c > 0 then
			self._dropCounts[userId] = c - 1
		end
	end)

	-- Auto-cleanup after lifetime or if falls below world
	task.delay(Constants.DROP_LIFETIME, function()
		if drop and drop.Parent then
			drop:Destroy()
		end
	end)

	-- Fall-off-world cleanup
	task.spawn(function()
		while drop and drop.Parent do
			if drop.Position.Y < -50 then
				drop:Destroy()
				return
			end
			task.wait(2)
		end
	end)
end

function DropperService:_cleanupPlayer(player: Player)
	local userId = player.UserId
	local droppers = self._activeDroppers[userId]

	if droppers then
		for _, dropperData in droppers do
			if dropperData.timer then
				dropperData.timer:Stop()
				dropperData.timer:Destroy()
			end
		end
	end

	self._activeDroppers[userId] = nil

	-- Destroy all drops belonging to this player
	if self._dropFolder then
		for _, drop in self._dropFolder:GetChildren() do
			if drop:GetAttribute("OwnerId") == userId then
				drop:Destroy()
			end
		end
	end

	self._dropCounts[userId] = nil
end

return DropperService
