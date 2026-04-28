--!strict
--[[
	CombatController — Owns local M1 chain, skill activation, block, and dash.

	Server is authoritative for all state changes; the client predicts to feel snappy
	but never modifies stamina/stun/recovery — those come back via character attributes
	the server writes. The server gates all damage paths.

	Inputs handled:
		LMB              → M1 chain
		skill1..skill6   → bound skill (skill6 maps to "ult" slot)
		block (LCtrl)    → hold to block; release to drop block
		dash (LShift)    → dash in current movement direction (or look)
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
local lastSkillAt = 0
local lastDashAt = 0
local isHoldingBlock = false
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

local function isLockedOut(char: Model): boolean
	local now = workspace:GetServerTimeNow()
	local stunnedUntil = (char :: any):GetAttribute("StunnedUntil") or 0
	if now < stunnedUntil then
		return true
	end
	local recoveryUntil = (char :: any):GetAttribute("RecoveryUntil") or 0
	if now < recoveryUntil then
		return true
	end
	return false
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
	if isHoldingBlock or isLockedOut(char) or (char :: any):GetAttribute("Dashing") then
		return
	end
	local now = workspace:GetServerTimeNow()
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

	if controllers.AnimationController then
		controllers.AnimationController:PlayAction("m1_" .. comboIndex)
	end
	if controllers.SFXController then
		controllers.SFXController:Play("rbxassetid://4499427861", 0.6)
	end
	if controllers.CameraController and #hits > 0 then
		controllers.CameraController:Shake(0.3, 1.5)
	end
end

local function activateSkill(slot: string)
	if not profile or not profile.currentAnime then
		controllers.NotificationController:Push({ kind = "warn", text = "No fruit equipped (press N)." })
		return
	end
	local char = localPlayer.Character
	if not char then
		return
	end
	if isHoldingBlock then
		controllers.NotificationController:Push({ kind = "warn", text = "Drop block to cast." })
		return
	end
	if isLockedOut(char) then
		return
	end
	local now = workspace:GetServerTimeNow()
	if now - lastSkillAt < Constants.Combat.GLOBAL_SKILL_LOCK then
		return
	end
	local def = Animes.getById(profile.currentAnime)
	if not def then
		return
	end
	for _, skill in ipairs(def.skills) do
		if skill.bind == slot then
			lastSkillAt = now
			Net:FireServer("SkillRequest", skill.key)
			if controllers.AnimationController and skill.animationId then
				controllers.AnimationController:PlayActionId(skill.animationId)
			end
			return
		end
	end
end

-- ─── Block ───────────────────────────────────────────────────────────────────
local function setBlocking(state: boolean)
	if isHoldingBlock == state then
		return
	end
	local char = localPlayer.Character
	if state then
		if not char or isLockedOut(char) or (char :: any):GetAttribute("Dashing") then
			return
		end
		if ((char :: any):GetAttribute("Stamina") or 0) <= 0 then
			return
		end
	end
	isHoldingBlock = state
	Net:FireServer("BlockState", { blocking = state })
	if controllers.AnimationController then
		if state then
			controllers.AnimationController:PlayAction("block_start")
		else
			controllers.AnimationController:PlayAction("block_end")
		end
	end
end

-- ─── Dash ────────────────────────────────────────────────────────────────────
local function performDash()
	local char, hum, hrp = getCharacterParts()
	if not char or not hum or not hrp then
		return
	end
	if isLockedOut(char) then
		return
	end
	if (char :: any):GetAttribute("Dashing") then
		return
	end
	local now = workspace:GetServerTimeNow()
	if now - lastDashAt < Constants.Combat.DASH_COOLDOWN then
		return
	end
	if ((char :: any):GetAttribute("Stamina") or 0) < Constants.Combat.DASH_COST then
		controllers.NotificationController:Push({ kind = "warn", text = "Not enough stamina to dash." })
		return
	end
	lastDashAt = now
	-- If holding block, drop it first.
	if isHoldingBlock then
		setBlocking(false)
	end
	local dir = hum.MoveDirection
	if dir.Magnitude < 0.05 then
		dir = hrp.CFrame.LookVector
	end
	Net:FireServer("DashRequest", { dir = dir })
	if controllers.AnimationController then
		controllers.AnimationController:PlayAction("dash")
	end
	if controllers.CameraController then
		controllers.CameraController:Shake(0.18, 0.9)
	end
end

function CombatController:Init(deps: any)
	controllers = deps

	-- Subscribe to input.
	controllers.InputController.Pressed:Connect(function(action: string)
		if action == "m1" then
			performM1()
		elseif action == "block" then
			setBlocking(true)
		elseif action == "dash" then
			performDash()
		elseif action == "skill1" or action == "skill2" or action == "skill3" or action == "skill4" then
			activateSkill(action)
		elseif action == "skill5" then
			activateSkill("skill5")
		elseif action == "skill6" then
			activateSkill("ult")
		elseif action == "swapFruit" then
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

	controllers.InputController.Released:Connect(function(action: string)
		if action == "block" then
			setBlocking(false)
		end
	end)

	-- When the server forcibly drops our block (guard break, stun, respawn, …),
	-- mirror that into the local prediction state so isHoldingBlock doesn't
	-- get stuck and gate M1/skills until the player physically taps the
	-- block key again.
	local function watchBlockingAttribute(char: Model)
		(char :: any):GetAttributeChangedSignal("Blocking"):Connect(function()
			if not (char :: any):GetAttribute("Blocking") and isHoldingBlock then
				isHoldingBlock = false
				if controllers.AnimationController then
					controllers.AnimationController:PlayAction("block_end")
				end
			end
		end)
	end
	if localPlayer.Character then
		watchBlockingAttribute(localPlayer.Character)
	end
	localPlayer.CharacterAdded:Connect(function(char)
		isHoldingBlock = false
		watchBlockingAttribute(char)
	end)

	-- Profile sync.
	Net:OnEvent("ProfileLoaded", function(p)
		profile = p
	end)
	Net:OnEvent("ProfileUpdated", function(p)
		profile = p
	end)

	-- Server VFX broadcast → spawn locally.
	Net:OnEvent("SkillFired", function(payload)
		if controllers.VFXController and payload.vfxPreset and payload.vfxPreset ~= "" then
			-- For projectile skills the server provides `payload.projectile` (a BasePart)
			-- so we attach the VFX preset to that part instead of the caster's root.
			if payload.projectile then
				local presets = require(Shared:WaitForChild("VFX"):WaitForChild("Presets"))
				pcall(function()
					presets.play(payload.vfxPreset, payload.projectile)
				end)
			else
				controllers.VFXController:Play(payload.vfxPreset, payload.caster, payload.origin)
			end
		end
		if controllers.SFXController and payload.sfxId and payload.sfxId ~= "" then
			controllers.SFXController:PlayAt(payload.sfxId, payload.origin.Position, 0.8)
		end
		if controllers.CameraController then
			if payload.caster ~= localPlayer then
				controllers.CameraController:Shake(0.4, 1.0)
			else
				controllers.CameraController:Shake(0.6, 2.0)
			end
		end
	end)

	-- Block / parry / guard-break feedback (subtle UX cues).
	Net:OnEvent("BlockFeedback", function(payload)
		if not payload then
			return
		end
		if controllers.VFXController then
			local kind = payload.kind
			local preset = if kind == "parry" then "ParryFlash" elseif kind == "guardBreak" then "GuardBreak" else "BlockGuard"
			local target = payload.defender
			if target and target:IsA("Model") then
				controllers.VFXController:Play(preset, nil, CFrame.new(payload.position))
			end
		end
		if payload.kind == "parry" and controllers.CameraController then
			controllers.CameraController:Shake(0.5, 1.4)
		end
		if payload.kind == "guardBreak" and controllers.NotificationController and payload.defender == localPlayer.Character then
			controllers.NotificationController:Push({ kind = "warn", text = "Guard broken!" })
		end
	end)

	-- Dash VFX broadcast.
	Net:OnEvent("DashPerformed", function(payload)
		if controllers.VFXController and payload and payload.caster then
			controllers.VFXController:Play("DashTrail", payload.caster, payload.origin)
		end
	end)

	-- Stun broadcast (visual ring).
	Net:OnEvent("Stunned", function(payload)
		if controllers.VFXController and payload and payload.character then
			local hrp = payload.character:FindFirstChild("HumanoidRootPart")
			if hrp then
				controllers.VFXController:Play("StunRing", nil, hrp.CFrame)
			end
		end
	end)

	-- Damage numbers.
	Net:OnEvent("DamageDealt", function(payload)
		if controllers.UIController and controllers.UIController.ShowDamage then
			controllers.UIController:ShowDamage(payload)
		end
	end)
end

return CombatController
