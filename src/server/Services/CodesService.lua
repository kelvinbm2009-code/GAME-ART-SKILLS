--!strict
--[[
	CodesService — Single-use redeemable codes.

	Each code can only be redeemed once per player (tracked in profile.redeemedCodes).
]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local CodesConfig = require(Shared:WaitForChild("Configs"):WaitForChild("Codes"))
local BossesConfig = require(Shared.Configs:WaitForChild("Bosses"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local EconomyService = require(script.Parent:WaitForChild("EconomyService"))
local PlotService = require(script.Parent:WaitForChild("PlotService"))
local RebirthService = require(script.Parent:WaitForChild("RebirthService"))

local HttpService = game:GetService("HttpService")

local CodesService = {}

local function notify(player: Player, kind: string, text: string, color: Color3?, dur: number?)
	Net:FireClient("NotifyClient", player, {
		kind = kind,
		text = text,
		color = color or Color3.fromRGB(255, 255, 255),
		duration = dur or 4,
	})
end

local function normalize(s: string): string
	return string.upper((s:gsub("%s+", "")))
end

function CodesService:Redeem(player: Player, raw: string)
	if type(raw) ~= "string" or #raw == 0 or #raw > 32 then
		return
	end
	local profile = DataService:Get(player)
	if not profile then
		return
	end
	local key = normalize(raw)
	if profile.redeemedCodes[key] then
		notify(player, "warning", "Code already used.", Color3.fromRGB(255, 200, 60))
		return
	end
	local def = CodesConfig.get(key)
	if not def or def.disabled or (def.expiresAt and def.expiresAt <= os.time()) then
		notify(player, "warning", "Invalid or expired code.", Color3.fromRGB(255, 100, 100))
		return
	end

	-- Apply rewards
	local reward = def.reward
	if reward.cash then
		EconomyService:GrantCash(player, reward.cash)
	end
	if reward.gems then
		EconomyService:GrantGems(player, reward.gems)
	end
	if reward.timedBoost then
		local k = string.lower(reward.timedBoost.kind)
		profile.boosts[k] = {
			multiplier = reward.timedBoost.multiplier,
			expiresAt = os.time() + reward.timedBoost.duration,
		}
		Net:FireClient("ProfileUpdated", player, { boosts = profile.boosts })
	end
	if reward.rebirths and reward.rebirths > 0 then
		for _ = 1, reward.rebirths do
			RebirthService:GrantFreeRebirth(player)
		end
	end
	if reward.bossId then
		local def_ = BossesConfig.get(reward.bossId)
		if def_ then
			local instanceId = HttpService:GenerateGUID(false)
			-- Place if room
			local placed = PlotService:PlaceBoss(player, instanceId, def_.id, def_.rarity, "None", false)
			if not placed then
				table.insert(profile.owned, {
					instanceId = instanceId,
					bossId = def_.id,
					rarity = def_.rarity,
					mutation = "None",
					slotIndex = nil,
					acquiredAt = os.time(),
				})
			end
		end
	end

	profile.redeemedCodes[key] = true
	Net:FireClient("ProfileUpdated", player, { redeemedCodes = profile.redeemedCodes })
	notify(player, "success", `Code redeemed: {def.description}`, Color3.fromRGB(120, 255, 140), 5)
end

function CodesService:Start()
	Net:LimitEvent("RequestRedeemCode", 2)
	Net:OnEvent("RequestRedeemCode", function(player, code)
		CodesService:Redeem(player, code)
	end)
end

return CodesService
