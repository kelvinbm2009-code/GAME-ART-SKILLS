--!strict
--[[
	Server bootstrap.

	Loads all services in dependency order and starts them. Each service exposes:
		.Init(deps)  - synchronous wiring
		.Start()     - kicks off long-running coroutines (optional)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Services = script:WaitForChild("Services")

-- Force-require Net and Remotes early so RemoteEvents exist before clients spawn.
require(Shared:WaitForChild("Remotes"))
require(Shared:WaitForChild("Net"))

local function loadService(name: string)
	local module = Services:FindFirstChild(name)
	assert(module, `[Server] Missing service module: {name}`)
	local ok, result = pcall(require, module)
	if not ok then
		error(`[Server] Failed to require {name}: {result}`)
	end
	return result
end

-- Load order matters: data → combat-deps → consumers.
local DataService = loadService("DataService")
local PlayerService = loadService("PlayerService")
local EconomyService = loadService("EconomyService")
local CombatService = loadService("CombatService")
local FruitService = loadService("FruitService")
local MobService = loadService("MobService")
local QuestService = loadService("QuestService")
local WorldService = loadService("WorldService")
local BattlegroundService = loadService("BattlegroundService")
local AtmosphereService = loadService("AtmosphereService")
local AntiExploit = loadService("AntiExploit")

local services = {
	DataService = DataService,
	PlayerService = PlayerService,
	EconomyService = EconomyService,
	CombatService = CombatService,
	FruitService = FruitService,
	MobService = MobService,
	QuestService = QuestService,
	WorldService = WorldService,
	BattlegroundService = BattlegroundService,
	AtmosphereService = AtmosphereService,
	AntiExploit = AntiExploit,
}

-- Initialize.
for name, svc in pairs(services) do
	if svc.Init then
		local ok, err = pcall(svc.Init, svc, services)
		if not ok then
			warn(`[Server] {name}:Init failed: {err}`)
		end
	end
end

-- Start.
for name, svc in pairs(services) do
	if svc.Start then
		task.spawn(function()
			local ok, err = pcall(svc.Start, svc)
			if not ok then
				warn(`[Server] {name}:Start failed: {err}`)
			end
		end)
	end
end

print("[MortalGGG57] Server services initialised.")
