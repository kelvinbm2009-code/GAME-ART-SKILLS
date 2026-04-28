--!strict
--[[
	BattlegroundService — Procedurally builds compact PvP arenas.

	For each entry in `Configs/Battlegrounds.lua`, this service constructs a small
	fixed-layout map under `Workspace.Battlegrounds.<id>`. The first prototype map
	is "Konoha Training Grounds": a Naruto-styled training square with a central
	open arena, four wooden village buildings around the edges, a handful of
	trees and rocks for light cover, and two low rooftop platforms for vertical
	play. Maps are intentionally compact, symmetric, and highly visible — tuned
	for fast 4–8 player skirmishes rather than exploration.

	Everything is built from primitive Roblox parts so the prototype runs without
	any external models or asset uploads. Swap individual builder functions with
	imported MeshParts later to upgrade the look without changing layout.
]]

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Battlegrounds = require(Shared:WaitForChild("Configs"):WaitForChild("Battlegrounds"))

local BattlegroundService = {}

-- Anime-style palette. Kept saturated but not neon; reads cleanly under the
-- bright `ClockTime = 14` lighting set in default.project.json.
local PALETTE = {
	groundGrass = Color3.fromRGB(132, 196, 108),
	groundDirt = Color3.fromRGB(182, 148, 96),
	arenaSand = Color3.fromRGB(232, 210, 158),
	wallWood = Color3.fromRGB(196, 156, 110),
	frameWood = Color3.fromRGB(96, 64, 40),
	roofRed = Color3.fromRGB(178, 62, 52),
	paper = Color3.fromRGB(244, 236, 214),
	leaf = Color3.fromRGB(72, 148, 84),
	leafDark = Color3.fromRGB(48, 110, 60),
	bark = Color3.fromRGB(110, 78, 54),
	rock = Color3.fromRGB(150, 150, 156),
	konohaRed = Color3.fromRGB(196, 52, 52),
	platform = Color3.fromRGB(168, 124, 84),
}

local function makePart(props: { [string]: any }): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	for key, value in pairs(props) do
		(part :: any)[key] = value
	end
	return part
end

local function makeWedge(props: { [string]: any }): WedgePart
	local wedge = Instance.new("WedgePart")
	wedge.Anchored = true
	wedge.CanCollide = true
	for key, value in pairs(props) do
		(wedge :: any)[key] = value
	end
	return wedge
end

-- ───────────────────── Ground & arena floor ─────────────────────

local function buildGround(parent: Instance, origin: CFrame, size: number)
	local ground = makePart({
		Name = "Ground",
		Size = Vector3.new(size, 4, size),
		CFrame = origin * CFrame.new(0, -2, 0),
		Material = Enum.Material.Grass,
		Color = PALETTE.groundGrass,
		Parent = parent,
	})

	-- Soft dirt ring just inside the perimeter — visual hint that the playspace
	-- ends, without using invisible walls.
	local ringInset = 8
	local ringSize = size - ringInset * 2
	local ring = makePart({
		Name = "DirtRing",
		Size = Vector3.new(ringSize, 0.2, ringSize),
		CFrame = origin * CFrame.new(0, 0.1, 0),
		Material = Enum.Material.Ground,
		Color = PALETTE.groundDirt,
		Transparency = 0.4,
		CanCollide = false,
		Parent = parent,
	})

	-- Central sand arena — the primary fight pit.
	local arenaSize = 80
	local arena = makePart({
		Name = "Arena",
		Size = Vector3.new(arenaSize, 0.4, arenaSize),
		CFrame = origin * CFrame.new(0, 0.2, 0),
		Material = Enum.Material.Sand,
		Color = PALETTE.arenaSand,
		Parent = parent,
	})

	-- Konoha leaf accent on the arena floor (red disc + swirl wedge).
	local leafDisc = makePart({
		Name = "LeafSymbol",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.2, 18, 18),
		CFrame = origin * CFrame.new(0, 0.45, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.SmoothPlastic,
		Color = PALETTE.konohaRed,
		CanCollide = false,
		Parent = parent,
	})

	return ground, ring, arena, leafDisc
end

-- ───────────────────── Buildings ─────────────────────

-- Builds one Konoha-style hut: wooden walls, paper-screen front, sloped red
-- roof. The roof top is walkable so it doubles as a low platform.
local function buildHut(parent: Instance, position: Vector3, yaw: number, label: string)
	local hut = Instance.new("Model")
	hut.Name = label
	hut.Parent = parent

	local width, depth, height = 24, 20, 14
	local base = CFrame.new(position) * CFrame.Angles(0, yaw, 0)

	-- Floor.
	local floor = makePart({
		Name = "Floor",
		Size = Vector3.new(width, 1, depth),
		CFrame = base * CFrame.new(0, 0.5, 0),
		Material = Enum.Material.WoodPlanks,
		Color = PALETTE.platform,
		Parent = hut,
	})
	hut.PrimaryPart = floor

	-- Back wall.
	makePart({
		Name = "BackWall",
		Size = Vector3.new(width, height, 1),
		CFrame = base * CFrame.new(0, height / 2 + 1, -depth / 2),
		Material = Enum.Material.WoodPlanks,
		Color = PALETTE.wallWood,
		Parent = hut,
	})

	-- Side walls.
	for _, sx in ipairs({ -1, 1 }) do
		makePart({
			Name = "SideWall",
			Size = Vector3.new(1, height, depth),
			CFrame = base * CFrame.new(sx * (width / 2), height / 2 + 1, 0),
			Material = Enum.Material.WoodPlanks,
			Color = PALETTE.wallWood,
			Parent = hut,
		})
	end

	-- Front: paper-screen panels with a wooden frame, leaving an open doorway.
	local frameThickness = 1
	local doorWidth = 6
	local panelWidth = (width - doorWidth) / 2
	for i, sx in ipairs({ -1, 1 }) do
		local centerX = sx * (doorWidth / 2 + panelWidth / 2)
		makePart({
			Name = `FrontPanel{i}`,
			Size = Vector3.new(panelWidth, height, frameThickness),
			CFrame = base * CFrame.new(centerX, height / 2 + 1, depth / 2),
			Material = Enum.Material.SmoothPlastic,
			Color = PALETTE.paper,
			Transparency = 0.1,
			Parent = hut,
		})
	end

	-- Top horizontal beam above the doorway.
	makePart({
		Name = "DoorBeam",
		Size = Vector3.new(doorWidth, 2, frameThickness + 0.2),
		CFrame = base * CFrame.new(0, height + 0, depth / 2),
		Material = Enum.Material.Wood,
		Color = PALETTE.frameWood,
		Parent = hut,
	})

	-- Sloped red roof — two wedges meeting at the ridge. The flat top of the
	-- ridge cap acts as a low platform players can hop onto from nearby cover.
	local roofY = height + 2
	local roofWidth = width + 4
	local roofDepth = depth + 4
	local ridgeCap = makePart({
		Name = "RidgeCap",
		Size = Vector3.new(roofWidth, 1, 4),
		CFrame = base * CFrame.new(0, roofY + 4, 0),
		Material = Enum.Material.Slate,
		Color = PALETTE.roofRed,
		Parent = hut,
	})
	for _, sz in ipairs({ -1, 1 }) do
		makeWedge({
			Name = "RoofSlope",
			Size = Vector3.new(roofWidth, 4, roofDepth / 2),
			CFrame = base
				* CFrame.new(0, roofY + 2, sz * (roofDepth / 4))
				* CFrame.Angles(0, sz < 0 and math.pi or 0, 0),
			Material = Enum.Material.Slate,
			Color = PALETTE.roofRed,
			Parent = hut,
		}).TopSurface =
			Enum.SurfaceType.Smooth
	end

	return hut, ridgeCap
end

-- ───────────────────── Trees ─────────────────────

local function buildTree(parent: Instance, position: Vector3)
	local tree = Instance.new("Model")
	tree.Name = "Tree"
	tree.Parent = parent

	local trunkHeight = 12 + math.random() * 4
	local trunk = makePart({
		Name = "Trunk",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(trunkHeight, 2.4, 2.4),
		CFrame = CFrame.new(position + Vector3.new(0, trunkHeight / 2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.Wood,
		Color = PALETTE.bark,
		Parent = tree,
	})
	tree.PrimaryPart = trunk

	-- Foliage: 3 overlapping balls — keeps it stylized and low-poly without
	-- needing meshes. Bright leaf green reads clearly from a distance.
	local foliageY = trunkHeight + 1
	for _, offset in ipairs({
		Vector3.new(0, 2, 0),
		Vector3.new(2.5, 0, 0),
		Vector3.new(-2.5, 0, 0),
		Vector3.new(0, 0, 2.5),
		Vector3.new(0, 0, -2.5),
	}) do
		local diameter = 8 + math.random() * 3
		makePart({
			Name = "Foliage",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(diameter, diameter, diameter),
			CFrame = CFrame.new(position + Vector3.new(0, foliageY, 0) + offset),
			Material = Enum.Material.Grass,
			Color = if math.random() < 0.4 then PALETTE.leafDark else PALETTE.leaf,
			CanCollide = false,
			Parent = tree,
		})
	end

	return tree
end

-- ───────────────────── Rocks ─────────────────────

local function buildRock(parent: Instance, position: Vector3)
	local size = 5 + math.random() * 4
	local rock = makePart({
		Name = "Rock",
		Shape = Enum.PartType.Block,
		Size = Vector3.new(size, size * 0.7, size * 0.9),
		CFrame = CFrame.new(position + Vector3.new(0, size * 0.35, 0)) * CFrame.Angles(
			math.rad(math.random(-15, 15)),
			math.rad(math.random(0, 359)),
			math.rad(math.random(-15, 15))
		),
		Material = Enum.Material.Rock,
		Color = PALETTE.rock,
		Parent = parent,
	})
	return rock
end

-- ───────────────────── Cover platforms ─────────────────────

-- A short wooden platform players can hop onto for a height advantage. Kept
-- intentionally low (~8 studs) so falls don't punish missed jumps and so
-- snipers can't camp far above the action.
local function buildPlatform(parent: Instance, position: Vector3, yaw: number)
	local platform = Instance.new("Model")
	platform.Name = "Platform"
	platform.Parent = parent

	local base = CFrame.new(position) * CFrame.Angles(0, yaw, 0)

	local height = 8
	local top = makePart({
		Name = "Top",
		Size = Vector3.new(14, 1, 10),
		CFrame = base * CFrame.new(0, height, 0),
		Material = Enum.Material.WoodPlanks,
		Color = PALETTE.platform,
		Parent = platform,
	})
	platform.PrimaryPart = top

	for _, offset in ipairs({
		Vector3.new(-6, 0, -4),
		Vector3.new(6, 0, -4),
		Vector3.new(-6, 0, 4),
		Vector3.new(6, 0, 4),
	}) do
		makePart({
			Name = "Leg",
			Size = Vector3.new(1, height, 1),
			CFrame = base * CFrame.new(offset.X, height / 2, offset.Z),
			Material = Enum.Material.Wood,
			Color = PALETTE.frameWood,
			Parent = platform,
		})
	end

	-- Step at the front so the platform is reachable without a wall jump.
	makePart({
		Name = "Step",
		Size = Vector3.new(8, 1, 4),
		CFrame = base * CFrame.new(0, height / 2 + 1, 7),
		Material = Enum.Material.WoodPlanks,
		Color = PALETTE.platform,
		Parent = platform,
	})

	return platform
end

-- ───────────────────── Boundary fence ─────────────────────

-- A short bamboo-style fence that visually marks the playable area without
-- blocking the camera or sightlines.
local function buildFence(parent: Instance, origin: CFrame, size: number)
	local segmentLength = 16
	local half = size / 2
	local heightY = 4
	for axis = 0, 1 do
		for sign = -1, 1, 2 do
			local count = math.floor(size / segmentLength)
			for i = 0, count - 1 do
				local t = (i + 0.5) / count
				local along = -half + t * size
				local localPos
				if axis == 0 then
					localPos = Vector3.new(along, heightY / 2, sign * half)
				else
					localPos = Vector3.new(sign * half, heightY / 2, along)
				end
				local cf = origin * CFrame.new(localPos)
				makePart({
					Name = "FencePost",
					Size = if axis == 0
						then Vector3.new(segmentLength * 0.95, heightY, 0.6)
						else Vector3.new(0.6, heightY, segmentLength * 0.95),
					CFrame = cf,
					Material = Enum.Material.Wood,
					Color = PALETTE.frameWood,
					CanCollide = false,
					Parent = parent,
				})
			end
		end
	end
end

-- ───────────────────── Spawn points ─────────────────────

local function buildSpawnRing(parent: Instance, origin: CFrame, count: number, radius: number)
	for i = 1, count do
		local angle = (i - 1) / count * math.pi * 2
		local offset = Vector3.new(math.cos(angle) * radius, 1, math.sin(angle) * radius)
		local spawn = Instance.new("SpawnLocation")
		spawn.Name = `Spawn{i}`
		spawn.Size = Vector3.new(6, 1, 6)
		spawn.CFrame = origin * CFrame.new(offset)
		spawn.Anchored = true
		spawn.CanCollide = true
		spawn.Neutral = true
		spawn.TopSurface = Enum.SurfaceType.Smooth
		spawn.BottomSurface = Enum.SurfaceType.Smooth
		spawn.Material = Enum.Material.SmoothPlastic
		spawn.Color = PALETTE.konohaRed
		spawn.Parent = parent
	end
end

-- ───────────────────── Signage ─────────────────────

local function buildSign(parent: Instance, origin: CFrame, def: any)
	local post = makePart({
		Name = "SignPost",
		Size = Vector3.new(1, 16, 1),
		CFrame = origin * CFrame.new(0, 8, -50),
		Material = Enum.Material.Wood,
		Color = PALETTE.frameWood,
		Parent = parent,
	})

	local board = makePart({
		Name = "SignBoard",
		Size = Vector3.new(18, 6, 0.4),
		CFrame = origin * CFrame.new(0, 14, -50),
		Material = Enum.Material.WoodPlanks,
		Color = PALETTE.wallWood,
		Parent = parent,
	})

	local gui = Instance.new("BillboardGui")
	gui.Adornee = board
	gui.Size = UDim2.new(0, 360, 0, 90)
	gui.StudsOffset = Vector3.new(0, 8, 0)
	gui.AlwaysOnTop = true
	gui.Parent = board

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 28
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextStrokeTransparency = 0.4
	label.Text = `{def.displayName}\n{def.minPlayers}–{def.maxPlayers} players`
	label.Parent = gui

	return post, board
end

-- ───────────────────── Konoha builder (composed) ─────────────────────

local function buildKonoha(model: Model, def: any)
	local origin = def.origin
	local size = def.size

	buildGround(model, origin, size)
	buildFence(model, origin, size)
	buildSign(model, origin, def)

	-- Four buildings, one per side, facing the central arena. Building positions
	-- sit on the diagonals so players running between huts cross the arena
	-- rather than hugging the perimeter.
	local hutOffset = size / 2 - 32
	local hutLayouts = {
		{ pos = Vector3.new(hutOffset, 0, hutOffset), yaw = math.rad(-135), name = "HutNorthEast" },
		{ pos = Vector3.new(-hutOffset, 0, hutOffset), yaw = math.rad(135), name = "HutNorthWest" },
		{ pos = Vector3.new(hutOffset, 0, -hutOffset), yaw = math.rad(-45), name = "HutSouthEast" },
		{ pos = Vector3.new(-hutOffset, 0, -hutOffset), yaw = math.rad(45), name = "HutSouthWest" },
	}
	for _, layout in ipairs(hutLayouts) do
		local worldPos = (origin * CFrame.new(layout.pos)).Position
		buildHut(model, worldPos, layout.yaw, layout.name)
	end

	-- Two low platforms on the cardinal axes — gives every player a quick
	-- vertical option without dominating sightlines from a single roof.
	local platOffset = size / 2 - 18
	for _, layout in ipairs({
		{ pos = Vector3.new(0, 0, platOffset), yaw = math.rad(180) },
		{ pos = Vector3.new(0, 0, -platOffset), yaw = 0 },
	}) do
		local worldPos = (origin * CFrame.new(layout.pos)).Position
		buildPlatform(model, worldPos, layout.yaw)
	end

	-- Trees: ring just outside the arena, tucked between huts/platforms so they
	-- never block the spawn-to-arena sightline.
	local treeRadius = 70
	for i = 1, 12 do
		local angle = (i - 0.5) / 12 * math.pi * 2
		local jitter = (math.random() - 0.5) * 6
		local worldPos = (origin * CFrame.new(
			math.cos(angle) * (treeRadius + jitter),
			0,
			math.sin(angle) * (treeRadius + jitter)
		)).Position
		buildTree(model, worldPos)
	end

	-- Rocks: clustered just outside the arena ring to provide knee-height cover
	-- for slides / dashes during close-range fights.
	for i = 1, 10 do
		local angle = (i / 10) * math.pi * 2 + math.rad(15)
		local worldPos = (origin * CFrame.new(math.cos(angle) * 48, 0, math.sin(angle) * 48)).Position
		buildRock(model, worldPos)
	end

	buildSpawnRing(model, origin, def.maxPlayers, size / 2 - 28)
end

local function buildBattleground(id: string, def: any): Model
	local model = Instance.new("Model")
	model.Name = id

	if def.theme == "konoha" then
		buildKonoha(model, def)
	else
		warn(`[BattlegroundService] Unknown theme '{def.theme}' for '{id}'; skipping.`)
	end

	return model
end

-- ───────────────────── Lifecycle ─────────────────────

function BattlegroundService:Init(_deps: any)
	local container = Workspace:FindFirstChild("Battlegrounds") :: Folder
	if not container then
		container = Instance.new("Folder")
		container.Name = "Battlegrounds"
		container.Parent = Workspace
	end

	for id, def in pairs(Battlegrounds) do
		if container:FindFirstChild(id) then
			continue
		end
		local model = buildBattleground(id, def)
		model.Parent = container
	end
end

return BattlegroundService
