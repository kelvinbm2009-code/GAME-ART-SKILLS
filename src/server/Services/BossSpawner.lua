--!strict
--[[
	BossSpawner — Stateless helpers used by ConveyorService.

	`rollBoss(plotLuck)` picks a random rarity (weighted by Rarities config),
	then a random boss def of that rarity, and a mutation (separately weighted).

	`buildModel(def, rarity, mutation)` constructs the placeholder model. It first
	tries to clone `ReplicatedStorage.Models.Bosses[def.id]` — if that doesn't exist,
	it builds a procedural body so the game runs out of the box. Replace the
	placeholders later by dropping real models into ReplicatedStorage.Models.Bosses.

	The returned model has:
		- A Humanoid (so chat bubbles / nametags work)
		- A HumanoidRootPart for movement (welded to a "Hitbox" you can pick up)
		- A BillboardGui showing name + $/sec
		- Attributes: BossId, Rarity, Mutation, IncomePerSec, InstanceId, OwnerUserId
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BossesConfig = require(Shared:WaitForChild("Configs"):WaitForChild("Bosses"))
local Rarities = require(Shared.Configs:WaitForChild("Rarities"))
local Mutations = require(Shared.Configs:WaitForChild("Mutations"))
local Util = require(Shared:WaitForChild("Util"))

local BossSpawner = {}

local function chooseRarity(luckMultiplier: number?): Rarities.RarityKey
	-- Apply luck: rarer tiers get their weight scaled by `luckMultiplier`.
	-- Common stays as-is, then each tier above multiplies by luck^tierIndex
	-- but we cap so it doesn't get crazy.
	local lm = math.max(luckMultiplier or 1, 0.01)
	local entries = {} :: { { value: Rarities.RarityKey, weight: number } }
	for tierIdx, key in ipairs(Rarities.Order) do
		local r = Rarities.get(key)
		local weight = r.weight
		if tierIdx > 1 then
			weight = weight * (lm ^ math.min(tierIdx - 1, 4))
		end
		table.insert(entries, { value = key, weight = weight })
	end
	return Util.weightedRandom(entries)
end

local function chooseBossOfRarity(rarity: Rarities.RarityKey): BossesConfig.BossDef?
	local list = BossesConfig.allByRarity(rarity)
	if #list == 0 then
		return nil
	end
	return list[math.random(1, #list)]
end

local function chooseMutation(): Mutations.MutationKey
	return Util.weightedRandom(Mutations.weightedList())
end

function BossSpawner.roll(luckMultiplier: number?): {
	def: BossesConfig.BossDef,
	rarity: Rarities.RarityKey,
	mutation: Mutations.MutationKey,
}
	local rarity = chooseRarity(luckMultiplier)
	local def = chooseBossOfRarity(rarity)
	if not def then
		def = BossesConfig.allByRarity("Common")[1]
	end
	assert(def, "BossSpawner: no boss defs configured")
	local mutation = chooseMutation()
	return { def = def, rarity = rarity, mutation = mutation }
end

function BossSpawner.computeIncome(
	def: BossesConfig.BossDef,
	rarity: Rarities.RarityKey,
	mutation: Mutations.MutationKey,
	rebirths: number,
	externalMult: number?
): number
	local r = Rarities.get(rarity)
	local m = Mutations.get(mutation)
	local rebirthMult = 1 + rebirths * 0.15
	local ext = externalMult or 1
	return def.baseIncome * r.incomeMultiplier * m.incomeMultiplier * rebirthMult * ext
end

function BossSpawner.computeSellPrice(
	def: BossesConfig.BossDef,
	rarity: Rarities.RarityKey,
	mutation: Mutations.MutationKey
): number
	local r = Rarities.get(rarity)
	local m = Mutations.get(mutation)
	-- price = baseIncome * priceFactor * priceMultipliers
	local Constants = require(Shared:WaitForChild("Constants"))
	return def.baseIncome * Constants.Economy.BOSS_BASE_PRICE_FACTOR * r.priceMultiplier * m.priceMultiplier
end

local function applyAuraEffects(part: BasePart, mutation: Mutations.Mutation)
	if mutation.key == "None" then
		return
	end
	-- Glow
	local light = Instance.new("PointLight")
	light.Color = mutation.color
	light.Range = 12
	light.Brightness = 1.5
	light.Parent = part

	-- Particles
	if mutation.particleColor then
		local att = Instance.new("Attachment")
		att.Parent = part
		local p = Instance.new("ParticleEmitter")
		p.Texture = "rbxassetid://243660364"
		p.Color = mutation.particleColor
		p.Lifetime = NumberRange.new(0.6, 1.2)
		p.Rate = if mutation.key == "Ascended" then 80 elseif mutation.key == "Rainbow" then 40 else 20
		p.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.4),
			NumberSequenceKeypoint.new(1, 0),
		})
		p.Speed = NumberRange.new(2, 5)
		p.LightEmission = 0.5
		p.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		p.Parent = att
	end
end

local function makeBillboard(
	adornee: BasePart,
	def: BossesConfig.BossDef,
	rarity: Rarities.Rarity,
	mutation: Mutations.Mutation,
	incomePerSec: number
)
	local bb = Instance.new("BillboardGui")
	bb.Name = "BossBillboard"
	bb.Adornee = adornee
	bb.Size = UDim2.new(8, 0, 3.2, 0)
	bb.StudsOffset = Vector3.new(0, 5, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 200

	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 1)
	frame.Parent = bb

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Parent = frame

	local rarityTag = Instance.new("TextLabel")
	rarityTag.BackgroundTransparency = 1
	rarityTag.Size = UDim2.new(1, 0, 0.32, 0)
	rarityTag.Font = Enum.Font.GothamBlack
	rarityTag.TextColor3 = rarity.color
	rarityTag.TextStrokeTransparency = 0.4
	rarityTag.TextScaled = true
	rarityTag.Text = rarity.displayName
	rarityTag.Parent = frame

	local nameTag = Instance.new("TextLabel")
	nameTag.BackgroundTransparency = 1
	nameTag.Size = UDim2.new(1, 0, 0.36, 0)
	nameTag.Font = Enum.Font.GothamBlack
	nameTag.TextColor3 = Color3.fromRGB(255, 255, 255)
	nameTag.TextStrokeTransparency = 0.3
	nameTag.TextScaled = true
	local prefix = if mutation.prefix then mutation.prefix .. " " else ""
	nameTag.Text = prefix .. def.displayName
	nameTag.Parent = frame

	local incTag = Instance.new("TextLabel")
	incTag.BackgroundTransparency = 1
	incTag.Size = UDim2.new(1, 0, 0.32, 0)
	incTag.Font = Enum.Font.GothamMedium
	incTag.TextColor3 = Color3.fromRGB(120, 255, 140)
	incTag.TextStrokeTransparency = 0.4
	incTag.TextScaled = true
	incTag.Name = "IncomeLabel"
	incTag.Text = string.format("$%s/s", Util.formatNumber(incomePerSec))
	incTag.Parent = frame
end

function BossSpawner.buildModel(
	def: BossesConfig.BossDef,
	rarityKey: Rarities.RarityKey,
	mutationKey: Mutations.MutationKey,
	incomePerSec: number,
	instanceId: string?
): Model
	local rarity = Rarities.get(rarityKey)
	local mutation = Mutations.get(mutationKey)

	-- Try real model first
	local modelsRoot = ReplicatedStorage:FindFirstChild("Models")
	local bossesFolder = modelsRoot and modelsRoot:FindFirstChild("Bosses")
	local template = bossesFolder and bossesFolder:FindFirstChild(def.id)
	local model: Model
	local root: BasePart

	if template and template:IsA("Model") and template.PrimaryPart then
		model = template:Clone()
		root = model.PrimaryPart :: BasePart
		model.Name = def.id
	else
		model = Instance.new("Model")
		model.Name = def.id

		local body = Instance.new("Part")
		body.Name = "Body"
		body.Anchored = true -- spawner sets this; for belt we keep it anchored
		body.CanCollide = true
		body.Size = def.size
		body.TopSurface = Enum.SurfaceType.Smooth
		body.BottomSurface = Enum.SurfaceType.Smooth
		body.Material = Enum.Material.SmoothPlastic
		body.Color = if mutation.key == "Gold"
			then mutation.color
			elseif mutation.key == "Rainbow" then mutation.color
			else def.color
		body.Parent = model

		-- "head"/accent
		local head = Instance.new("Part")
		head.Name = "Head"
		head.Anchored = true
		head.CanCollide = false
		head.Size = Vector3.new(def.size.X * 0.7, def.size.Y * 0.35, def.size.Z * 0.7)
		head.Material = Enum.Material.Neon
		head.Color = def.accent
		head.Parent = model

		local rootPart = Instance.new("Part")
		rootPart.Name = "HumanoidRootPart"
		rootPart.Anchored = true
		rootPart.CanCollide = false
		rootPart.Transparency = 1
		rootPart.Size = Vector3.new(2, 2, 1)
		rootPart.Parent = model
		root = rootPart

		-- positions are set when the spawner places the model in the world
		model.PrimaryPart = root
	end

	-- Always add a Humanoid for nametag suppression / chat support, even on procedural bodies
	if not model:FindFirstChildOfClass("Humanoid") then
		local hum = Instance.new("Humanoid")
		hum.MaxHealth = math.huge
		hum.Health = math.huge
		hum.AutoRotate = false
		hum.NameDisplayDistance = 0
		hum.HealthDisplayDistance = 0
		hum.Parent = model
	end

	-- Visual bbillboard
	local primary = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	assert(primary, "Boss model has no parts")
	makeBillboard(primary, def, rarity, mutation, incomePerSec)
	applyAuraEffects(primary, mutation)

	-- Attributes
	local id = instanceId or HttpService:GenerateGUID(false)
	model:SetAttribute("InstanceId", id)
	model:SetAttribute("BossId", def.id)
	model:SetAttribute("Rarity", rarityKey)
	model:SetAttribute("Mutation", mutationKey)
	model:SetAttribute("IncomePerSec", incomePerSec)
	model:SetAttribute("OwnerUserId", 0)

	return model
end

function BossSpawner.computeAndStampIncome(
	model: Model,
	def: BossesConfig.BossDef,
	rarityKey: Rarities.RarityKey,
	mutationKey: Mutations.MutationKey,
	rebirths: number,
	externalMult: number?
)
	local income = BossSpawner.computeIncome(def, rarityKey, mutationKey, rebirths, externalMult)
	model:SetAttribute("IncomePerSec", income)
	local bb = model:FindFirstChild("BossBillboard", true) :: BillboardGui?
	if bb then
		local lbl = bb:FindFirstChild("IncomeLabel", true) :: TextLabel?
		if lbl then
			lbl.Text = string.format("$%s/s", Util.formatNumber(income))
		end
	end
	return income
end

return BossSpawner
