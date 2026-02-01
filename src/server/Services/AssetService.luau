--[[
	AssetService
	Validates that all required asset templates exist in ServerStorage.Assets.
	Models are pre-built in Studio; this service only generates basic fallbacks
	for any missing items (safety net).
]]

local ServerStorage = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)

local AssetService = {}

function AssetService:Init()
	local assets = ServerStorage:FindFirstChild("Assets")
	if not assets then
		assets = Instance.new("Folder")
		assets.Name = "Assets"
		assets.Parent = ServerStorage
	end

	-- Only generate fallback models for items that don't exist in Studio
	local generated = 0
	for _, item in Constants.TYCOON_ITEMS do
		if not assets:FindFirstChild(item.Id) then
			local model = self:_buildFallback(item)
			if model then
				model.Name = item.Id
				model.Parent = assets
				generated += 1
			end
		end
	end

	if generated > 0 then
		print(string.format("[AssetService] Generated %d fallback models.", generated))
	end
	print("[AssetService] Asset templates ready.")
end

function AssetService:Start() end

--- Builds a minimal fallback model for any missing asset
function AssetService:_buildFallback(item): Model?
	local model = Instance.new("Model")

	if item.Category == "Clicker" then
		-- Giant cookie fallback
		local body = Instance.new("Part")
		body.Name = "CookieBody"
		body.Shape = Enum.PartType.Cylinder
		body.Size = Vector3.new(2, 10, 10)
		body.BrickColor = BrickColor.new("Brown")
		body.Material = Enum.Material.SmoothPlastic
		body.CFrame = CFrame.Angles(0, 0, math.rad(90))
		body.Anchored = true
		body.Parent = model

		local click = Instance.new("ClickDetector")
		click.MaxActivationDistance = 20
		click.Parent = body

		model.PrimaryPart = body

	elseif item.Category == "Dropper" then
		local body = Instance.new("Part")
		body.Name = "Base"
		body.Size = Vector3.new(4, 4, 4)
		body.Anchored = true
		body.Material = Enum.Material.SmoothPlastic
		body.BrickColor = BrickColor.new("Brown")
		body.Parent = model

		local spout = Instance.new("Part")
		spout.Name = "Spout"
		spout.Size = Vector3.new(1, 1, 1)
		spout.Position = Vector3.new(0, 6, 0)
		spout.Anchored = true
		spout.Transparency = 1
		spout.CanCollide = false
		spout.Parent = model

		model.PrimaryPart = body

	elseif item.Category == "Conveyor" then
		local belt = Instance.new("Part")
		belt.Name = "Belt"
		belt.Size = Vector3.new(4, 0.5, 20)
		belt.Anchored = true
		belt.Material = Enum.Material.DiamondPlate
		belt.BrickColor = BrickColor.new("Brown")
		belt.Parent = model
		CollectionService:AddTag(belt, "Conveyor")

		model.PrimaryPart = belt

	elseif item.Category == "Collector" then
		local base = Instance.new("Part")
		base.Name = "Base"
		base.Size = Vector3.new(6, 4, 6)
		base.Anchored = true
		base.Material = Enum.Material.SmoothPlastic
		base.BrickColor = BrickColor.new("Brown")
		base.Parent = model

		local zone = Instance.new("Part")
		zone.Name = "CollectionZone"
		zone.Size = Vector3.new(6, 6, 6)
		zone.Anchored = true
		zone.CanCollide = false
		zone.Transparency = 1
		zone.Parent = model
		CollectionService:AddTag(zone, "Collector")

		model.PrimaryPart = base

	elseif item.Category == "Upgrade" or item.Category == "Decoration" then
		local body = Instance.new("Part")
		body.Name = "Base"
		body.Size = Vector3.new(4, 4, 4)
		body.Anchored = true
		body.Material = Enum.Material.SmoothPlastic
		body.BrickColor = BrickColor.new("Gold")
		body.Parent = model

		model.PrimaryPart = body
	else
		model:Destroy()
		return nil
	end

	return model
end

return AssetService
