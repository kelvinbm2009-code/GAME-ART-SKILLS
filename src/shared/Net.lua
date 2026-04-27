--!strict
--[[
	Net — Lightweight wrapper around Remotes with built-in rate limiting.

	Usage on server:
		Net:OnEvent("RequestClaimBoss", function(player, instanceId) ... end)
		Net:LimitEvent("RequestClaimBoss", 8) -- 8 calls/sec/player

	Usage on client:
		Net:FireServer("RequestClaimBoss", instanceId)
		Net:OnEvent("ProfileUpdated", function(payload) ... end)
]]

local Remotes = require(script.Parent.Remotes)
local RunService = game:GetService("RunService")

local IS_SERVER = RunService:IsServer()

local Net = {}
Net._limits = {} :: { [string]: number }
Net._counters = {} :: { [string]: { [Player]: { count: number, windowStart: number } } }

local function getEvent(name: string): RemoteEvent
	local ev = Remotes.Events[name]
	assert(ev, `[Net] Unknown event: {name}`)
	return ev
end

local function getFunction(name: string): RemoteFunction
	local fn = Remotes.Functions[name]
	assert(fn, `[Net] Unknown function: {name}`)
	return fn
end

function Net:LimitEvent(name: string, perSec: number)
	assert(IS_SERVER, "Net:LimitEvent is server-only")
	self._limits[name] = perSec
	self._counters[name] = {}
end

local function passesLimit(name: string, player: Player): boolean
	local limit = Net._limits[name]
	if not limit then
		return true
	end
	local bucket = Net._counters[name][player]
	local now = os.clock()
	if not bucket or now - bucket.windowStart >= 1 then
		Net._counters[name][player] = { count = 1, windowStart = now }
		return true
	end
	bucket.count += 1
	return bucket.count <= limit
end

function Net:OnEvent(name: string, handler: (...any) -> ())
	local ev = getEvent(name)
	if IS_SERVER then
		return ev.OnServerEvent:Connect(function(player: Player, ...)
			if not passesLimit(name, player) then
				return
			end
			local args = table.pack(...)
			task.spawn(function()
				local ok, err = pcall(handler, player, table.unpack(args, 1, args.n))
				if not ok then
					warn(`[Net] Handler {name} errored: {err}`)
				end
			end)
		end)
	else
		return ev.OnClientEvent:Connect(function(...)
			local args = table.pack(...)
			task.spawn(function()
				local ok, err = pcall(handler, table.unpack(args, 1, args.n))
				if not ok then
					warn(`[Net] Handler {name} errored: {err}`)
				end
			end)
		end)
	end
end

function Net:FireServer(name: string, ...)
	assert(not IS_SERVER, "Use FireClient on the server")
	getEvent(name):FireServer(...)
end

function Net:FireClient(name: string, player: Player, ...)
	assert(IS_SERVER, "Use FireServer on the client")
	getEvent(name):FireClient(player, ...)
end

function Net:FireAllClients(name: string, ...)
	assert(IS_SERVER, "Server-only")
	getEvent(name):FireAllClients(...)
end

function Net:FireOtherClients(name: string, except: Player, ...)
	assert(IS_SERVER, "Server-only")
	for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
		if plr ~= except then
			getEvent(name):FireClient(plr, ...)
		end
	end
end

function Net:OnInvoke(name: string, handler: (...any) -> ...any)
	local fn = getFunction(name)
	if IS_SERVER then
		fn.OnServerInvoke = function(player: Player, ...)
			return handler(player, ...)
		end
	else
		fn.OnClientInvoke = handler
	end
end

function Net:Invoke(name: string, ...)
	assert(not IS_SERVER, "Use the server's Invoke equivalents directly")
	return getFunction(name):InvokeServer(...)
end

return Net
