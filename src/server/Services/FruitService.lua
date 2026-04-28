--!strict
--[[
	FruitService — Activates skills defined in `Configs/Animes.lua`.

	Server validates: cooldown, energy cost, character alive, distance/aim.
	Server applies damage / spawns hitbox / fires VFX broadcast.
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Animes = require(Shared:WaitForChild("Configs"):WaitForChild("Animes"))
local Constants = require(Shared:WaitForChild("Constants"))
local Net = require(Shared:WaitForChild("Net"))

local FruitService = {}
local services: any

local cooldowns: { [Player]: { [string]: number } } = {}

local function isOnCooldown(player: Player, key: string): boolean
	local map = cooldowns[player]
	if not map then
		return false
	end
	return os.clock() < (map[key] or 0)
end

local function setCooldown(player: Player, key: string, duration: number)
	cooldowns[player] = cooldowns[player] or {}
	cooldowns[player][key] = os.clock() + duration
end

local function getCharacterParts(player: Player): (Model?, Humanoid?, BasePart?)
	local char = player.Character
	if not char then
		return nil, nil, nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hum or hum.Health <= 0 or not hrp then
		return char, hum, nil
	end
	return char, hum, hrp
end

local function consumeEnergy(character: Model, amount: number): boolean
	local cur = (character :: any):GetAttribute("Energy") or 0
	if cur < amount then
		return false
	end
	(character :: any):SetAttribute("Energy", cur - amount)
	return true
end

local function gatherTargetsInBox(origin: CFrame, size: Vector3, ignore: Model?): { Humanoid }
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = if ignore then { ignore } else {}
	local out = {}
	local seen: { [Humanoid]: boolean } = {}
	for _, p in ipairs(Workspace:GetPartBoundsInBox(origin, size, params)) do
		local model = p:FindFirstAncestorOfClass("Model")
		if model and model ~= ignore then
			local hum = model:FindFirstChildOfClass("Humanoid")
			if hum and not seen[hum] and hum.Health > 0 then
				seen[hum] = true
				table.insert(out, hum)
			end
		end
	end
	return out
end

local function gatherTargetsInSphere(center: Vector3, radius: number, ignore: Model?): { Humanoid }
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = if ignore then { ignore } else {}
	local out = {}
	local seen: { [Humanoid]: boolean } = {}
	for _, p in ipairs(Workspace:GetPartBoundsInRadius(center, radius, params)) do
		local model = p:FindFirstAncestorOfClass("Model")
		if model and model ~= ignore then
			local hum = model:FindFirstChildOfClass("Humanoid")
			if hum and not seen[hum] and hum.Health > 0 then
				seen[hum] = true
				table.insert(out, hum)
			end
		end
	end
	return out
end

function FruitService:Activate(player: Player, skillKey: string)
	local profile = services.DataService:GetProfile(player)
	if not profile or not profile.currentAnime then
		return
	end
	local def = Animes.getById(profile.currentAnime)
	if not def then
		return
	end
	local skill = Animes.getSkill(profile.currentAnime, skillKey)
	if not skill then
		return
	end

	if isOnCooldown(player, skillKey) then
		return
	end

	local char, _, hrp = getCharacterParts(player)
	if not char or not hrp then
		return
	end

	-- Gate on stun, blocking, dashing, and prior skill recovery (read from server state).
	local now = workspace:GetServerTimeNow()
	local state = services.CombatService:GetState(char)
	if now < state.stunnedUntil then
		return
	end
	if state.blocking then
		Net:FireClient("NotifyClient", player, { kind = "warn", text = "Cannot cast while blocking" })
		return
	end
	if now < state.recoveryUntil then
		return
	end
	if now < state.dashingUntil then
		return
	end

	if not consumeEnergy(char, skill.energyCost) then
		Net:FireClient("NotifyClient", player, { kind = "warn", text = "Not enough energy" })
		return
	end

	setCooldown(player, skillKey, skill.cooldown)
	-- Lock the caster into recovery for startup + recovery so they can't queue another skill.
	local lockDuration = (skill.startupTime or 0) + (skill.recoveryTime or 0)
	if lockDuration > 0 then
		services.CombatService:SetRecoveryUntil(char, now + lockDuration)
	end

	-- Tell every client to play the skill VFX/SFX/animation.
	Net:FireAllClients("SkillFired", {
		caster = player,
		anime = profile.currentAnime,
		skill = skillKey,
		origin = hrp.CFrame,
		element = def.element,
		vfxPreset = skill.vfxPreset,
		sfxId = skill.sfxId,
		animationId = skill.animationId,
	})

	-- Apply damage after the windup.
	task.delay(skill.startupTime, function()
		if not player.Parent then
			return
		end
		local _, _, freshRoot = getCharacterParts(player)
		if not freshRoot then
			return
		end
		local damageMult = (char :: any):GetAttribute("DamageMult") or 1
		local damage = (skill.damage or 0) * damageMult
		if damage <= 0 then
			return
		end

		-- Projectile path: spawn a server-driven bolt and let it deal damage on impact.
		-- Mastery is granted via onHit so it tracks actual hits, not casts (so
		-- players can't farm mastery by firing into empty space).
		if skill.flags and skill.flags.projectile then
			local proj = skill.projectile or {}
			local masteryKey = profile.currentAnime :: string
			services.CombatService:SpawnProjectile({
				caster = player,
				origin = freshRoot.CFrame * CFrame.new(0, 0, -2),
				direction = freshRoot.CFrame.LookVector,
				speed = proj.speed,
				lifetime = proj.lifetime or math.max(1.5, (skill.range or 60) / Constants.Combat.PROJECTILE_SPEED),
				radius = proj.radius or (typeof(skill.hitboxSize) == "number" and (skill.hitboxSize :: number) * 0.5 or nil),
				damage = damage,
				knockback = proj.knockback or 35,
				pierce = proj.pierce == true,
				visualPreset = skill.vfxPreset,
				color = proj.color,
				onHit = function(_victim)
					if services.DataService then
						services.DataService:Update(player, function(p)
							p.masteries[masteryKey] = math.min(
								Constants.Progression.MASTERY_MAX,
								(p.masteries[masteryKey] or 0) + Constants.Progression.MASTERY_PER_HIT
							)
						end)
					end
				end,
			})
			return
		end

		local victims: { Humanoid }
		if skill.hitboxShape == "Sphere" then
			local center = freshRoot.Position + freshRoot.CFrame.LookVector * (skill.range * 0.5)
			victims = gatherTargetsInSphere(center, skill.hitboxSize :: number, char)
		elseif skill.hitboxShape == "Box" or skill.hitboxShape == "Cone" or skill.hitboxShape == "Beam" then
			local size = skill.hitboxSize :: Vector3
			local cf = freshRoot.CFrame * CFrame.new(0, 0, -size.Z * 0.5)
			victims = gatherTargetsInBox(cf, size, char)
		else
			victims = {}
		end

		local multiHit = (skill.flags and skill.flags.multiHit) or 1
		for _, hum in ipairs(victims) do
			for _ = 1, multiHit do
				services.CombatService:DealDamage(player, hum, damage / multiHit, freshRoot.CFrame, 30)
			end
		end

		-- Mastery XP for hitting.
		if #victims > 0 and services.DataService then
			services.DataService:Update(player, function(p)
				local key = profile.currentAnime :: string
				p.masteries[key] = math.min(Constants.Progression.MASTERY_MAX, (p.masteries[key] or 0) + Constants.Progression.MASTERY_PER_HIT * #victims)
			end)
		end
	end)
end

function FruitService:Equip(player: Player, animeId: string): boolean
	if not Animes.getById(animeId) then
		return false
	end
	services.DataService:Update(player, function(profile)
		profile.currentAnime = animeId
		profile.masteries[animeId] = profile.masteries[animeId] or 0
	end)
	local char = player.Character
	if char then
		(char :: any):SetAttribute("CurrentAnime", animeId)
	end
	Net:FireClient("FruitEquipResult", player, { ok = true, animeId = animeId })
	return true
end

function FruitService:Init(deps: any)
	services = deps

	Net:LimitEvent("FruitEquipRequest", 4)
	Net:OnEvent("FruitEquipRequest", function(player: Player, animeId: string)
		if type(animeId) == "string" then
			self:Equip(player, animeId)
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		cooldowns[player] = nil
	end)

	-- Energy regen tick.
	task.spawn(function()
		while true do
			task.wait(0.5)
			for _, plr in ipairs(Players:GetPlayers()) do
				local char = plr.Character
				if char then
					local cur = (char :: any):GetAttribute("Energy") or 0
					local maxE = (char :: any):GetAttribute("MaxEnergy") or 100
					if cur < maxE then
						(char :: any):SetAttribute("Energy", math.min(maxE, cur + 4))
					end
				end
			end
		end
	end)
end

return FruitService
