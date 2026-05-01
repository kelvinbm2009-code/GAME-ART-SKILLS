--!strict
--[[
	AtmosphereService — Watches each player's character position and fires
	an AtmosphereChanged event whenever they enter or leave a battleground's
	bounding radius. The client's AtmosphereController then applies the
	biome's Lighting/Atmosphere/Sky locally.

	A player is "inside" a battleground when their HRP is within `size / 2 +
	HYSTERESIS_PADDING` studs of the arena's origin. Hysteresis prevents
	flicker at the boundary.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Battlegrounds = require(Shared:WaitForChild("Configs"):WaitForChild("Battlegrounds"))

local AtmosphereService = {}

local POLL_INTERVAL = 0.5
local HYSTERESIS_ENTER = -8 -- shrink by 8 studs to enter
local HYSTERESIS_LEAVE = 24 -- expand by 24 studs to leave (sticky)

local lastBiome: { [Player]: string? } = {}
local heartbeatConn: RBXScriptConnection?

local function getRoot(player: Player): BasePart?
	local char = player.Character
	if not char then
		return nil
	end
	return char:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function biomeAt(pos: Vector3, current: string?): string?
	for id, def in pairs(Battlegrounds) do
		local origin = def.origin :: CFrame
		local halfSize = (def.size or 200) / 2
		-- biomeAt returns def.theme (or id as fallback) below, so the stored
		-- `current` is the theme. Compare against the same value here so the
		-- hysteresis pad correctly applies once a player is inside.
		local key = def.theme or id
		local pad = current == key and HYSTERESIS_LEAVE or HYSTERESIS_ENTER
		local dx = pos.X - origin.Position.X
		local dz = pos.Z - origin.Position.Z
		local dist = math.sqrt(dx * dx + dz * dz)
		if dist <= halfSize + pad then
			return def.theme or id
		end
	end
	return nil
end

local function tick()
	for _, player in ipairs(Players:GetPlayers()) do
		local root = getRoot(player)
		if not root then
			continue
		end
		local current = lastBiome[player]
		local b = biomeAt(root.Position, current)
		if b ~= current then
			lastBiome[player] = b
			Net:FireClient("AtmosphereChanged", player, {
				biome = b,
				fadeSec = b == nil and 1.4 or 1.2,
			})
		end
	end
end

function AtmosphereService:Init(_deps: any)
	Players.PlayerRemoving:Connect(function(player)
		lastBiome[player] = nil
	end)

	-- Poll on a coarse interval to keep CPU cost negligible.
	local accumulator = 0
	heartbeatConn = RunService.Heartbeat:Connect(function(dt)
		accumulator += dt
		if accumulator >= POLL_INTERVAL then
			accumulator = 0
			tick()
		end
	end)
end

function AtmosphereService:Destroy()
	if heartbeatConn then
		heartbeatConn:Disconnect()
		heartbeatConn = nil
	end
end

return AtmosphereService
