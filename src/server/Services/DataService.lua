--!strict
--[[
	DataService — Player profile DataStore with autosave and session locking.

	NOTE: This is an in-house implementation. For production we recommend
	`ProfileService` from loleris on the asset library — drop it into
	ReplicatedStorage and replace this module's internals with that. The
	public API surface (GetProfile / Update / Save) matches.
]]

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Util = require(Shared:WaitForChild("Util"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Signal = require(Shared:WaitForChild("Signal"))

local PROFILE_TEMPLATE = {
	version = 1,
	level = 1,
	xp = 0,
	beli = Constants.Economy.STARTING_BELI,
	currentAnime = nil :: string?,
	masteries = {} :: { [string]: number }, -- animeId → mastery 0..1000
	inventory = {} :: { [string]: number }, -- itemKey → count
	equipped = { main = nil, torso = nil, legs = nil, accessory = nil },
	quests = {} :: { [string]: { stage: number, progress: { [string]: number } } },
	settings = {
		masterVolume = 0.7,
		musicVolume = 0.6,
		sfxVolume = 0.9,
		graphicsQuality = "High",
		cameraShake = true,
		showDamageNumbers = true,
	},
	keybinds = {} :: { [string]: string },
	stats = { kills = 0, deaths = 0, bossKills = 0, playtime = 0 },
	lastSeen = 0,
}

local DataService = {}
DataService.__index = DataService

local store: DataStore = if RunService:IsStudio()
		and not (game.PlaceId > 0 and game:GetService("RunService"):IsRunning())
	then nil :: any
	else DataStoreService:GetDataStore(Constants.Data.PROFILE_STORE)

local profiles: { [Player]: { data: any, dirty: boolean, lockedAt: number } } = {}

DataService.ProfileLoaded = Signal.new()
DataService.ProfileSaved = Signal.new()

local function key(player: Player): string
	return `player_{player.UserId}`
end

local function migrate(profile: any)
	-- Future-proof: add new fields with defaults if missing.
	for k, v in pairs(PROFILE_TEMPLATE) do
		if profile[k] == nil then
			profile[k] = if type(v) == "table" then Util.deepCopy(v) else v
		end
	end
	if type(profile.settings) == "table" then
		for k, v in pairs(PROFILE_TEMPLATE.settings) do
			if profile.settings[k] == nil then
				profile.settings[k] = v
			end
		end
	end
	return profile
end

local function loadProfile(player: Player)
	local fresh = Util.deepCopy(PROFILE_TEMPLATE)
	if not store then
		profiles[player] = { data = fresh, dirty = false, lockedAt = os.time() }
		return profiles[player]
	end

	local ok, profile = Util.attempt(Constants.Data.SAVE_RETRY_ATTEMPTS, Constants.Data.SAVE_RETRY_DELAY, function()
		return store:UpdateAsync(key(player), function(old)
			local data = old or fresh
			data = migrate(data)
			-- Session locking
			if data.sessionId and data.sessionId ~= 0 and (os.time() - (data.sessionAt or 0)) < Constants.Data.SESSION_LOCK_DURATION then
				warn(`[DataService] Profile for {player.Name} is locked, waiting...`)
				return nil
			end
			data.sessionId = math.random(1, 1e9)
			data.sessionAt = os.time()
			data.lastSeen = os.time()
			return data
		end)
	end)

	if not ok or not profile then
		warn(`[DataService] Failed to load profile for {player.Name}, using fresh.`)
		profiles[player] = { data = fresh, dirty = false, lockedAt = os.time() }
		return profiles[player]
	end

	profiles[player] = { data = profile, dirty = false, lockedAt = os.time() }
	return profiles[player]
end

local function saveProfile(player: Player, releaseLock: boolean?): boolean
	local entry = profiles[player]
	if not entry then
		return false
	end
	if not store then
		entry.dirty = false
		return true
	end

	local ok, _ = Util.attempt(Constants.Data.SAVE_RETRY_ATTEMPTS, Constants.Data.SAVE_RETRY_DELAY, function()
		return store:UpdateAsync(key(player), function(_)
			local snapshot = Util.deepCopy(entry.data)
			if releaseLock then
				snapshot.sessionId = 0
				snapshot.sessionAt = 0
			end
			return snapshot
		end)
	end)

	entry.dirty = false
	if ok then
		DataService.ProfileSaved:Fire(player)
	else
		warn(`[DataService] Failed to save profile for {player.Name}.`)
	end
	return ok
end

function DataService:Init()
	Remotes.Functions.GetProfile.OnServerInvoke = function(player)
		local entry = profiles[player]
		if entry then
			return entry.data
		end
		return nil
	end

	Players.PlayerAdded:Connect(function(player)
		local entry = loadProfile(player)
		if entry then
			DataService.ProfileLoaded:Fire(player, entry.data)
			Remotes.Events.ProfileLoaded:FireClient(player, entry.data)
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		saveProfile(player, true)
		profiles[player] = nil
	end)

	game:BindToClose(function()
		for player in pairs(profiles) do
			task.spawn(saveProfile, player, true)
		end
		task.wait(2)
	end)
end

function DataService:Start()
	-- Autosave loop
	task.spawn(function()
		while true do
			task.wait(Constants.Data.AUTOSAVE_INTERVAL)
			for player, entry in pairs(profiles) do
				if entry.dirty then
					saveProfile(player, false)
				end
			end
		end
	end)
end

function DataService:GetProfile(player: Player)
	local entry = profiles[player]
	return entry and entry.data
end

function DataService:Update(player: Player, mutator: (profile: any) -> ())
	local entry = profiles[player]
	if not entry then
		return false
	end
	mutator(entry.data)
	entry.dirty = true
	-- Notify the owner client.
	Remotes.Events.ProfileUpdated:FireClient(player, entry.data)
	return true
end

function DataService:ForceSave(player: Player)
	return saveProfile(player, false)
end

return DataService
