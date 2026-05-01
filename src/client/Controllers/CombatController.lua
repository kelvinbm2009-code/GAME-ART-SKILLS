--!strict
--[[
	CombatController — Owns local M1 chain + skill activation.

	On M1: scans for nearby humanoids in front of the player, sends server hit list.
	On skill key: sends SkillRequest to server, plays animation locally for snappiness,
	then waits for server to broadcast `SkillFired` with the authoritative VFX trigger.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Animes = require(Shared:WaitForChild("Configs"):WaitForChild("Animes"))
local Net = require(Shared:WaitForChild("Net"))

local CombatController = {}
local controllers: any

local localPlayer = Players.LocalPlayer
local comboIndex = 0
local lastM1At = 0
local profile: any = {}

local function getCharacterParts()
	local char = localPlayer.Character
	if not char then
		return nil, nil, nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	return char, hum, hrp
end

local function findM1Targets(char: Model, hrp: BasePart): { Humanoid }
	local cf = hrp.CFrame * CFrame.new(0, 0, -Constants.Combat.M1_HITBOX_SIZE.Z * 0.5)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char }
	local seen: { [Humanoid]: boolean } = {}
	local out: { Humanoid } = {}
	for _, p in ipairs(Workspace:GetPartBoundsInBox(cf, Constants.Combat.M1_HITBOX_SIZE, params)) do
		local model = p:FindFirstAncestorOfClass("Model")
		if model and model ~= char then
			local hum = model:FindFirstChildOfClass("Humanoid")
			if hum and not seen[hum] and hum.Health > 0 then
				seen[hum] = true
				table.insert(out, hum)
			end
		end
	end
	return out
end

local function performM1()
	local char, _, hrp = getCharacterParts()
	if not char or not hrp then
		return
	end
	local now = os.clock()
	if now - lastM1At < Constants.Combat.M1_COOLDOWN then
		return
	end
	if now - lastM1At > Constants.Combat.M1_COMBO_RESET_TIME then
		comboIndex = 0
	end
	lastM1At = now
	comboIndex = (comboIndex % Constants.Combat.M1_COMBO_LENGTH) + 1

	local hits = findM1Targets(char, hrp)
	if #hits > 0 then
		Net:FireServer("M1Hit", { combo = comboIndex, hits = hits })
	end

	-- Local punch animation hint.
	if controllers.AnimationController then
		controllers.AnimationController:PlayAction("m1_" .. comboIndex)
	end
	if controllers.SFXController then
		controllers.SFXController:Play("rbxassetid://4499427861", 0.6)
	end

	-- Camera shake for feedback.
	if controllers.CameraController and #hits > 0 then
		controllers.CameraController:Shake(0.3, 1.5)
	end
end

local function activateSkill(slot: string)
	if not profile or not profile.currentAnime then
		controllers.NotificationController:Push({ kind = "warn", text = "No fruit equipped (press N)." })
		return
	end
	local def = Animes.getById(profile.currentAnime)
	if not def then
		return
	end
	for _, skill in ipairs(def.skills) do
		if skill.bind == slot then
			Net:FireServer("SkillRequest", skill.key)
			if controllers.AnimationController and skill.animationId then
				controllers.AnimationController:PlayActionId(skill.animationId)
			end
			return
		end
	end
end

function CombatController:Init(deps: any)
	controllers = deps

	-- Subscribe to input.
	controllers.InputController.Pressed:Connect(function(action: string)
		if action == "m1" then
			performM1()
		elseif action:match("^skill") then
			activateSkill(action)
		elseif action == "swapFruit" then
			-- Convenience: cycle through known animes for testing.
			local list = Animes.list()
			local cur = profile and profile.currentAnime
			local idx = 1
			for i, id in ipairs(list) do
				if id == cur then
					idx = (i % #list) + 1
					break
				end
			end
			Net:FireServer("FruitEquipRequest", list[idx])
		end
	end)

	-- Profile sync.
	Net:OnEvent("ProfileLoaded", function(p)
		profile = p
	end)
	Net:OnEvent("ProfileUpdated", function(p)
		profile = p
	end)

	-- The skill1–skill5 binds are already dispatched by the `^skill` matcher
	-- above. The skill6 keybind is special-cased to the "ult" slot, which
	-- the matcher cannot handle since slot names don't follow the same
	-- naming convention. (Previously this handler also re-dispatched
	-- skill5, which made any skill bound to skill5 — e.g. ryuChargeStance —
	-- fire twice per keypress.)
	controllers.InputController.Pressed:Connect(function(action)
		if action == "skill6" then
			activateSkill("ult")
		end
	end)

	-- Server VFX broadcast → spawn locally.
	Net:OnEvent("SkillFired", function(payload)
		if controllers.VFXController and payload.vfxPreset then
			controllers.VFXController:Play(payload.vfxPreset, payload.caster, payload.origin)
		end
		if controllers.SFXController and payload.sfxId then
			controllers.SFXController:PlayAt(payload.sfxId, payload.origin.Position, 0.8)
		end
		if controllers.CameraController and payload.caster ~= localPlayer then
			controllers.CameraController:Shake(0.4, 1.0)
		else
			controllers.CameraController:Shake(0.6, 2.0)
		end
	end)

	-- Damage numbers.
	Net:OnEvent("DamageDealt", function(payload)
		if controllers.UIController then
			controllers.UIController:ShowDamage(payload)
		end
	end)
end

return CombatController
