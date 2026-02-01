--[[
	UIController
	Cookie Clicker Tycoon UI — cookie-themed HUD, shop, upgrades, rebirth.
	Features: cookie count with CPS, animated click feedback, shop with
	descriptions, upgrade progress bars, rebirth confirmation.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Constants = require(ReplicatedStorage.Shared.Constants)

local DataController = require(script.Parent.DataController)
local TycoonController = require(script.Parent.TycoonController)

local UIController = {}
UIController._gui = nil
UIController._cookieLabel = nil
UIController._cpsLabel = nil
UIController._lastCookies = 0

-- Cookie-themed colors
local COLORS = {
	bg = Color3.fromRGB(15, 10, 8),
	bgLight = Color3.fromRGB(35, 25, 20),
	bgPanel = Color3.fromRGB(25, 18, 14),
	cookie = Color3.fromRGB(210, 160, 60),
	cookieLight = Color3.fromRGB(255, 200, 80),
	text = Color3.fromRGB(240, 230, 210),
	textDim = Color3.fromRGB(160, 140, 110),
	green = Color3.fromRGB(100, 220, 80),
	red = Color3.fromRGB(220, 60, 60),
	blue = Color3.fromRGB(80, 160, 255),
	purple = Color3.fromRGB(180, 100, 255),
	gold = Color3.fromRGB(255, 215, 0),
}

function UIController:Init() end

function UIController:Start()
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	self:_createMainGui(playerGui)
	self:_setupClickDetection()

	DataController.DataChanged:Connect(function(data)
		self:_updateHUD(data)
	end)
end

function UIController:_createMainGui(playerGui)
	local gui = Instance.new("ScreenGui")
	gui.Name = "CookieClickerHUD"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui
	self._gui = gui

	self:_createTopBar()
	self:_createBottomButtons()
end

-- ============================================================
-- CLICK DETECTION (for Giant Cookie)
-- ============================================================
function UIController:_setupClickDetection()
	local mouse = Players.LocalPlayer:GetMouse()

	mouse.Button1Down:Connect(function()
		local target = mouse.Target
		if not target then return end

		-- Check if clicked on a part inside a model named "giant_cookie"
		local model = target:FindFirstAncestorOfClass("Model")
		if model and model.Name == "giant_cookie" then
			TycoonController:ClickCookie()
			self:_showClickFeedback(mouse.X, mouse.Y)
		end
	end)
end

function UIController:_showClickFeedback(x, y)
	local gui = self._gui
	if not gui then return end

	local data = DataController:GetData() or {}
	local cpc = Constants.BASE_COOKIES_PER_CLICK

	-- Calculate approximate CPC for display
	for _, upgrade in Constants.UPGRADES do
		if upgrade.Effect == "ClickMultiplier" then
			local level = (data.Upgrades and data.Upgrades[upgrade.Id]) or 0
			cpc += level * upgrade.EffectPerLevel
		end
	end
	for _, item in Constants.TYCOON_ITEMS do
		if data.UnlockedItems and data.UnlockedItems[item.Id] and item.ClickMultiplier then
			cpc *= item.ClickMultiplier
		end
	end

	local popup = Instance.new("TextLabel")
	popup.Size = UDim2.new(0, 100, 0, 30)
	popup.Position = UDim2.new(0, x - 50, 0, y - 20)
	popup.BackgroundTransparency = 1
	popup.Text = "+" .. self:_formatNumber(math.floor(cpc))
	popup.TextColor3 = COLORS.cookieLight
	popup.TextStrokeTransparency = 0.3
	popup.TextStrokeColor3 = Color3.fromRGB(80, 50, 0)
	popup.TextSize = 24
	popup.Font = Enum.Font.GothamBlack
	popup.Parent = gui

	-- Random slight horizontal offset
	local xOffset = math.random(-30, 30)

	local tween = TweenService:Create(popup, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.new(0, x - 50 + xOffset, 0, y - 80),
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	})
	tween:Play()
	tween.Completed:Connect(function()
		popup:Destroy()
	end)
end

-- ============================================================
-- TOP BAR
-- ============================================================
function UIController:_createTopBar()
	local gui = self._gui

	local topBar = Instance.new("Frame")
	topBar.Name = "TopBar"
	topBar.Size = UDim2.new(0, 350, 0, 80)
	topBar.Position = UDim2.new(0.5, -175, 0, 8)
	topBar.BackgroundColor3 = COLORS.bg
	topBar.BackgroundTransparency = 0.1
	topBar.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = topBar

	local stroke = Instance.new("UIStroke")
	stroke.Color = COLORS.cookie
	stroke.Thickness = 2
	stroke.Transparency = 0.4
	stroke.Parent = topBar

	-- Cookie emoji + count
	local cookieIcon = Instance.new("TextLabel")
	cookieIcon.Size = UDim2.new(0, 40, 0, 40)
	cookieIcon.Position = UDim2.new(0, 12, 0, 8)
	cookieIcon.BackgroundTransparency = 1
	cookieIcon.Text = "🍪"
	cookieIcon.TextSize = 32
	cookieIcon.Parent = topBar

	local cookieLabel = Instance.new("TextLabel")
	cookieLabel.Name = "CookieLabel"
	cookieLabel.Size = UDim2.new(1, -60, 0, 38)
	cookieLabel.Position = UDim2.new(0, 55, 0, 6)
	cookieLabel.BackgroundTransparency = 1
	cookieLabel.Text = "0 cookies"
	cookieLabel.TextColor3 = COLORS.cookieLight
	cookieLabel.TextSize = 26
	cookieLabel.Font = Enum.Font.GothamBold
	cookieLabel.TextXAlignment = Enum.TextXAlignment.Left
	cookieLabel.Parent = topBar
	self._cookieLabel = cookieLabel

	-- CPS line
	local cpsLabel = Instance.new("TextLabel")
	cpsLabel.Name = "CpsLabel"
	cpsLabel.Size = UDim2.new(1, -60, 0, 22)
	cpsLabel.Position = UDim2.new(0, 55, 0, 46)
	cpsLabel.BackgroundTransparency = 1
	cpsLabel.Text = "per second: 0"
	cpsLabel.TextColor3 = COLORS.textDim
	cpsLabel.TextSize = 14
	cpsLabel.Font = Enum.Font.Gotham
	cpsLabel.TextXAlignment = Enum.TextXAlignment.Left
	cpsLabel.Parent = topBar
	self._cpsLabel = cpsLabel

	-- Rebirth info (smaller, right side)
	local rebirthLabel = Instance.new("TextLabel")
	rebirthLabel.Name = "RebirthLabel"
	rebirthLabel.Size = UDim2.new(0, 100, 0, 22)
	rebirthLabel.Position = UDim2.new(1, -110, 0, 50)
	rebirthLabel.BackgroundTransparency = 1
	rebirthLabel.Text = "x1.00"
	rebirthLabel.TextColor3 = COLORS.gold
	rebirthLabel.TextSize = 14
	rebirthLabel.Font = Enum.Font.GothamBold
	rebirthLabel.TextXAlignment = Enum.TextXAlignment.Right
	rebirthLabel.Parent = topBar
	self._rebirthLabel = rebirthLabel
end

-- ============================================================
-- BOTTOM BUTTONS
-- ============================================================
function UIController:_createBottomButtons()
	local gui = self._gui

	local buttonBar = Instance.new("Frame")
	buttonBar.Name = "ButtonBar"
	buttonBar.Size = UDim2.new(0, 420, 0, 52)
	buttonBar.Position = UDim2.new(0.5, -210, 1, -62)
	buttonBar.BackgroundTransparency = 1
	buttonBar.Parent = gui

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Padding = UDim.new(0, 8)
	layout.Parent = buttonBar

	self:_createButton(buttonBar, "🏪 Shop", COLORS.blue, function()
		self:_toggleShop()
	end)

	self:_createButton(buttonBar, "⬆ Upgrades", COLORS.purple, function()
		self:_toggleUpgrades()
	end)

	self:_createButton(buttonBar, "🔄 Rebirth", COLORS.red, function()
		self:_showRebirthConfirm()
	end)
end

function UIController:_createButton(parent, text, color, callback)
	local btn = Instance.new("TextButton")
	btn.Name = text
	btn.Size = UDim2.new(0, 130, 0, 46)
	btn.BackgroundColor3 = color
	btn.Text = text
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.TextSize = 16
	btn.Font = Enum.Font.GothamBold
	btn.AutoButtonColor = true
	btn.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = btn

	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12), { Size = UDim2.new(0, 135, 0, 49) }):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12), { Size = UDim2.new(0, 130, 0, 46) }):Play()
	end)

	btn.MouseButton1Click:Connect(callback)
	return btn
end

-- ============================================================
-- PANELS (Shop / Upgrades)
-- ============================================================
function UIController:_toggleShop()
	if self._shopFrame then self:_closePanel(self._shopFrame); self._shopFrame = nil; return end
	if self._upgradeFrame then self._upgradeFrame:Destroy(); self._upgradeFrame = nil end

	local panel = self:_createPanel("Cookie Shop")
	self._shopFrame = panel
	local content = panel:FindFirstChild("ContentRef") and panel.ContentRef.Value

	for _, item in Constants.TYCOON_ITEMS do
		self:_createShopEntry(content, item)
	end
end

function UIController:_toggleUpgrades()
	if self._upgradeFrame then self:_closePanel(self._upgradeFrame); self._upgradeFrame = nil; return end
	if self._shopFrame then self._shopFrame:Destroy(); self._shopFrame = nil end

	local panel = self:_createPanel("Upgrades")
	self._upgradeFrame = panel
	local content = panel:FindFirstChild("ContentRef") and panel.ContentRef.Value

	for _, upgrade in Constants.UPGRADES do
		self:_createUpgradeEntry(content, upgrade)
	end
end

function UIController:_createPanel(title: string)
	local gui = self._gui

	local bg = Instance.new("Frame")
	bg.Name = "PanelBG"
	bg.Size = UDim2.new(1, 0, 1, 0)
	bg.BackgroundColor3 = Color3.new(0, 0, 0)
	bg.BackgroundTransparency = 0.4
	bg.Parent = gui
	bg.ZIndex = 10

	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.Size = UDim2.new(0, 400, 0, 500)
	panel.Position = UDim2.new(0.5, -200, 0.5, -250)
	panel.BackgroundColor3 = COLORS.bgPanel
	panel.Parent = bg
	panel.ZIndex = 11

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 16)
	corner.Parent = panel

	local stroke = Instance.new("UIStroke")
	stroke.Color = COLORS.cookie
	stroke.Thickness = 1.5
	stroke.Transparency = 0.5
	stroke.Parent = panel

	-- Title
	local titleBar = Instance.new("Frame")
	titleBar.Size = UDim2.new(1, 0, 0, 48)
	titleBar.BackgroundColor3 = COLORS.bg
	titleBar.Parent = panel
	titleBar.ZIndex = 12

	local titleCorner = Instance.new("UICorner")
	titleCorner.CornerRadius = UDim.new(0, 16)
	titleCorner.Parent = titleBar

	local titleFix = Instance.new("Frame")
	titleFix.Size = UDim2.new(1, 0, 0, 16)
	titleFix.Position = UDim2.new(0, 0, 1, -16)
	titleFix.BackgroundColor3 = COLORS.bg
	titleFix.BorderSizePixel = 0
	titleFix.Parent = titleBar
	titleFix.ZIndex = 12

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, -50, 1, 0)
	titleLabel.Position = UDim2.new(0, 16, 0, 0)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = title
	titleLabel.TextColor3 = COLORS.cookieLight
	titleLabel.TextSize = 20
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Parent = titleBar
	titleLabel.ZIndex = 13

	-- Close
	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0, 32, 0, 32)
	closeBtn.Position = UDim2.new(1, -40, 0, 8)
	closeBtn.BackgroundColor3 = COLORS.red
	closeBtn.Text = "X"
	closeBtn.TextColor3 = Color3.new(1, 1, 1)
	closeBtn.TextSize = 16
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.Parent = titleBar
	closeBtn.ZIndex = 13

	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

	closeBtn.MouseButton1Click:Connect(function()
		self:_closePanel(bg)
		if self._shopFrame == bg then self._shopFrame = nil end
		if self._upgradeFrame == bg then self._upgradeFrame = nil end
	end)

	-- Content
	local content = Instance.new("ScrollingFrame")
	content.Name = "Content"
	content.Size = UDim2.new(1, -12, 1, -58)
	content.Position = UDim2.new(0, 6, 0, 52)
	content.BackgroundTransparency = 1
	content.ScrollBarThickness = 4
	content.ScrollBarImageColor3 = COLORS.cookie
	content.CanvasSize = UDim2.new(0, 0, 0, 0)
	content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	content.Parent = panel
	content.ZIndex = 12

	Instance.new("UIListLayout", content).Padding = UDim.new(0, 5)
	local pad = Instance.new("UIPadding", content)
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 4)
	pad.PaddingRight = UDim.new(0, 4)

	-- Animate
	panel.Size = UDim2.new(0, 400, 0, 0)
	TweenService:Create(panel, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, 400, 0, 500),
	}):Play()

	-- Store content reference as an ObjectValue so callers can find it
	local contentRef = Instance.new("ObjectValue")
	contentRef.Name = "ContentRef"
	contentRef.Value = content
	contentRef.Parent = bg

	return bg
end

function UIController:_closePanel(panel)
	if not panel or not panel.Parent then return end
	local inner = panel:FindFirstChild("Panel")
	if inner then
		local t = TweenService:Create(inner, TweenInfo.new(0.12), { Size = UDim2.new(0, 400, 0, 0) })
		t:Play()
		t.Completed:Connect(function() panel:Destroy() end)
	else
		panel:Destroy()
	end
end

-- ============================================================
-- SHOP ENTRIES
-- ============================================================
function UIController:_createShopEntry(parent, item)
	local data = DataController:GetData() or {}
	local unlocked = data.UnlockedItems and data.UnlockedItems[item.Id]

	local catColors = {
		Clicker = COLORS.cookieLight,
		Dropper = COLORS.green,
		Conveyor = COLORS.gold,
		Collector = Color3.fromRGB(0, 220, 130),
		Upgrade = COLORS.purple,
		Decoration = COLORS.blue,
	}

	local entry = Instance.new("TextButton")
	entry.Name = item.Id
	entry.Size = UDim2.new(1, 0, 0, 70)
	entry.BackgroundColor3 = unlocked and Color3.fromRGB(20, 40, 15) or COLORS.bgLight
	entry.AutoButtonColor = not unlocked
	entry.Text = ""
	entry.Parent = parent
	entry.ZIndex = 13

	Instance.new("UICorner", entry).CornerRadius = UDim.new(0, 10)

	-- Color indicator
	local ind = Instance.new("Frame")
	ind.Size = UDim2.new(0, 4, 1, -10)
	ind.Position = UDim2.new(0, 5, 0, 5)
	ind.BackgroundColor3 = catColors[item.Category] or Color3.new(1, 1, 1)
	ind.Parent = entry
	ind.ZIndex = 14
	Instance.new("UICorner", ind).CornerRadius = UDim.new(0, 2)

	-- Name
	local name = Instance.new("TextLabel")
	name.Size = UDim2.new(0.55, 0, 0, 22)
	name.Position = UDim2.new(0, 18, 0, 6)
	name.BackgroundTransparency = 1
	name.Text = item.Name
	name.TextColor3 = COLORS.text
	name.TextSize = 16
	name.Font = Enum.Font.GothamBold
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.Parent = entry
	name.ZIndex = 14

	-- Description
	local desc = Instance.new("TextLabel")
	desc.Size = UDim2.new(0.6, 0, 0, 16)
	desc.Position = UDim2.new(0, 18, 0, 28)
	desc.BackgroundTransparency = 1
	desc.Text = item.Description or item.Category
	desc.TextColor3 = COLORS.textDim
	desc.TextSize = 11
	desc.Font = Enum.Font.Gotham
	desc.TextXAlignment = Enum.TextXAlignment.Left
	desc.TextTruncate = Enum.TextTruncate.AtEnd
	desc.Parent = entry
	desc.ZIndex = 14

	-- Category tag
	local cat = Instance.new("TextLabel")
	cat.Size = UDim2.new(0, 80, 0, 16)
	cat.Position = UDim2.new(0, 18, 0, 48)
	cat.BackgroundTransparency = 1
	cat.Text = item.Category
	cat.TextColor3 = catColors[item.Category] or COLORS.textDim
	cat.TextSize = 11
	cat.Font = Enum.Font.GothamBold
	cat.TextXAlignment = Enum.TextXAlignment.Left
	cat.Parent = entry
	cat.ZIndex = 14

	-- Price / Status
	local status = Instance.new("TextLabel")
	status.Size = UDim2.new(0.35, -10, 0, 30)
	status.Position = UDim2.new(0.65, 0, 0, 10)
	status.BackgroundTransparency = 1
	status.TextSize = 16
	status.Font = Enum.Font.GothamBold
	status.TextXAlignment = Enum.TextXAlignment.Right
	status.Parent = entry
	status.ZIndex = 14

	if unlocked then
		status.Text = "✓ OWNED"
		status.TextColor3 = COLORS.green
	elseif item.Price == 0 then
		status.Text = "FREE"
		status.TextColor3 = COLORS.green
	else
		status.Text = "🍪 " .. self:_formatNumber(item.Price)
		status.TextColor3 = COLORS.cookieLight
	end

	if not unlocked then
		entry.MouseButton1Click:Connect(function()
			TycoonController:PurchaseItem(item.Id)
		end)
	end
end

-- ============================================================
-- UPGRADE ENTRIES
-- ============================================================
function UIController:_createUpgradeEntry(parent, upgrade)
	local data = DataController:GetData() or {}
	local currentLevel = (data.Upgrades and data.Upgrades[upgrade.Id]) or 0
	local cost = math.floor(upgrade.BaseCost * (upgrade.CostMultiplier ^ currentLevel))
	local maxed = currentLevel >= upgrade.MaxLevel

	local entry = Instance.new("TextButton")
	entry.Name = upgrade.Id
	entry.Size = UDim2.new(1, 0, 0, 80)
	entry.BackgroundColor3 = maxed and Color3.fromRGB(20, 40, 15) or COLORS.bgLight
	entry.AutoButtonColor = not maxed
	entry.Text = ""
	entry.Parent = parent
	entry.ZIndex = 13

	Instance.new("UICorner", entry).CornerRadius = UDim.new(0, 10)

	-- Name
	local name = Instance.new("TextLabel")
	name.Size = UDim2.new(0.6, 0, 0, 22)
	name.Position = UDim2.new(0, 12, 0, 6)
	name.BackgroundTransparency = 1
	name.Text = upgrade.Name
	name.TextColor3 = COLORS.text
	name.TextSize = 16
	name.Font = Enum.Font.GothamBold
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.Parent = entry
	name.ZIndex = 14

	-- Description
	local desc = Instance.new("TextLabel")
	desc.Size = UDim2.new(0.6, 0, 0, 14)
	desc.Position = UDim2.new(0, 12, 0, 28)
	desc.BackgroundTransparency = 1
	desc.Text = upgrade.Description or ""
	desc.TextColor3 = COLORS.textDim
	desc.TextSize = 11
	desc.Font = Enum.Font.Gotham
	desc.TextXAlignment = Enum.TextXAlignment.Left
	desc.Parent = entry
	desc.ZIndex = 14

	-- Progress bar
	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.new(0.55, 0, 0, 8)
	barBg.Position = UDim2.new(0, 12, 0, 48)
	barBg.BackgroundColor3 = Color3.fromRGB(15, 10, 8)
	barBg.Parent = entry
	barBg.ZIndex = 14
	Instance.new("UICorner", barBg).CornerRadius = UDim.new(0, 4)

	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.new(math.clamp(currentLevel / upgrade.MaxLevel, 0, 1), 0, 1, 0)
	barFill.BackgroundColor3 = COLORS.purple
	barFill.Parent = barBg
	barFill.ZIndex = 15
	Instance.new("UICorner", barFill).CornerRadius = UDim.new(0, 4)

	-- Level
	local lvl = Instance.new("TextLabel")
	lvl.Size = UDim2.new(0.55, 0, 0, 14)
	lvl.Position = UDim2.new(0, 12, 0, 60)
	lvl.BackgroundTransparency = 1
	lvl.Text = "Lv. " .. currentLevel .. " / " .. upgrade.MaxLevel
	lvl.TextColor3 = COLORS.textDim
	lvl.TextSize = 11
	lvl.Font = Enum.Font.Gotham
	lvl.TextXAlignment = Enum.TextXAlignment.Left
	lvl.Parent = entry
	lvl.ZIndex = 14

	-- Price
	local price = Instance.new("TextLabel")
	price.Size = UDim2.new(0.35, -10, 1, 0)
	price.Position = UDim2.new(0.65, 0, 0, 0)
	price.BackgroundTransparency = 1
	price.TextSize = 16
	price.Font = Enum.Font.GothamBold
	price.TextXAlignment = Enum.TextXAlignment.Right
	price.Parent = entry
	price.ZIndex = 14

	if maxed then
		price.Text = "✓ MAX"
		price.TextColor3 = COLORS.green
	else
		price.Text = "🍪 " .. self:_formatNumber(cost)
		price.TextColor3 = COLORS.cookieLight
	end

	if not maxed then
		entry.MouseButton1Click:Connect(function()
			TycoonController:PurchaseUpgrade(upgrade.Id)
		end)
	end
end

-- ============================================================
-- REBIRTH
-- ============================================================
function UIController:_showRebirthConfirm()
	if self._rebirthConfirm then self._rebirthConfirm:Destroy(); self._rebirthConfirm = nil; return end

	local data = DataController:GetData() or {}
	local rebirths = data.Rebirths or 0
	local cost = math.floor(Constants.REBIRTH_COST_BASE * (Constants.REBIRTH_COST_MULTIPLIER ^ rebirths))
	local total = data.TotalCookiesBaked or 0

	local bg = Instance.new("Frame")
	bg.Size = UDim2.new(1, 0, 1, 0)
	bg.BackgroundColor3 = Color3.new(0, 0, 0)
	bg.BackgroundTransparency = 0.35
	bg.Parent = self._gui
	bg.ZIndex = 20

	local dialog = Instance.new("Frame")
	dialog.Size = UDim2.new(0, 360, 0, 240)
	dialog.Position = UDim2.new(0.5, -180, 0.5, -120)
	dialog.BackgroundColor3 = COLORS.bg
	dialog.Parent = bg
	dialog.ZIndex = 21

	Instance.new("UICorner", dialog).CornerRadius = UDim.new(0, 16)
	local s = Instance.new("UIStroke", dialog)
	s.Color = COLORS.red
	s.Thickness = 2

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 40)
	title.Position = UDim2.new(0, 0, 0, 10)
	title.BackgroundTransparency = 1
	title.Text = "🔄 REBIRTH"
	title.TextColor3 = COLORS.red
	title.TextSize = 24
	title.Font = Enum.Font.GothamBlack
	title.Parent = dialog
	title.ZIndex = 22

	local desc = Instance.new("TextLabel")
	desc.Size = UDim2.new(1, -30, 0, 50)
	desc.Position = UDim2.new(0, 15, 0, 55)
	desc.BackgroundTransparency = 1
	desc.Text = "Reset ALL progress for a permanent\n+" .. math.floor(Constants.REBIRTH_MULTIPLIER_BONUS * 100) .. "% cookie production multiplier?"
	desc.TextColor3 = COLORS.text
	desc.TextSize = 14
	desc.Font = Enum.Font.Gotham
	desc.TextWrapped = true
	desc.Parent = dialog
	desc.ZIndex = 22

	local costLabel = Instance.new("TextLabel")
	costLabel.Size = UDim2.new(1, 0, 0, 25)
	costLabel.Position = UDim2.new(0, 0, 0, 120)
	costLabel.BackgroundTransparency = 1
	costLabel.Text = "Requires: 🍪 " .. self:_formatNumber(cost) .. " total baked"
	costLabel.TextColor3 = total >= cost and COLORS.green or COLORS.red
	costLabel.TextSize = 15
	costLabel.Font = Enum.Font.GothamBold
	costLabel.Parent = dialog
	costLabel.ZIndex = 22

	-- Buttons
	local btnRow = Instance.new("Frame")
	btnRow.Size = UDim2.new(1, -30, 0, 44)
	btnRow.Position = UDim2.new(0, 15, 0, 165)
	btnRow.BackgroundTransparency = 1
	btnRow.Parent = dialog
	btnRow.ZIndex = 22

	local rowLayout = Instance.new("UIListLayout", btnRow)
	rowLayout.FillDirection = Enum.FillDirection.Horizontal
	rowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	rowLayout.Padding = UDim.new(0, 15)

	for _, btnData in { {"REBIRTH", COLORS.red, true}, {"Cancel", Color3.fromRGB(50, 50, 55), false} } do
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(0, 140, 0, 44)
		btn.BackgroundColor3 = btnData[2]
		btn.Text = btnData[1]
		btn.TextColor3 = Color3.new(1, 1, 1)
		btn.TextSize = 16
		btn.Font = Enum.Font.GothamBold
		btn.Parent = btnRow
		btn.ZIndex = 23
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

		btn.MouseButton1Click:Connect(function()
			if btnData[3] then TycoonController:Rebirth() end
			bg:Destroy()
			self._rebirthConfirm = nil
		end)
	end

	self._rebirthConfirm = bg
end

-- ============================================================
-- UPDATE HUD
-- ============================================================
function UIController:_updateHUD(data)
	if not data then return end

	if self._cookieLabel and data.Cookies then
		local n = math.floor(data.Cookies)
		local diff = n - self._lastCookies

		self._cookieLabel.Text = self:_formatNumber(n) .. " cookies"

		if diff ~= 0 then
			TweenService:Create(self._cookieLabel, TweenInfo.new(0.08), { TextSize = 32 }):Play()
			task.delay(0.08, function()
				if self._cookieLabel then
					TweenService:Create(self._cookieLabel, TweenInfo.new(0.15), { TextSize = 26 }):Play()
				end
			end)
		end

		self._lastCookies = n
	end

	if self._cpsLabel then
		-- Estimate CPS from data
		local cps = 0
		if data.UnlockedItems then
			for _, item in Constants.TYCOON_ITEMS do
				if data.UnlockedItems[item.Id] and item.DropValue and item.DropInterval then
					cps += item.DropValue / item.DropInterval
				end
			end
		end

		-- Apply multipliers
		local mult = 1
		if data.Upgrades then
			for _, upgrade in Constants.UPGRADES do
				if upgrade.Effect == "IncomeMultiplier" then
					local level = data.Upgrades[upgrade.Id] or 0
					mult += level * upgrade.EffectPerLevel
				end
			end
		end
		if data.UnlockedItems then
			for _, item in Constants.TYCOON_ITEMS do
				if data.UnlockedItems[item.Id] and item.IncomeMultiplier then
					mult *= item.IncomeMultiplier
				end
			end
		end
		local rebirthMult = 1 + ((data.Rebirths or 0) * Constants.REBIRTH_MULTIPLIER_BONUS)
		cps = cps * mult * rebirthMult

		self._cpsLabel.Text = "per second: " .. self:_formatNumber(math.floor(cps))
	end

	if self._rebirthLabel and data.Rebirths then
		local m = 1 + (data.Rebirths * Constants.REBIRTH_MULTIPLIER_BONUS)
		self._rebirthLabel.Text = string.format("x%.2f", m)
	end
end

-- ============================================================
-- UTILITY
-- ============================================================
function UIController:_formatNumber(n: number): string
	if n >= 1e12 then return string.format("%.2fT", n / 1e12)
	elseif n >= 1e9 then return string.format("%.2fB", n / 1e9)
	elseif n >= 1e6 then return string.format("%.2fM", n / 1e6)
	elseif n >= 1e3 then return string.format("%.1fK", n / 1e3)
	end
	return tostring(n)
end

return UIController
