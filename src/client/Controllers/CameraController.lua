--!strict
--[[
	CameraController — Camera shake, FOV pulse, hit-stop, slow-mo, directional
	kick. All effects are local to the player; remote players' camera is not
	affected by their actions, only by their own SkillFired payloads relevant
	to the local player.

	Trauma model: `trauma` is a 0..1 scalar that decays linearly. Per-frame
	we offset the camera by an angle proportional to `trauma * trauma`, which
	gives a quick punchy shake that tapers off.

	HitStop: temporarily sets Workspace.Gravity to 0 and freezes the local
	character via WalkSpeed/JumpPower. Server-side state is unaffected; this
	is purely a client-side juice effect.

	SlowMo: sets RunService time scale via Workspace.Gravity tricks isn't
	possible from the client, so we approximate by lerping the camera toward
	a focal point with reduced shake decay during the slow-mo window. Roblox
	doesn't expose true client-side time scaling.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))

local CameraController = {}

local localPlayer = Players.LocalPlayer
local camera = Workspace.CurrentCamera
local connection: RBXScriptConnection?

-- Trauma + decay (Mark Brown / Squirrel Eiserloh shake model).
-- BASE_TRAUMA_DECAY is the canonical default; SlowMo lowers `traumaDecay` for
-- a window and a slowMoToken ensures only the latest SlowMo's restore fires,
-- so overlapping calls don't ratchet the value down permanently.
local BASE_TRAUMA_DECAY = 1.6
local trauma = 0
local traumaDecay = BASE_TRAUMA_DECAY
local slowMoToken = 0

-- Directional kick: a transient CFrame offset that decays separately from
-- the random shake. Used for "punch back from impact" effects.
local kickOffset = CFrame.new()
local kickDecay = 8

-- FOV pulse: smoothly tween FOV up/down to telegraph speed/power.
-- `originalFOV` is captured once at Init and never changes; FOVPulse always
-- restores back to it so overlapping pulses don't ratchet the camera FOV.
-- `pulseToken` increments on every pulse so only the most recent pulse's
-- release callback applies the restore tween.
local originalFOV = 70
local pulseToken = 0

-- Hit-stop window: when > 0, freeze the local character. We snapshot the
-- pre-stop WalkSpeed/JumpPower in `savedWalk`/`savedJump` exactly once
-- (when entering a fresh stop) so overlapping HitStop calls can't capture
-- the already-zeroed values and lose the player's real movement state.
local hitStopUntil = 0
local savedWalk: number? = nil
local savedJump: number? = nil

local function update(dt: number)
	camera = Workspace.CurrentCamera

	trauma = math.max(0, trauma - dt * traumaDecay)
	local shake = CFrame.new()
	if trauma > 0 then
		local intensity = trauma * trauma
		shake = CFrame.Angles(
			math.rad((math.random() - 0.5) * 4 * intensity),
			math.rad((math.random() - 0.5) * 4 * intensity),
			math.rad((math.random() - 0.5) * 2 * intensity)
		)
	end

	-- Decay the directional kick toward identity.
	local r = math.exp(-dt * kickDecay)
	kickOffset = kickOffset:Lerp(CFrame.new(), 1 - r)

	-- kickOffset is a pure rotation (built from CFrame.fromAxisAngle), so we
	-- compare CFrames directly rather than checking Position magnitude.
	if shake ~= CFrame.new() or kickOffset ~= CFrame.new() then
		camera.CFrame = camera.CFrame * kickOffset * shake
	end
end

local function applyHitStop()
	local char = localPlayer.Character
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	-- Only snapshot the player's real WalkSpeed/JumpPower the first time we
	-- enter a hit-stop window. Subsequent overlapping HitStop calls reuse
	-- the saved values so we don't capture the already-zeroed state.
	if savedWalk == nil then
		savedWalk = hum.WalkSpeed
		savedJump = hum.JumpPower
	end
	hum.WalkSpeed = 0
	hum.JumpPower = 0
	local untilT = hitStopUntil
	task.delay(untilT - os.clock(), function()
		-- Only restore once the latest hit-stop window has fully elapsed.
		if os.clock() >= hitStopUntil and hum.Parent then
			local w = savedWalk
			local j = savedJump
			hum.WalkSpeed = (w and w > 0) and w or 16
			hum.JumpPower = (j and j > 0) and j or 50
			savedWalk = nil
			savedJump = nil
		end
	end)
end

function CameraController:Init()
	camera = Workspace.CurrentCamera
	originalFOV = camera.FieldOfView
	connection = RunService.RenderStepped:Connect(update)

	Net:OnEvent("CameraShake", function(amount, _duration)
		self:Shake(amount or 0.5, 1)
	end)
end

-- Trauma-based random shake. `amount` is a 0..1 contribution to the trauma
-- pool; multiple Shake calls stack and clamp at 1.
function CameraController:Shake(amount: number, scale: number?)
	trauma = math.min(1.0, trauma + amount * (scale or 1))
end

-- Push the camera in a specific world direction, decaying back over ~0.4s.
-- `magnitude` is in studs of CFrame translation.
function CameraController:Kick(direction: Vector3, magnitude: number)
	local d = direction.Magnitude > 0 and direction.Unit or Vector3.new(0, 0, -1)
	-- Convert world direction into a small camera-local rotation: tilt the
	-- camera toward `d` by ~5° per stud of magnitude, capped.
	local tilt = math.clamp(magnitude * 0.05, 0, math.rad(15))
	local axis = camera.CFrame.RightVector:Cross(d).Unit
	if axis.Magnitude > 0 then
		kickOffset = CFrame.fromAxisAngle(axis, tilt) * kickOffset
	end
end

-- Pulse the camera's FOV: tween up by `delta` over `attackSec`, hold, then
-- back to the original FOV captured at Init over `releaseSec`. Overlapping
-- pulses are tracked via `pulseToken` so only the most recent release fires.
function CameraController:FOVPulse(delta: number, attackSec: number?, holdSec: number?, releaseSec: number?)
	camera = Workspace.CurrentCamera
	local target = originalFOV + delta
	local atk = attackSec or 0.1
	local hold = holdSec or 0.1
	local rel = releaseSec or 0.4

	pulseToken += 1
	local myToken = pulseToken

	TweenService:Create(camera, TweenInfo.new(atk, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		FieldOfView = target,
	}):Play()

	task.delay(atk + hold, function()
		if myToken ~= pulseToken then
			return -- a newer pulse is in flight; let it own the restore.
		end
		TweenService:Create(camera, TweenInfo.new(rel, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			FieldOfView = originalFOV,
		}):Play()
	end)
end

-- Brief freeze on the local character + screen for `duration` seconds.
-- Server-side state is unaffected.
function CameraController:HitStop(duration: number)
	hitStopUntil = math.max(hitStopUntil, os.clock() + duration)
	applyHitStop()
end

-- Approximate slow-mo: reduce trauma decay so shake lingers, and pulse FOV in
-- to give the "zoomed-in moment" feel. Roblox doesn't expose true client-side
-- time dilation, so this is a stylistic stand-in. Overlapping calls always
-- restore to BASE_TRAUMA_DECAY (not a captured local) and only the most recent
-- SlowMo's restore wins, so the decay value can't drift permanently.
function CameraController:SlowMo(duration: number, fovZoom: number?)
	slowMoToken += 1
	local myToken = slowMoToken
	traumaDecay = BASE_TRAUMA_DECAY * 0.35
	self:FOVPulse(-(fovZoom or 14), 0.18, duration, 0.35)
	task.delay(duration, function()
		if myToken == slowMoToken then
			traumaDecay = BASE_TRAUMA_DECAY
		end
	end)
end

function CameraController:Destroy()
	if connection then
		connection:Disconnect()
		connection = nil
	end
end

return CameraController
