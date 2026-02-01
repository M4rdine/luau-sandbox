--[[
	Server entry point.
	Cookie Clicker Tycoon — initializes all services.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- Services
local DataService = require(script.Services.DataService)
local PlotService = require(script.Services.PlotService)
local AssetService = require(script.Services.AssetService)
local TycoonService = require(script.Services.TycoonService)
local ClickService = require(script.Services.ClickService)
local IncomeService = require(script.Services.IncomeService)
local PurchaseService = require(script.Services.PurchaseService)
local PurchaseButtonService = require(script.Services.PurchaseButtonService)
local DropperService = require(script.Services.DropperService)
local RebirthService = require(script.Services.RebirthService)
local NetworkService = require(script.Services.NetworkService)

-- Components (require to register them with CollectionService)
local ConveyorComponent = require(script.Components.ConveyorComponent)
local CollectorComponent = require(script.Components.CollectorComponent)

-- Init phase (order matters: Network first, then Data, Assets before Tycoon)
NetworkService:Init()
DataService:Init()
AssetService:Init()
PlotService:Init()
TycoonService:Init()
ClickService:Init()
DropperService:Init()
PurchaseButtonService:Init()
IncomeService:Init()
PurchaseService:Init()
RebirthService:Init()

-- Start phase
DataService:Start()
PlotService:Start()
TycoonService:Start()
ClickService:Start()
DropperService:Start()
PurchaseButtonService:Start()
IncomeService:Start()
PurchaseService:Start()
RebirthService:Start()
NetworkService:Start()
AssetService:Start()

print("[Server] Cookie Clicker Tycoon started!")
