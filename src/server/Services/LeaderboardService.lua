--!strict
--[[
	LeaderboardService — Pushes top-N players per category to all clients.

	Categories (configured in Constants.Leaderboard.CATEGORIES):
		- NetWorth: profile.totalEarned
		- Rebirths: profile.rebirths
		- BossesOwned: #profile.owned

	Server-only in-memory leaderboard for now (not cross-server). For a global
	cross-server board, an OrderedDataStore can be added on top of `_orderedStores`.
]]

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Net = require(Shared:WaitForChild("Net"))

local DataService = require(script.Parent:WaitForChild("DataService"))

local LeaderboardService = {}

local function snapshot(): { [string]: { { name: string, userId: number, value: number } } }
	local rows = {} :: { [string]: { { name: string, userId: number, value: number } } }
	for _, cat in ipairs(Constants.Leaderboard.CATEGORIES) do
		rows[cat] = {}
	end
	for _, player in ipairs(Players:GetPlayers()) do
		local profile = DataService:Get(player)
		if profile then
			table.insert(
				rows.NetWorth,
				{ name = player.DisplayName, userId = player.UserId, value = math.floor(profile.totalEarned or 0) }
			)
			table.insert(
				rows.Rebirths,
				{ name = player.DisplayName, userId = player.UserId, value = profile.rebirths or 0 }
			)
			table.insert(
				rows.BossesOwned,
				{ name = player.DisplayName, userId = player.UserId, value = #profile.owned }
			)
		end
	end
	for _, cat in ipairs(Constants.Leaderboard.CATEGORIES) do
		table.sort(rows[cat], function(a, b)
			return a.value > b.value
		end)
		while #rows[cat] > Constants.Leaderboard.TOP_N do
			table.remove(rows[cat])
		end
	end
	return rows
end

function LeaderboardService:Start()
	task.spawn(function()
		while true do
			task.wait(Constants.Leaderboard.UPDATE_INTERVAL)
			local rows = snapshot()
			Net:FireAllClients("LeaderboardUpdated", rows)
		end
	end)
end

return LeaderboardService
