--!strict
--[[
	StealService — Lets players steal placed bosses off other players' plots.

	Steal flow:
		1. Thief approaches a rival's plot, points at one of their placed bosses,
		   and presses (and holds) E. Client fires RequestStartSteal(instanceId).
		2. Server validates: the thief is NOT the owner, the boss is placed (not on
		   belt), the thief is within STEAL_BOSS_RANGE of the boss, the thief is
		   not on cooldown, the boss isn't in its STEAL_GRACE_AFTER_PLACEMENT window.
		3. Server marks "stealing" state and starts a timer of STEAL_HOLD_TIME
		   (reduced by gamepass.stealSpeedBonus).
		4. While stealing: the client should keep sending heartbeat by holding E
		   (via RequestStartSteal repeats not needed — server ticks itself). If
		   thief moves > range or fires RequestCancelSteal, abort.
		5. On completion: ownership transfers — boss becomes thief's, placed in
		   their first free slot. Broadcast BossStolen and big notification.
		6. Cooldowns applied to thief and victim.

	Anti-grief:
		- Newly placed bosses can't be stolen for STEAL_GRACE_AFTER_PLACEMENT secs.
		- Victim can press a "panic" hotkey (TODO future) to lock plot for X sec on cooldown.
]]

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Net = require(Shared:WaitForChild("Net"))
local BossesConfig = require(Shared:WaitForChild("Configs"):WaitForChild("Bosses"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local PlotService = require(script.Parent:WaitForChild("PlotService"))

local StealService = {}
StealService._activeSteals = {} :: {
	[Player]: { instanceId: string, plotIndex: number, startedAt: number, finishAt: number, target: any, model: Model? },
}
StealService._stealCooldown = {} :: { [Player]: number } -- earliest os.clock to allow next steal
StealService._victimCooldown = {} :: { [Player]: number }

-- providers populated by GamepassService
StealService._stealSpeedProvider = function(_player: Player?): number
	return 1 -- 1 = baseline; gamepass returns >1 to speed up
end
StealService._stealCooldownReductionProvider = function(_player: Player?): number
	return 0
end
StealService._walkSpeedProvider = function(_player: Player?): number
	return Constants.AntiExploit.MAX_WALK_SPEED
end

function StealService:SetStealSpeedProvider(fn: (Player?) -> number)
	self._stealSpeedProvider = fn
end
function StealService:SetStealCooldownReductionProvider(fn: (Player?) -> number)
	self._stealCooldownReductionProvider = fn
end

local function getCharacterPos(player: Player): Vector3?
	local char = player.Character
	if not char then
		return nil
	end
	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	return hrp and hrp.Position or nil
end

local function notify(player: Player, kind: string, text: string, color: Color3?, duration: number?)
	Net:FireClient("NotifyClient", player, {
		kind = kind,
		text = text,
		color = color or Color3.fromRGB(255, 255, 255),
		duration = duration or Constants.UI.NOTIFICATION_DURATION,
	})
end

function StealService:_findPlotForBoss(instanceId: string): (number?, any)
	for plotIdx = 1, Constants.Plot.MAX_PLOTS do
		local placed = PlotService:GetPlaced(plotIdx)
		if placed[instanceId] then
			return plotIdx, placed[instanceId]
		end
	end
	return nil, nil
end

function StealService:_handleStart(player: Player, instanceId: string)
	if type(instanceId) ~= "string" then
		return
	end
	if self._activeSteals[player] then
		return -- already stealing
	end
	local cd = self._stealCooldown[player] or 0
	if os.clock() < cd then
		notify(
			player,
			"warning",
			string.format("On cooldown — wait %ds", math.ceil(cd - os.clock())),
			Color3.fromRGB(255, 200, 60),
			1.5
		)
		return
	end

	local plotIdx, entry = self:_findPlotForBoss(instanceId)
	if not plotIdx or not entry then
		return
	end
	local owner = PlotService:GetOwner(plotIdx)
	if not owner or owner == player then
		return -- can't steal from yourself
	end
	-- Grace
	if os.time() - (entry.placedAt or 0) < Constants.Steal.STEAL_GRACE_AFTER_PLACEMENT then
		notify(player, "warning", "Boss just placed — wait a moment.", Color3.fromRGB(255, 200, 60), 1.5)
		return
	end
	-- Range check
	local thiefPos = getCharacterPos(player)
	if not thiefPos then
		return
	end
	local bossPos = entry.model.PrimaryPart and entry.model.PrimaryPart.Position
	if not bossPos then
		return
	end
	if (thiefPos - bossPos).Magnitude > Constants.Plot.STEAL_BOSS_RANGE then
		notify(player, "warning", "Get closer to steal!", Color3.fromRGB(255, 200, 60), 1.2)
		return
	end

	local speed = self._stealSpeedProvider(player) -- 1 baseline, >1 faster
	local hold = math.max(Constants.Steal.HOLD_TIME / math.max(speed, 0.1), 0.5)
	local startedAt = os.clock()
	local finishAt = startedAt + hold

	self._activeSteals[player] = {
		instanceId = instanceId,
		plotIndex = plotIdx,
		startedAt = startedAt,
		finishAt = finishAt,
		target = entry,
		model = entry.model,
	}

	-- Slow walking while stealing
	local char = player.Character
	if char then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = Constants.Steal.WALK_SPEED_WHILE_CARRYING
		end
	end

	-- Notify victim and broadcast
	notify(
		owner,
		"warning",
		string.format("%s is stealing your %s!", player.DisplayName, BossesConfig.get(entry.bossId).displayName),
		Color3.fromRGB(255, 100, 100),
		4
	)
	Net:FireClient("PlayEffect", player, { kind = "StealStart", finishAt = finishAt, instanceId = instanceId })
	Net:FireClient(
		"PlayEffect",
		owner,
		{ kind = "BeingStolen", thiefUserId = player.UserId, instanceId = instanceId, finishAt = finishAt }
	)

	-- Tick: every 0.1s check distance, if bad cancel; on completion finalize.
	task.spawn(function()
		while true do
			task.wait(0.1)
			local active = self._activeSteals[player]
			if not active or active.instanceId ~= instanceId then
				return
			end
			-- still placed?
			local stillPlaced = PlotService:GetPlaced(active.plotIndex)[instanceId]
			if not stillPlaced then
				self:_cancel(player, "boss-removed")
				return
			end
			-- distance check
			local pos = getCharacterPos(player)
			if not pos or not active.model or not active.model.PrimaryPart then
				self:_cancel(player, "no-position")
				return
			end
			if (pos - active.model.PrimaryPart.Position).Magnitude > Constants.Plot.STEAL_BOSS_RANGE + 4 then
				self:_cancel(player, "out-of-range")
				return
			end
			-- finished?
			if os.clock() >= active.finishAt then
				self:_complete(player)
				return
			end
		end
	end)
end

function StealService:_cancel(player: Player, reason: string?)
	local active = self._activeSteals[player]
	if not active then
		return
	end
	self._activeSteals[player] = nil
	-- Reset walk speed
	local char = player.Character
	if char then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = self._walkSpeedProvider(player)
		end
	end
	Net:FireClient("PlayEffect", player, { kind = "StealCancel", instanceId = active.instanceId, reason = reason })
	if reason == "out-of-range" then
		notify(player, "warning", "Steal cancelled — you moved away!", Color3.fromRGB(255, 100, 100), 2)
	end
end

function StealService:_complete(player: Player)
	local active = self._activeSteals[player]
	if not active then
		return
	end
	self._activeSteals[player] = nil

	local plotIdx = active.plotIndex
	local instanceId = active.instanceId
	local victim = PlotService:GetOwner(plotIdx)

	-- Move from victim to thief
	local entry = PlotService:_stealMove(player, plotIdx, instanceId)
	if not entry then
		self:_cancel(player, "victim-cleared")
		return
	end

	-- Place into thief's plot (or send to inventory if full)
	local placedOk = PlotService:PlaceBoss(player, instanceId, entry.bossId, entry.rarity, entry.mutation, false)
	if not placedOk then
		local profile = DataService:Get(player)
		if profile then
			table.insert(profile.owned, {
				instanceId = instanceId,
				bossId = entry.bossId,
				rarity = entry.rarity,
				mutation = entry.mutation,
				slotIndex = nil,
				acquiredAt = os.time(),
			})
		end
		notify(player, "info", "Plot full — boss saved to inventory.", Color3.fromRGB(255, 200, 60), 3)
	end

	-- Cooldown for thief & victim
	local reduction = math.clamp(self._stealCooldownReductionProvider(player), 0, 0.9)
	self._stealCooldown[player] = os.clock() + Constants.Steal.COOLDOWN_AFTER_STEAL * (1 - reduction)
	if victim then
		self._victimCooldown[victim] = os.clock() + Constants.Steal.COOLDOWN_AFTER_VICTIM
	end

	-- Reset walk speed
	local char = player.Character
	if char then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = self._walkSpeedProvider(player)
		end
	end

	-- Broadcast
	local def = BossesConfig.get(entry.bossId)
	local victimName = victim and victim.DisplayName or "???"
	Net:FireAllClients("BossStolen", {
		thiefUserId = player.UserId,
		thiefName = player.DisplayName,
		victimUserId = victim and victim.UserId or 0,
		victimName = victimName,
		instanceId = instanceId,
		bossId = entry.bossId,
		rarity = entry.rarity,
		mutation = entry.mutation,
	})
	Net:FireAllClients("BroadcastFeed", {
		kind = "steal",
		text = string.format(
			"%s stole %s from %s!",
			player.DisplayName,
			def and def.displayName or entry.bossId,
			victimName
		),
	})
end

function StealService:Start()
	Net:LimitEvent("RequestStartSteal", 6)
	Net:LimitEvent("RequestCancelSteal", 6)
	Net:OnEvent("RequestStartSteal", function(player, instanceId)
		StealService:_handleStart(player, instanceId)
	end)
	Net:OnEvent("RequestCancelSteal", function(player)
		StealService:_cancel(player, "client-cancel")
	end)

	-- On player leaving, cancel
	Players.PlayerRemoving:Connect(function(player)
		self._activeSteals[player] = nil
		self._stealCooldown[player] = nil
		self._victimCooldown[player] = nil
	end)
end

return StealService
