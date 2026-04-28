--!strict
--[[
	CombatService — Server-authoritative damage, hit registration, ragdoll, knockback,
	plus block/parry, dash with i-frames, guard break stuns, and a projectile
	spawner used by FruitService for skills flagged `projectile = true`.

	Clients call:
		Net "M1Hit"        with { combo, hits = { [Humanoid] } }
		Net "SkillRequest" with skillKey
		Net "BlockState"   with { blocking = bool }
		Net "DashRequest"  with { dir = Vector3 }

	The server validates and applies damage; broadcasts to peers for VFX replication.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Net = require(Shared:WaitForChild("Net"))

local CombatService = {}
local services: any

local lastHitAt: { [Player]: number } = {}
local cursedCharge: { [Player]: number } = {}

-- Server-authoritative combat state. Clients have network ownership of their
-- characters and can spoof attributes, so we never read combat decisions back
-- from attributes — they're only mirrored TO clients for UI.
type CombatState = {
	stamina: number,
	maxStamina: number,
	lastStaminaSpend: number,
	blocking: boolean,
	blockStartedAt: number,
	stunnedUntil: number,
	dashingUntil: number,
	dashIFrameUntil: number,
	lastDashAt: number,
	recoveryUntil: number,
}

local combatState: { [Model]: CombatState } = setmetatable({}, { __mode = "k" }) :: any

local function getState(char: Model): CombatState
	local s = combatState[char]
	if not s then
		s = {
			stamina = Constants.Combat.STAMINA_MAX_BASE,
			maxStamina = Constants.Combat.STAMINA_MAX_BASE,
			lastStaminaSpend = 0,
			blocking = false,
			blockStartedAt = 0,
			stunnedUntil = 0,
			dashingUntil = 0,
			dashIFrameUntil = 0,
			lastDashAt = 0,
			recoveryUntil = 0,
		}
		combatState[char] = s
	end
	return s
end

local function getCharacter(player: Player): (Model?, Humanoid?, BasePart?)
	local char = player.Character
	if not char then
		return nil, nil, nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	return char, hum, hrp
end

local function isDashing(state: CombatState): boolean
	return workspace:GetServerTimeNow() < state.dashingUntil
end

local function spendStamina(character: Model, amount: number): boolean
	local s = getState(character)
	if s.stamina < amount then
		return false
	end
	s.stamina = math.max(0, s.stamina - amount)
	s.lastStaminaSpend = workspace:GetServerTimeNow()
	(character :: any):SetAttribute("Stamina", s.stamina)
	return true
end

local function refundStamina(character: Model, amount: number)
	local s = getState(character)
	s.stamina = math.min(s.maxStamina, s.stamina + amount)
	(character :: any):SetAttribute("Stamina", s.stamina)
end

local function applyKnockback(humanoid: Humanoid, fromCFrame: CFrame, force: number)
	local rootPart = humanoid.RootPart
	if not rootPart then
		return
	end
	local dir = (rootPart.Position - fromCFrame.Position)
	if dir.Magnitude < 0.01 then
		dir = fromCFrame.LookVector
	else
		dir = dir.Unit
	end
	rootPart.AssemblyLinearVelocity = dir * force + Vector3.new(0, force * 0.35, 0)
end

local function applyKnockbackOnRoot(rootPart: BasePart, fromCFrame: CFrame, force: number)
	local dir = (rootPart.Position - fromCFrame.Position)
	if dir.Magnitude < 0.01 then
		-- When defender and attacker overlap, push the attacker the same way
		-- the defender is facing (toward whatever the defender was facing at
		-- the time of the parry) — matches applyKnockback's positive-LookVector
		-- fallback above.
		dir = fromCFrame.LookVector
	else
		dir = dir.Unit
	end
	rootPart.AssemblyLinearVelocity = dir * force + Vector3.new(0, force * 0.25, 0)
end

local function ragdoll(character: Model, duration: number)
	local hum = character:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)
	hum:ChangeState(Enum.HumanoidStateType.Physics)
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

local function stun(character: Model, duration: number)
	local s = getState(character)
	s.stunnedUntil = workspace:GetServerTimeNow() + duration
	s.blocking = false;
	(character :: any):SetAttribute("StunnedUntil", s.stunnedUntil);
	(character :: any):SetAttribute("Blocking", false)
	Net:FireAllClients("Stunned", { character = character, duration = duration })
end

-- ─── Block / Parry resolution ────────────────────────────────────────────────
-- Returns (finalDamage, outcome) where outcome is one of:
--   "passthrough" : not blocking; damage passes
--   "blocked"     : blocked; damage reduced, stamina drained
--   "parry"       : perfect block; no damage; attacker knocked
--   "guardBreak"  : block exhausted stamina; damage passes + victim stunned
--   "iframe"      : dash i-frames or post-hit i-frames; no damage
local function resolveDefense(attacker: Player, victim: Humanoid, damage: number, attackerCFrame: CFrame): (number, string)
	local victimChar = victim.Parent
	if not (victimChar and victimChar:IsA("Model")) then
		return damage, "passthrough"
	end
	local now = workspace:GetServerTimeNow()

	local state = getState(victimChar :: Model)

	-- Dash i-frames.
	if now < state.dashIFrameUntil then
		return 0, "iframe"
	end

	-- Post-hit i-frames are still handled below via LastHitAt.
	if not state.blocking then
		return damage, "passthrough"
	end

	-- Must be facing the attacker within ~110° to actually block.
	local victimRoot = victim.RootPart
	if victimRoot then
		local toAttacker = (attackerCFrame.Position - victimRoot.Position)
		if toAttacker.Magnitude > 0.01 then
			local facing = victimRoot.CFrame.LookVector:Dot(toAttacker.Unit)
			if facing < -0.35 then
				-- Hit from behind: block fails entirely.
				return damage, "passthrough"
			end
		end
	end

	-- Perfect block window.
	if now - state.blockStartedAt <= Constants.Combat.PERFECT_BLOCK_WINDOW then
		refundStamina(victimChar :: Model, Constants.Combat.PERFECT_BLOCK_STAMINA_REFUND)
		-- Stagger the attacker.
		local attackerChar = attacker and attacker.Character
		local attackerRoot = attackerChar and attackerChar:FindFirstChild("HumanoidRootPart")
		if attackerRoot and victimRoot then
			applyKnockbackOnRoot(attackerRoot :: BasePart, victimRoot.CFrame, Constants.Combat.PERFECT_BLOCK_KNOCKBACK)
		end
		Net:FireAllClients("BlockFeedback", {
			kind = "parry",
			position = victimRoot and victimRoot.Position or attackerCFrame.Position,
			defender = victimChar,
			attacker = attackerChar,
		})
		return 0, "parry"
	end

	-- Drain stamina; if depleted we guard-break.
	if not spendStamina(victimChar :: Model, Constants.Combat.BLOCK_STAMINA_DRAIN_PER_HIT) then
		-- spendStamina returns false without consuming anything when the
		-- requested amount exceeds the remaining stamina. We still want a
		-- guard break to be punishing, so zero the bar out here and reset
		-- the regen-delay clock so the victim doesn't regen during the stun.
		local vs = getState(victimChar :: Model)
		vs.stamina = 0
		vs.lastStaminaSpend = workspace:GetServerTimeNow();
		(victimChar :: any):SetAttribute("Stamina", 0)
		stun(victimChar :: Model, Constants.Combat.GUARD_BREAK_STUN)
		Net:FireAllClients("BlockFeedback", {
			kind = "guardBreak",
			position = victimRoot and victimRoot.Position or attackerCFrame.Position,
			defender = victimChar,
		})
		return damage, "guardBreak"
	end

	Net:FireAllClients("BlockFeedback", {
		kind = "blocked",
		position = victimRoot and victimRoot.Position or attackerCFrame.Position,
		defender = victimChar,
	})
	return damage * (1 - Constants.Combat.BLOCK_DAMAGE_REDUCTION), "blocked"
end

local function applyDamage(attackerPlayer: Player, target: Humanoid, amount: number, fromCFrame: CFrame, knockback: number)
	if not target.Parent or target.Health <= 0 then
		return false
	end
	local now = workspace:GetServerTimeNow()
	local lastHit = (target :: any):GetAttribute("LastHitAt") or 0
	if now - lastHit < Constants.Combat.I_FRAME_AFTER_HIT then
		return false
	end

	-- Block/parry/iframe gate.
	local final, outcome = resolveDefense(attackerPlayer, target, amount, fromCFrame)
	if outcome == "iframe" or outcome == "parry" then
		return false
	end

	(target :: any):SetAttribute("LastHitAt", now)

	local isCrit = math.random() < Constants.Combat.CRIT_CHANCE
	final = final * (if isCrit then Constants.Combat.CRIT_MULTIPLIER else 1)

	if final <= 0 then
		return false
	end

	target:TakeDamage(final)
	-- Reduce knockback while blocking.
	local kb = knockback
	if outcome == "blocked" then
		kb = knockback * 0.4
	end
	applyKnockback(target, fromCFrame, kb)

	-- Tell the attacker for floating numbers.
	Net:FireClient("DamageDealt", attackerPlayer, {
		victim = target,
		amount = final,
		isCrit = isCrit,
		blocked = outcome == "blocked" or outcome == "guardBreak",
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

	-- Ragdoll on heavy hits (skip if we already guard-broke; stun overlaps).
	if final >= Constants.Combat.RAGDOLL_THRESHOLD and outcome ~= "guardBreak" then
		local char = target.Parent
		if char and char:IsA("Model") then
			ragdoll(char, Constants.Combat.RAGDOLL_DURATION)
		end
	end

	return true
end

-- ─── M1 melee ────────────────────────────────────────────────────────────────
local function handleM1(attacker: Player, payload: any)
	if type(payload) ~= "table" or type(payload.hits) ~= "table" then
		return
	end
	local now = workspace:GetServerTimeNow()
	if now - (lastHitAt[attacker] or 0) < Constants.Combat.M1_COOLDOWN then
		return
	end

	local char, _, hrp = getCharacter(attacker)
	if not char or not hrp then
		return
	end

	local state = getState(char)
	-- Cannot M1 while stunned, blocking, dashing or in skill recovery.
	if now < state.stunnedUntil or state.blocking or now < state.recoveryUntil or isDashing(state) then
		return
	end
	lastHitAt[attacker] = now

	local profile = services.DataService:GetProfile(attacker)
	-- DamageMult is set by the server in PlayerService and read here. Even though
	-- the client could spoof it, M1 base damage is the authoritative cap; spoofed
	-- values would only affect their own outgoing damage which the server then
	-- applies — clamp it conservatively.
	local damageMult = math.clamp(((char :: any):GetAttribute("DamageMult") or 1) :: number, 0, 10)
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
			local victimRoot = hum.RootPart
			if victimRoot and (victimRoot.Position - hrp.Position).Magnitude <= 12 then
				applyDamage(attacker, hum, damage, hrp.CFrame, Constants.Combat.M1_KNOCKBACK)
			end
		end
	end
end

-- ─── Block ───────────────────────────────────────────────────────────────────
local function handleBlockState(player: Player, payload: any)
	local char, _, _ = getCharacter(player)
	if not char then
		return
	end
	local state = getState(char)
	local blocking = type(payload) == "table" and payload.blocking == true
	local now = workspace:GetServerTimeNow()
	if blocking then
		-- Mirror handleM1 / FruitService:Activate gating: block must also be denied
		-- during skill recovery so a cheating client cannot escape the vulnerability
		-- window by sending BlockState directly.
		if now < state.stunnedUntil or isDashing(state) or state.stamina <= 0 or now < state.recoveryUntil then
			return
		end
		state.blockStartedAt = now
	end
	state.blocking = blocking;
	(char :: any):SetAttribute("Blocking", blocking)
end

-- ─── Dash ────────────────────────────────────────────────────────────────────
local function handleDash(player: Player, payload: any)
	local char, hum, hrp = getCharacter(player)
	if not char or not hum or not hrp then
		return
	end
	local state = getState(char)
	local now = workspace:GetServerTimeNow()
	-- Mirror handleM1 / FruitService:Activate gating: dash must also be denied
	-- during skill recovery so a cheating client cannot use dash i-frames to skip
	-- the vulnerability window.
	if now < state.stunnedUntil or now < state.recoveryUntil then
		return
	end
	if now - state.lastDashAt < Constants.Combat.DASH_COOLDOWN then
		return
	end
	if not spendStamina(char, Constants.Combat.DASH_COST) then
		return
	end
	-- All gates passed: now drop blocking. Doing this earlier would let a
	-- failed dash request (cooldown / stamina / clock skew) silently strip
	-- the player's block.
	if state.blocking then
		state.blocking = false;
		(char :: any):SetAttribute("Blocking", false)
	end

	-- Direction: prefer client-supplied (sanitised) else movement direction else look.
	local dir: Vector3 = hrp.CFrame.LookVector
	if type(payload) == "table" and typeof(payload.dir) == "Vector3" then
		local magnitude = payload.dir.Magnitude
		if magnitude > 0.05 then
			dir = payload.dir.Unit
		end
	elseif hum.MoveDirection.Magnitude > 0.05 then
		dir = hum.MoveDirection.Unit
	end

	state.lastDashAt = now
	state.dashingUntil = now + Constants.Combat.DASH_DURATION
	state.dashIFrameUntil = now + Constants.Combat.DASH_IFRAME_DURATION;
	(char :: any):SetAttribute("LastDashAt", now);
	(char :: any):SetAttribute("Dashing", true);
	(char :: any):SetAttribute("DashIFrameUntil", state.dashIFrameUntil)

	-- Apply impulse + LinearVelocity for the dash window.
	hrp.AssemblyLinearVelocity = dir * Constants.Combat.DASH_VELOCITY
		+ Vector3.new(0, Constants.Combat.DASH_VERTICAL_BOOST, 0)

	local attachment = Instance.new("Attachment")
	attachment.Parent = hrp
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = attachment
	lv.MaxForce = math.huge
	lv.VectorVelocity = dir * Constants.Combat.DASH_VELOCITY
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.Parent = hrp

	Net:FireAllClients("DashPerformed", {
		caster = player,
		origin = hrp.CFrame,
		dir = dir,
		duration = Constants.Combat.DASH_DURATION,
	})

	task.delay(Constants.Combat.DASH_DURATION, function()
		if lv.Parent then
			lv:Destroy()
		end
		if attachment.Parent then
			attachment:Destroy()
		end
		if char.Parent then
			(char :: any):SetAttribute("Dashing", false)
		end
	end)
end

-- ─── Public state API for other services ────────────────────────────────────
function CombatService:GetState(char: Model): CombatState
	return getState(char)
end

function CombatService:InitState(char: Model, level: number)
	local maxS = Constants.Combat.STAMINA_MAX_BASE + (level - 1) * Constants.Combat.STAMINA_PER_LEVEL
	local s = getState(char)
	s.stamina = maxS
	s.maxStamina = maxS
	s.lastStaminaSpend = 0
	s.blocking = false
	s.blockStartedAt = 0
	s.stunnedUntil = 0
	s.dashingUntil = 0
	s.dashIFrameUntil = 0
	s.lastDashAt = 0
	s.recoveryUntil = 0;
	(char :: any):SetAttribute("MaxStamina", maxS);
	(char :: any):SetAttribute("Stamina", maxS);
	(char :: any):SetAttribute("Blocking", false);
	(char :: any):SetAttribute("Dashing", false);
	(char :: any):SetAttribute("StunnedUntil", 0);
	(char :: any):SetAttribute("RecoveryUntil", 0);
	(char :: any):SetAttribute("DashIFrameUntil", 0)
end

function CombatService:IsDashing(char: Model): boolean
	return isDashing(getState(char))
end

function CombatService:SetRecoveryUntil(char: Model, untilClock: number)
	local s = getState(char)
	if untilClock > s.recoveryUntil then
		s.recoveryUntil = untilClock;
		(char :: any):SetAttribute("RecoveryUntil", untilClock)
	end
end

-- ─── Projectile spawner (used by FruitService for skills with flags.projectile) ──
-- A self-contained server-driven projectile: spawns a part, moves it forward each
-- physics step, tests for humanoid hits in a sphere, despawns on hit/static/timeout.
function CombatService:SpawnProjectile(opts: {
	caster: Player,
	origin: CFrame,
	direction: Vector3,
	speed: number?,
	lifetime: number?,
	radius: number?,
	damage: number,
	knockback: number?,
	pierce: boolean?,
	visualPreset: string?,
	color: Color3?,
	-- Called once per humanoid that the projectile damages (pierce can call
	-- multiple times). Used by callers that want to grant rewards (mastery,
	-- quest progress, etc.) only on actual hits, not on cast.
	onHit: ((victim: Humanoid) -> ())?,
})
	local caster = opts.caster
	local casterChar = caster and caster.Character
	local speed = opts.speed or Constants.Combat.PROJECTILE_SPEED
	local lifetime = opts.lifetime or Constants.Combat.PROJECTILE_LIFETIME
	local radius = opts.radius or Constants.Combat.PROJECTILE_RADIUS
	local pierce = opts.pierce == true

	local proj = Instance.new("Part")
	proj.Name = "Projectile"
	proj.Shape = Enum.PartType.Ball
	proj.Size = Vector3.new(radius * 2, radius * 2, radius * 2)
	proj.Material = Enum.Material.Neon
	proj.Color = opts.color or Color3.fromRGB(255, 200, 80)
	proj.Anchored = true
	proj.CanCollide = false
	proj.CanQuery = false
	proj.CanTouch = false
	proj.CFrame = opts.origin
	proj.Parent = Workspace
	Debris:AddItem(proj, lifetime + 0.5)

	local light = Instance.new("PointLight")
	light.Brightness = 1.5
	light.Range = 12
	light.Color = proj.Color
	light.Parent = proj

	-- Tag for clients to optionally attach VFX to.
	proj:SetAttribute("Caster", caster and caster.UserId or 0)
	proj:SetAttribute("VFXPreset", opts.visualPreset or "")

	local dir = (opts.direction.Magnitude > 0.001 and opts.direction.Unit) or opts.origin.LookVector
	local startTime = workspace:GetServerTimeNow()
	local hitTargets: { [Humanoid]: boolean } = {}

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = { proj }
	if casterChar then
		table.insert(ignore, casterChar)
	end
	rayParams.FilterDescendantsInstances = ignore
	rayParams.IgnoreWater = true

	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = ignore

	local conn: RBXScriptConnection?
	local function destroy()
		if conn then
			conn:Disconnect()
		end
		if proj.Parent then
			proj:Destroy()
		end
	end

	conn = RunService.Heartbeat:Connect(function(dt)
		if not proj.Parent then
			if conn then
				conn:Disconnect()
			end
			return
		end
		if workspace:GetServerTimeNow() - startTime >= lifetime then
			destroy()
			return
		end
		local step = speed * dt
		local nextPos = proj.Position + dir * step

		-- Static collision via raycast from current to next position.
		local ray = Workspace:Raycast(proj.Position, dir * step, rayParams)
		if ray and ray.Instance then
			-- If we hit a part of a humanoid model, treat as a humanoid hit.
			local model = ray.Instance:FindFirstAncestorOfClass("Model")
			local hum = model and model:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 and not hitTargets[hum] then
				hitTargets[hum] = true
				applyDamage(caster, hum, opts.damage, opts.origin, opts.knockback or 30)
				if opts.onHit then
					task.spawn(opts.onHit, hum)
				end
				if not pierce then
					destroy()
					return
				end
			elseif not pierce or not hum then
				-- Static geometry, OR non-pierce hitting an already-damaged/dead humanoid:
				-- destroy. Pierce projectiles passing through their own previous victim
				-- (hum but already in hitTargets) keep flying.
				destroy()
				return
			end
		end

		-- Sphere overlap for splash hit detection (catches fast targets / non-collide rigs).
		local hits = Workspace:GetPartBoundsInRadius(nextPos, radius, overlap)
		for _, p in ipairs(hits) do
			local model = p:FindFirstAncestorOfClass("Model")
			local hum = model and model:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 and not hitTargets[hum] then
				hitTargets[hum] = true
				applyDamage(caster, hum, opts.damage, opts.origin, opts.knockback or 30)
				if opts.onHit then
					task.spawn(opts.onHit, hum)
				end
				if not pierce then
					destroy()
					return
				end
			end
		end

		proj.CFrame = CFrame.new(nextPos, nextPos + dir)
	end)

	-- Replicate so clients can attach a VFX preset onto the part.
	Net:FireAllClients("SkillFired", {
		caster = caster,
		anime = casterChar and (casterChar :: any):GetAttribute("CurrentAnime") or "",
		skill = "_projectile",
		origin = opts.origin,
		element = "",
		vfxPreset = opts.visualPreset or "",
		sfxId = "",
		animationId = "",
		projectile = proj,
	})

	return proj
end

function CombatService:Init(deps: any)
	services = deps

	Net:LimitEvent("M1Hit", 10)
	Net:LimitEvent("SkillRequest", 8)
	Net:LimitEvent("BlockState", 12)
	Net:LimitEvent("DashRequest", 6)

	Net:OnEvent("M1Hit", handleM1)
	Net:OnEvent("BlockState", handleBlockState)
	Net:OnEvent("DashRequest", handleDash)

	Net:OnEvent("SkillRequest", function(player: Player, skillKey: string)
		if services.FruitService then
			services.FruitService:Activate(player, skillKey)
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		lastHitAt[player] = nil
		cursedCharge[player] = nil
	end)

	-- Stamina regen tick (server-side; clients only see mirrored attribute).
	task.spawn(function()
		local tick = Constants.Combat.STAMINA_TICK
		local regenPerTick = Constants.Combat.STAMINA_REGEN_PER_SEC * tick
		while true do
			task.wait(tick)
			local now = workspace:GetServerTimeNow()
			for char, s in pairs(combatState) do
				if char.Parent and s.stamina < s.maxStamina then
					if not s.blocking and now - s.lastStaminaSpend >= Constants.Combat.STAMINA_REGEN_DELAY then
						s.stamina = math.min(s.maxStamina, s.stamina + regenPerTick);
						(char :: any):SetAttribute("Stamina", s.stamina)
					end
				end
			end
		end
	end)
end

function CombatService:DealDamage(attackerPlayer: Player, target: Humanoid, amount: number, fromCFrame: CFrame, knockback: number?)
	return applyDamage(attackerPlayer, target, amount, fromCFrame, knockback or Constants.Combat.M1_KNOCKBACK)
end

function CombatService:Stun(character: Model, duration: number)
	stun(character, duration)
end

function CombatService:Ragdoll(character: Model, duration: number)
	ragdoll(character, duration)
end

return CombatService
