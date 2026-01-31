--[[
	PlotService
	Manages tycoon plot assignment and ownership.
	Players claim plots when they join, plots are released when they leave.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Packages.Signal)
local Constants = require(ReplicatedStorage.Shared.Constants)

local DataService -- forward declaration, resolved in Init

local PlotService = {}
PlotService._plots = {} -- { [plotId] = { OwnerId: number?, Model: Model? } }
PlotService._playerPlots = {} -- { [userId] = plotId }
PlotService.PlotClaimed = Signal.new()
PlotService.PlotReleased = Signal.new()

function PlotService:Init()
	DataService = require(script.Parent.DataService)
end

function PlotService:Start()
	-- Initialize plots from workspace
	local plotsFolder = workspace:FindFirstChild("Plots")
	if not plotsFolder then
		plotsFolder = Instance.new("Folder")
		plotsFolder.Name = "Plots"
		plotsFolder.Parent = workspace

		-- Create default plots
		for i = 1, Constants.MAX_PLOTS do
			local plot = Instance.new("Folder")
			plot.Name = "Plot_" .. i
			plot.Parent = plotsFolder

			-- Base part for plot location
			local base = Instance.new("Part")
			base.Name = "Base"
			base.Size = Vector3.new(60, 1, 60)
			base.Position = Vector3.new((i - 1) * 70, 0, 0)
			base.Anchored = true
			base.Material = Enum.Material.SmoothPlastic
			base.BrickColor = BrickColor.new("Medium stone grey")
			base.Parent = plot
		end
	end

	for _, plot in plotsFolder:GetChildren() do
		self._plots[plot.Name] = {
			OwnerId = nil,
			Model = plot,
		}
	end

	-- Auto-assign plot when player data loads
	DataService.PlayerDataLoaded:Connect(function(player)
		self:_autoClaimPlot(player)
	end)

	DataService.PlayerDataRemoving:Connect(function(player)
		self:ReleasePlot(player)
	end)
end

function PlotService:_autoClaimPlot(player: Player)
	for plotId, plotData in self._plots do
		if plotData.OwnerId == nil then
			self:ClaimPlot(player, plotId)
			return
		end
	end
	player:Kick("No available plots. Please try again later.")
end

function PlotService:ClaimPlot(player: Player, plotId: string): boolean
	local plotData = self._plots[plotId]
	if not plotData or plotData.OwnerId ~= nil then
		return false
	end

	plotData.OwnerId = player.UserId
	self._playerPlots[player.UserId] = plotId
	self.PlotClaimed:Fire(player, plotId, plotData.Model)

	return true
end

function PlotService:ReleasePlot(player: Player)
	local plotId = self._playerPlots[player.UserId]
	if not plotId then
		return
	end

	local plotData = self._plots[plotId]
	if plotData then
		plotData.OwnerId = nil
		self.PlotReleased:Fire(player, plotId)
	end

	self._playerPlots[player.UserId] = nil
end

function PlotService:GetPlayerPlot(player: Player): (string?, Model?)
	local plotId = self._playerPlots[player.UserId]
	if plotId and self._plots[plotId] then
		return plotId, self._plots[plotId].Model
	end
	return nil, nil
end

function PlotService:GetPlotOwner(plotId: string): number?
	local plotData = self._plots[plotId]
	if plotData then
		return plotData.OwnerId
	end
	return nil
end

return PlotService
