--[[
	Client entry point.
	Initializes all client controllers.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataController = require(script.Controllers.DataController)
local TycoonController = require(script.Controllers.TycoonController)
local UIController = require(script.Controllers.UIController)

-- Wait for remotes to be created by server
ReplicatedStorage:WaitForChild("Remotes", 30)

DataController:Init()
TycoonController:Init()
UIController:Init()

DataController:Start()
TycoonController:Start()
UIController:Start()

print("[Client] All controllers started successfully.")
