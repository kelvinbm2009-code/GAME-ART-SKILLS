--!strict
--[[
	GamepassService — Tracks ownership and provides multiplier providers.

	On player join, queries MarketplaceService for each configured gamepass and
	stores result in profile.gamepasses[key] = true. Re-checks on PromptGamepassPurchaseFinished.

	Also handles ProcessReceipt for developer products in DevProducts.lua.
]]

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Gamepasses = require(Shared:WaitForChild("Configs"):WaitForChild("Gamepasses"))
local DevProducts = require(Shared.Configs:WaitForChild("DevProducts"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local EconomyService = require(script.Parent:WaitForChild("EconomyService"))
local RebirthService = require(script.Parent:WaitForChild("RebirthService"))
local ConveyorService = require(script.Parent:WaitForChild("ConveyorService"))
local StealService = require(script.Parent:WaitForChild("StealService"))

local GamepassService = {}

local function ownsPass(player: Player, assetId: number): boolean
	if assetId == 0 then
		return false
	end
	local ok, owns = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, assetId)
	return ok and owns or false
end

function GamepassService:Owns(player: Player, key: string): boolean
	local profile = DataService:Get(player)
	if not profile then
		return false
	end
	return profile.gamepasses[key] == true
end

function GamepassService:_refresh(player: Player)
	local profile = DataService:Get(player)
	if not profile then
		return
	end
	for key, def in pairs(Gamepasses.Gamepasses) do
		if (not profile.gamepasses[key]) and def.assetId ~= 0 and ownsPass(player, def.assetId) then
			profile.gamepasses[key] = true
		end
	end
	Net:FireClient("ProfileUpdated", player, { gamepasses = profile.gamepasses })
end

function GamepassService:_aggregateEffect(player: Player): { [string]: number }
	local out = {
		incomeMultiplier = 1,
		spawnRateBonus = 1,
		walkSpeedBonus = 0,
		stealSpeedBonus = 1,
		stealCooldownReduction = 0,
		luckMultiplier = 1,
		extraPodiumSlots = 0,
	}
	local profile = DataService:Get(player)
	if not profile then
		return out
	end
	for key, owned in pairs(profile.gamepasses) do
		if owned then
			local def = Gamepasses.get(key)
			if def then
				local e = def.effects
				if e.incomeMultiplier then
					out.incomeMultiplier *= e.incomeMultiplier
				end
				if e.spawnRateBonus then
					out.spawnRateBonus *= e.spawnRateBonus
				end
				if e.walkSpeedBonus then
					out.walkSpeedBonus += e.walkSpeedBonus
				end
				if e.stealSpeedBonus then
					out.stealSpeedBonus *= 1 + e.stealSpeedBonus
				end
				if e.stealCooldownReduction then
					out.stealCooldownReduction = math.max(out.stealCooldownReduction, e.stealCooldownReduction)
				end
				if e.luckMultiplier then
					out.luckMultiplier *= e.luckMultiplier
				end
				if e.extraPodiumSlots then
					out.extraPodiumSlots += e.extraPodiumSlots
				end
			end
		end
	end
	return out
end

local function processReceipt(receiptInfo: { [string]: any })
	local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local def = DevProducts.byAssetId(receiptInfo.ProductId)
	if not def then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local profile = DataService:Get(player)
	if not profile then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	-- Idempotency: track granted purchase ids in profile if you want full safety;
	-- for now we trust ProcessReceipt's "PurchaseId" semantics.

	if def.grantCash then
		EconomyService:GrantCash(player, def.grantCash)
	end
	if def.grantGems then
		EconomyService:GrantGems(player, def.grantGems)
	end
	if def.grantRebirths and def.grantRebirths > 0 then
		for _ = 1, def.grantRebirths do
			RebirthService:GrantFreeRebirth(player)
		end
	end
	if def.grantTimedBoost then
		local kind = string.lower(def.grantTimedBoost.kind)
		profile.boosts[kind] = {
			multiplier = def.grantTimedBoost.multiplier,
			expiresAt = os.time() + def.grantTimedBoost.duration,
		}
		Net:FireClient("ProfileUpdated", player, { boosts = profile.boosts })
	end

	Net:FireClient("DevProductGranted", player, { key = def.key, displayName = def.displayName })
	Net:FireClient("NotifyClient", player, {
		kind = "success",
		text = "Purchase granted: " .. def.displayName,
		color = Color3.fromRGB(120, 255, 140),
		duration = 4,
	})
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function GamepassService:Start()
	-- Wire providers into other services
	EconomyService:SetIncomeMultiplierProvider(function(player)
		if not player then
			return 1
		end
		local agg = self:_aggregateEffect(player)
		return agg.incomeMultiplier
	end)
	ConveyorService:SetSpawnRateProvider(function(player)
		if not player then
			return 1
		end
		local agg = self:_aggregateEffect(player)
		return agg.spawnRateBonus
	end)
	ConveyorService:SetLuckProvider(function(player)
		if not player then
			return 1
		end
		local agg = self:_aggregateEffect(player)
		local profile = DataService:Get(player)
		local boost = profile and profile.boosts and profile.boosts.luck
		local timed = if boost and boost.expiresAt > os.time() then boost.multiplier else 1
		return agg.luckMultiplier * timed
	end)
	StealService:SetStealSpeedProvider(function(player)
		if not player then
			return 1
		end
		local agg = self:_aggregateEffect(player)
		return agg.stealSpeedBonus
	end)
	StealService:SetStealCooldownReductionProvider(function(player)
		if not player then
			return 0
		end
		local agg = self:_aggregateEffect(player)
		return agg.stealCooldownReduction
	end)

	-- Refresh ownership on join
	DataService.ProfileLoaded:Connect(function(player)
		task.spawn(function()
			GamepassService:_refresh(player)
		end)
	end)

	-- Listen for new gamepass purchases
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(
		function(player: Player, assetId: number, wasPurchased: boolean)
			if not wasPurchased then
				return
			end
			local def = Gamepasses.byAssetId(assetId)
			if not def then
				return
			end
			local profile = DataService:Get(player)
			if profile then
				profile.gamepasses[def.key] = true
				Net:FireClient("ProfileUpdated", player, { gamepasses = profile.gamepasses })
				Net:FireClient("GamepassPurchased", player, { key = def.key, displayName = def.displayName })
			end
		end
	)

	MarketplaceService.ProcessReceipt = processReceipt
end

return GamepassService
