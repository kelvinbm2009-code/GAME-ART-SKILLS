--!strict
--[[
	DataService — DataStore-backed profile load/save.

	Responsibilities
	  • Load a profile when a player joins, falling back to a fresh template
	  • Autosave every Constants.Data.AUTOSAVE_INTERVAL seconds
	  • Save on PlayerRemoving and BindToClose
	  • Rate-limit + retry on DataStore failures
	  • Expose the in-memory cache for other services
	  • Fire ProfileLoaded / ProfileChanged signals

	The profile schema is intentionally small (no live boss instances stored),
	so it stays well under the 4MB limit and is fast to round-trip.
]]

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Util = require(Shared:WaitForChild("Util"))
local Signal = require(Shared:WaitForChild("Signal"))

local store = DataStoreService:GetDataStore(Constants.Data.PROFILE_STORE)

export type Boost = {
	multiplier: number,
	expiresAt: number,
}

export type OwnedBoss = {
	instanceId: string,
	bossId: string,
	rarity: string,
	mutation: string,
	slotIndex: number?, -- placed on this slot, nil if in inventory
	acquiredAt: number,
}

export type Profile = {
	version: number,
	cash: number,
	gems: number,
	rebirths: number,
	totalEarned: number,
	owned: { OwnedBoss },
	gamepasses: { [string]: boolean },
	redeemedCodes: { [string]: boolean },
	boosts: { [string]: Boost },
	bestBossRarity: string,
	joinedAt: number,
	lastSavedAt: number,
	lastOnlineAt: number,
	settings: { music: number, sfx: number },
}

local function defaultProfile(): Profile
	return {
		version = 1,
		cash = Constants.Economy.STARTING_CASH,
		gems = Constants.Economy.STARTING_GEMS,
		rebirths = 0,
		totalEarned = 0,
		owned = {},
		gamepasses = {},
		redeemedCodes = {},
		boosts = {},
		bestBossRarity = "Common",
		joinedAt = os.time(),
		lastSavedAt = os.time(),
		lastOnlineAt = os.time(),
		settings = { music = 0.5, sfx = 0.7 },
	}
end

local DataService = {}
DataService._profiles = {} :: { [Player]: Profile }
DataService._loading = {} :: { [Player]: boolean }
DataService._lastSave = {} :: { [Player]: number }
DataService.ProfileLoaded = Signal.new()
DataService.ProfileChanged = Signal.new() -- (player, profile, partial)

local function profileKey(userId: number): string
	return "u_" .. tostring(userId)
end

local function migrate(raw: any): Profile
	-- Defensive: if any field missing, copy from default.
	local defaults = defaultProfile()
	if type(raw) ~= "table" then
		return defaults
	end
	for k, v in pairs(defaults) do
		if (raw :: any)[k] == nil then
			(raw :: any)[k] = if type(v) == "table" then Util.deepCopy(v) else v
		end
	end
	-- forward-compat: drop unknown root keys
	return raw :: Profile
end

function DataService:Get(player: Player): Profile?
	return self._profiles[player]
end

function DataService:GetOrLoad(player: Player): Profile
	if self._profiles[player] then
		return self._profiles[player]
	end
	-- Block until loaded (caller responsibility)
	while self._loading[player] do
		task.wait(0.05)
	end
	return self._profiles[player] or defaultProfile()
end

function DataService:_load(player: Player)
	if self._profiles[player] or self._loading[player] then
		return
	end
	self._loading[player] = true

	local key = profileKey(player.UserId)
	local ok, result = Util.attempt(Constants.Data.SAVE_RETRY_ATTEMPTS, Constants.Data.SAVE_RETRY_DELAY, function()
		return store:GetAsync(key)
	end)

	local profile: Profile
	if ok and result then
		profile = migrate(result)
	else
		if not ok then
			warn(`[DataService] Load failed for {player.Name}, using fresh profile: {tostring(result)}`)
		end
		profile = defaultProfile()
	end
	profile.lastOnlineAt = os.time()

	self._profiles[player] = profile
	self._loading[player] = nil
	self.ProfileLoaded:Fire(player, profile)
end

function DataService:Save(player: Player, force: boolean?): boolean
	local profile = self._profiles[player]
	if not profile then
		return false
	end
	-- throttle saves to once per 5 sec unless forced
	local now = os.clock()
	local last = self._lastSave[player] or 0
	if not force and now - last < 5 then
		return false
	end
	self._lastSave[player] = now

	profile.lastSavedAt = os.time()
	local key = profileKey(player.UserId)

	local ok, err = Util.attempt(Constants.Data.SAVE_RETRY_ATTEMPTS, Constants.Data.SAVE_RETRY_DELAY, function()
		return store:UpdateAsync(key, function()
			return profile
		end)
	end)

	if not ok then
		warn(`[DataService] Save failed for {player.Name}: {tostring(err)}`)
	end
	return ok
end

function DataService:Mutate(player: Player, fn: (Profile) -> ())
	local profile = self._profiles[player]
	if not profile then
		return
	end
	fn(profile)
	self.ProfileChanged:Fire(player, profile)
end

function DataService:_unload(player: Player)
	self:Save(player, true)
	self._profiles[player] = nil
	self._loading[player] = nil
	self._lastSave[player] = nil
end

function DataService:Start()
	Players.PlayerAdded:Connect(function(player)
		self:_load(player)
	end)
	for _, plr in ipairs(Players:GetPlayers()) do
		task.spawn(function()
			self:_load(plr)
		end)
	end

	Players.PlayerRemoving:Connect(function(player)
		self:_unload(player)
	end)

	-- Autosave loop
	task.spawn(function()
		while true do
			task.wait(Constants.Data.AUTOSAVE_INTERVAL)
			for player in pairs(self._profiles) do
				task.spawn(function()
					self:Save(player, false)
				end)
			end
		end
	end)

	-- BindToClose: save everyone before the server shuts down
	game:BindToClose(function()
		if RunService:IsStudio() then
			return
		end
		local pending = {}
		for player in pairs(self._profiles) do
			table.insert(pending, player)
		end
		local n = #pending
		if n == 0 then
			return
		end
		local done = 0
		for _, player in ipairs(pending) do
			task.spawn(function()
				self:Save(player, true)
				done += 1
			end)
		end
		while done < n do
			task.wait(0.1)
		end
	end)
end

return DataService
