--!strict
--[[
	EventService — Rotates limited-time events that buff the whole server.

	The active event applies multipliers (income, luck, spawn) which are returned
	via _eventMultipliers() and consumed by other providers (GamepassService
	currently composes them at query time via the active getter).

	Schedule: pick a random event from Rotation, run for `durationSec`, then
	enter cooldown of `cooldownSec`, repeat.
]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local EventsConfig = require(Shared:WaitForChild("Configs"):WaitForChild("Events"))

local EconomyService = require(script.Parent:WaitForChild("EconomyService"))
local ConveyorService = require(script.Parent:WaitForChild("ConveyorService"))

local EventService = {}
EventService._active = nil :: EventsConfig.EventDef?
EventService._activeUntil = 0
EventService._cooldownUntil = 0

function EventService:GetActive(): (EventsConfig.EventDef?, number?)
	if self._active and os.clock() < self._activeUntil then
		return self._active, self._activeUntil - os.clock()
	end
	return nil, nil
end

local function pickEvent(): EventsConfig.EventDef
	local choices = EventsConfig.Rotation
	local key = choices[math.random(1, #choices)]
	return EventsConfig.get(key) :: EventsConfig.EventDef
end

local function broadcastStarted(def: EventsConfig.EventDef, secsRemaining: number)
	Net:FireAllClients("EventStarted", {
		key = def.key,
		displayName = def.displayName,
		description = def.description,
		color = def.color,
		secsRemaining = secsRemaining,
	})
end

local function broadcastEnded(def: EventsConfig.EventDef)
	Net:FireAllClients("EventEnded", { key = def.key })
end

function EventService:Start()
	-- Wrap the providers set by GamepassService so they also fold in event multipliers.
	-- We do this by re-wrapping after a small delay so GamepassService has run.
	task.delay(2, function()
		local prevIncome = EconomyService._incomeMultiplierProvider
		EconomyService:SetIncomeMultiplierProvider(function(player)
			local base = prevIncome(player)
			local def = self._active
			if def and os.clock() < self._activeUntil and def.incomeMultiplier then
				base *= def.incomeMultiplier
			end
			return base
		end)
		local prevLuck = ConveyorService._luckProvider
		ConveyorService:SetLuckProvider(function(player)
			local base = prevLuck(player)
			local def = self._active
			if def and os.clock() < self._activeUntil and def.luckMultiplier then
				base *= def.luckMultiplier
			end
			return base
		end)
		local prevSpawn = ConveyorService._spawnRateProvider
		ConveyorService:SetSpawnRateProvider(function(player)
			local base = prevSpawn(player)
			local def = self._active
			if def and os.clock() < self._activeUntil and def.spawnRateBonus then
				base *= def.spawnRateBonus
			end
			return base
		end)
	end)

	task.spawn(function()
		while true do
			-- cooldown phase
			task.wait(60) -- give the server a minute before first event
			local def = pickEvent()
			self._active = def
			self._activeUntil = os.clock() + def.durationSec
			broadcastStarted(def, def.durationSec)
			-- duration
			while os.clock() < self._activeUntil do
				task.wait(1)
			end
			self._active = nil
			broadcastEnded(def)
			task.wait(def.cooldownSec)
		end
	end)

	-- Late-join state push for `EventState`: register an OnInvoke if remote function exists,
	-- but since we use only RemoteEvents here, fire a snapshot when player joins:
	game:GetService("Players").PlayerAdded:Connect(function(player)
		task.wait(3)
		if self._active and os.clock() < self._activeUntil then
			Net:FireClient("EventState", player, {
				key = self._active.key,
				displayName = self._active.displayName,
				description = self._active.description,
				color = self._active.color,
				secsRemaining = self._activeUntil - os.clock(),
			})
		end
	end)
end

return EventService
