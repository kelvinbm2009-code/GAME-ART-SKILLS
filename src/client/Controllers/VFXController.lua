--!strict
--[[
	VFXController — Spawns presets from `Shared.VFX.Presets` at runtime.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Presets = require(Shared:WaitForChild("VFX"):WaitForChild("Presets"))

local VFXController = {}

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

function VFXController:Play(presetKey: string, caster: any, origin: CFrame?)
	-- Prefer attaching to the caster's root part so the VFX moves with them.
	local target: BasePart? = nil
	if typeof(caster) == "Instance" and caster:IsA("Player") then
		target = casterRoot(caster :: Player)
	end
	if not target and origin then
		-- Spawn an invisible anchor part as fallback.
		local anchor = Instance.new("Part")
		anchor.Anchored = true
		anchor.CanCollide = false
		anchor.CanQuery = false
		anchor.Transparency = 1
		anchor.Size = Vector3.new(0.5, 0.5, 0.5)
		anchor.CFrame = origin
		anchor.Parent = Workspace
		target = anchor
		task.delay(8, function()
			if anchor.Parent then
				anchor:Destroy()
			end
		end)
	end
	if target then
		Presets.play(presetKey, target)
	end
end

function VFXController:Init() end

return VFXController
