--[[
	Game constants and configuration.
	Single source of truth for balancing and game settings.
]]

local Constants = {}

-- Player data defaults (new player starts with these values)
Constants.DEFAULT_PLAYER_DATA = {
	Cash = 100,
	Rebirths = 0,
	RebirthMultiplier = 1,
	UnlockedItems = {},
	Upgrades = {},
	GamePasses = {},
}

-- Income settings
Constants.BASE_INCOME_TICK = 1 -- seconds between income ticks
Constants.REBIRTH_MULTIPLIER_BONUS = 0.25 -- +25% per rebirth

-- Rebirth settings
Constants.REBIRTH_COST_BASE = 10000
Constants.REBIRTH_COST_MULTIPLIER = 2.5

-- Plot settings
Constants.MAX_PLOTS = 6

-- Tycoon items catalog
-- Each item that can be purchased in the tycoon
Constants.TYCOON_ITEMS = {
	{
		Id = "dropper_basic",
		Name = "Basic Dropper",
		Price = 0, -- free starter
		Category = "Dropper",
		Prerequisites = {},
		IncomePerSecond = 2,
	},
	{
		Id = "dropper_advanced",
		Name = "Advanced Dropper",
		Price = 500,
		Category = "Dropper",
		Prerequisites = { "dropper_basic" },
		IncomePerSecond = 8,
	},
	{
		Id = "dropper_super",
		Name = "Super Dropper",
		Price = 2500,
		Category = "Dropper",
		Prerequisites = { "dropper_advanced" },
		IncomePerSecond = 25,
	},
	{
		Id = "collector_basic",
		Name = "Basic Collector",
		Price = 100,
		Category = "Collector",
		Prerequisites = { "dropper_basic" },
	},
	{
		Id = "upgrade_speed",
		Name = "Speed Upgrade",
		Price = 1000,
		Category = "Upgrade",
		Prerequisites = { "collector_basic" },
		IncomeMultiplier = 1.5,
	},
	{
		Id = "upgrade_value",
		Name = "Value Multiplier",
		Price = 3000,
		Category = "Upgrade",
		Prerequisites = { "collector_basic" },
		IncomeMultiplier = 2.0,
	},
	{
		Id = "decoration_fountain",
		Name = "Fountain",
		Price = 750,
		Category = "Decoration",
		Prerequisites = {},
	},
}

-- Upgrades catalog (repeatable purchases with scaling cost)
Constants.UPGRADES = {
	{
		Id = "income_boost",
		Name = "Income Boost",
		BaseCost = 200,
		CostMultiplier = 1.5,
		MaxLevel = 50,
		Effect = "IncomeMultiplier",
		EffectPerLevel = 0.1, -- +10% per level
	},
	{
		Id = "drop_speed",
		Name = "Drop Speed",
		BaseCost = 300,
		CostMultiplier = 1.6,
		MaxLevel = 30,
		Effect = "DropSpeed",
		EffectPerLevel = 0.05, -- +5% faster per level
	},
}

-- GamePass IDs (replace with real IDs after creating in Roblox)
Constants.GAME_PASSES = {
	AutoCollect = 0, -- placeholder
	VIP = 0,
	DoubleIncome = 0,
}

-- Network event names
Constants.REMOTES = {
	PurchaseItem = "PurchaseItem",
	PurchaseUpgrade = "PurchaseUpgrade",
	Rebirth = "Rebirth",
	ClaimPlot = "ClaimPlot",
	PlayerDataUpdate = "PlayerDataUpdate",
}

return Constants
