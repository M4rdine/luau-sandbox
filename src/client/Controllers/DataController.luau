--[[
	DataController
	Client-side data cache. Listens for server updates and provides
	reactive access to player data.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Packages.Signal)

local DataController = {}
DataController._data = nil
DataController.DataChanged = Signal.new()

function DataController:Init()
	-- Nothing to init
end

function DataController:Start()
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local playerDataUpdate = remotes:WaitForChild("PlayerDataUpdate")

	playerDataUpdate.OnClientEvent:Connect(function(updatedFields)
		if not self._data then
			self._data = updatedFields
		else
			for key, value in updatedFields do
				self._data[key] = value
			end
		end
		self.DataChanged:Fire(self._data)
	end)
end

function DataController:GetData()
	return self._data
end

function DataController:GetCookies(): number
	if self._data then
		return self._data.Cookies or 0
	end
	return 0
end

return DataController
