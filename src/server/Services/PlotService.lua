--!strict
--[[
	PlotService — Assigns plots to players and tracks placed bosses per plot.

	Source of truth for:
		- player ↔ plot assignment
		- "placed bosses" on each plot (the ones generating income)
		- the live model instance for each placed boss

	Conveyor-belt entities (un-claimed bosses) live in ConveyorService.

	On player join: the first free plot is assigned. On leave: their bosses are
	saved to their profile (already living in DataService.profile.owned), and the
	plot is freed for someone else.

	When a player rejoins, their owned bosses are re-instantiated from the profile.
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Net = require(Shared:WaitForChild("Net"))
local Signal = require(Shared:WaitForChild("Signal"))
local BossesConfig = require(Shared:WaitForChild("Configs"):WaitForChild("Bosses"))
local Rarities = require(Shared.Configs:WaitForChild("Rarities"))
local Mutations = require(Shared.Configs:WaitForChild("Mutations"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local WorldService = require(script.Parent:WaitForChild("WorldService"))
local BossSpawner = require(script.Parent:WaitForChild("BossSpawner"))

export type PlacedBoss = {
	instanceId: string,
	bossId: string,
	rarity: Rarities.RarityKey,
	mutation: Mutations.MutationKey,
	slotIndex: number,
	model: Model,
	placedAt: number,
}

local PlotService = {}
PlotService._plotOwner = {} :: { [number]: Player } -- plotIndex → Player
PlotService._playerPlot = {} :: { [Player]: number } -- Player → plotIndex
PlotService._placed = {} :: { [number]: { [string]: PlacedBoss } } -- plotIndex → { instanceId → entry }

PlotService.PlotAssigned = Signal.new() -- (player, plotIndex)
PlotService.PlotFreed = Signal.new() -- (plotIndex, formerOwner)
PlotService.BossPlaced = Signal.new() -- (player, placed)
PlotService.BossRemoved = Signal.new() -- (player, instanceId)

local function freePlotIndex(): number?
	for i = 1, Constants.Plot.MAX_PLOTS do
		if not PlotService._plotOwner[i] then
			return i
		end
	end
	return nil
end

function PlotService:GetPlotIndex(player: Player): number?
	return self._playerPlot[player]
end

function PlotService:GetOwner(plotIndex: number): Player?
	return self._plotOwner[plotIndex]
end

function PlotService:GetPlaced(plotIndex: number): { [string]: PlacedBoss }
	return self._placed[plotIndex] or {}
end

local function buildPlacedModel(
	owner: Player,
	plotRig: WorldService.PlotRig,
	slotIndex: number,
	instanceId: string,
	bossId: string,
	rarity: Rarities.RarityKey,
	mutation: Mutations.MutationKey,
	incomePerSec: number
): Model
	local def = assert(BossesConfig.get(bossId), `Unknown bossId: {bossId}`)
	local model = BossSpawner.buildModel(def, rarity, mutation, incomePerSec, instanceId)
	model:SetAttribute("OwnerUserId", owner.UserId)
	model:SetAttribute("PlotIndex", plotRig.index)
	model:SetAttribute("SlotIndex", slotIndex)
	model:SetAttribute("OnBelt", false)

	local slotAtt = plotRig.podiumSlots[slotIndex]
	assert(slotAtt, `Plot {plotRig.index} missing slot {slotIndex}`)
	local worldPos = plotRig.floor.CFrame * CFrame.new(slotAtt.Position) * CFrame.new(0, def.size.Y / 2 + 0.5, 0)
	model:PivotTo(worldPos)
	model.Parent = Workspace:WaitForChild("LiveBosses")
	return model
end

function PlotService:_findFreeSlot(plotIndex: number, gamepassExtraSlots: number?): number?
	local placed = self._placed[plotIndex]
	if not placed then
		return 1
	end
	local maxSlots = Constants.Plot.PODIUM_SLOTS + (gamepassExtraSlots or 0)
	maxSlots = math.min(maxSlots, Constants.Plot.PODIUM_SLOTS) -- visual cap (real rigs only have these many)
	for i = 1, maxSlots do
		local taken = false
		for _, p in pairs(placed) do
			if p.slotIndex == i then
				taken = true
				break
			end
		end
		if not taken then
			return i
		end
	end
	return nil
end

local function notify(player: Player, kind: string, text: string, color: Color3?, duration: number?)
	Net:FireClient("NotifyClient", player, {
		kind = kind,
		text = text,
		color = color or Color3.fromRGB(255, 255, 255),
		duration = duration or Constants.UI.NOTIFICATION_DURATION,
	})
end

function PlotService:PlaceBoss(
	player: Player,
	instanceId: string,
	bossId: string,
	rarity: Rarities.RarityKey,
	mutation: Mutations.MutationKey,
	fromInventory: boolean
): (boolean, string?)
	local plotIndex = self._playerPlot[player]
	if not plotIndex then
		return false, "no plot"
	end
	local plotRig = WorldService:GetPlot(plotIndex)
	if not plotRig then
		return false, "rig missing"
	end

	local slotIndex = self:_findFreeSlot(plotIndex)
	if not slotIndex then
		notify(player, "warning", "Your plot is full! Sell or rebirth.", Color3.fromRGB(255, 200, 60))
		return false, "plot full"
	end

	local profile = DataService:Get(player)
	if not profile then
		return false, "no profile"
	end

	-- Compute income with rebirth bonus
	local def = BossesConfig.get(bossId)
	if not def then
		return false, "unknown boss"
	end
	local income = BossSpawner.computeIncome(def, rarity, mutation, profile.rebirths, 1)

	local model = buildPlacedModel(player, plotRig, slotIndex, instanceId, bossId, rarity, mutation, income)
	model:SetAttribute("PlacedAt", os.time())

	self._placed[plotIndex] = self._placed[plotIndex] or {}
	self._placed[plotIndex][instanceId] = {
		instanceId = instanceId,
		bossId = bossId,
		rarity = rarity,
		mutation = mutation,
		slotIndex = slotIndex,
		model = model,
		placedAt = os.time(),
	}

	-- Persist into profile
	if fromInventory then
		for _, owned in ipairs(profile.owned) do
			if owned.instanceId == instanceId then
				owned.slotIndex = slotIndex
				break
			end
		end
	else
		table.insert(profile.owned, {
			instanceId = instanceId,
			bossId = bossId,
			rarity = rarity,
			mutation = mutation,
			slotIndex = slotIndex,
			acquiredAt = os.time(),
		})
		-- track best rarity
		local order = Rarities.Order
		local function rank(k: string)
			for i, v in ipairs(order) do
				if v == k then
					return i
				end
			end
			return 0
		end
		if rank(rarity) > rank(profile.bestBossRarity or "Common") then
			profile.bestBossRarity = rarity
		end
	end

	-- Update sign
	local cnt = 0
	for _ in pairs(self._placed[plotIndex]) do
		cnt += 1
	end
	plotRig.signLabel.Text = string.format("%s\n[%d/%d bosses]", player.DisplayName, cnt, Constants.Plot.PODIUM_SLOTS)

	-- Replicate
	Net:FireAllClients("BossPlaced", {
		plotIndex = plotIndex,
		slotIndex = slotIndex,
		instanceId = instanceId,
		bossId = bossId,
		rarity = rarity,
		mutation = mutation,
		ownerUserId = player.UserId,
		incomePerSec = income,
	})
	self.BossPlaced:Fire(player, self._placed[plotIndex][instanceId])
	return true
end

function PlotService:RemoveBossFromPlot(plotIndex: number, instanceId: string): PlacedBoss?
	local placed = self._placed[plotIndex]
	if not placed then
		return nil
	end
	local entry = placed[instanceId]
	if not entry then
		return nil
	end
	placed[instanceId] = nil
	if entry.model then
		entry.model:Destroy()
	end
	-- update sign if owner present
	local owner = self._plotOwner[plotIndex]
	local plotRig = WorldService:GetPlot(plotIndex)
	if owner and plotRig then
		local cnt = 0
		for _ in pairs(placed) do
			cnt += 1
		end
		plotRig.signLabel.Text =
			string.format("%s\n[%d/%d bosses]", owner.DisplayName, cnt, Constants.Plot.PODIUM_SLOTS)
	end
	if owner then
		self.BossRemoved:Fire(owner, instanceId)
	end
	return entry
end

local function pivotTeleport(character: Model, cframe: CFrame)
	local hrp = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if hrp then
		hrp.CFrame = cframe
		hrp.AssemblyLinearVelocity = Vector3.zero
		return
	end
	character:PivotTo(cframe)
end

function PlotService:_assign(player: Player)
	local idx = freePlotIndex()
	if not idx then
		notify(player, "warning", "No plots available! Server is full.", Color3.fromRGB(255, 100, 100))
		return
	end
	self._plotOwner[idx] = player
	self._playerPlot[player] = idx
	self._placed[idx] = self._placed[idx] or {}

	local plotRig = WorldService:GetPlot(idx)
	if plotRig then
		plotRig.signLabel.Text = `{player.DisplayName}\n[ Empty ]`
	end

	-- Push assignment to client (and a teleport CFrame)
	local spawnCF = if plotRig then plotRig.floor.CFrame * CFrame.new(8, 5, 0) else CFrame.new(0, 5, 0)
	Net:FireClient("PlotAssigned", player, {
		plotIndex = idx,
		spawnCFrame = spawnCF,
	})
	self.PlotAssigned:Fire(player, idx)

	-- Re-instantiate any owned bosses that were placed previously
	local profile = DataService:Get(player)
	if profile then
		for _, owned in ipairs(profile.owned) do
			if owned.slotIndex then
				-- guard against stale slot indices outside current cap
				if owned.slotIndex > Constants.Plot.PODIUM_SLOTS then
					owned.slotIndex = nil
				else
					self:PlaceBoss(player, owned.instanceId, owned.bossId, owned.rarity, owned.mutation, true)
				end
			end
		end
	end

	-- Teleport the character (if spawned) to the plot
	task.defer(function()
		if player.Character and player.Character.PrimaryPart then
			pivotTeleport(player.Character, spawnCF)
		end
	end)
end

function PlotService:_release(player: Player)
	local idx = self._playerPlot[player]
	if not idx then
		return
	end
	-- Despawn placed bosses (data persists in profile)
	if self._placed[idx] then
		for _, entry in pairs(self._placed[idx]) do
			if entry.model then
				entry.model:Destroy()
			end
		end
		self._placed[idx] = nil
	end
	self._playerPlot[player] = nil
	self._plotOwner[idx] = nil

	local plotRig = WorldService:GetPlot(idx)
	if plotRig then
		plotRig.signLabel.Text = `Plot {idx}\n[ Empty ]`
	end
	self.PlotFreed:Fire(idx, player)
end

function PlotService:GetClaimZonePart(plotIndex: number): BasePart?
	local plotRig = WorldService:GetPlot(plotIndex)
	return plotRig and plotRig.claimZone or nil
end

-- Helper used by StealService to move a boss model across plots after a steal
function PlotService:_stealMove(_thief: Player, fromPlot: number, instanceId: string): PlacedBoss?
	local entry = self._placed[fromPlot] and self._placed[fromPlot][instanceId]
	if not entry then
		return nil
	end
	-- Remove from victim's plot data (model lives on)
	self._placed[fromPlot][instanceId] = nil
	-- Update victim's profile
	local victim = self._plotOwner[fromPlot]
	if victim then
		local profile = DataService:Get(victim)
		if profile then
			for i = #profile.owned, 1, -1 do
				if profile.owned[i].instanceId == instanceId then
					table.remove(profile.owned, i)
					break
				end
			end
		end
		-- Update victim's sign
		local plotRig = WorldService:GetPlot(fromPlot)
		if plotRig then
			local cnt = 0
			for _ in pairs(self._placed[fromPlot]) do
				cnt += 1
			end
			plotRig.signLabel.Text =
				string.format("%s\n[%d/%d bosses]", victim.DisplayName, cnt, Constants.Plot.PODIUM_SLOTS)
		end
	end
	return entry
end

function PlotService:Start()
	Players.PlayerAdded:Connect(function(player)
		-- Wait for profile to load before assigning the plot
		task.spawn(function()
			while not DataService:Get(player) and player.Parent do
				task.wait(0.1)
			end
			if player.Parent then
				self:_assign(player)
			end
		end)
	end)
	for _, plr in ipairs(Players:GetPlayers()) do
		task.spawn(function()
			while not DataService:Get(plr) and plr.Parent do
				task.wait(0.1)
			end
			if plr.Parent then
				self:_assign(plr)
			end
		end)
	end
	Players.PlayerRemoving:Connect(function(player)
		self:_release(player)
	end)
end

return PlotService
