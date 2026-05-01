--!strict
--[[
	VFX.Presets — Builders that assemble VFX rigs at runtime.

	Each preset returns a function that takes (parent: Instance, options: table?) and
	emits a fully-configured set of ParticleEmitter / Beam / Trail / Light objects.
	The returned cleanup function is the caller's responsibility to invoke.

	All asset IDs here are placeholders from the public Roblox library — replace with
	your own decals/textures for higher fidelity. The builder structure is what gives
	the "AAA-feeling" with layered emitters, light flicker, and timed fades.
]]

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

-- Placeholder texture IDs — Roblox public library.
local TEX = {
	smoke = "rbxassetid://244514357",
	spark = "rbxassetid://243660364",
	fire = "rbxassetid://2273224484",
	soft = "rbxassetid://6886124400",
	beam = "rbxassetid://446111271",
	star = "rbxassetid://285821613",
	flash = "rbxassetid://7203099101",
	swirl = "rbxassetid://1138738156",
}

local Presets = {}

local function ensureAttachment(part: BasePart, name: string?): Attachment
	local a = Instance.new("Attachment")
	a.Name = name or "VfxAttach"
	a.Parent = part
	return a
end

local function quickFade(instance: Instance, time: number, after: () -> ()?)
	task.delay(time, function()
		if instance and instance.Parent then
			pcall(after :: any)
			instance:Destroy()
		end
	end)
end

local function makeEmitter(parent: Instance, props: { [string]: any }): ParticleEmitter
	local p = Instance.new("ParticleEmitter")
	for k, v in pairs(props) do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

local function makeLight(parent: Instance, color: Color3, range: number, brightness: number): PointLight
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = range
	l.Brightness = brightness
	l.Parent = parent
	return l
end

-- ─── NARUTO ──────────────────────────────────────────────────────────────────
function Presets.RasenganOrb(parent: BasePart, opts: { color: Color3? }?)
	local color = (opts and opts.color) or Color3.fromRGB(120, 200, 255)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = ColorSequence.new(color),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.5),
			NumberSequenceKeypoint.new(1, 0.2),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.4, 0.5),
		Rate = 220,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-720, 720),
		Speed = NumberRange.new(0, 0),
		Drag = 1,
	})
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(color),
		LightEmission = 1,
		Size = NumberSequence.new(0.4),
		Transparency = NumberSequence.new(0.1),
		Lifetime = NumberRange.new(0.25, 0.4),
		Rate = 90,
		Speed = NumberRange.new(8, 14),
		SpreadAngle = Vector2.new(180, 180),
	})
	local light = makeLight(parent, color, 18, 4)
	quickFade(attach, 1.4)
	quickFade(light, 1.4)
end

function Presets.LightningStream(parent: BasePart)
	local color = Color3.fromRGB(180, 220, 255)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(color),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.4),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new(0.2),
		Lifetime = NumberRange.new(0.2, 0.4),
		Rate = 400,
		Speed = NumberRange.new(20, 40),
		SpreadAngle = Vector2.new(15, 15),
	})
	makeLight(parent, color, 12, 3)
	quickFade(attach, 1.0)
end

function Presets.BlackFlame(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.fire,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 0, 60)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(10, 0, 20)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
		}),
		LightEmission = 0.7,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 2),
			NumberSequenceKeypoint.new(1, 0.4),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.6, 1.0),
		Rate = 140,
		Speed = NumberRange.new(2, 5),
		SpreadAngle = Vector2.new(40, 40),
	})
	makeLight(parent, Color3.fromRGB(120, 0, 200), 15, 2)
	quickFade(attach, 2.5)
end

function Presets.KamuiPortal(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = ColorSequence.new(Color3.fromRGB(200, 60, 120)),
		LightEmission = 0.8,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(0.5, 3),
			NumberSequenceKeypoint.new(1, 0.2),
		}),
		Transparency = NumberSequence.new(0.1),
		Lifetime = NumberRange.new(0.4, 0.6),
		Rate = 200,
		RotSpeed = NumberRange.new(-360, 360),
		Speed = NumberRange.new(0, 0),
	})
	makeLight(parent, Color3.fromRGB(220, 60, 140), 10, 5)
	quickFade(attach, 0.9)
end

function Presets.SusanooConstruct(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.fire,
		Color = ColorSequence.new(Color3.fromRGB(120, 200, 255)),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 4),
			NumberSequenceKeypoint.new(1, 0.5),
		}),
		Transparency = NumberSequence.new(0.2),
		Lifetime = NumberRange.new(0.6, 1.0),
		Rate = 60,
		Speed = NumberRange.new(0, 6),
	})
	makeLight(parent, Color3.fromRGB(120, 200, 255), 30, 5)
	quickFade(attach, 8)
end

-- ─── BLEACH ──────────────────────────────────────────────────────────────────
function Presets.CrescentSlash(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(Color3.fromRGB(60, 80, 220)),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 14),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.4, 0.6),
		Rate = 0,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(80, 80),
		Rotation = NumberRange.new(0, 360),
	})
	makeLight(parent, Color3.fromRGB(80, 120, 255), 16, 4)
	quickFade(attach, 1.0)
end

function Presets.CeroBeam(parent: BasePart)
	local color = Color3.fromRGB(220, 60, 60)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(color),
		LightEmission = 1,
		Size = NumberSequence.new(8),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.3, 0.5),
		Rate = 600,
		Speed = NumberRange.new(0, 0),
	})
	makeLight(parent, color, 20, 6)
	quickFade(attach, 1.2)
end

function Presets.HollowAura(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.smoke,
		Color = ColorSequence.new(Color3.fromRGB(0, 0, 0)),
		LightEmission = 0,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 4),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(1, 2),
		Rate = 30,
		Speed = NumberRange.new(2, 6),
		SpreadAngle = Vector2.new(180, 180),
	})
	makeLight(parent, Color3.fromRGB(220, 30, 30), 14, 2)
	quickFade(attach, 12)
end

function Presets.FlashStep(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.soft,
		Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 2),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new(0.1),
		Lifetime = NumberRange.new(0.15, 0.25),
		Rate = 0,
		Speed = NumberRange.new(0, 0),
	})
	(attach :: any).EmittingEnabled = true
	quickFade(attach, 0.4)
end

function Presets.BankaiAscension(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.flash,
		Color = ColorSequence.new(Color3.fromRGB(220, 220, 255)),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 16),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.8, 1.4),
		Rate = 30,
		Speed = NumberRange.new(20, 40),
		SpreadAngle = Vector2.new(180, 180),
	})
	makeLight(parent, Color3.fromRGB(220, 220, 255), 60, 8)
	quickFade(attach, 6)
end

-- ─── JUJUTSU KAISEN ─────────────────────────────────────────────────────────
function Presets.CrimsonSlash(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(Color3.fromRGB(180, 30, 30)),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 12),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.4, 0.5),
		Rate = 0,
		Speed = NumberRange.new(60, 60),
	})
	makeLight(parent, Color3.fromRGB(255, 50, 50), 14, 4)
	quickFade(attach, 0.8)
end

function Presets.HollowPurpleOrb(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = ColorSequence.new(Color3.fromRGB(160, 40, 220)),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 6),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.6, 1.0),
		Rate = 200,
		RotSpeed = NumberRange.new(-720, 720),
		Speed = NumberRange.new(0, 4),
	})
	makeLight(parent, Color3.fromRGB(160, 40, 220), 25, 8)
	quickFade(attach, 1.6)
end

function Presets.VoidBubble(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.soft,
		Color = ColorSequence.new(Color3.fromRGB(20, 20, 40)),
		LightEmission = 0,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(1, 24),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 0.5),
		}),
		Lifetime = NumberRange.new(1.0, 1.5),
		Rate = 60,
		Speed = NumberRange.new(2, 4),
		SpreadAngle = Vector2.new(180, 180),
	})
	makeLight(parent, Color3.fromRGB(60, 30, 90), 22, 2)
	quickFade(attach, 4)
end

function Presets.ShockwavePunch(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.flash,
		Color = ColorSequence.new(Color3.fromRGB(255, 255, 200)),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(1, 8),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.5, 0.8),
		Rate = 0,
		Speed = NumberRange.new(0, 0),
	})
	makeLight(parent, Color3.fromRGB(255, 240, 180), 18, 6)
	quickFade(attach, 1.2)
end

function Presets.DomainExpansion(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.flash,
		Color = ColorSequence.new(Color3.fromRGB(20, 20, 40)),
		LightEmission = 0,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 80),
		}),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(1.5, 2.5),
		Rate = 5,
		Speed = NumberRange.new(0, 0),
	})
	makeLight(parent, Color3.fromRGB(80, 0, 180), 80, 10)
	quickFade(attach, 8)
end

-- ─── DRAGON BALL Z ──────────────────────────────────────────────────────────
function Presets.KamehamehaBeam(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(Color3.fromRGB(120, 200, 255)),
		LightEmission = 1,
		Size = NumberSequence.new(10),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.4, 0.6),
		Rate = 800,
		Speed = NumberRange.new(0, 0),
	})
	makeLight(parent, Color3.fromRGB(120, 200, 255), 25, 8)
	quickFade(attach, 1.5)
end

function Presets.KaiokenAura(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.fire,
		Color = ColorSequence.new(Color3.fromRGB(255, 60, 60)),
		LightEmission = 0.9,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.5),
			NumberSequenceKeypoint.new(1, 4),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.5, 0.8),
		Rate = 80,
		Speed = NumberRange.new(4, 8),
		SpreadAngle = Vector2.new(20, 20),
	})
	makeLight(parent, Color3.fromRGB(255, 60, 60), 20, 4)
	quickFade(attach, 12)
end

function Presets.FinalFlashBeam(parent: BasePart)
	local color = Color3.fromRGB(255, 240, 80)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(color),
		LightEmission = 1,
		Size = NumberSequence.new(14),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.5, 0.8),
		Rate = 1000,
		Speed = NumberRange.new(0, 0),
	})
	makeLight(parent, color, 35, 10)
	quickFade(attach, 2)
end

function Presets.BlindingFlash(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.flash,
		Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 50),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.6, 0.8),
		Rate = 0,
	})
	makeLight(parent, Color3.fromRGB(255, 255, 255), 80, 15)
	quickFade(attach, 1)
end

function Presets.SpiritBomb(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = ColorSequence.new(Color3.fromRGB(120, 220, 255)),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(0.5, 14),
			NumberSequenceKeypoint.new(1, 12),
		}),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(2, 3.5),
		Rate = 400,
		RotSpeed = NumberRange.new(-180, 180),
		Speed = NumberRange.new(0, 2),
	})
	makeLight(parent, Color3.fromRGB(120, 220, 255), 60, 10)
	quickFade(attach, 6)
end

-- ─── ONE PIECE — FIRE ───────────────────────────────────────────────────────
function Presets.FireFist(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.fire,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 220, 60)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 80, 20)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 20, 0)),
		}),
		LightEmission = 0.8,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 6),
			NumberSequenceKeypoint.new(1, 0.5),
		}),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.6, 1.0),
		Rate = 200,
		Speed = NumberRange.new(40, 60),
		SpreadAngle = Vector2.new(8, 8),
	})
	makeLight(parent, Color3.fromRGB(255, 120, 30), 20, 6)
	quickFade(attach, 1.6)
end

function Presets.FireBullets(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(Color3.fromRGB(255, 160, 30)),
		LightEmission = 1,
		Size = NumberSequence.new(0.4),
		Lifetime = NumberRange.new(0.3, 0.5),
		Rate = 400,
		Speed = NumberRange.new(80, 100),
		SpreadAngle = Vector2.new(4, 4),
	})
	makeLight(parent, Color3.fromRGB(255, 160, 30), 12, 3)
	quickFade(attach, 0.8)
end

function Presets.HeatWave(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.smoke,
		Color = ColorSequence.new(Color3.fromRGB(255, 180, 60)),
		LightEmission = 0.4,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 4),
			NumberSequenceKeypoint.new(1, 8),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.3),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.6, 1.0),
		Rate = 150,
		Speed = NumberRange.new(15, 25),
		SpreadAngle = Vector2.new(20, 20),
	})
	makeLight(parent, Color3.fromRGB(255, 180, 60), 18, 3)
	quickFade(attach, 1.4)
end

function Presets.FireRain(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.fire,
		Color = ColorSequence.new(Color3.fromRGB(255, 100, 30)),
		LightEmission = 0.8,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 3),
			NumberSequenceKeypoint.new(1, 0.5),
		}),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(1.2, 1.6),
		Rate = 90,
		Speed = NumberRange.new(40, 60),
		Acceleration = Vector3.new(0, -120, 0),
		SpreadAngle = Vector2.new(180, 180),
	})
	makeLight(parent, Color3.fromRGB(255, 100, 30), 30, 4)
	quickFade(attach, 6)
end

function Presets.EnteiBlast(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.fire,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 120)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 80, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 0, 0)),
		}),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 14),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.8, 1.4),
		Rate = 600,
		Speed = NumberRange.new(0, 0),
	})
	makeLight(parent, Color3.fromRGB(255, 100, 30), 50, 12)
	quickFade(attach, 4)
end

-- ─── ONE PIECE — GURA GURA NO MI (Quake) ───────────────────────────────────
--[[
	"Quake" tier presets used by the Gura Gura no Mi power-set.

	Concept: the user shatters the air itself. Each effect is layered from:
		• cascading shockwave rings (3–5 expanding cylinders, staggered)
		• air-crack shards (thin neon parts radiating in a perpendicular plane,
		  mimicking shattered glass)
		• heat-haze distortion (low-emission swirl particles)
		• converging speed lines (white/blue parts that streak inward into the
		  impact point and vanish)
		• a central white flash (light + particle)
		• outward white/blue energy sparks

	The presets below compose those primitives in different shapes (close-range
	rift, projectile bubble, ground fault, uppercut, ultimate dome).
]]

local QUAKE_COLOR_CORE = Color3.fromRGB(235, 245, 255)
local QUAKE_COLOR_EDGE = Color3.fromRGB(120, 180, 255)
local QUAKE_COLOR_RIM = Color3.fromRGB(60, 120, 220)

local function makeCosmeticPart(): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	return p
end

-- One expanding ring of cracked-air. `delay` lets callers stagger several rings
-- to produce the cascading shockwave feel.
local function spawnShockwaveRing(
	cf: CFrame,
	color: Color3,
	maxRadius: number,
	thickness: number,
	duration: number,
	startDelay: number
)
	task.delay(startDelay, function()
		local ring = makeCosmeticPart()
		ring.Shape = Enum.PartType.Cylinder
		ring.Material = Enum.Material.Neon
		ring.Color = color
		ring.Transparency = 0.1
		ring.Size = Vector3.new(thickness, 0.5, 0.5)
		-- Cylinder's long axis is X — rotate so it lies flat as a ring.
		ring.CFrame = cf * CFrame.Angles(0, 0, math.rad(90))
		ring.Parent = Workspace

		local goal = {
			Size = Vector3.new(thickness, maxRadius * 2, maxRadius * 2),
			Transparency = 1,
		}
		local info = TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		TweenService:Create(ring, info, goal):Play()
		Debris:AddItem(ring, duration + 0.2)
	end)
end

-- A radial spray of thin shards in the plane perpendicular to `cf.LookVector`
-- — reads as the air "shattering like glass" around an impact point.
local function spawnAirCracks(cf: CFrame, count: number, length: number, duration: number)
	for i = 1, count do
		local angle = (i / count) * math.pi * 2 + (math.random() - 0.5) * 0.4
		local right = cf.RightVector * math.cos(angle) + cf.UpVector * math.sin(angle)
		local shardCF = CFrame.lookAt(cf.Position + right * 0.5, cf.Position + right * 1.5)
		local shard = makeCosmeticPart()
		shard.Material = Enum.Material.Neon
		shard.Color = QUAKE_COLOR_CORE
		shard.Transparency = 0.05
		shard.Size = Vector3.new(0.18, 0.18, 0.4)
		shard.CFrame = shardCF
		shard.Parent = Workspace

		local extend = length * (0.7 + math.random() * 0.6)
		local goalCF = shardCF + right * (extend * 0.5)
		local info = TweenInfo.new(duration * 0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		TweenService:Create(shard, info, {
			Size = Vector3.new(0.12, 0.12, extend),
			CFrame = goalCF,
		}):Play()

		task.delay(duration * 0.4, function()
			if shard.Parent then
				local fade = TweenInfo.new(duration * 0.6, Enum.EasingStyle.Linear)
				TweenService:Create(shard, fade, { Transparency = 1 }):Play()
			end
		end)
		Debris:AddItem(shard, duration + 0.2)
	end
end

-- Thin streaks that converge toward the impact point — gives the iconic
-- "everything snaps inward right before the boom" anime hit.
local function spawnSpeedLines(cf: CFrame, count: number, distance: number, duration: number)
	for i = 1, count do
		local angle = (i / count) * math.pi * 2
		local outward = cf.RightVector * math.cos(angle) + cf.UpVector * math.sin(angle)
		local startPos = cf.Position + outward * distance
		local streak = makeCosmeticPart()
		streak.Material = Enum.Material.Neon
		streak.Color = QUAKE_COLOR_EDGE
		streak.Transparency = 0.2
		streak.Size = Vector3.new(0.1, 0.1, distance * 0.6)
		streak.CFrame = CFrame.lookAt(startPos, cf.Position)
		streak.Parent = Workspace

		local info = TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
		TweenService:Create(streak, info, {
			CFrame = CFrame.lookAt(cf.Position, cf.Position + outward),
			Transparency = 1,
			Size = Vector3.new(0.05, 0.05, 0.3),
		}):Play()
		Debris:AddItem(streak, duration + 0.1)
	end
end

local function spawnHeatHaze(parent: Instance, color: Color3, lifetime: number)
	local attach = ensureAttachment(parent :: BasePart, "QuakeHaze")
	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = ColorSequence.new(color),
		LightEmission = 0.2,
		LightInfluence = 0,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 2),
			NumberSequenceKeypoint.new(1, 8),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.6),
			NumberSequenceKeypoint.new(0.4, 0.85),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.6, 1.0),
		Rate = 90,
		RotSpeed = NumberRange.new(-180, 180),
		Speed = NumberRange.new(2, 6),
		SpreadAngle = Vector2.new(180, 180),
	})
	quickFade(attach, lifetime)
end

local function spawnImpactBurst(parent: Instance)
	local attach = ensureAttachment(parent :: BasePart, "QuakeBurst")
	local flashEmitter = makeEmitter(attach, {
		Texture = TEX.flash,
		Color = ColorSequence.new(QUAKE_COLOR_CORE),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 14),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.18, 0.28),
		Rate = 0,
		Speed = NumberRange.new(0, 0),
	})
	flashEmitter:Emit(1)
	local sparkEmitter = makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, QUAKE_COLOR_CORE),
			ColorSequenceKeypoint.new(1, QUAKE_COLOR_RIM),
		}),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.7),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.35, 0.6),
		Rate = 0,
		Speed = NumberRange.new(40, 70),
		SpreadAngle = Vector2.new(180, 180),
	})
	sparkEmitter:Emit(40)
	quickFade(attach, 1.0)
end

-- Primary palm-strike rift in front of caster (Q skill).
function Presets.QuakeRift(parent: BasePart, opts: { offset: number? }?)
	local offset = (opts and opts.offset) or 5
	local hrp = parent.CFrame
	local centerCF = hrp * CFrame.new(0, 0, -offset)

	-- Five staggered shockwave rings facing the caster's forward direction.
	for i = 0, 4 do
		spawnShockwaveRing(
			centerCF * CFrame.Angles(0, math.rad(90), 0),
			(i % 2 == 0) and QUAKE_COLOR_CORE or QUAKE_COLOR_EDGE,
			14 + i * 4,
			0.6,
			0.55 + i * 0.08,
			i * 0.07
		)
	end

	spawnAirCracks(centerCF, 14, 10, 0.7)
	spawnSpeedLines(centerCF, 12, 12, 0.18)

	-- Use a tiny anchor part to host particle emitters at the world impact point.
	local anchor = makeCosmeticPart()
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.CFrame = centerCF
	anchor.Parent = Workspace
	spawnImpactBurst(anchor)
	spawnHeatHaze(anchor, QUAKE_COLOR_EDGE, 1.2)
	makeLight(anchor, QUAKE_COLOR_CORE, 28, 8)
	Debris:AddItem(anchor, 1.6)
end

-- Compact "quake bubble" — designed to attach to a thrown projectile or to
-- play at a target location. Smaller scale than QuakeRift.
function Presets.QuakeBubble(parent: BasePart)
	local cf = parent.CFrame

	for i = 0, 2 do
		spawnShockwaveRing(cf, QUAKE_COLOR_CORE, 6 + i * 2, 0.35, 0.4, i * 0.06)
	end
	spawnAirCracks(cf, 8, 4, 0.5)
	spawnHeatHaze(parent, QUAKE_COLOR_EDGE, 0.8)

	local attach = ensureAttachment(parent, "QuakeBubble")
	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, QUAKE_COLOR_CORE),
			ColorSequenceKeypoint.new(1, QUAKE_COLOR_RIM),
		}),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 3),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.4, 0.7),
		Rate = 220,
		RotSpeed = NumberRange.new(-360, 360),
		Speed = NumberRange.new(0, 2),
	})
	makeLight(parent, QUAKE_COLOR_CORE, 14, 5)
	quickFade(attach, 1.0)
end

-- Ground rupture forward of the caster — line of sequential rings + cracks
-- crawling away from them.
function Presets.QuakeFault(parent: BasePart, opts: { length: number?, segments: number? }?)
	local length = (opts and opts.length) or 30
	local segments = (opts and opts.segments) or 5
	local hrp = parent.CFrame

	for i = 1, segments do
		local t = i / segments
		local segCF = hrp * CFrame.new(0, -2, -length * t)
		local startDelay = (i - 1) * 0.06
		spawnShockwaveRing(segCF, QUAKE_COLOR_CORE, 6 + t * 6, 0.5, 0.55, startDelay)
		task.delay(startDelay, function()
			spawnAirCracks(segCF, 6, 5, 0.5)
		end)
	end

	local attach = ensureAttachment(parent, "QuakeFaultDust")
	makeEmitter(attach, {
		Texture = TEX.smoke,
		Color = ColorSequence.new(Color3.fromRGB(180, 200, 230)),
		LightEmission = 0.1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 3),
			NumberSequenceKeypoint.new(1, 7),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.3),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.8, 1.4),
		Rate = 60,
		Speed = NumberRange.new(8, 16),
		SpreadAngle = Vector2.new(45, 45),
		EmissionDirection = Enum.NormalId.Front,
	})
	makeLight(parent, QUAKE_COLOR_EDGE, 18, 4)
	quickFade(attach, 1.6)
end

-- Upward quake uppercut — vertical column of converging speed lines and
-- ascending shockwaves.
function Presets.QuakeUppercut(parent: BasePart)
	local cf = parent.CFrame
	for i = 0, 3 do
		local layer = cf * CFrame.new(0, i * 4, -2) * CFrame.Angles(math.rad(90), 0, 0)
		spawnShockwaveRing(layer, QUAKE_COLOR_CORE, 8, 0.4, 0.5, i * 0.06)
	end
	spawnAirCracks(cf * CFrame.new(0, 4, -2), 10, 6, 0.6)
	spawnSpeedLines(cf * CFrame.new(0, 4, -2), 10, 10, 0.2)

	local attach = ensureAttachment(parent, "QuakeUppercut")
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(QUAKE_COLOR_CORE),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.6),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.4, 0.7),
		Rate = 200,
		Speed = NumberRange.new(40, 70),
		SpreadAngle = Vector2.new(8, 8),
		EmissionDirection = Enum.NormalId.Top,
	})
	makeLight(parent, QUAKE_COLOR_EDGE, 22, 6)
	quickFade(attach, 1.2)
end

-- Ultimate: massive radial earthquake. Heavy on cascading rings and persistent
-- heat-haze. Designed to be paired with a strong CameraShake from the server.
function Presets.QuakeDaishinkan(parent: BasePart)
	local cf = parent.CFrame

	-- Central burst.
	spawnImpactBurst(parent)

	-- Eight cascading rings.
	for i = 0, 7 do
		local color = (i % 2 == 0) and QUAKE_COLOR_CORE or QUAKE_COLOR_EDGE
		spawnShockwaveRing(cf * CFrame.Angles(math.rad(90), 0, 0), color, 30 + i * 10, 0.7, 1.0 + i * 0.1, i * 0.12)
	end

	-- Cracks in three tilted planes for full 3D shatter feel.
	spawnAirCracks(cf, 18, 18, 1.2)
	spawnAirCracks(cf * CFrame.Angles(math.rad(45), 0, 0), 14, 18, 1.2)
	spawnAirCracks(cf * CFrame.Angles(0, 0, math.rad(45)), 14, 18, 1.2)

	spawnSpeedLines(cf, 18, 22, 0.22)

	spawnHeatHaze(parent, QUAKE_COLOR_EDGE, 2.2)

	local attach = ensureAttachment(parent, "QuakeUltAura")
	makeEmitter(attach, {
		Texture = TEX.flash,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, QUAKE_COLOR_CORE),
			ColorSequenceKeypoint.new(1, QUAKE_COLOR_RIM),
		}),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 4),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.6, 1.0),
		Rate = 50,
		Speed = NumberRange.new(20, 40),
		SpreadAngle = Vector2.new(180, 180),
	})
	makeLight(parent, QUAKE_COLOR_CORE, 60, 12)
	quickFade(attach, 3)
end

-- ─── DEFAULT FALLBACK ──────────────────────────────────────────────────────
function Presets.Default(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.soft,
		Color = ColorSequence.new(Color3.fromRGB(200, 200, 200)),
		LightEmission = 0.5,
		Size = NumberSequence.new(2),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.5, 1.0),
		Rate = 60,
		Speed = NumberRange.new(2, 6),
	})
	quickFade(attach, 1.5)
end

function Presets.play(name: string, parent: BasePart, opts: any?)
	local fn = Presets[name] or Presets.Default
	pcall(fn, parent, opts)
end

return Presets
