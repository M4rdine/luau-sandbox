--[[
	ConveyorComponent
	Sets Velocity on anchored conveyor belt parts to create surface movement.
	Uses CollectionService tags via sleitnick/component.
	Roblox physics applies friction from an anchored part's Velocity to
	touching unanchored parts, creating the classic conveyor belt effect.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Component = require(ReplicatedStorage.Packages.Component)
local Constants = require(ReplicatedStorage.Shared.Constants)

local ConveyorComponent = Component.new({ Tag = "Conveyor" })

function ConveyorComponent:Construct()
	-- Nothing to construct
end

function ConveyorComponent:Start()
	local part = self.Instance :: BasePart

	part.Anchored = true

	-- Setting Velocity on an anchored part makes its surface act as a conveyor.
	-- Touching unanchored parts get pushed by friction.
	local speed = Constants.CONVEYOR_SPEED or 20
	part.Velocity = part.CFrame.LookVector * speed
end

function ConveyorComponent:Stop()
	-- Reset velocity
	local part = self.Instance :: BasePart
	if part and part.Parent then
		part.Velocity = Vector3.zero
	end
end

return ConveyorComponent
