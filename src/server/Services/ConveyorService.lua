--!strict
--[[
	ConveyorService — Spawns bosses on each plot's conveyor belt at a steady rate.

	Per-plot loop:
		while plot has owner:
			wait(spawnInterval)   -- modulated by gamepass + event + boost
			if currentBeltCount < MAX_BOSSES_ON_BELT:
				roll boss
				build model, parent under Workspace.LiveBosses
				tween from beltSpawn to beltExit
				on completion (or lifetime expiry, or claim) → cleanup
				broadcast BossSpawnedOnBelt and (if expired) BossDespawned

	Claim flow:
		client → "RequestClaimBoss"(instanceId)
		server validates: requester is plot owner, instance is on this plot's belt
		server moves the boss into PlotService:PlaceBoss(...)
		broadcasts BossClaimedFromBelt + BossPlaced
]]

local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Net = require(Shared:WaitForChild("Net"))
local Util = require(Shared:WaitForChild("Util"))
local Rarities = require(Shared:WaitForChild("Configs"):WaitForChild("Rarities"))
local Mutations = require(Shared.Configs:WaitForChild("Mutations"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local WorldService = require(script.Parent:WaitForChild("WorldService"))
local PlotService = require(script.Parent:WaitForChild("PlotService"))
local BossSpawner = require(script.Parent:WaitForChild("BossSpawner"))

export type BeltBoss = {
	instanceId: string,
	bossId: string,
	rarity: Rarities.RarityKey,
	mutation: Mutations.MutationKey,
	model: Model,
	expiresAt: number,
	plotIndex: number,
	claimed: boolean,
	tween: Tween?,
}

local ConveyorService = {}
ConveyorService._belts = {} :: { [number]: { [string]: BeltBoss } }
ConveyorService._spawnTimers = {} :: { [number]: number } -- last spawn os.clock

-- Forward decls; set by GamepassService / EventService later via setters
ConveyorService._luckProvider = function(_player: Player?): number
	return 1
end
ConveyorService._spawnRateProvider = function(_player: Player?): number
	return 1
end

function ConveyorService:SetLuckProvider(fn: (Player?) -> number)
	self._luckProvider = fn
end

function ConveyorService:SetSpawnRateProvider(fn: (Player?) -> number)
	self._spawnRateProvider = fn
end

local function despawnBelt(plotIndex: number, instanceId: string, reason: string)
	local belt = ConveyorService._belts[plotIndex]
	if not belt then
		return
	end
	local entry = belt[instanceId]
	if not entry then
		return
	end
	belt[instanceId] = nil
	if entry.tween then
		entry.tween:Cancel()
	end
	if entry.model then
		entry.model:Destroy()
	end
	Net:FireAllClients("BossDespawned", { plotIndex = plotIndex, instanceId = instanceId, reason = reason })
end

local function spawnOnBelt(plotIndex: number)
	local plotRig = WorldService:GetPlot(plotIndex)
	if not plotRig then
		return
	end
	local owner = PlotService:GetOwner(plotIndex)
	if not owner then
		return
	end

	local belt = ConveyorService._belts[plotIndex] or {}
	ConveyorService._belts[plotIndex] = belt
	if Util.tableSize(belt) >= Constants.Conveyor.MAX_BOSSES_ON_BELT then
		return
	end

	-- Roll
	local luck = ConveyorService._luckProvider(owner)
	local rolled = BossSpawner.roll(luck)
	local profile = DataService:Get(owner)
	local rebirths = profile and profile.rebirths or 0
	local income = BossSpawner.computeIncome(rolled.def, rolled.rarity, rolled.mutation, rebirths, 1)

	local instanceId = HttpService:GenerateGUID(false)
	local model = BossSpawner.buildModel(rolled.def, rolled.rarity, rolled.mutation, income, instanceId)
	model:SetAttribute("OwnerUserId", 0) -- unclaimed
	model:SetAttribute("PlotIndex", plotIndex)
	model:SetAttribute("OnBelt", true)

	-- Position at the spawn end of the belt
	local startCF = plotRig.conveyor.CFrame
		* CFrame.new(plotRig.beltSpawn.Position)
		* CFrame.new(0, rolled.def.size.Y / 2 + 0.5, 0)
	local endCF = plotRig.conveyor.CFrame
		* CFrame.new(plotRig.beltExit.Position)
		* CFrame.new(0, rolled.def.size.Y / 2 + 0.5, 0)
	model:PivotTo(startCF)
	model.Parent = Workspace:WaitForChild("LiveBosses")

	-- Movement: anchored move via Heartbeat (so multiple bosses stack predictably)
	-- We use a Tween of the PrimaryPart's CFrame.
	local primary = model.PrimaryPart
	local travelTime = Constants.Plot.CONVEYOR_LENGTH / Constants.Plot.CONVEYOR_SPEED
	local tween: Tween? = nil
	if primary then
		local info = TweenInfo.new(travelTime, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
		tween = TweenService:Create(primary, info, { CFrame = endCF })
		tween:Play()
	end

	belt[instanceId] = {
		instanceId = instanceId,
		bossId = rolled.def.id,
		rarity = rolled.rarity,
		mutation = rolled.mutation,
		model = model,
		expiresAt = os.clock() + Constants.Conveyor.BOSS_LIFETIME_ON_BELT,
		plotIndex = plotIndex,
		claimed = false,
		tween = tween,
	}

	Net:FireAllClients("BossSpawnedOnBelt", {
		plotIndex = plotIndex,
		instanceId = instanceId,
		bossId = rolled.def.id,
		rarity = rolled.rarity,
		mutation = rolled.mutation,
		incomePerSec = income,
	})

	-- Schedule auto-despawn (if not claimed by then)
	task.delay(Constants.Conveyor.BOSS_LIFETIME_ON_BELT, function()
		local cur = ConveyorService._belts[plotIndex] and ConveyorService._belts[plotIndex][instanceId]
		if cur and not cur.claimed then
			despawnBelt(plotIndex, instanceId, "expired")
		end
	end)
end

local function spawnLoop()
	while true do
		task.wait(0.5)
		local now = os.clock()
		for plotIdx = 1, Constants.Plot.MAX_PLOTS do
			local owner = PlotService:GetOwner(plotIdx)
			if owner then
				local last = ConveyorService._spawnTimers[plotIdx] or 0
				local rate = ConveyorService._spawnRateProvider(owner) -- multiplier
				rate = math.max(rate, 0.1)
				local interval =
					math.max(Constants.Conveyor.SPAWN_INTERVAL_BASE / rate, Constants.Conveyor.SPAWN_INTERVAL_MIN)
				if now - last >= interval then
					ConveyorService._spawnTimers[plotIdx] = now
					task.spawn(spawnOnBelt, plotIdx)
				end
			else
				ConveyorService._spawnTimers[plotIdx] = now -- reset so a new owner doesn't get insta-spawn
			end
		end
	end
end

local function inClaimZone(player: Player, plotIndex: number): boolean
	local rig = WorldService:GetPlot(plotIndex)
	if not rig then
		return false
	end
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return false
	end
	local zone = rig.claimZone
	local rel = zone.CFrame:PointToObjectSpace((hrp :: BasePart).Position)
	local s = zone.Size / 2 + Vector3.new(2, 4, 2) -- slight tolerance
	return math.abs(rel.X) <= s.X and math.abs(rel.Y) <= s.Y and math.abs(rel.Z) <= s.Z
end

function ConveyorService:_handleClaim(player: Player, instanceId: string)
	local plotIdx = PlotService:GetPlotIndex(player)
	if not plotIdx then
		return
	end
	local belt = self._belts[plotIdx]
	if not belt then
		return
	end
	local entry = belt[instanceId]
	if not entry or entry.claimed then
		return
	end
	if not inClaimZone(player, plotIdx) then
		Net:FireClient("NotifyClient", player, {
			kind = "warning",
			text = "Stand on the yellow strip to claim bosses!",
			color = Color3.fromRGB(255, 200, 60),
			duration = 2.0,
		})
		return
	end

	entry.claimed = true
	if entry.tween then
		entry.tween:Cancel()
	end
	-- Remove from belt
	belt[instanceId] = nil
	if entry.model then
		entry.model:Destroy()
	end
	Net:FireAllClients("BossClaimedFromBelt", {
		plotIndex = plotIdx,
		instanceId = instanceId,
		bossId = entry.bossId,
		rarity = entry.rarity,
		mutation = entry.mutation,
		by = player.UserId,
	})

	-- Place into player's plot (allocates a new slot)
	local ok, err = PlotService:PlaceBoss(player, instanceId, entry.bossId, entry.rarity, entry.mutation, false)
	if not ok then
		-- Inventory could not place (e.g., full plot) — fall back to inventory only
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
		Net:FireClient("NotifyClient", player, {
			kind = "info",
			text = `{err or "Plot full"} — boss saved to inventory.`,
			color = Color3.fromRGB(255, 200, 60),
			duration = 3.5,
		})
	end
end

function ConveyorService:Start()
	-- Init belt tables
	for i = 1, Constants.Plot.MAX_PLOTS do
		self._belts[i] = {}
		self._spawnTimers[i] = 0
	end

	-- Spawn loop
	task.spawn(spawnLoop)

	-- Handle remote
	Net:LimitEvent("RequestClaimBoss", 6)
	Net:OnEvent("RequestClaimBoss", function(player, instanceId)
		if type(instanceId) ~= "string" then
			return
		end
		ConveyorService:_handleClaim(player, instanceId)
	end)

	-- Wipe a plot's belt when ownership changes
	PlotService.PlotFreed:Connect(function(plotIndex)
		local belt = self._belts[plotIndex]
		if belt then
			for id in pairs(belt) do
				despawnBelt(plotIndex, id, "owner-left")
			end
		end
	end)
end

function ConveyorService:GetBelt(plotIndex: number): { [string]: BeltBoss }
	return self._belts[plotIndex] or {}
end

return ConveyorService
