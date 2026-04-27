--!strict
--[[
	Remotes — Centralised remote object factory for "Steal a Boss".

	Both server and client require this module. The server creates the RemoteEvents/Functions
	on first require, and the client waits for them to exist.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local IS_SERVER = RunService:IsServer()

local EVENTS = {
	-- Profile / state replication
	"ProfileLoaded", -- server → owner: full profile snapshot
	"ProfileUpdated", -- server → owner: partial diff (cash, gems, rebirths, owned)

	-- World / plots
	"PlotAssigned", -- server → owner: plot index + spawn cframe
	"BossSpawnedOnBelt", -- server → all: { plotIndex, bossId, instanceId, rarity, mutation }
	"BossClaimedFromBelt", -- server → all: { plotIndex, instanceId, by }
	"BossPlaced", -- server → all: { plotIndex, slotIndex, instanceId, ... }
	"BossSold", -- server → owner: { instanceId, refund }
	"BossStolen", -- server → all: { from, by, instanceId, bossId }
	"BossDespawned", -- server → all: { plotIndex, instanceId } (fell off belt)

	-- Client → server actions
	"RequestClaimBoss", -- args: instanceId
	"RequestSellBoss", -- args: instanceId
	"RequestStartSteal", -- args: instanceId (begin holding E on someone's plot boss)
	"RequestCancelSteal",
	"RequestPlaceBoss", -- args: instanceId, slotIndex
	"RequestRebirth",
	"RequestRedeemCode", -- args: code string

	-- UI / feedback
	"NotifyClient", -- server → client: { kind, text, color, duration }
	"BroadcastFeed", -- server → all: feed entries (steals, big sales)
	"PlayEffect", -- server → all: { kind, position, ... }

	-- Gamepass / DevProducts
	"GamepassPurchased", -- server → owner
	"DevProductGranted", -- server → owner

	-- Events
	"EventStarted",
	"EventEnded",
	"EventState", -- snapshot of current event for late joiners

	-- Leaderboard
	"LeaderboardUpdated", -- server → all: top N per category
}

local FUNCTIONS = {
	"GetProfile", -- one-time at join
	"GetLeaderboard",
	"GetPublicState", -- snapshot of plots + bosses for late joiners
}

local function ensureFolder(parent: Instance, name: string, className: string): Instance
	local existing = parent:FindFirstChild(name)
	if existing then
		return existing
	end
	if IS_SERVER then
		local folder = Instance.new(className)
		folder.Name = name
		folder.Parent = parent
		return folder
	end
	return parent:WaitForChild(name)
end

local root = ensureFolder(ReplicatedStorage, "Net", "Folder")
local eventsFolder = ensureFolder(root, "Events", "Folder")
local functionsFolder = ensureFolder(root, "Functions", "Folder")

local function ensureRemote(folder: Instance, name: string, className: string)
	local existing = folder:FindFirstChild(name)
	if existing then
		return existing
	end
	if IS_SERVER then
		local r = Instance.new(className)
		r.Name = name
		r.Parent = folder
		return r
	end
	return folder:WaitForChild(name, 10) or error(`[Remotes] Missing remote: {name}`)
end

local Remotes = { Events = {}, Functions = {} }

for _, name in ipairs(EVENTS) do
	Remotes.Events[name] = ensureRemote(eventsFolder, name, "RemoteEvent")
end

for _, name in ipairs(FUNCTIONS) do
	Remotes.Functions[name] = ensureRemote(functionsFolder, name, "RemoteFunction")
end

return Remotes
