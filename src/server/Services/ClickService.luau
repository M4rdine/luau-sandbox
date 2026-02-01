--[[
	ClickService
	Handles manual cookie clicking — the core early-game mechanic.
	Players click the Giant Cookie to earn cookies.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)

local DataService
local NetworkService
local TycoonService

local ClickService = {}
ClickService._cooldowns = {} -- anti-spam: { [userId] = lastClickTick }

local MIN_CLICK_INTERVAL = 0.05 -- 50ms minimum between clicks

function ClickService:Init()
	DataService = require(script.Parent.DataService)
	NetworkService = require(script.Parent.NetworkService)
	TycoonService = require(script.Parent.TycoonService)
end

function ClickService:Start()
	NetworkService:OnServerEvent("ClickCookie", function(player)
		self:_handleClick(player)
	end)
end

function ClickService:_handleClick(player: Player)
	local now = tick()
	local userId = player.UserId
	local last = self._cooldowns[userId] or 0

	if now - last < MIN_CLICK_INTERVAL then
		return -- too fast, ignore
	end
	self._cooldowns[userId] = now

	-- Must have giant cookie unlocked
	local data = DataService:GetData(player)
	if not data then
		return
	end

	if not data.UnlockedItems["giant_cookie"] then
		return
	end

	-- Calculate cookies per click
	local cpc = self:CalculateCookiesPerClick(data)

	-- Award cookies
	DataService:UpdateData(player, function(d)
		d.Cookies += cpc
		d.TotalCookiesBaked += cpc
	end)

	-- Notify client
	NetworkService:FireClient(player, "PlayerDataUpdate", {
		Cookies = data.Cookies,
		TotalCookiesBaked = data.TotalCookiesBaked,
	})
end

function ClickService:CalculateCookiesPerClick(data): number
	local base = Constants.BASE_COOKIES_PER_CLICK

	-- Apply click multiplier from upgrades (repeatable)
	for _, upgrade in Constants.UPGRADES do
		if upgrade.Effect == "ClickMultiplier" then
			local level = data.Upgrades[upgrade.Id] or 0
			base += level * upgrade.EffectPerLevel
		end
	end

	-- Apply one-time click multiplier items
	for _, item in Constants.TYCOON_ITEMS do
		if data.UnlockedItems[item.Id] and item.ClickMultiplier then
			base *= item.ClickMultiplier
		end
	end

	-- Apply rebirth multiplier
	local rebirthMult = 1 + (data.Rebirths * Constants.REBIRTH_MULTIPLIER_BONUS)
	base *= rebirthMult

	return math.floor(base)
end

return ClickService
