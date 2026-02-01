--[[
	TycoonController
	Client-side tycoon interaction handler.
	Sends purchase requests to the server.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)

local TycoonController = {}
TycoonController._remotes = nil

function TycoonController:Init() end

function TycoonController:Start()
	self._remotes = ReplicatedStorage:WaitForChild("Remotes")
end

function TycoonController:ClickCookie()
	local remote = self._remotes:FindFirstChild("ClickCookie")
	if remote then
		remote:FireServer()
	end
end

function TycoonController:PurchaseItem(itemId: string)
	local remote = self._remotes:FindFirstChild("PurchaseItem")
	if remote then
		remote:FireServer(itemId)
	end
end

function TycoonController:PurchaseUpgrade(upgradeId: string)
	local remote = self._remotes:FindFirstChild("PurchaseUpgrade")
	if remote then
		remote:FireServer(upgradeId)
	end
end

function TycoonController:Rebirth()
	local remote = self._remotes:FindFirstChild("Rebirth")
	if remote then
		remote:FireServer()
	end
end

function TycoonController:GetItemConfig(itemId: string)
	for _, item in Constants.TYCOON_ITEMS do
		if item.Id == itemId then
			return item
		end
	end
	return nil
end

function TycoonController:GetUpgradeConfig(upgradeId: string)
	for _, upgrade in Constants.UPGRADES do
		if upgrade.Id == upgradeId then
			return upgrade
		end
	end
	return nil
end

return TycoonController
