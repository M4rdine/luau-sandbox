--[[
	Game constants and configuration.
	Cookie Clicker Tycoon — single source of truth.
]]

local Constants = {}

-- Player data defaults
Constants.DEFAULT_PLAYER_DATA = {
	Cookies = 0,
	TotalCookiesBaked = 0, -- lifetime total (for prestige)
	CookiesPerClick = 1,
	Rebirths = 0,
	RebirthMultiplier = 1,
	UnlockedItems = {},
	BuildingCounts = {}, -- { [buildingId] = count }
	Upgrades = {},
	GamePasses = {},
}

-- Click settings
Constants.BASE_COOKIES_PER_CLICK = 1

-- Income settings
Constants.BASE_INCOME_TICK = 1 -- seconds between CPS ticks
Constants.REBIRTH_MULTIPLIER_BONUS = 0.25 -- +25% per rebirth

-- Rebirth settings
Constants.REBIRTH_COST_BASE = 1000000 -- 1 million cookies
Constants.REBIRTH_COST_MULTIPLIER = 3

-- Plot settings
Constants.MAX_PLOTS = 6

-- Building cost scaling (each additional building costs 15% more)
Constants.BUILDING_COST_SCALE = 1.15

-- Drop / pipeline settings (for dropper-type buildings)
Constants.DROP_LIFETIME = 15
Constants.DROP_SIZE = Vector3.new(0.4, 1.2, 1.2) -- flat cylinder = cookie shape
Constants.MAX_DROPS_PER_PLOT = 50
Constants.CONVEYOR_SPEED = 18

-- Plot layout: positions relative to the plot Base center (60×60 plot)
Constants.PLOT_LAYOUT = {
	-- Center: Giant Cookie (click target)
	giant_cookie       = CFrame.new(0, 3, 0),
	-- Production line (back)
	cursor             = CFrame.new(-18, 3, -22),
	grandma            = CFrame.new(-6, 3, -22),
	farm               = CFrame.new(6, 3, -22),
	mine               = CFrame.new(18, 3, -22),
	factory            = CFrame.new(-12, 5, -22),
	bank               = CFrame.new(12, 5, -22),
	-- Conveyor (middle)
	conveyor_basic     = CFrame.new(0, 0.6, -8),
	-- Collector (front of conveyor)
	collector          = CFrame.new(0, 1.5, 8),
	-- Upgrades (sides)
	upgrade_click      = CFrame.new(-22, 2, 5),
	upgrade_cps        = CFrame.new(22, 2, 5),
	-- Decorations
	cookie_fountain    = CFrame.new(-22, 2, -10),
	golden_shrine      = CFrame.new(22, 2, -10),
}

-- ============================================================
-- TYCOON ITEMS (Buildings & Infrastructure)
-- ============================================================
-- Cookie Clicker buildings adapted to Roblox tycoon mechanics.
-- "Dropper" category buildings spawn cookie drops on the conveyor.
-- ============================================================
Constants.TYCOON_ITEMS = {
	-- === PHASE 1: Manual + First Automation ===
	{
		Id = "giant_cookie",
		Name = "Giant Cookie",
		Price = 0, -- free starter
		Category = "Clicker",
		Prerequisites = {},
		Description = "Click to bake cookies!",
	},
	{
		Id = "cursor",
		Name = "Cursor",
		Price = 15,
		Category = "Dropper",
		Prerequisites = { "giant_cookie" },
		DropInterval = 4,
		DropValue = 1,
		DropColor = Color3.fromRGB(210, 180, 120), -- cookie brown
		Description = "Autoclicks once every 4 seconds.",
	},
	{
		Id = "conveyor_basic",
		Name = "Cookie Conveyor",
		Price = 50,
		Category = "Conveyor",
		Prerequisites = { "cursor" },
		Description = "Transports cookies to the collector.",
	},
	{
		Id = "collector",
		Name = "Cookie Jar",
		Price = 100,
		Category = "Collector",
		Prerequisites = { "conveyor_basic" },
		Description = "Collects cookies from the conveyor.",
	},

	-- === PHASE 2: Classic Cookie Clicker Buildings ===
	{
		Id = "grandma",
		Name = "Grandma",
		Price = 100,
		Category = "Dropper",
		Prerequisites = { "collector" },
		DropInterval = 3,
		DropValue = 4,
		DropColor = Color3.fromRGB(230, 200, 150),
		Description = "A nice grandma to bake more cookies.",
	},
	{
		Id = "farm",
		Name = "Farm",
		Price = 1100,
		Category = "Dropper",
		Prerequisites = { "grandma" },
		DropInterval = 2.5,
		DropValue = 16,
		DropColor = Color3.fromRGB(120, 200, 80),
		Description = "Grows cookie plants from cookie seeds.",
	},
	{
		Id = "mine",
		Name = "Mine",
		Price = 12000,
		Category = "Dropper",
		Prerequisites = { "farm" },
		DropInterval = 2,
		DropValue = 94,
		DropColor = Color3.fromRGB(160, 130, 90),
		Description = "Mines out cookie dough and chocolate chips.",
	},
	{
		Id = "factory",
		Name = "Factory",
		Price = 130000,
		Category = "Dropper",
		Prerequisites = { "mine" },
		DropInterval = 1.5,
		DropValue = 520,
		DropColor = Color3.fromRGB(150, 150, 160),
		Description = "Produces large quantities of cookies.",
	},
	{
		Id = "bank",
		Name = "Bank",
		Price = 1400000,
		Category = "Dropper",
		Prerequisites = { "factory" },
		DropInterval = 1,
		DropValue = 2800,
		DropColor = Color3.fromRGB(220, 200, 50),
		Description = "Generates cookies from interest.",
	},

	-- === UPGRADES ===
	{
		Id = "upgrade_click",
		Name = "Reinforced Index Finger",
		Price = 100,
		Category = "Upgrade",
		Prerequisites = { "cursor" },
		ClickMultiplier = 2,
		Description = "Doubles cookies per click.",
	},
	{
		Id = "upgrade_cps",
		Name = "Forwards from Grandma",
		Price = 1000,
		Category = "Upgrade",
		Prerequisites = { "grandma" },
		IncomeMultiplier = 2.0,
		Description = "Doubles all building production.",
	},

	-- === DECORATIONS ===
	{
		Id = "cookie_fountain",
		Name = "Cookie Fountain",
		Price = 5000,
		Category = "Decoration",
		Prerequisites = {},
		Description = "A beautiful fountain of melted chocolate.",
	},
	{
		Id = "golden_shrine",
		Name = "Golden Cookie Shrine",
		Price = 50000,
		Category = "Decoration",
		Prerequisites = {},
		Description = "Increases your luck... maybe.",
	},
}

-- Repeatable upgrades
Constants.UPGRADES = {
	{
		Id = "click_power",
		Name = "Click Power",
		BaseCost = 50,
		CostMultiplier = 1.8,
		MaxLevel = 50,
		Effect = "ClickMultiplier",
		EffectPerLevel = 0.5, -- +0.5 cookies per click per level
		Description = "+0.5 cookies per click",
	},
	{
		Id = "production_boost",
		Name = "Production Boost",
		BaseCost = 200,
		CostMultiplier = 1.5,
		MaxLevel = 50,
		Effect = "IncomeMultiplier",
		EffectPerLevel = 0.1, -- +10% per level
		Description = "+10% all cookie production",
	},
	{
		Id = "drop_speed",
		Name = "Faster Baking",
		BaseCost = 500,
		CostMultiplier = 1.6,
		MaxLevel = 30,
		Effect = "DropSpeed",
		EffectPerLevel = 0.05, -- +5% faster per level
		Description = "+5% faster drop rate",
	},
}

-- GamePass IDs (placeholders)
Constants.GAME_PASSES = {
	AutoCollect = 0,
	VIP = 0,
	DoubleProduction = 0,
}

-- Network event names
Constants.REMOTES = {
	ClickCookie = "ClickCookie",
	PurchaseItem = "PurchaseItem",
	PurchaseUpgrade = "PurchaseUpgrade",
	Rebirth = "Rebirth",
	ClaimPlot = "ClaimPlot",
	PlayerDataUpdate = "PlayerDataUpdate",
}

return Constants
