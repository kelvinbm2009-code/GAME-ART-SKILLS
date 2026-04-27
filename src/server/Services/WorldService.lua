--!strict
--[[
	WorldService — Builds the playable world procedurally on server start.

	Layout
		┌────────── Lobby (center) ──────────┐
		│         Spawn pad + signs          │
		└────────────────────────────────────┘
		Plot 1 | Plot 2 | Plot 3 | … | Plot N

	Each plot is a flat tile with:
		- Floor (BasePart)
		- Fence walls (decorative)
		- Sign (BillboardGui with owner name)
		- Conveyor (a moving SurfaceGui-textured belt)
		- BeltSpawnAttachment (Attachment) — where new bosses spawn
		- BeltExitAttachment (Attachment) — where unclaimed bosses fall off
		- PodiumSlots (Folder of CFrame attachments, indexed 1..N)
		- ClaimZone (Part) — players inside this zone (if owner) can claim bosses

	Other services read these via WorldService:GetPlot(index).
]]

local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))

local WorldService = {}
WorldService._plots = {} :: { [number]: PlotRig }
WorldService._lobby = nil :: Folder?

export type PlotRig = {
	index: number,
	model: Model,
	floor: BasePart,
	sign: BasePart,
	signLabel: TextLabel,
	conveyor: BasePart,
	beltSpawn: Attachment,
	beltExit: Attachment,
	podiumSlots: { Attachment },
	claimZone: BasePart,
	stealZone: BasePart, -- where rivals can stand to steal placed bosses
	origin: CFrame,
}

local function newPart(parent: Instance, props: { [string]: any }): BasePart
	local p = Instance.new("Part")
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Anchored = true
	p.CanCollide = true
	for k, v in pairs(props) do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

local function newAttachment(parent: BasePart, name: string, offset: Vector3): Attachment
	local a = Instance.new("Attachment")
	a.Name = name
	a.Position = offset
	a.Parent = parent
	return a
end

local function buildLobby(rootCFrame: CFrame): Folder
	local lobby = Instance.new("Folder")
	lobby.Name = "Lobby"

	local pad = newPart(lobby, {
		Name = "SpawnPad",
		Size = Vector3.new(40, 1, 40),
		CFrame = rootCFrame,
		Color = Color3.fromRGB(60, 60, 80),
		Material = Enum.Material.SmoothPlastic,
	})
	-- spawn point
	local sp = Instance.new("SpawnLocation")
	sp.Name = "Spawn"
	sp.Anchored = true
	sp.CanCollide = true
	sp.Size = Vector3.new(8, 1, 8)
	sp.CFrame = rootCFrame * CFrame.new(0, 1, 0)
	sp.TopSurface = Enum.SurfaceType.Smooth
	sp.BottomSurface = Enum.SurfaceType.Smooth
	sp.Material = Enum.Material.Neon
	sp.Color = Color3.fromRGB(120, 200, 255)
	sp.Neutral = true
	sp.AllowTeamChangeOnTouch = false
	sp.Duration = 0
	sp.Parent = lobby

	-- floating sign
	local signPart = newPart(lobby, {
		Name = "Banner",
		Size = Vector3.new(28, 6, 1),
		CFrame = rootCFrame * CFrame.new(0, 14, -10),
		Color = Color3.fromRGB(20, 20, 30),
		Material = Enum.Material.Neon,
	})
	local bg = Instance.new("BillboardGui")
	bg.Adornee = signPart
	bg.Size = UDim2.new(20, 0, 4, 0)
	bg.AlwaysOnTop = true
	bg.LightInfluence = 0
	bg.MaxDistance = 1000
	bg.Parent = signPart
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.fromScale(1, 1)
	title.Text = Constants.Game.NAME
	title.TextColor3 = Color3.fromRGB(255, 220, 80)
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.TextStrokeTransparency = 0.4
	title.Parent = bg

	pad.Parent = lobby
	lobby.Parent = Workspace
	return lobby
end

local function buildPlot(index: number, originCFrame: CFrame): PlotRig
	local model = Instance.new("Model")
	model.Name = `Plot_{index}`

	local floor = newPart(model, {
		Name = "Floor",
		Size = Vector3.new(Constants.Plot.WIDTH, 1, Constants.Plot.DEPTH),
		CFrame = originCFrame,
		Color = Color3.fromRGB(48, 48, 64),
		Material = Enum.Material.SmoothPlastic,
	})

	-- Fence (4 walls, low so it's visual-only; players walk through gates)
	local function fence(name: string, offset: Vector3, size: Vector3)
		newPart(model, {
			Name = name,
			Size = size,
			CFrame = originCFrame * CFrame.new(offset),
			Color = Color3.fromRGB(80, 80, 120),
			Material = Enum.Material.Metal,
			CanCollide = false,
			Transparency = 0.4,
		})
	end
	fence(
		"FenceN",
		Vector3.new(0, Constants.Plot.FENCE_HEIGHT / 2, -Constants.Plot.DEPTH / 2),
		Vector3.new(Constants.Plot.WIDTH, Constants.Plot.FENCE_HEIGHT, 1)
	)
	fence(
		"FenceS",
		Vector3.new(0, Constants.Plot.FENCE_HEIGHT / 2, Constants.Plot.DEPTH / 2),
		Vector3.new(Constants.Plot.WIDTH, Constants.Plot.FENCE_HEIGHT, 1)
	)
	fence(
		"FenceW",
		Vector3.new(-Constants.Plot.WIDTH / 2, Constants.Plot.FENCE_HEIGHT / 2, 0),
		Vector3.new(1, Constants.Plot.FENCE_HEIGHT, Constants.Plot.DEPTH)
	)
	fence(
		"FenceE",
		Vector3.new(Constants.Plot.WIDTH / 2, Constants.Plot.FENCE_HEIGHT / 2, 0),
		Vector3.new(1, Constants.Plot.FENCE_HEIGHT, Constants.Plot.DEPTH)
	)

	-- Owner sign at the front of the plot
	local sign = newPart(model, {
		Name = "Sign",
		Size = Vector3.new(10, 4, 1),
		CFrame = originCFrame * CFrame.new(0, 8, Constants.Plot.DEPTH / 2 - 2),
		Color = Color3.fromRGB(20, 20, 30),
		Material = Enum.Material.Neon,
	})
	local signGui = Instance.new("BillboardGui")
	signGui.Adornee = sign
	signGui.Size = UDim2.new(10, 0, 3, 0)
	signGui.AlwaysOnTop = true
	signGui.LightInfluence = 0
	signGui.MaxDistance = 600
	signGui.Parent = sign
	local signLabel = Instance.new("TextLabel")
	signLabel.BackgroundTransparency = 1
	signLabel.Size = UDim2.fromScale(1, 1)
	signLabel.Text = `Plot {index}\n[ Empty ]`
	signLabel.TextColor3 = Color3.fromRGB(255, 220, 100)
	signLabel.Font = Enum.Font.GothamBlack
	signLabel.TextScaled = true
	signLabel.TextStrokeTransparency = 0.5
	signLabel.Parent = signGui

	-- Conveyor: a long beltway running along the front of the plot
	local conveyor = newPart(model, {
		Name = "Conveyor",
		Size = Vector3.new(6, 1, Constants.Plot.CONVEYOR_LENGTH),
		CFrame = originCFrame * CFrame.new(-Constants.Plot.WIDTH / 2 + 6, 1.5, 0),
		Color = Color3.fromRGB(40, 40, 60),
		Material = Enum.Material.Metal,
	})
	-- Visualize the belt direction with an SurfaceGui (cosmetic)
	conveyor.AssemblyLinearVelocity = Vector3.new(0, 0, Constants.Plot.CONVEYOR_SPEED)

	local beltSpawn = newAttachment(conveyor, "BeltSpawn", Vector3.new(0, 1, -Constants.Plot.CONVEYOR_LENGTH / 2 + 2))
	local beltExit = newAttachment(conveyor, "BeltExit", Vector3.new(0, 1, Constants.Plot.CONVEYOR_LENGTH / 2 - 2))

	-- Podium grid: 4 wide x 3 deep grid of attachments on the floor
	local podiumSlots = {} :: { Attachment }
	local cols = 4
	local rows = math.ceil(Constants.Plot.PODIUM_SLOTS / cols)
	local spacing = Constants.Plot.PODIUM_SPACING
	local startX = -((cols - 1) * spacing) / 2
	local startZ = -((rows - 1) * spacing) / 2 + 8
	local i = 0
	for r = 1, rows do
		for c = 1, cols do
			i += 1
			if i > Constants.Plot.PODIUM_SLOTS then
				break
			end
			local pos = Vector3.new(startX + (c - 1) * spacing + 8, 1.5, startZ + (r - 1) * spacing)
			local att = newAttachment(floor, `Slot_{i}`, pos)
			-- visualize with a small disc
			local disc = newPart(model, {
				Name = `SlotDisc_{i}`,
				Size = Vector3.new(spacing * 0.7, 0.4, spacing * 0.7),
				CFrame = originCFrame * CFrame.new(pos),
				Color = Color3.fromRGB(70, 70, 100),
				Material = Enum.Material.Neon,
				Transparency = 0.5,
				CanCollide = false,
			})
			disc:SetAttribute("SlotIndex", i)
			table.insert(podiumSlots, att)
		end
	end

	-- Claim zone: the strip along the conveyor (only owner can claim while inside)
	local claimZone = newPart(model, {
		Name = "ClaimZone",
		Size = Vector3.new(8, 6, Constants.Plot.CONVEYOR_LENGTH),
		CFrame = originCFrame * CFrame.new(-Constants.Plot.WIDTH / 2 + 12, 4, 0),
		Color = Color3.fromRGB(255, 220, 100),
		Material = Enum.Material.ForceField,
		CanCollide = false,
		Transparency = 0.85,
	})
	-- Steal zone: the rest of the floor (where rivals stand)
	local stealZone = newPart(model, {
		Name = "StealZone",
		Size = Vector3.new(Constants.Plot.WIDTH - 16, 1, Constants.Plot.DEPTH - 4),
		CFrame = originCFrame * CFrame.new(8, 0.6, 0),
		Color = Color3.fromRGB(100, 100, 100),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		Transparency = 1,
	})

	model.PrimaryPart = floor
	model.Parent = Workspace

	return {
		index = index,
		model = model,
		floor = floor,
		sign = sign,
		signLabel = signLabel,
		conveyor = conveyor,
		beltSpawn = beltSpawn,
		beltExit = beltExit,
		podiumSlots = podiumSlots,
		claimZone = claimZone,
		stealZone = stealZone,
		origin = originCFrame,
	}
end

function WorldService:GetPlot(index: number): PlotRig?
	return self._plots[index]
end

function WorldService:GetAllPlots(): { [number]: PlotRig }
	return self._plots
end

function WorldService:Start()
	-- Plots arranged in a row, lobby at center on -Z side
	local total = Constants.Plot.MAX_PLOTS
	local plotPitch = Constants.Plot.WIDTH + Constants.Plot.GAP
	local startX = -(total - 1) * plotPitch / 2

	self._lobby = buildLobby(CFrame.new(0, 0, 80))

	for i = 1, total do
		local cf = CFrame.new(startX + (i - 1) * plotPitch, 0, -40)
		self._plots[i] = buildPlot(i, cf)
	end

	-- Container for live boss instances (server-only side, but parented to Workspace
	-- so they replicate to all clients).
	if not Workspace:FindFirstChild("LiveBosses") then
		local f = Instance.new("Folder")
		f.Name = "LiveBosses"
		f.Parent = Workspace
	end
end

return WorldService
