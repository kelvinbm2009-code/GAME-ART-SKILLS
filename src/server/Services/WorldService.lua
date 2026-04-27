--!strict
--[[
	WorldService — Loads islands and dispatches mob spawners.

	Each island defined in Configs/Islands.lua corresponds (optionally) to a model under
	Workspace.Islands.<id>. If missing, a placeholder cylinder is built so the world is
	still navigable while you produce real island models.
]]

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Islands = require(Shared:WaitForChild("Configs"):WaitForChild("Islands"))

local WorldService = {}
local services: any

local islandsFolder: Folder

local function buildPlaceholder(id: string, def: any): Model
	local model = Instance.new("Model")
	model.Name = id

	local base = Instance.new("Part")
	base.Name = "Base"
	base.Size = Vector3.new(400, 12, 400)
	base.Position = def.spawnCFrame.Position - Vector3.new(0, 8, 0)
	base.Anchored = true
	base.TopSurface = Enum.SurfaceType.Smooth
	base.BottomSurface = Enum.SurfaceType.Smooth
	base.Color = Color3.fromRGB(140, 200, 120)
	base.Material = Enum.Material.Grass
	base.Parent = model
	model.PrimaryPart = base

	-- Sandy beach ring.
	local sand = Instance.new("Part")
	sand.Name = "Beach"
	sand.Size = Vector3.new(450, 10, 450)
	sand.Position = base.Position - Vector3.new(0, 1, 0)
	sand.Anchored = true
	sand.Color = Color3.fromRGB(238, 220, 160)
	sand.Material = Enum.Material.Sand
	sand.Parent = model

	-- A simple stone marker to identify island.
	local marker = Instance.new("Part")
	marker.Name = "Marker"
	marker.Shape = Enum.PartType.Cylinder
	marker.Size = Vector3.new(2, 24, 24)
	marker.Position = base.Position + Vector3.new(0, 18, 0)
	marker.Orientation = Vector3.new(0, 0, 90)
	marker.Anchored = true
	marker.Color = Color3.fromRGB(80, 60, 40)
	marker.Material = Enum.Material.Wood
	marker.Parent = model

	local sign = Instance.new("BillboardGui")
	sign.Adornee = marker
	sign.Size = UDim2.new(0, 360, 0, 80)
	sign.StudsOffset = Vector3.new(0, 14, 0)
	sign.AlwaysOnTop = true
	sign.Parent = marker
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 28
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.TextStrokeTransparency = 0.4
	lbl.Text = `{def.displayName}\nLvl {def.recommendedLevel}`
	lbl.Parent = sign

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.CFrame = def.spawnCFrame
	spawn.Anchored = true
	spawn.CanCollide = true
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.Parent = model
	spawn.Neutral = true

	return model
end

local function setupOcean()
	if Workspace:FindFirstChild("Ocean") then
		return
	end
	local ocean = Instance.new("Part")
	ocean.Name = "Ocean"
	ocean.Size = Vector3.new(8000, 4, 8000)
	ocean.Position = Vector3.new(0, 0, 0)
	ocean.Anchored = true
	ocean.Material = Enum.Material.Water
	ocean.Color = Color3.fromRGB(40, 110, 170)
	ocean.Transparency = 0.2
	ocean.TopSurface = Enum.SurfaceType.Smooth
	ocean.BottomSurface = Enum.SurfaceType.Smooth
	ocean.Parent = Workspace
end

local function setupAtmosphere()
	if not Lighting:FindFirstChildOfClass("Atmosphere") then
		local atmo = Instance.new("Atmosphere")
		atmo.Density = 0.3
		atmo.Color = Color3.fromRGB(199, 199, 199)
		atmo.Decay = Color3.fromRGB(106, 112, 125)
		atmo.Glare = 0.5
		atmo.Haze = 1
		atmo.Parent = Lighting
	end
	if not Lighting:FindFirstChildOfClass("Sky") then
		local sky = Instance.new("Sky")
		sky.SkyboxBk = "rbxasset://textures/sky/sky512_bk.tex"
		sky.SkyboxDn = "rbxasset://textures/sky/sky512_dn.tex"
		sky.SkyboxFt = "rbxasset://textures/sky/sky512_ft.tex"
		sky.SkyboxLf = "rbxasset://textures/sky/sky512_lf.tex"
		sky.SkyboxRt = "rbxasset://textures/sky/sky512_rt.tex"
		sky.SkyboxUp = "rbxasset://textures/sky/sky512_up.tex"
		sky.Parent = Lighting
	end
	if not Lighting:FindFirstChildOfClass("BloomEffect") then
		local bloom = Instance.new("BloomEffect")
		bloom.Intensity = 0.3
		bloom.Size = 24
		bloom.Threshold = 1.4
		bloom.Parent = Lighting
	end
	if not Lighting:FindFirstChildOfClass("ColorCorrectionEffect") then
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Saturation = 0.05
		cc.Contrast = 0.05
		cc.Parent = Lighting
	end
	if not Lighting:FindFirstChildOfClass("DepthOfFieldEffect") then
		local dof = Instance.new("DepthOfFieldEffect")
		dof.FarIntensity = 0.05
		dof.FocusDistance = 100
		dof.InFocusRadius = 60
		dof.NearIntensity = 0.02
		dof.Parent = Lighting
	end
end

function WorldService:Init(deps: any)
	services = deps
	setupAtmosphere()
	setupOcean()

	islandsFolder = Workspace:FindFirstChild("Islands") :: Folder
	if not islandsFolder then
		islandsFolder = Instance.new("Folder")
		islandsFolder.Name = "Islands"
		islandsFolder.Parent = Workspace
	end

	for id, def in pairs(Islands) do
		local existing = islandsFolder:FindFirstChild(id)
		if not existing then
			local placeholder = buildPlaceholder(id, def)
			placeholder.Parent = islandsFolder
		end
	end
end

function WorldService:Start()
	-- Spawn mobs for each island.
	for id, def in pairs(Islands) do
		for _, spawnDef in ipairs(def.mobSpawns) do
			task.spawn(function()
				local center = def.spawnCFrame.Position
				for i = 1, spawnDef.count do
					local angle = (i / spawnDef.count) * math.pi * 2
					local r = math.random(20, spawnDef.radius)
					local pos = center + Vector3.new(math.cos(angle) * r, 0, math.sin(angle) * r)
					services.MobService:SpawnAt(spawnDef.mob, pos, islandsFolder:FindFirstChild(id))
					task.wait()
				end
			end)
		end
	end
end

return WorldService
