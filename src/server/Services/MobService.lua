--!strict
--[[
	MobService — Spawns mobs from `Configs/Mobs.lua` at points defined by Islands.lua.

	Mobs are simple R15 NPC characters built procedurally if no template exists.
	AI runs a basic FSM: Idle → Pursue → Attack → Leash.
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Mobs = require(Shared:WaitForChild("Configs"):WaitForChild("Mobs"))
local Constants = require(Shared:WaitForChild("Constants"))

local MobService = {}
local services: any

local mobsRoot: Folder
local activeMobs: { [Model]: { mobKey: string, originPos: Vector3, leashing: boolean } } = {}

local function buildPlaceholderMob(mobKey: string): Model
	local def = Mobs[mobKey]
	local model = Instance.new("Model")
	model.Name = def.displayName

	local hrp = Instance.new("Part")
	hrp.Name = "HumanoidRootPart"
	hrp.Size = Vector3.new(2, 2, 1)
	hrp.Anchored = false
	hrp.CanCollide = true
	hrp.TopSurface = Enum.SurfaceType.Smooth
	hrp.BottomSurface = Enum.SurfaceType.Smooth
	hrp.Color = Color3.fromRGB(180, 80, 80)
	hrp.Parent = model
	model.PrimaryPart = hrp

	local body = Instance.new("Part")
	body.Name = "Torso"
	body.Size = Vector3.new(2, 2, 1)
	body.Color = Color3.fromRGB(140, 60, 60)
	body.Parent = model
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = hrp
	weld.Part1 = body
	weld.Parent = body

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = Enum.PartType.Ball
	head.Size = Vector3.new(1.4, 1.4, 1.4)
	head.Color = Color3.fromRGB(220, 180, 160)
	head.Parent = model
	local hWeld = Instance.new("WeldConstraint")
	hWeld.Part0 = hrp
	hWeld.Part1 = head
	hWeld.Parent = head
	head.CFrame = hrp.CFrame * CFrame.new(0, 1.7, 0)

	local nameTag = Instance.new("BillboardGui")
	nameTag.Adornee = head
	nameTag.Size = UDim2.new(0, 220, 0, 50)
	nameTag.StudsOffset = Vector3.new(0, 2.4, 0)
	nameTag.AlwaysOnTop = true
	nameTag.Parent = head

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 18
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextStrokeTransparency = 0
	label.Text = `[Lvl {def.level}] {def.displayName}`
	label.Parent = nameTag

	local hum = Instance.new("Humanoid")
	hum.MaxHealth = def.health
	hum.Health = def.health
	hum.WalkSpeed = def.walkSpeed
	hum.Parent = model
	hum.RigType = Enum.HumanoidRigType.R15
	hum.HipHeight = 1
	hum.BreakJointsOnDeath = false

	model:SetAttribute("MobKey", mobKey)
	model:SetAttribute("IsBoss", def.isBoss == true)

	return model
end

local function dropLoot(mobModel: Model, killer: Player?)
	local mobKey = (mobModel :: any):GetAttribute("MobKey")
	local def = Mobs[mobKey]
	if not def or not killer then
		return
	end
	for _, drop in ipairs(def.loot) do
		if math.random() < drop.chance then
			local count = math.random(drop.min or 1, drop.max or 1)
			services.DataService:Update(killer, function(p)
				p.inventory[drop.key] = (p.inventory[drop.key] or 0) + count
			end)
		end
	end
	-- XP + Beli
	if services.PlayerService then
		services.PlayerService:GrantXP(killer, def.xpReward)
	end
	if services.EconomyService then
		services.EconomyService:GrantBeli(killer, def.beliReward)
	end
end

local function findNearestPlayer(position: Vector3, range: number): (Player?, Humanoid?, BasePart?)
	local closest, closestDist = nil, range
	local closestHum, closestHrp = nil, nil
	for _, plr in ipairs(Players:GetPlayers()) do
		local char = plr.Character
		if char then
			local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hrp and hum and hum.Health > 0 then
				local d = (hrp.Position - position).Magnitude
				if d < closestDist then
					closestDist = d
					closest, closestHum, closestHrp = plr, hum, hrp
				end
			end
		end
	end
	return closest, closestHum, closestHrp
end

local function aiTick(model: Model)
	local entry = activeMobs[model]
	if not entry then
		return
	end
	local def = Mobs[entry.mobKey]
	local hum = model:FindFirstChildOfClass("Humanoid")
	local hrp = model:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hum or not hrp or hum.Health <= 0 then
		return
	end

	local distFromOrigin = (hrp.Position - entry.originPos).Magnitude
	if distFromOrigin > Constants.World.MOB_LEASH_DISTANCE and not entry.leashing then
		entry.leashing = true
		hum:MoveTo(entry.originPos)
		return
	end
	if entry.leashing and distFromOrigin < 4 then
		entry.leashing = false
	end

	local _, victimHum, victimHrp = findNearestPlayer(hrp.Position, def.aggroRange)
	if victimHum and victimHrp then
		hum:MoveTo(victimHrp.Position)
		local dist = (victimHrp.Position - hrp.Position).Magnitude
		if dist < def.attackRange then
			local now = os.clock()
			local lastAttack = (model :: any):GetAttribute("LastAttack") or 0
			if now - lastAttack >= 1.5 then
				(model :: any):SetAttribute("LastAttack", now)
				victimHum:TakeDamage(def.damage)
			end
		end
	else
		-- Wander.
		local angle = math.random() * math.pi * 2
		local r = math.random(0, 12)
		hum:MoveTo(entry.originPos + Vector3.new(math.cos(angle) * r, 0, math.sin(angle) * r))
	end
end

function MobService:SpawnAt(mobKey: string, position: Vector3, parent: Instance?): Model?
	if not Mobs[mobKey] then
		return nil
	end
	local model = buildPlaceholderMob(mobKey)
	model:PivotTo(CFrame.new(position + Vector3.new(0, 4, 0)))
	model.Parent = parent or mobsRoot

	activeMobs[model] = { mobKey = mobKey, originPos = position, leashing = false }

	local hum = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	hum.Died:Connect(function()
		task.delay(2, function()
			if model.Parent then
				model:Destroy()
			end
		end)
		activeMobs[model] = nil
	end)

	return model
end

function MobService:OnMobKilled(model: Model, killer: Player?)
	dropLoot(model, killer)
end

function MobService:Init(deps: any)
	services = deps
	mobsRoot = Workspace:FindFirstChild("Mobs") :: Folder
	if not mobsRoot then
		mobsRoot = Instance.new("Folder")
		mobsRoot.Name = "Mobs"
		mobsRoot.Parent = Workspace
	end
end

function MobService:Start()
	-- AI tick loop.
	task.spawn(function()
		while true do
			task.wait(0.4)
			for model, _ in pairs(activeMobs) do
				if model.Parent then
					pcall(aiTick, model)
				else
					activeMobs[model] = nil
				end
			end
		end
	end)
end

return MobService
