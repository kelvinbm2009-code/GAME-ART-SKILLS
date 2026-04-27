--!strict
--[[
	EconomyService — Cash income tick + sell + offline-income reconciliation.

	Once per Constants.Economy.CASH_TICK_INTERVAL seconds, for each player with a
	plot, sum up the income/sec of every placed boss they own and add it to their
	`cash`. Income is multiplied by:
		- their rebirth bonus (already baked into PlacedBoss.IncomePerSec attribute)
		- their gamepass income multiplier
		- their active timed boost (if any)
		- the active server event multiplier

	On join, EconomyService grants up to OFFLINE_INCOME_MAX_HOURS of catch-up at
	OFFLINE_INCOME_RATIO of their last computed rate.

	On RequestSellBoss, refunds the boss's sell price and removes it from the plot.
]]

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Net = require(Shared:WaitForChild("Net"))
local Util = require(Shared:WaitForChild("Util"))
local BossesConfig = require(Shared:WaitForChild("Configs"):WaitForChild("Bosses"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local PlotService = require(script.Parent:WaitForChild("PlotService"))
local BossSpawner = require(script.Parent:WaitForChild("BossSpawner"))

local EconomyService = {}
EconomyService._lastTick = 0

-- Set by GamepassService / EventService
EconomyService._incomeMultiplierProvider = function(_player: Player?): number
	return 1
end

function EconomyService:SetIncomeMultiplierProvider(fn: (Player?) -> number)
	self._incomeMultiplierProvider = fn
end

local function broadcastDelta(player: Player, partial: { [string]: any })
	Net:FireClient("ProfileUpdated", player, partial)
end

local function applyBoostMultiplier(profile: any, kind: string): number
	local b = profile.boosts and profile.boosts[kind]
	if b and b.expiresAt > os.time() then
		return b.multiplier
	end
	return 1
end

function EconomyService:GrantCash(player: Player, amount: number)
	local profile = DataService:Get(player)
	if not profile then
		return
	end
	profile.cash += amount
	profile.totalEarned += math.max(amount, 0)
	broadcastDelta(player, { cash = profile.cash, totalEarned = profile.totalEarned })
end

function EconomyService:GrantGems(player: Player, amount: number)
	local profile = DataService:Get(player)
	if not profile then
		return
	end
	profile.gems += amount
	broadcastDelta(player, { gems = profile.gems })
end

function EconomyService:Charge(player: Player, amount: number): boolean
	local profile = DataService:Get(player)
	if not profile then
		return false
	end
	if profile.cash < amount then
		return false
	end
	profile.cash -= amount
	broadcastDelta(player, { cash = profile.cash })
	return true
end

function EconomyService:GetIncomeRate(player: Player): number
	local plotIdx = PlotService:GetPlotIndex(player)
	if not plotIdx then
		return 0
	end
	local placed = PlotService:GetPlaced(plotIdx)
	local incomeMult = self._incomeMultiplierProvider(player)
	local profile = DataService:Get(player)
	local boost = if profile then applyBoostMultiplier(profile, "income") else 1
	local total = 0
	for _, p in pairs(placed) do
		local def = BossesConfig.get(p.bossId)
		if def then
			local rebirths = profile and profile.rebirths or 0
			-- Recompute fresh each tick so boosts/events apply
			local incomePerSec = BossSpawner.computeIncome(def, p.rarity, p.mutation, rebirths, incomeMult * boost)
			total += incomePerSec
		end
	end
	return total
end

local function tickAll()
	local now = os.clock()
	local dt = now - EconomyService._lastTick
	if dt <= 0 then
		return
	end
	EconomyService._lastTick = now

	for _, player in ipairs(Players:GetPlayers()) do
		local rate = EconomyService:GetIncomeRate(player)
		if rate > 0 then
			local profile = DataService:Get(player)
			if profile then
				local gain = rate * dt
				profile.cash += gain
				profile.totalEarned += gain
				broadcastDelta(player, { cash = profile.cash, totalEarned = profile.totalEarned, ratePerSec = rate })
			end
		else
			-- still send rate so HUD updates to 0
			broadcastDelta(player, { ratePerSec = 0 })
		end
	end
end

function EconomyService:SellBoss(player: Player, instanceId: string): (boolean, string?)
	local plotIdx = PlotService:GetPlotIndex(player)
	if not plotIdx then
		return false, "no plot"
	end
	local placed = PlotService:GetPlaced(plotIdx)
	local entry = placed[instanceId]
	if not entry then
		return false, "not placed"
	end
	local def = BossesConfig.get(entry.bossId)
	if not def then
		return false, "unknown"
	end
	local price = BossSpawner.computeSellPrice(def, entry.rarity, entry.mutation)
	-- Apply rebirth and event multipliers minimally to selling? Sell price is static for clarity.

	PlotService:RemoveBossFromPlot(plotIdx, instanceId)
	-- Also remove from profile.owned
	local profile = DataService:Get(player)
	if profile then
		for i = #profile.owned, 1, -1 do
			if profile.owned[i].instanceId == instanceId then
				table.remove(profile.owned, i)
				break
			end
		end
		profile.cash += price
		broadcastDelta(player, { cash = profile.cash, owned = profile.owned })
	end
	Net:FireClient("BossSold", player, { instanceId = instanceId, refund = price })
	Net:FireClient("NotifyClient", player, {
		kind = "success",
		text = string.format("Sold %s for $%s", def.displayName, Util.formatNumber(price)),
		color = Color3.fromRGB(120, 255, 140),
		duration = 3,
	})
	return true
end

local function applyOfflineIncome(player: Player)
	local profile = DataService:Get(player)
	if not profile then
		return
	end
	local now = os.time()
	local last = profile.lastOnlineAt or now
	local elapsed = math.max(now - last, 0)
	local cap = Constants.Economy.OFFLINE_INCOME_MAX_HOURS * 3600
	elapsed = math.min(elapsed, cap)
	if elapsed < 60 then
		return
	end

	-- Estimate rate from owned bosses (using last known multipliers; conservative).
	local rate = 0
	for _, owned in ipairs(profile.owned) do
		local def = BossesConfig.get(owned.bossId)
		if def then
			rate += BossSpawner.computeIncome(def, owned.rarity, owned.mutation, profile.rebirths, 1)
		end
	end
	local gain = rate * elapsed * Constants.Economy.OFFLINE_INCOME_RATIO
	if gain > 0 then
		profile.cash += gain
		profile.totalEarned += gain
		broadcastDelta(player, { cash = profile.cash, totalEarned = profile.totalEarned })
		Net:FireClient("NotifyClient", player, {
			kind = "info",
			text = string.format("Welcome back! Offline earnings: $%s", Util.formatNumber(gain)),
			color = Color3.fromRGB(255, 220, 100),
			duration = 6,
		})
	end
end

function EconomyService:Start()
	self._lastTick = os.clock()

	-- Apply offline income on profile load
	DataService.ProfileLoaded:Connect(function(player: Player, _profile)
		applyOfflineIncome(player)
	end)

	-- Tick loop
	task.spawn(function()
		while true do
			task.wait(Constants.Economy.CASH_TICK_INTERVAL)
			local ok, err = pcall(tickAll)
			if not ok then
				warn(`[EconomyService] tick failed: {err}`)
			end
		end
	end)

	-- Sell remote
	Net:LimitEvent("RequestSellBoss", 4)
	Net:OnEvent("RequestSellBoss", function(player, instanceId)
		if type(instanceId) ~= "string" then
			return
		end
		EconomyService:SellBoss(player, instanceId)
	end)
end

return EconomyService
