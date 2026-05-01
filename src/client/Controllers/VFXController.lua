--!strict
--[[
	VFXController — Orchestrates the full per-skill FX bundle when SkillFired
	arrives: particle preset → post-processing pulse → camera shake/FOV/hit-
	stop/slow-mo → impact decals/debris/shockwave/screen-flash.

	The VFX preset is always played in the world (visible to everyone). The
	post-processing and camera effects only fire for the LOCAL player; remote
	players' SkillFired events still trigger their world VFX but never their
	post-FX or camera. Big hits to the local player produce a smaller "remote
	echo" shake to telegraph the danger.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Presets = require(Shared:WaitForChild("VFX"):WaitForChild("Presets"))
local FXProfiles = require(Shared:WaitForChild("Configs"):WaitForChild("FXProfiles"))
local Net = require(Shared:WaitForChild("Net"))

local VFXController = {}
local controllers: any
local localPlayer = Players.LocalPlayer

local function casterRoot(caster: Player?): BasePart?
	if not caster then
		return nil
	end
	local char = caster.Character
	if not char then
		return nil
	end
	return char:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- Spawn a temporary anchor so we can attach VFX even when no caster is
-- available (e.g. proximity-only payloads).
local function makeAnchor(origin: CFrame): BasePart
	local anchor = Instance.new("Part")
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.5, 0.5, 0.5)
	anchor.CFrame = origin
	anchor.Parent = Workspace
	task.delay(8, function()
		if anchor.Parent then
			anchor:Destroy()
		end
	end)
	return anchor
end

-- Public entry point for direct preset playback (kept for backwards compat).
function VFXController:Play(presetKey: string, caster: any, origin: CFrame?)
	local target: BasePart? = nil
	if typeof(caster) == "Instance" and caster:IsA("Player") then
		target = casterRoot(caster :: Player)
	end
	if not target and origin then
		target = makeAnchor(origin)
	end
	if target then
		Presets.play(presetKey, target)
	end
end

local function applyPostFX(profile: any)
	if not controllers.PostFXController or not profile.postFX then
		return
	end
	controllers.PostFXController:Pulse(profile.postFX)
end

local function applyCamera(profile: any)
	if not controllers.CameraController or not profile.camera then
		return
	end
	local cam = profile.camera
	if cam.shake then
		controllers.CameraController:Shake(cam.shake, 1)
	end
	if cam.fov then
		controllers.CameraController:FOVPulse(cam.fov, 0.1, 0.1, 0.4)
	end
	if cam.hitStop and cam.hitStop > 0 then
		controllers.CameraController:HitStop(cam.hitStop)
	end
	if cam.kick then
		local root = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local dir = root and root.CFrame.LookVector or Vector3.new(0, 0, -1)
		controllers.CameraController:Kick(dir, cam.kick.magnitude or 4)
	end
	if cam.slowMo then
		controllers.CameraController:SlowMo(cam.slowMo.duration or 0.5, cam.slowMo.fovZoom)
	end
end

local function applyImpact(profile: any, origin: CFrame, isLocal: boolean)
	if not controllers.ImpactController or not profile.impact then
		return
	end
	local pos = origin.Position
	local imp = profile.impact

	if imp.scorch then
		controllers.ImpactController:Scorch(pos, imp.scorch)
	end
	if imp.shockwave then
		controllers.ImpactController:Shockwave(pos, imp.shockwave)
	end
	if imp.debris then
		controllers.ImpactController:Debris(pos, imp.debris)
	end
	if imp.fissures then
		controllers.ImpactController:Fissures(pos, imp.fissures)
	end
	if imp.screenFlash and isLocal then
		controllers.ImpactController:ScreenFlash(
			imp.screenFlash.color or Color3.fromRGB(255, 255, 255),
			imp.screenFlash.peakAlpha or 0.6,
			imp.screenFlash.duration or 0.4
		)
	end
end

-- A "remote echo" of the camera effects when another player nearby does a
-- big skill — small shake, no hit-stop or post-FX. Tunes for "I felt that".
local function applyRemoteEcho(profile: any, casterPos: Vector3?)
	if not controllers.CameraController or not profile.camera then
		return
	end
	local localRoot = casterRoot(localPlayer)
	local distance = math.huge
	if localRoot and casterPos then
		distance = (localRoot.Position - casterPos).Magnitude
	end
	-- Scale shake by distance — full at 30 studs, none beyond 200.
	local strength = 1 - math.clamp((distance - 30) / 170, 0, 1)
	if strength <= 0 then
		return
	end
	if profile.camera.shake then
		controllers.CameraController:Shake(profile.camera.shake * 0.4 * strength, 1)
	end
end

function VFXController:Init(deps: any)
	controllers = deps

	Net:OnEvent("SkillFired", function(payload)
		if typeof(payload) ~= "table" then
			return
		end
		-- World VFX preset (visible to everyone).
		if payload.vfxPreset then
			self:Play(payload.vfxPreset, payload.caster, payload.origin)
		end

		local profile = payload.vfxPreset and FXProfiles[payload.vfxPreset] or nil
		if not profile then
			return
		end

		local isLocal = payload.caster == localPlayer
		if isLocal then
			applyPostFX(profile)
			applyCamera(profile)
			applyImpact(profile, payload.origin or CFrame.new(), true)
		else
			-- Remote skill — light impact world effects (others can see your
			-- crater) plus a softer camera echo.
			local origin = payload.origin or CFrame.new()
			applyImpact(profile, origin, false)
			applyRemoteEcho(profile, origin.Position)
		end
	end)
end

return VFXController
