--!strict
--[[
	PlayerService — leaderstats + send full profile snapshot when ready.
]]

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Util = require(Shared:WaitForChild("Util"))

local DataService = require(script.Parent:WaitForChild("DataService"))

local PlayerService = {}

local function setupLeaderstats(player: Player, profile: any)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"

	local cash = Instance.new("StringValue")
	cash.Name = "Cash"
	cash.Value = "$0"
	cash.Parent = stats

	local rebirths = Instance.new("IntValue")
	rebirths.Name = "Rebirths"
	rebirths.Value = profile.rebirths or 0
	rebirths.Parent = stats

	local bosses = Instance.new("IntValue")
	bosses.Name = "Bosses"
	bosses.Value = #profile.owned
	bosses.Parent = stats

	stats.Parent = player

	-- Refresh values on profile updates
	DataService.ProfileChanged:Connect(function(p, prof)
		if p ~= player then
			return
		end
		if cash and cash.Parent then
			cash.Value = "$" .. Util.formatNumber(prof.cash or 0)
		end
		if rebirths and rebirths.Parent then
			rebirths.Value = prof.rebirths or 0
		end
		if bosses and bosses.Parent then
			bosses.Value = #prof.owned
		end
	end)
end

function PlayerService:Start()
	Net:OnInvoke("GetProfile", function(player)
		local profile = DataService:Get(player)
		if not profile then
			-- Wait briefly for profile to load
			for _ = 1, 60 do
				task.wait(0.1)
				profile = DataService:Get(player)
				if profile then
					break
				end
			end
		end
		if not profile then
			return nil
		end
		Net:FireClient("ProfileLoaded", player, profile)
		return profile
	end)

	DataService.ProfileLoaded:Connect(function(player, profile)
		setupLeaderstats(player, profile)
		Net:FireClient("ProfileLoaded", player, profile)
	end)

	-- When player joins, also push live cash to leaderstats every few sec
	task.spawn(function()
		while true do
			task.wait(1)
			for _, player in ipairs(Players:GetPlayers()) do
				local stats = player:FindFirstChild("leaderstats") :: Folder?
				if stats then
					local profile = DataService:Get(player)
					local cash = stats:FindFirstChild("Cash") :: StringValue?
					if cash and profile then
						cash.Value = "$" .. Util.formatNumber(profile.cash or 0)
					end
				end
			end
		end
	end)
end

return PlayerService
