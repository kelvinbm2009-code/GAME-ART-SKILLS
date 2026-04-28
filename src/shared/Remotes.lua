--!strict
--[[
	Remotes — Centralised remote object factory.

	Both server and client require this module. The server creates the RemoteEvents/Functions
	on first require, and the client waits for them to exist. Add new remotes by appending
	to the EVENTS or FUNCTIONS arrays below.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local IS_SERVER = RunService:IsServer()

local EVENTS = {
	-- Combat
	"M1Hit", -- client → server: chain index, target list
	"SkillRequest", -- client → server: skill key
	"SkillFired", -- server → all clients: VFX/SFX broadcast
	"DamageDealt", -- server → owner client: floating numbers
	"Ragdolled", -- server → all clients: ragdoll character
	"BlockState", -- client → server: { blocking = bool }
	"BlockFeedback", -- server → involved clients: { kind = "blocked"|"parry"|"guardBreak", position }
	"DashRequest", -- client → server: { dir = Vector3 }
	"DashPerformed", -- server → all clients: { caster, origin, dir, duration }
	"Stunned", -- server → all clients: { character, duration }

	-- State
	"ProfileLoaded", -- server → owner: full profile snapshot
	"ProfileUpdated", -- server → owner: partial diff
	"FruitEquipRequest", -- client → server
	"FruitEquipResult", -- server → client

	-- Quests / Economy
	"QuestStartRequest",
	"QuestProgress",
	"QuestCompleted",
	"ShopBuyRequest",
	"ShopBuyResult",

	-- World
	"NotifyClient", -- server → client: { kind, text, duration, color }
	"PlayMusic", -- server → client
	"CameraShake", -- server → client

	-- QoL
	"SettingsChanged", -- client → server
	"KeybindsChanged", -- client → server
	"Chat", -- bidirectional
}

local FUNCTIONS = {
	"GetProfile", -- client → server (one-time at join)
	"GetServerInfo", -- meta info
	"PurchaseDevProduct", -- internal proxy for receipts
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
