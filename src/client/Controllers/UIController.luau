--[[
	UIController
	Manages all UI elements: HUD (cash display), shop menu, rebirth button.
	Creates UI programmatically for now — can be replaced with React later.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)

local DataController = require(script.Parent.DataController)
local TycoonController = require(script.Parent.TycoonController)

local UIController = {}
UIController._gui = nil
UIController._cashLabel = nil

function UIController:Init()
	-- Nothing to init
end

function UIController:Start()
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	self:_createHUD(playerGui)
	self:_createShopButton(playerGui)

	DataController.DataChanged:Connect(function(data)
		self:_updateHUD(data)
	end)
end

function UIController:_createHUD(playerGui: PlayerGui)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "TycoonHUD"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui

	-- Cash display
	local cashFrame = Instance.new("Frame")
	cashFrame.Name = "CashFrame"
	cashFrame.Size = UDim2.new(0, 250, 0, 50)
	cashFrame.Position = UDim2.new(0.5, -125, 0, 10)
	cashFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	cashFrame.BackgroundTransparency = 0.3
	cashFrame.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = cashFrame

	local cashLabel = Instance.new("TextLabel")
	cashLabel.Name = "CashLabel"
	cashLabel.Size = UDim2.new(1, -20, 1, 0)
	cashLabel.Position = UDim2.new(0, 10, 0, 0)
	cashLabel.BackgroundTransparency = 1
	cashLabel.Text = "$0"
	cashLabel.TextColor3 = Color3.fromRGB(85, 255, 85)
	cashLabel.TextSize = 28
	cashLabel.Font = Enum.Font.GothamBold
	cashLabel.TextXAlignment = Enum.TextXAlignment.Center
	cashLabel.Parent = cashFrame

	self._cashLabel = cashLabel
	self._gui = screenGui

	-- Rebirth info
	local rebirthLabel = Instance.new("TextLabel")
	rebirthLabel.Name = "RebirthLabel"
	rebirthLabel.Size = UDim2.new(0, 250, 0, 25)
	rebirthLabel.Position = UDim2.new(0.5, -125, 0, 65)
	rebirthLabel.BackgroundTransparency = 1
	rebirthLabel.Text = "Rebirths: 0 | Multiplier: 1.00x"
	rebirthLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
	rebirthLabel.TextSize = 16
	rebirthLabel.Font = Enum.Font.Gotham
	rebirthLabel.Parent = screenGui

	self._rebirthLabel = rebirthLabel
end

function UIController:_createShopButton(playerGui: PlayerGui)
	local gui = self._gui

	local shopButton = Instance.new("TextButton")
	shopButton.Name = "ShopButton"
	shopButton.Size = UDim2.new(0, 120, 0, 40)
	shopButton.Position = UDim2.new(1, -130, 1, -50)
	shopButton.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
	shopButton.Text = "Shop"
	shopButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	shopButton.TextSize = 20
	shopButton.Font = Enum.Font.GothamBold
	shopButton.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = shopButton

	shopButton.MouseButton1Click:Connect(function()
		self:_toggleShop()
	end)

	-- Rebirth button
	local rebirthButton = Instance.new("TextButton")
	rebirthButton.Name = "RebirthButton"
	rebirthButton.Size = UDim2.new(0, 120, 0, 40)
	rebirthButton.Position = UDim2.new(1, -260, 1, -50)
	rebirthButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
	rebirthButton.Text = "Rebirth"
	rebirthButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	rebirthButton.TextSize = 20
	rebirthButton.Font = Enum.Font.GothamBold
	rebirthButton.Parent = gui

	local corner2 = Instance.new("UICorner")
	corner2.CornerRadius = UDim.new(0, 8)
	corner2.Parent = rebirthButton

	rebirthButton.MouseButton1Click:Connect(function()
		TycoonController:Rebirth()
	end)
end

function UIController:_toggleShop()
	if self._shopFrame then
		self._shopFrame:Destroy()
		self._shopFrame = nil
		return
	end

	local shopFrame = Instance.new("ScrollingFrame")
	shopFrame.Name = "ShopFrame"
	shopFrame.Size = UDim2.new(0, 350, 0, 400)
	shopFrame.Position = UDim2.new(0.5, -175, 0.5, -200)
	shopFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
	shopFrame.BackgroundTransparency = 0.1
	shopFrame.ScrollBarThickness = 6
	shopFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	shopFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	shopFrame.Parent = self._gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = shopFrame

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Parent = shopFrame

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 10)
	padding.PaddingBottom = UDim.new(0, 10)
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = shopFrame

	-- Title
	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 35)
	title.BackgroundTransparency = 1
	title.Text = "SHOP"
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.TextSize = 24
	title.Font = Enum.Font.GothamBold
	title.Parent = shopFrame

	-- Add items
	for _, item in Constants.TYCOON_ITEMS do
		self:_createShopEntry(shopFrame, item)
	end

	self._shopFrame = shopFrame
end

function UIController:_createShopEntry(parent: ScrollingFrame, item: any)
	local entry = Instance.new("TextButton")
	entry.Size = UDim2.new(1, 0, 0, 50)
	entry.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
	entry.Text = ""
	entry.Parent = parent

	local entryCorner = Instance.new("UICorner")
	entryCorner.CornerRadius = UDim.new(0, 6)
	entryCorner.Parent = entry

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(0.6, 0, 1, 0)
	nameLabel.Position = UDim2.new(0, 10, 0, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = item.Name
	nameLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
	nameLabel.TextSize = 16
	nameLabel.Font = Enum.Font.Gotham
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.Parent = entry

	local priceLabel = Instance.new("TextLabel")
	priceLabel.Size = UDim2.new(0.35, 0, 1, 0)
	priceLabel.Position = UDim2.new(0.65, 0, 0, 0)
	priceLabel.BackgroundTransparency = 1
	priceLabel.Text = "$" .. tostring(item.Price)
	priceLabel.TextColor3 = Color3.fromRGB(85, 255, 85)
	priceLabel.TextSize = 16
	priceLabel.Font = Enum.Font.GothamBold
	priceLabel.TextXAlignment = Enum.TextXAlignment.Right
	priceLabel.Parent = entry

	entry.MouseButton1Click:Connect(function()
		TycoonController:PurchaseItem(item.Id)
	end)
end

function UIController:_updateHUD(data: any)
	if self._cashLabel and data.Cash then
		self._cashLabel.Text = "$" .. tostring(math.floor(data.Cash))
	end

	if self._rebirthLabel and data.Rebirths then
		local multiplier = 1 + (data.Rebirths * Constants.REBIRTH_MULTIPLIER_BONUS)
		self._rebirthLabel.Text = string.format(
			"Rebirths: %d | Multiplier: %.2fx",
			data.Rebirths,
			multiplier
		)
	end
end

return UIController
