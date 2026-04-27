--!strict
--[[
	CombatService — Server-authoritative damage, hit registration, ragdoll, knockback.

	Clients call:
		Net "M1Hit"        with { combo, hits = { [Humanoid] } }
		Net "SkillRequest" with skillKey

	The server validates and applies damage; broadcasts to peers for VFX replication.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Net = require(Shared:WaitForChild("Net"))

local CombatService = {}
local services: any

local lastHitAt: { [Player]: number } = {}
local cursedCharge: { [Player]: number } = {}

local function getCharacter(player: Player): (Model?, Humanoid?, BasePart?)
	local char = player.Character
	if not char then
		return nil, nil, nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	return char, hum, hrp
end

local function applyKnockback(humanoid: Humanoid, fromCFrame: CFrame, force: number)
	local rootPart = humanoid.RootPart
	if not rootPart then
		return
	end
	local dir = (rootPart.Position - fromCFrame.Position).Unit
	rootPart.AssemblyLinearVelocity = dir * force + Vector3.new(0, force * 0.35, 0)
end

local function ragdoll(character: Model, duration: number)
	local hum = character:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)
	hum:ChangeState(Enum.HumanoidStateType.Physics)
	-- Best-effort: turn motors into ball sockets.
	for _, motor in ipairs(character:GetDescendants()) do
		if motor:IsA("Motor6D") then
			local socket = Instance.new("BallSocketConstraint")
			local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
			a0.CFrame, a1.CFrame = motor.C0, motor.C1
			a0.Parent = motor.Part0
			a1.Parent = motor.Part1
			socket.Attachment0 = a0
			socket.Attachment1 = a1
			socket.Parent = motor.Parent
			motor.Enabled = false
			task.delay(duration, function()
				if motor.Parent then
					motor.Enabled = true
				end
				if socket.Parent then
					socket:Destroy()
					a0:Destroy()
					a1:Destroy()
				end
			end)
		end
	end
	Net:FireAllClients("Ragdolled", character, duration)
	task.delay(duration, function()
		if hum.Parent then
			hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end)
end

local function applyDamage(attackerPlayer: Player, target: Humanoid, amount: number, fromCFrame: CFrame, knockback: number)
	if not target.Parent or target.Health <= 0 then
		return false
	end
	local now = os.clock()
	local lastHit = (target :: any):GetAttribute("LastHitAt") or 0
	if now - lastHit < Constants.Combat.I_FRAME_AFTER_HIT then
		return false
	end
	(target :: any):SetAttribute("LastHitAt", now)

	local isCrit = math.random() < Constants.Combat.CRIT_CHANCE
	local final = amount * (if isCrit then Constants.Combat.CRIT_MULTIPLIER else 1)

	target:TakeDamage(final)
	applyKnockback(target, fromCFrame, knockback)

	-- Tell the attacker for floating numbers.
	Net:FireClient("DamageDealt", attackerPlayer, {
		victim = target,
		amount = final,
		isCrit = isCrit,
		position = if target.RootPart then target.RootPart.Position else fromCFrame.Position,
	})

	-- Build cursed charge for JJK passive.
	cursedCharge[attackerPlayer] = math.min(100, (cursedCharge[attackerPlayer] or 0) + 12)

	if target.Health <= 0 then
		local victimChar = target.Parent :: Model
		local mobKey = (victimChar :: any):GetAttribute("MobKey")
		if mobKey and services.PlayerService then
			services.PlayerService:RecordKill(attackerPlayer, mobKey, (victimChar :: any):GetAttribute("IsBoss"))
		end
		if mobKey and services.MobService then
			services.MobService:OnMobKilled(victimChar, attackerPlayer)
		end
	end

	-- Ragdoll on heavy hits.
	if final >= Constants.Combat.RAGDOLL_THRESHOLD then
		local char = target.Parent
		if char and char:IsA("Model") then
			ragdoll(char, Constants.Combat.RAGDOLL_DURATION)
		end
	end

	return true
end

local function handleM1(attacker: Player, payload: any)
	if type(payload) ~= "table" or type(payload.hits) ~= "table" then
		return
	end
	local now = os.clock()
	if now - (lastHitAt[attacker] or 0) < Constants.Combat.M1_COOLDOWN then
		return
	end
	lastHitAt[attacker] = now

	local char, _, hrp = getCharacter(attacker)
	if not char or not hrp then
		return
	end

	local profile = services.DataService:GetProfile(attacker)
	local damageMult = (char :: any):GetAttribute("DamageMult") or 1
	local damage = Constants.Combat.M1_BASE_DAMAGE * damageMult

	-- Black Flash check (JJK passive).
	local animeId = profile and profile.currentAnime
	if animeId == "cursedEnergy" then
		local charge = cursedCharge[attacker] or 0
		if charge >= 100 and math.random() < 0.20 then
			damage *= 3
			cursedCharge[attacker] = 0
			Net:FireClient("NotifyClient", attacker, { kind = "info", text = "BLACK FLASH!", color = "purple" })
		end
	end

	for _, hum in ipairs(payload.hits) do
		if typeof(hum) == "Instance" and hum:IsA("Humanoid") and hum.Parent then
			-- Range check vs attacker root part.
			local victimRoot = hum.RootPart
			if victimRoot and (victimRoot.Position - hrp.Position).Magnitude <= 12 then
				applyDamage(attacker, hum, damage, hrp.CFrame, Constants.Combat.M1_KNOCKBACK)
			end
		end
	end
end

function CombatService:Init(deps: any)
	services = deps

	Net:LimitEvent("M1Hit", 10)
	Net:LimitEvent("SkillRequest", 8)

	Net:OnEvent("M1Hit", handleM1)

	Net:OnEvent("SkillRequest", function(player: Player, skillKey: string)
		if services.FruitService then
			services.FruitService:Activate(player, skillKey)
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		lastHitAt[player] = nil
		cursedCharge[player] = nil
	end)
end

function CombatService:DealDamage(attackerPlayer: Player, target: Humanoid, amount: number, fromCFrame: CFrame, knockback: number?)
	return applyDamage(attackerPlayer, target, amount, fromCFrame, knockback or Constants.Combat.M1_KNOCKBACK)
end

return CombatService
