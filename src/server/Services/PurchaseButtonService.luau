--[[
	PurchaseButtonService
	Spawns physical purchase buttons on the plot floor for each locked item.
	Classic tycoon mechanic: step on button to buy.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)

local DataService
local TycoonService
local PlotService
local NetworkService

local PurchaseButtonService = {}
PurchaseButtonService._plotButtons = {} -- { [userId] = { [itemId] = Part } }

function PurchaseButtonService:Init()
	DataService = require(script.Parent.DataService)
	TycoonService = require(script.Parent.TycoonService)
	PlotService = require(script.Parent.PlotService)
	NetworkService = require(script.Parent.NetworkService)
end

function PurchaseButtonService:Start()
	-- Spawn buttons when tycoon is initialized
	PlotService.PlotClaimed:Connect(function(player, plotId, plotModel)
		-- Defer to let TycoonService init first
		task.defer(function()
			self:_spawnButtons(player, plotModel)
		end)
	end)

	-- Remove button when item is purchased
	TycoonService.ItemPlaced:Connect(function(player, itemId, model)
		self:_removeButton(player, itemId)
		-- Update button colors after a purchase (prerequisites may have changed)
		task.defer(function()
			self:_updateButtonColors(player)
		end)
	end)

	-- Cleanup on tycoon destroy
	TycoonService.TycoonCleanup:Connect(function(player)
		self:_cleanupPlayer(player)
	end)
end

function PurchaseButtonService:_spawnButtons(player: Player, plotModel: Model)
	local userId = player.UserId
	local data = DataService:GetData(player)
	if not data then
		return
	end

	self._plotButtons[userId] = {}

	local base = plotModel:FindFirstChild("Base")
	if not base then
		return
	end

	local baseCF = base.CFrame
	local baseTop = baseCF.Position.Y + (base.Size.Y / 2)

	for _, item in Constants.TYCOON_ITEMS do
		if not data.UnlockedItems[item.Id] then
			self:_createButton(player, item, baseCF, baseTop, plotModel)
		end
	end
end

function PurchaseButtonService:_createButton(player: Player, item, baseCF: CFrame, baseTop: number, plotModel: Model)
	local userId = player.UserId
	local layoutCF = Constants.PLOT_LAYOUT[item.Id]
	if not layoutCF then
		return
	end

	-- Place button on the floor near where the item will be built
	local buttonPos = baseCF * CFrame.new(layoutCF.Position.X, 0, layoutCF.Position.Z)
	local buttonCF = CFrame.new(buttonPos.Position.X, baseTop + 0.5, buttonPos.Position.Z)

	local button = Instance.new("Part")
	button.Name = "Button_" .. item.Id
	button.Size = Vector3.new(5, 1, 5)
	button.CFrame = buttonCF
	button.Anchored = true
	button.Material = Enum.Material.Neon
	button.Shape = Enum.PartType.Cylinder
	-- Rotate cylinder to lay flat
	button.CFrame = buttonCF * CFrame.Angles(0, 0, math.rad(90))
	button.Parent = plotModel

	-- Set color based on prerequisites
	self:_applyButtonColor(button, item, player)

	-- BillboardGui with item name + price
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "ButtonGui"
	billboard.Size = UDim2.new(0, 180, 0, 60)
	billboard.StudsOffset = Vector3.new(0, 3, 0)
	billboard.Adornee = button
	billboard.AlwaysOnTop = false
	billboard.Parent = button

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = item.Name
	nameLabel.TextColor3 = Color3.new(1, 1, 1)
	nameLabel.TextScaled = true
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.Parent = billboard

	local priceLabel = Instance.new("TextLabel")
	priceLabel.Name = "PriceLabel"
	priceLabel.Size = UDim2.new(1, 0, 0.5, 0)
	priceLabel.Position = UDim2.new(0, 0, 0.5, 0)
	priceLabel.BackgroundTransparency = 1
	priceLabel.Text = item.Price == 0 and "FREE" or (tostring(item.Price) .. " cookies")
	priceLabel.TextColor3 = Color3.fromRGB(85, 255, 85)
	priceLabel.TextScaled = true
	priceLabel.Font = Enum.Font.GothamBold
	priceLabel.Parent = billboard

	-- Debounce per player
	local debounce = false

	button.Touched:Connect(function(hit)
		if debounce then
			return
		end

		local character = hit.Parent
		if not character then
			return
		end

		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not humanoid then
			return
		end

		local touchPlayer = game:GetService("Players"):GetPlayerFromCharacter(character)
		if not touchPlayer or touchPlayer.UserId ~= userId then
			return
		end

		debounce = true

		self:_attemptPurchase(touchPlayer, item)

		task.delay(0.5, function()
			debounce = false
		end)
	end)

	self._plotButtons[userId][item.Id] = button
end

function PurchaseButtonService:_attemptPurchase(player: Player, item)
	local data = DataService:GetData(player)
	if not data then
		return
	end

	-- Already owned
	if data.UnlockedItems[item.Id] then
		return
	end

	-- Check prerequisites
	if item.Prerequisites then
		for _, prereqId in item.Prerequisites do
			if not data.UnlockedItems[prereqId] then
				return
			end
		end
	end

	-- Check cash
	if data.Cookies < item.Price then
		return
	end

	-- Deduct cash
	DataService:UpdateData(player, function(d)
		d.Cookies -= item.Price
	end)

	-- Unlock item through TycoonService
	local success = TycoonService:UnlockItem(player, item.Id)
	if not success then
		-- Refund
		DataService:UpdateData(player, function(d)
			d.Cookies += item.Price
		end)
		return
	end

	-- Notify client
	NetworkService:FireClient(player, "PlayerDataUpdate", {
		Cookies = data.Cookies,
		UnlockedItems = data.UnlockedItems,
	})
end

function PurchaseButtonService:_removeButton(player: Player, itemId: string)
	local userId = player.UserId
	local buttons = self._plotButtons[userId]
	if not buttons then
		return
	end

	local button = buttons[itemId]
	if button and button.Parent then
		button:Destroy()
	end
	buttons[itemId] = nil
end

function PurchaseButtonService:_updateButtonColors(player: Player)
	local userId = player.UserId
	local buttons = self._plotButtons[userId]
	if not buttons then
		return
	end

	for itemId, button in buttons do
		if button and button.Parent then
			local itemConfig = nil
			for _, item in Constants.TYCOON_ITEMS do
				if item.Id == itemId then
					itemConfig = item
					break
				end
			end
			if itemConfig then
				self:_applyButtonColor(button, itemConfig, player)
			end
		end
	end
end

function PurchaseButtonService:_applyButtonColor(button: Part, item, player: Player)
	local data = DataService:GetData(player)
	if not data then
		return
	end

	local canBuy = true

	-- Check prerequisites
	if item.Prerequisites then
		for _, prereqId in item.Prerequisites do
			if not data.UnlockedItems[prereqId] then
				canBuy = false
				break
			end
		end
	end

	if canBuy then
		button.Color = Color3.fromRGB(80, 200, 80) -- green = purchasable
	else
		button.Color = Color3.fromRGB(150, 80, 80) -- muted red = prerequisites missing
	end
end

function PurchaseButtonService:_cleanupPlayer(player: Player)
	local userId = player.UserId
	local buttons = self._plotButtons[userId]

	if buttons then
		for _, button in buttons do
			if button and button.Parent then
				button:Destroy()
			end
		end
	end

	self._plotButtons[userId] = nil
end

return PurchaseButtonService
