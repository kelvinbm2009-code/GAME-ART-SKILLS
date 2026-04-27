--!strict
--[[
	Server bootstrap for "Steal a Boss".

	Order matters:
		1. DataService     (profile loading)
		2. WorldService    (build plots / lobby)
		3. PlotService     (assign plots, place bosses)
		4. ConveyorService (spawn loop on belts)
		5. EconomyService  (cash tick, sell)
		6. StealService    (steal interactions)
		7. RebirthService
		8. GamepassService (wires multiplier providers into Economy/Conveyor/Steal)
		9. EventService    (further composes multipliers on top of Gamepass)
		10. CodesService
		11. LeaderboardService
		12. AntiExploit
		13. PlayerService  (leaderstats + final profile push)

	Touching order: GamepassService MUST run before EventService so that EventService
	can wrap GamepassService's multiplier providers (it composes on top of them).
]]

local Services = script:WaitForChild("Services")

local DataService = require(Services:WaitForChild("DataService"))
local WorldService = require(Services:WaitForChild("WorldService"))
local PlotService = require(Services:WaitForChild("PlotService"))
local ConveyorService = require(Services:WaitForChild("ConveyorService"))
local EconomyService = require(Services:WaitForChild("EconomyService"))
local StealService = require(Services:WaitForChild("StealService"))
local RebirthService = require(Services:WaitForChild("RebirthService"))
local GamepassService = require(Services:WaitForChild("GamepassService"))
local EventService = require(Services:WaitForChild("EventService"))
local CodesService = require(Services:WaitForChild("CodesService"))
local LeaderboardService = require(Services:WaitForChild("LeaderboardService"))
local AntiExploit = require(Services:WaitForChild("AntiExploit"))
local PlayerService = require(Services:WaitForChild("PlayerService"))

local function safeStart(name: string, svc: { Start: (any) -> () })
	local ok, err = pcall(function()
		svc:Start()
	end)
	if not ok then
		warn(string.format("[Server] %s:Start() failed: %s", name, tostring(err)))
	else
		print(`[Server] {name} started`)
	end
end

print("[StealABoss] Server boot…")

safeStart("DataService", DataService)
safeStart("WorldService", WorldService)
safeStart("PlotService", PlotService)
safeStart("ConveyorService", ConveyorService)
safeStart("EconomyService", EconomyService)
safeStart("StealService", StealService)
safeStart("RebirthService", RebirthService)
safeStart("GamepassService", GamepassService)
safeStart("EventService", EventService)
safeStart("CodesService", CodesService)
safeStart("LeaderboardService", LeaderboardService)
safeStart("AntiExploit", AntiExploit)
safeStart("PlayerService", PlayerService)

print("[StealABoss] Server boot complete.")
