--!strict
--[[
	ImpactController — Spawns world-space impact effects: scorch decals on the
	ground, debris parts, expanding shockwave rings, and full-screen flashes.

	The decals/debris ARE part of the world (visible to all clients on this
	machine — but each client renders its own copy locally). They auto-clean
	after a short lifetime to keep workspace tidy.

	Shockwave rings use TweenService to scale a transparent ring mesh from
	0 → max radius while fading out — a classic "impact pop" pattern.

	Screen flashes are implemented as a fullscreen ScreenGui with a Frame
	whose BackgroundTransparency is tweened from `peakAlpha` → 1.
]]

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local ImpactController = {}

local SCORCH_TEX = "rbxassetid://297225415"
local localPlayer = Players.LocalPlayer

local fxFolder: Folder

local function ensureFolder(): Folder
	if fxFolder and fxFolder.Parent then
		return fxFolder
	end
	local f = Workspace:FindFirstChild("ClientImpactFX")
	if f and f:IsA("Folder") then
		fxFolder = f
		return fxFolder
	end
	fxFolder = Instance.new("Folder")
	fxFolder.Name = "ClientImpactFX"
	fxFolder.Parent = Workspace
	return fxFolder
end

local function newPart(props: { [string]: any }): BasePart
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	for k, v in pairs(props) do
		(p :: any)[k] = v
	end
	p.Parent = ensureFolder()
	return p
end

-- ─── SCORCH DECAL ────────────────────────────────────────────────────────────
-- Stamps a decal on the floor below `worldPos`. Auto-fades over `lifetime` s.
function ImpactController:Scorch(
	worldPos: Vector3,
	opts: {
		radius: number?,
		color: Color3?,
		lifetime: number?,
		texture: string?,
	}?
)
	opts = opts or {}
	local radius = (opts and opts.radius) or 8
	local color = (opts and opts.color) or Color3.fromRGB(40, 20, 20)
	local lifetime = (opts and opts.lifetime) or 6
	local texture = (opts and opts.texture) or SCORCH_TEX

	-- Raycast straight down to find the floor.
	local rayParams = RaycastParams.new()
	rayParams.FilterDescendantsInstances = { ensureFolder(), localPlayer.Character or Instance.new("Folder") }
	rayParams.FilterType = Enum.RaycastFilterType.Exclude

	local hit = Workspace:Raycast(worldPos + Vector3.new(0, 1, 0), Vector3.new(0, -200, 0), rayParams)
	local pos = hit and hit.Position or worldPos

	local decalPart = newPart({
		Size = Vector3.new(radius * 2, 0.05, radius * 2),
		CFrame = CFrame.new(pos + Vector3.new(0, 0.02, 0)),
		Color = color,
		Transparency = 1, -- the part is invisible, only the decal shows
	})

	local decal = Instance.new("Decal")
	decal.Texture = texture
	decal.Face = Enum.NormalId.Top
	decal.Color3 = color
	decal.Transparency = 0.15
	decal.Parent = decalPart

	-- Linger fully opaque for half lifetime, then fade out.
	task.delay(lifetime * 0.5, function()
		if decal.Parent then
			TweenService:Create(decal, TweenInfo.new(lifetime * 0.5), { Transparency = 1 }):Play()
		end
	end)
	Debris:AddItem(decalPart, lifetime + 0.2)
end

-- ─── SHOCKWAVE RING ──────────────────────────────────────────────────────────
-- Expanding torus-style ring of light at `worldPos`. Uses a thin cylinder
-- which is fine for a flat-ground arena.
function ImpactController:Shockwave(
	worldPos: Vector3,
	opts: {
		startRadius: number?,
		endRadius: number?,
		color: Color3?,
		thickness: number?,
		duration: number?,
	}
)
	local startR = opts.startRadius or 1
	local endR = opts.endRadius or 24
	local color = opts.color or Color3.fromRGB(255, 100, 60)
	local thickness = opts.thickness or 0.4
	local duration = opts.duration or 0.55

	local part = newPart({
		Shape = Enum.PartType.Cylinder,
		Material = Enum.Material.Neon,
		Color = color,
		Size = Vector3.new(thickness, startR * 2, startR * 2),
		CFrame = CFrame.new(worldPos + Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Transparency = 0.05,
	})

	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = endR
	light.Brightness = 4
	light.Parent = part

	local info = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(part, info, {
		Size = Vector3.new(thickness, endR * 2, endR * 2),
		Transparency = 1,
	}):Play()
	TweenService:Create(light, info, { Brightness = 0 }):Play()
	Debris:AddItem(part, duration + 0.15)
end

-- ─── DEBRIS PHYSICS ──────────────────────────────────────────────────────────
-- Throws `count` small unanchored chunks outward from `worldPos`.
function ImpactController:Debris(
	worldPos: Vector3,
	opts: {
		count: number?,
		speed: number?,
		color: Color3?,
		size: Vector3?,
		lifetime: number?,
	}
)
	local count = opts.count or 12
	local speed = opts.speed or 60
	local color = opts.color or Color3.fromRGB(140, 130, 120)
	local size = opts.size or Vector3.new(0.8, 0.8, 0.8)
	local lifetime = opts.lifetime or 2.4

	for _ = 1, count do
		local p = Instance.new("Part")
		p.Size = size * (0.6 + math.random() * 0.8)
		p.CFrame = CFrame.new(worldPos + Vector3.new(0, 0.5, 0))
			* CFrame.Angles(math.random() * 6.28, math.random() * 6.28, 0)
		p.Color = color
		p.Material = Enum.Material.Slate
		p.Anchored = false
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Parent = ensureFolder()

		local dir = Vector3.new(math.random() - 0.5, math.random() * 0.6 + 0.4, math.random() - 0.5).Unit
		p.AssemblyLinearVelocity = dir * speed * (0.6 + math.random() * 0.8)
		p.AssemblyAngularVelocity = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 20

		Debris:AddItem(p, lifetime)
	end
end

-- ─── SCREEN FLASH ────────────────────────────────────────────────────────────
-- Fullscreen flash overlay. Use sparingly — only on ult-tier moments.
function ImpactController:ScreenFlash(color: Color3, peakAlpha: number?, duration: number?)
	local pg = localPlayer:FindFirstChildOfClass("PlayerGui")
	if not pg then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "ImpactFlash"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 999
	gui.Parent = pg

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = 1 - (peakAlpha or 0.85)
	frame.BorderSizePixel = 0
	frame.Parent = gui

	local dur = duration or 0.45
	TweenService:Create(frame, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 1,
	}):Play()
	Debris:AddItem(gui, dur + 0.2)
end

-- ─── CRACK DECAL CHAIN ───────────────────────────────────────────────────────
-- Lays a chain of glowing fissure parts radiating outward from `worldPos`,
-- evoking the post-Granite Blast crater pattern. Used by the Ryu ult.
function ImpactController:Fissures(
	worldPos: Vector3,
	opts: {
		count: number?,
		length: number?,
		color: Color3?,
		lifetime: number?,
	}
)
	local count = opts.count or 8
	local length = opts.length or 14
	local color = opts.color or Color3.fromRGB(255, 90, 50)
	local lifetime = opts.lifetime or 5

	for i = 1, count do
		local angle = (i / count) * math.pi * 2 + (math.random() - 0.5) * 0.2
		local dir = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local len = length * (0.6 + math.random() * 0.8)
		local p = newPart({
			Size = Vector3.new(0.4, 0.05, len),
			Material = Enum.Material.Neon,
			Color = color,
			CFrame = CFrame.lookAt(
				worldPos + Vector3.new(0, 0.05, 0) + dir * (len * 0.5),
				worldPos + Vector3.new(0, 0.05, 0)
			),
			Transparency = 0.1,
		})
		TweenService:Create(p, TweenInfo.new(lifetime, Enum.EasingStyle.Linear), {
			Transparency = 1,
		}):Play()
		Debris:AddItem(p, lifetime + 0.1)
	end
end

function ImpactController:Init() end

return ImpactController
