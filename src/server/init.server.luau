--[[
	Server entry point.
	Initializes all server services in the correct order.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local DataService = require(script.Services.DataService)
local PlotService = require(script.Services.PlotService)
local TycoonService = require(script.Services.TycoonService)
local IncomeService = require(script.Services.IncomeService)
local PurchaseService = require(script.Services.PurchaseService)
local RebirthService = require(script.Services.RebirthService)
local NetworkService = require(script.Services.NetworkService)

-- Boot order matters: Data -> Network -> Plot -> Tycoon -> Income -> Purchase -> Rebirth
NetworkService:Init()
DataService:Init()
PlotService:Init()
TycoonService:Init()
IncomeService:Init()
PurchaseService:Init()
RebirthService:Init()

-- Start all services after init
DataService:Start()
PlotService:Start()
TycoonService:Start()
IncomeService:Start()
PurchaseService:Start()
RebirthService:Start()
NetworkService:Start()

print("[Server] All services started successfully.")
