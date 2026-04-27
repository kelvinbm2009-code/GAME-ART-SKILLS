--!strict
--[[
	RebirthService — Resets the player's progress for a permanent income bonus.

	Cost: REBIRTH_REQUIREMENT_BASE * REBIRTH_REQUIREMENT_GROWTH ^ rebirths
	Reward: +REBIRTH_INCOME_BONUS multiplier per rebirth (already applied via
	BossSpawner.computeIncome) + REBIRTH_GEMS gems.

	Resets: cash to 0, all placed bosses removed (refund a small amount), but
	rebirths counter increments and gems reward is granted.
]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Net = require(Shared:WaitForChild("Net"))
local Util = require(Shared:WaitForChild("Util"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local PlotService = require(script.Parent:WaitForChild("PlotService"))

local RebirthService = {}

function RebirthService:GetCost(rebirths: number): number
	return math.floor(
		Constants.Economy.REBIRTH_REQUIREMENT_BASE * (Constants.Economy.REBIRTH_REQUIREMENT_GROWTH ^ rebirths)
	)
end

function RebirthService:_doRebirth(player: Player, free: boolean?)
	local profile = DataService:Get(player)
	if not profile then
		return false
	end
	local cost = self:GetCost(profile.rebirths)
	if not free then
		if profile.cash < cost then
			Net:FireClient("NotifyClient", player, {
				kind = "warning",
				text = string.format(
					"Need $%s for rebirth (you have $%s)",
					Util.formatNumber(cost),
					Util.formatNumber(profile.cash)
				),
				color = Color3.fromRGB(255, 100, 100),
				duration = 3.5,
			})
			return false
		end
	end

	-- Wipe placed bosses and inventory bosses (rebirth is a hard reset of bosses)
	local plotIdx = PlotService:GetPlotIndex(player)
	if plotIdx then
		local placed = PlotService:GetPlaced(plotIdx)
		for instanceId in pairs(placed) do
			PlotService:RemoveBossFromPlot(plotIdx, instanceId)
		end
	end
	profile.owned = {}
	profile.cash = if free then profile.cash else 0
	profile.rebirths += 1
	profile.gems += Constants.Economy.REBIRTH_GEMS
	profile.bestBossRarity = "Common"

	Net:FireClient("ProfileUpdated", player, {
		cash = profile.cash,
		gems = profile.gems,
		rebirths = profile.rebirths,
		owned = profile.owned,
	})
	Net:FireClient("NotifyClient", player, {
		kind = "success",
		text = string.format(
			"REBIRTH #%d! +%d%% income permanent. +%d gems.",
			profile.rebirths,
			math.floor(Constants.Economy.REBIRTH_INCOME_BONUS * 100),
			Constants.Economy.REBIRTH_GEMS
		),
		color = Color3.fromRGB(255, 220, 100),
		duration = 6,
	})
	Net:FireAllClients("BroadcastFeed", {
		kind = "rebirth",
		text = string.format("%s reached Rebirth %d!", player.DisplayName, profile.rebirths),
	})
	return true
end

function RebirthService:GrantFreeRebirth(player: Player)
	self:_doRebirth(player, true)
end

function RebirthService:Start()
	Net:LimitEvent("RequestRebirth", 1)
	Net:OnEvent("RequestRebirth", function(player)
		RebirthService:_doRebirth(player, false)
	end)
end

return RebirthService
