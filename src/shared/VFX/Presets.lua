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

-- Multi-keypoint NumberSequence helper. Pass {{t, v}, ...} pairs.
local function makeNumberSeq(pairs_: { { number } }): NumberSequence
	local kp: { NumberSequenceKeypoint } = {}
	for _, pair in ipairs(pairs_) do
		table.insert(kp, NumberSequenceKeypoint.new(pair[1], pair[2]))
	end
	return NumberSequence.new(kp)
end

-- Multi-stop ColorSequence helper. Pass {{t, color}, ...}.
local function makeColorSeq(pairs_: { { any } }): ColorSequence
	local kp: { ColorSequenceKeypoint } = {}
	for _, pair in ipairs(pairs_) do
		table.insert(kp, ColorSequenceKeypoint.new(pair[1], pair[2]))
	end
	return ColorSequence.new(kp)
end

-- Beam helper — creates two attachments + a Beam between them, anchored to
-- the parent part. The beam extends `length` studs along the part's
-- LookVector. Useful for ranged attacks (Cero, Kamehameha, Final Flash, etc).
local function makeBeam(
	parent: BasePart,
	length: number,
	width: NumberSequence,
	color: ColorSequence,
	texture: string?,
	transparency: NumberSequence?
): { Beam }
	local a0 = Instance.new("Attachment")
	a0.Name = "BeamA0"
	a0.Position = Vector3.new(0, 0, 0)
	a0.Parent = parent
	local a1 = Instance.new("Attachment")
	a1.Name = "BeamA1"
	a1.Position = Vector3.new(0, 0, -length)
	a1.Parent = parent

	local beam = Instance.new("Beam")
	beam.Attachment0 = a0
	beam.Attachment1 = a1
	beam.Width0 = 1
	beam.Width1 = 1
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.FaceCamera = true
	beam.Texture = texture or TEX.beam
	beam.TextureMode = Enum.TextureMode.Stretch
	beam.TextureLength = length
	beam.TextureSpeed = 6
	beam.WidthScale = width
	beam.Color = color
	if transparency then
		beam.Transparency = transparency
	else
		beam.Transparency = NumberSequence.new(0.05)
	end
	beam.Parent = parent
	return { beam }
end

-- One-shot expanding shell — used for "BOOM" pop bursts.
local function makeShellBurst(parent: Instance, color: Color3, peakSize: number, lifetime: number)
	local burst = makeEmitter(parent, {
		Texture = TEX.flash,
		Color = ColorSequence.new(color),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 0.5 }, { 0.3, peakSize * 0.6 }, { 1, peakSize } }),
		Transparency = makeNumberSeq({ { 0, 0.05 }, { 0.6, 0.6 }, { 1, 1 } }),
		Lifetime = NumberRange.new(lifetime, lifetime),
		Rate = 0,
		Speed = NumberRange.new(0, 0),
	})
	burst:Emit(1)
	return burst
end

-- ─── NARUTO ──────────────────────────────────────────────────────────────────
function Presets.RasenganOrb(parent: BasePart, opts: { color: Color3? }?)
	local color = (opts and opts.color) or Color3.fromRGB(120, 200, 255)
	local coreColor = Color3.fromRGB(
		math.min(color.R * 255 + 60, 255),
		math.min(color.G * 255 + 40, 255),
		math.min(color.B * 255 + 20, 255)
	)
	local attach = ensureAttachment(parent)

	-- Inner blinding core.
	makeEmitter(attach, {
		Texture = TEX.soft,
		Color = ColorSequence.new(coreColor),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 0.6 }, { 1, 0 } }),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.18, 0.28),
		Rate = 320,
		Speed = NumberRange.new(0, 0),
		Drag = 1,
	})

	-- Wind-shell swirl: rotating rings of chakra texture.
	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = makeColorSeq({
			{ 0, color },
			{ 0.6, coreColor },
			{ 1, color },
		}),
		LightEmission = 1,
		LightInfluence = 0,
		Size = makeNumberSeq({ { 0, 1.8 }, { 0.5, 1.4 }, { 1, 0 } }),
		Transparency = makeNumberSeq({ { 0, 0 }, { 0.7, 0.2 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.42, 0.55),
		Rate = 260,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-720, 720),
		Speed = NumberRange.new(0, 0),
		Drag = 1,
	})

	-- Outer wind-cut crescents.
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(color),
		LightEmission = 0.6,
		Size = makeNumberSeq({ { 0, 0.05 }, { 0.5, 0.6 }, { 1, 0 } }),
		Transparency = makeNumberSeq({ { 0, 0.2 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.3, 0.5),
		Rate = 80,
		Speed = NumberRange.new(2, 4),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-360, 360),
	})

	-- Cracking sparks fly out tangentially.
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(coreColor),
		LightEmission = 1,
		Size = NumberSequence.new(0.4),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.25, 0.45),
		Rate = 140,
		Speed = NumberRange.new(8, 18),
		SpreadAngle = Vector2.new(180, 180),
	})

	local light = makeLight(parent, color, 22, 6)
	quickFade(attach, 1.4)
	quickFade(light, 1.4)
end

function Presets.LightningStream(parent: BasePart)
	local color = Color3.fromRGB(180, 220, 255)
	local hot = Color3.fromRGB(245, 250, 255)
	local attach = ensureAttachment(parent)

	-- Crackling forks — fast bright sparks.
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = makeColorSeq({ { 0, hot }, { 0.6, color }, { 1, color } }),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 0.6 }, { 1, 0 } }),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.18, 0.32),
		Rate = 600,
		Speed = NumberRange.new(28, 50),
		SpreadAngle = Vector2.new(20, 20),
	})

	-- Slower glowing trails behind the forks.
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(color),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 0.2 }, { 0.5, 0.4 }, { 1, 0 } }),
		Transparency = makeNumberSeq({ { 0, 0.1 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.35, 0.55),
		Rate = 200,
		Speed = NumberRange.new(8, 14),
		SpreadAngle = Vector2.new(8, 8),
		Rotation = NumberRange.new(0, 360),
	})

	-- Flicker shell that strobes around the caster.
	makeEmitter(attach, {
		Texture = TEX.flash,
		Color = ColorSequence.new(hot),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 1.2 }, { 1, 0 } }),
		Transparency = makeNumberSeq({ { 0, 0.5 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.08, 0.14),
		Rate = 60,
		Speed = NumberRange.new(0, 0),
	})

	makeLight(parent, color, 16, 5)
	quickFade(attach, 1.0)
end

function Presets.BlackFlame(parent: BasePart)
	local attach = ensureAttachment(parent)

	-- Outer black flame body.
	makeEmitter(attach, {
		Texture = TEX.fire,
		Color = makeColorSeq({
			{ 0, Color3.fromRGB(60, 0, 80) },
			{ 0.4, Color3.fromRGB(20, 0, 30) },
			{ 1, Color3.fromRGB(0, 0, 0) },
		}),
		LightEmission = 0.7,
		Size = makeNumberSeq({ { 0, 2.4 }, { 0.4, 2.0 }, { 1, 0.3 } }),
		Transparency = makeNumberSeq({ { 0, 0.05 }, { 0.6, 0.4 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.7, 1.2),
		Rate = 180,
		Speed = NumberRange.new(2, 5),
		SpreadAngle = Vector2.new(40, 40),
	})

	-- Inner violet glow, smaller and brighter.
	makeEmitter(attach, {
		Texture = TEX.fire,
		Color = ColorSequence.new(Color3.fromRGB(180, 30, 220)),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 1.0 }, { 0.5, 0.6 }, { 1, 0 } }),
		Transparency = NumberSequence.new(0.1),
		Lifetime = NumberRange.new(0.4, 0.7),
		Rate = 100,
		Speed = NumberRange.new(2, 6),
		SpreadAngle = Vector2.new(35, 35),
	})

	-- Lingering smoke for that uneasy black-flame look.
	makeEmitter(attach, {
		Texture = TEX.smoke,
		Color = ColorSequence.new(Color3.fromRGB(20, 0, 30)),
		LightEmission = 0,
		Size = makeNumberSeq({ { 0, 1.5 }, { 1, 4 } }),
		Transparency = makeNumberSeq({ { 0, 0.5 }, { 1, 1 } }),
		Lifetime = NumberRange.new(1.5, 2.5),
		Rate = 30,
		Speed = NumberRange.new(1, 3),
		SpreadAngle = Vector2.new(180, 180),
	})

	makeLight(parent, Color3.fromRGB(140, 0, 220), 18, 3)
	quickFade(attach, 2.5)
end

function Presets.KamuiPortal(parent: BasePart)
	local attach = ensureAttachment(parent)

	-- Outer counter-rotating portal swirl.
	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = makeColorSeq({
			{ 0, Color3.fromRGB(255, 100, 180) },
			{ 0.5, Color3.fromRGB(180, 40, 130) },
			{ 1, Color3.fromRGB(60, 0, 60) },
		}),
		LightEmission = 0.9,
		Size = makeNumberSeq({ { 0, 0.2 }, { 0.4, 4 }, { 0.7, 4 }, { 1, 0.2 } }),
		Transparency = makeNumberSeq({ { 0, 0.1 }, { 0.7, 0.2 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.5, 0.7),
		Rate = 240,
		RotSpeed = NumberRange.new(-540, 540),
		Speed = NumberRange.new(0, 0),
	})

	-- Inner counter-rotating ring at half size.
	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = ColorSequence.new(Color3.fromRGB(255, 230, 240)),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 0.1 }, { 0.5, 1.8 }, { 1, 0.1 } }),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.3, 0.45),
		Rate = 180,
		RotSpeed = NumberRange.new(720, 720),
		Speed = NumberRange.new(0, 0),
	})

	-- Sucking-in sparks pulled toward the center.
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(Color3.fromRGB(255, 180, 220)),
		LightEmission = 1,
		Size = NumberSequence.new(0.4),
		Lifetime = NumberRange.new(0.4, 0.6),
		Rate = 120,
		Speed = NumberRange.new(20, 40),
		SpreadAngle = Vector2.new(180, 180),
		Drag = 8,
	})

	makeLight(parent, Color3.fromRGB(255, 80, 160), 14, 7)
	quickFade(attach, 1.0)
end

function Presets.SusanooConstruct(parent: BasePart)
	local attach = ensureAttachment(parent)
	local core = Color3.fromRGB(255, 220, 140)
	local frame = Color3.fromRGB(255, 130, 30)

	-- Glowing skeletal aura — the ribcage outline burns bright.
	makeEmitter(attach, {
		Texture = TEX.fire,
		Color = makeColorSeq({ { 0, core }, { 0.5, frame }, { 1, Color3.fromRGB(80, 30, 0) } }),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 4.5 }, { 0.6, 3.5 }, { 1, 0.4 } }),
		Transparency = makeNumberSeq({ { 0, 0.1 }, { 0.6, 0.3 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.6, 1.1),
		Rate = 90,
		Speed = NumberRange.new(0, 6),
		SpreadAngle = Vector2.new(180, 180),
	})

	-- Vertical column of orange light streaming up the construct.
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(frame),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 0.4 }, { 1, 1.2 } }),
		Transparency = makeNumberSeq({ { 0, 0.1 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.5, 0.9),
		Rate = 40,
		Speed = NumberRange.new(20, 40),
		EmissionDirection = Enum.NormalId.Top,
		SpreadAngle = Vector2.new(8, 8),
	})

	-- Embers floating around the construct.
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(core),
		LightEmission = 1,
		Size = NumberSequence.new(0.3),
		Transparency = makeNumberSeq({ { 0, 0.05 }, { 1, 1 } }),
		Lifetime = NumberRange.new(1.0, 2.0),
		Rate = 60,
		Speed = NumberRange.new(2, 6),
		SpreadAngle = Vector2.new(180, 180),
		Acceleration = Vector3.new(0, 4, 0),
	})

	makeLight(parent, frame, 36, 8)
	quickFade(attach, 8)
end

-- ─── BLEACH ──────────────────────────────────────────────────────────────────
function Presets.CrescentSlash(parent: BasePart)
	local attach = ensureAttachment(parent)
	local cool = Color3.fromRGB(80, 120, 255)
	local hot = Color3.fromRGB(180, 200, 255)

	-- Slash arc — a single big crescent that sweeps forward.
	local slash = makeEmitter(attach, {
		Texture = TEX.beam,
		Color = makeColorSeq({ { 0, hot }, { 0.4, cool }, { 1, Color3.fromRGB(20, 40, 120) } }),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 16 }, { 0.6, 14 }, { 1, 0 } }),
		Transparency = makeNumberSeq({ { 0, 0.05 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.4, 0.6),
		Rate = 0,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(80, 80),
		Rotation = NumberRange.new(0, 360),
	})
	slash:Emit(8)

	-- Inner core sliver.
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(hot),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 6 }, { 1, 0 } }),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.25, 0.4),
		Rate = 0,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(80, 80),
	}):Emit(4)

	-- Trailing sparks falling away from the slash.
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(cool),
		LightEmission = 1,
		Size = NumberSequence.new(0.5),
		Lifetime = NumberRange.new(0.4, 0.7),
		Rate = 200,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(40, 70),
		SpreadAngle = Vector2.new(40, 40),
		Acceleration = Vector3.new(0, -8, 0),
	})

	makeLight(parent, cool, 22, 7)
	quickFade(attach, 1.0)
end

function Presets.CeroBeam(parent: BasePart)
	local color = Color3.fromRGB(220, 60, 60)
	local hot = Color3.fromRGB(255, 200, 200)
	local attach = ensureAttachment(parent)

	-- Solid beam (Roblox Beam instance) running along the caster's LookVector.
	local beams = makeBeam(
		parent,
		100,
		makeNumberSeq({ { 0, 6 }, { 0.3, 8 }, { 0.7, 8 }, { 1, 4 } }),
		makeColorSeq({ { 0, hot }, { 0.5, color }, { 1, Color3.fromRGB(60, 0, 0) } }),
		TEX.beam,
		makeNumberSeq({ { 0, 0.05 }, { 0.7, 0.1 }, { 1, 1 } })
	)
	quickFade(beams[1], 1.0)

	-- Compression rings inside the beam.
	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = ColorSequence.new(hot),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 4 }, { 1, 12 } }),
		Transparency = makeNumberSeq({ { 0, 0.1 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.35, 0.55),
		Rate = 60,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(140, 180),
		RotSpeed = NumberRange.new(-360, 360),
	})

	-- Muzzle hot flash.
	makeShellBurst(attach, hot, 8, 0.4)

	-- Inner spray.
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(color),
		LightEmission = 1,
		Size = NumberSequence.new(8),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.3, 0.5),
		Rate = 800,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(80, 100),
	})

	makeLight(parent, color, 28, 10)
	quickFade(attach, 1.2)
end

function Presets.HollowAura(parent: BasePart)
	local attach = ensureAttachment(parent)
	local red = Color3.fromRGB(220, 30, 30)

	-- Black smoke pillar.
	makeEmitter(attach, {
		Texture = TEX.smoke,
		Color = makeColorSeq({
			{ 0, Color3.fromRGB(20, 0, 0) },
			{ 0.5, Color3.fromRGB(10, 0, 0) },
			{ 1, Color3.fromRGB(0, 0, 0) },
		}),
		LightEmission = 0.1,
		Size = makeNumberSeq({ { 0, 1 }, { 0.6, 5 }, { 1, 6 } }),
		Transparency = makeNumberSeq({ { 0, 0.2 }, { 1, 1 } }),
		Lifetime = NumberRange.new(1.4, 2.4),
		Rate = 40,
		Speed = NumberRange.new(2, 5),
		EmissionDirection = Enum.NormalId.Top,
		SpreadAngle = Vector2.new(40, 40),
	})

	-- Inner red glow embers.
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(red),
		LightEmission = 1,
		Size = NumberSequence.new(0.5),
		Transparency = makeNumberSeq({ { 0, 0.05 }, { 1, 1 } }),
		Lifetime = NumberRange.new(1.0, 1.6),
		Rate = 100,
		Speed = NumberRange.new(3, 8),
		EmissionDirection = Enum.NormalId.Top,
		SpreadAngle = Vector2.new(30, 30),
		Acceleration = Vector3.new(0, 4, 0),
	})

	-- Pulsing red flash that throbs.
	makeEmitter(attach, {
		Texture = TEX.flash,
		Color = ColorSequence.new(Color3.fromRGB(255, 60, 60)),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 3 }, { 1, 0 } }),
		Transparency = makeNumberSeq({ { 0, 0.4 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.4, 0.7),
		Rate = 12,
		Speed = NumberRange.new(0, 0),
	})

	makeLight(parent, red, 18, 4)
	quickFade(attach, 12)
end

function Presets.FlashStep(parent: BasePart)
	local attach = ensureAttachment(parent)
	-- One-shot flash burst. Capturing the emitter and calling `:Emit(n)` is
	-- the only way to fire a `Rate = 0` ParticleEmitter — assigning to
	-- `attach.EmittingEnabled` does nothing because Attachment has no such
	-- property, and the previous chained syntax `})(attach...)` was parsed
	-- as a function call on the emitter and threw at runtime.
	local burst = makeEmitter(attach, {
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
	burst:Emit(1)
	quickFade(attach, 0.4)
end

function Presets.BankaiAscension(parent: BasePart)
	local attach = ensureAttachment(parent)
	local cold = Color3.fromRGB(220, 220, 255)
	local accent = Color3.fromRGB(255, 60, 90)

	-- Rising column of light beneath the caster.
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(cold),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 10 }, { 0.5, 18 }, { 1, 4 } }),
		Transparency = makeNumberSeq({ { 0, 0.1 }, { 1, 1 } }),
		Lifetime = NumberRange.new(1.0, 1.6),
		Rate = 60,
		EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(60, 80),
		SpreadAngle = Vector2.new(2, 2),
	})

	-- Outward shockwave shells — multiple pulses to telegraph transformation.
	for i = 1, 3 do
		task.delay((i - 1) * 0.18, function()
			if attach.Parent then
				makeShellBurst(attach, cold, 14 + i * 6, 0.7)
			end
		end)
	end

	-- Ribbon-cut accent flares (red/blue — reiatsu split).
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = makeColorSeq({ { 0, accent }, { 0.5, cold }, { 1, accent } }),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 0.6 }, { 0.4, 1.4 }, { 1, 0 } }),
		Transparency = makeNumberSeq({ { 0, 0.05 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.7, 1.2),
		Rate = 30,
		Speed = NumberRange.new(40, 80),
		EmissionDirection = Enum.NormalId.Top,
		SpreadAngle = Vector2.new(180, 180),
		Rotation = NumberRange.new(0, 360),
	})

	-- Star-burst flash.
	makeEmitter(attach, {
		Texture = TEX.flash,
		Color = ColorSequence.new(cold),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 18 }, { 1, 0 } }),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.8, 1.4),
		Rate = 20,
		Speed = NumberRange.new(20, 40),
		SpreadAngle = Vector2.new(180, 180),
	})

	makeLight(parent, cold, 80, 14)
	quickFade(attach, 6)
end

-- ─── JUJUTSU KAISEN ─────────────────────────────────────────────────────────
function Presets.CrimsonSlash(parent: BasePart)
	local attach = ensureAttachment(parent)
	local red = Color3.fromRGB(220, 50, 50)
	local hot = Color3.fromRGB(255, 200, 200)

	-- Crimson arc — the main slash visual.
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = makeColorSeq({ { 0, hot }, { 0.4, red }, { 1, Color3.fromRGB(80, 0, 0) } }),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 14 }, { 0.6, 12 }, { 1, 0 } }),
		Transparency = makeNumberSeq({ { 0, 0.05 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.4, 0.55),
		Rate = 0,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(60, 60),
	}):Emit(6)

	-- Inner blade-glow.
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(hot),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 5 }, { 1, 0 } }),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.25, 0.35),
		Rate = 0,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(60, 60),
	}):Emit(3)

	-- Bloodspray sparks.
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(red),
		LightEmission = 1,
		Size = NumberSequence.new(0.6),
		Lifetime = NumberRange.new(0.4, 0.6),
		Rate = 220,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(30, 60),
		SpreadAngle = Vector2.new(35, 35),
		Acceleration = Vector3.new(0, -10, 0),
	})

	makeLight(parent, red, 18, 6)
	quickFade(attach, 0.9)
end

function Presets.HollowPurpleOrb(parent: BasePart)
	local attach = ensureAttachment(parent)
	local violet = Color3.fromRGB(160, 40, 220)
	local core = Color3.fromRGB(255, 200, 255)

	-- Compressed inner singularity.
	makeEmitter(attach, {
		Texture = TEX.soft,
		Color = ColorSequence.new(core),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 2 }, { 1, 0 } }),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.3, 0.5),
		Rate = 200,
		Speed = NumberRange.new(0, 0),
	})

	-- Counter-rotating swirl shells.
	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = makeColorSeq({ { 0, core }, { 0.6, violet }, { 1, Color3.fromRGB(40, 0, 80) } }),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 6 }, { 0.5, 8 }, { 1, 0 } }),
		Transparency = makeNumberSeq({ { 0, 0.05 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.6, 1.0),
		Rate = 240,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-720, 720),
		Speed = NumberRange.new(0, 4),
	})

	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = ColorSequence.new(violet),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 4 }, { 1, 0 } }),
		Transparency = NumberSequence.new(0.1),
		Lifetime = NumberRange.new(0.5, 0.8),
		Rate = 160,
		RotSpeed = NumberRange.new(720, 720),
		Speed = NumberRange.new(0, 2),
	})

	-- Inward-sucking cyan/red duality sparks.
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = makeColorSeq({
			{ 0, Color3.fromRGB(255, 60, 60) },
			{ 0.5, violet },
			{ 1, Color3.fromRGB(60, 200, 255) },
		}),
		LightEmission = 1,
		Size = NumberSequence.new(0.5),
		Lifetime = NumberRange.new(0.5, 0.8),
		Rate = 220,
		Speed = NumberRange.new(20, 40),
		SpreadAngle = Vector2.new(180, 180),
		Drag = 6,
	})

	makeLight(parent, violet, 32, 12)
	quickFade(attach, 1.6)
end

function Presets.VoidBubble(parent: BasePart)
	local attach = ensureAttachment(parent)
	local voidColor = Color3.fromRGB(40, 30, 80)
	local accent = Color3.fromRGB(180, 130, 255)

	-- Outward expanding dome — the bubble itself.
	makeEmitter(attach, {
		Texture = TEX.soft,
		Color = ColorSequence.new(voidColor),
		LightEmission = 0,
		Size = makeNumberSeq({ { 0, 0.5 }, { 0.6, 18 }, { 1, 24 } }),
		Transparency = makeNumberSeq({ { 0, 0.05 }, { 0.6, 0.3 }, { 1, 0.6 } }),
		Lifetime = NumberRange.new(1.2, 1.8),
		Rate = 80,
		Speed = NumberRange.new(2, 4),
		SpreadAngle = Vector2.new(180, 180),
	})

	-- Latticed energy ribs along the dome surface.
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(accent),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 0.4 }, { 0.5, 0.8 }, { 1, 0 } }),
		Transparency = makeNumberSeq({ { 0, 0.1 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.8, 1.4),
		Rate = 50,
		Speed = NumberRange.new(8, 16),
		SpreadAngle = Vector2.new(180, 180),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-90, 90),
	})

	-- Ambient inward flux.
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(accent),
		LightEmission = 0.7,
		Size = NumberSequence.new(0.3),
		Transparency = makeNumberSeq({ { 0, 0.4 }, { 1, 1 } }),
		Lifetime = NumberRange.new(1.0, 1.6),
		Rate = 90,
		Speed = NumberRange.new(4, 8),
		SpreadAngle = Vector2.new(180, 180),
		Drag = 2,
	})

	makeLight(parent, Color3.fromRGB(80, 50, 140), 28, 4)
	quickFade(attach, 4)
end

function Presets.ShockwavePunch(parent: BasePart)
	local attach = ensureAttachment(parent)
	local hot = Color3.fromRGB(255, 240, 180)

	makeShellBurst(attach, hot, 14, 0.7)

	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = ColorSequence.new(hot),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 0.5 }, { 0.6, 6 }, { 1, 8 } }),
		Transparency = makeNumberSeq({ { 0, 0.1 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.5, 0.7),
		Rate = 0,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(120, 120),
		Speed = NumberRange.new(0, 0),
	}):Emit(2)

	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(hot),
		LightEmission = 1,
		Size = NumberSequence.new(0.5),
		Lifetime = NumberRange.new(0.4, 0.6),
		Rate = 0,
		Speed = NumberRange.new(60, 90),
		SpreadAngle = Vector2.new(180, 180),
	}):Emit(20)

	makeLight(parent, hot, 24, 10)
	quickFade(attach, 1.2)
end

function Presets.DomainExpansion(parent: BasePart)
	local attach = ensureAttachment(parent)
	local voidPurple = Color3.fromRGB(80, 0, 180)
	local accent = Color3.fromRGB(220, 100, 255)

	makeEmitter(attach, {
		Texture = TEX.flash,
		Color = makeColorSeq({
			{ 0, accent },
			{ 0.5, voidPurple },
			{ 1, Color3.fromRGB(20, 0, 60) },
		}),
		LightEmission = 0.6,
		Size = makeNumberSeq({ { 0, 1 }, { 0.4, 60 }, { 1, 80 } }),
		Transparency = makeNumberSeq({ { 0, 0.05 }, { 0.7, 0.2 }, { 1, 0.5 } }),
		Lifetime = NumberRange.new(2.0, 3.2),
		Rate = 8,
		Speed = NumberRange.new(0, 0),
	})

	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = ColorSequence.new(accent),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 4 }, { 1, 90 } }),
		Transparency = makeNumberSeq({ { 0, 0.1 }, { 1, 1 } }),
		Lifetime = NumberRange.new(1.5, 2.2),
		Rate = 6,
		RotSpeed = NumberRange.new(-45, 45),
		Speed = NumberRange.new(0, 0),
	})

	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(accent),
		LightEmission = 1,
		Size = NumberSequence.new(0.6),
		Lifetime = NumberRange.new(1.5, 2.5),
		Rate = 60,
		Speed = NumberRange.new(20, 40),
		SpreadAngle = Vector2.new(180, 180),
		Drag = 4,
	})

	for i = 1, 4 do
		task.delay((i - 1) * 0.2, function()
			if attach.Parent then
				makeShellBurst(attach, accent, 30 + i * 14, 0.9)
			end
		end)
	end

	makeLight(parent, voidPurple, 100, 14)
	quickFade(attach, 8)
end

-- ─── DRAGON BALL Z ──────────────────────────────────────────────────────────
function Presets.KamehamehaBeam(parent: BasePart)
	local attach = ensureAttachment(parent)
	local cyan = Color3.fromRGB(120, 200, 255)
	local hot = Color3.fromRGB(220, 240, 255)

	local beams = makeBeam(
		parent,
		140,
		makeNumberSeq({ { 0, 8 }, { 0.2, 12 }, { 0.8, 12 }, { 1, 4 } }),
		makeColorSeq({ { 0, hot }, { 0.4, cyan }, { 1, Color3.fromRGB(20, 60, 120) } }),
		TEX.beam,
		makeNumberSeq({ { 0, 0.05 }, { 0.7, 0.1 }, { 1, 1 } })
	)
	quickFade(beams[1], 1.2)

	makeShellBurst(attach, hot, 12, 0.6)

	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = ColorSequence.new(hot),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 5 }, { 1, 16 } }),
		Transparency = makeNumberSeq({ { 0, 0.1 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.4, 0.7),
		Rate = 80,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(140, 200),
		RotSpeed = NumberRange.new(-360, 360),
	})

	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(cyan),
		LightEmission = 1,
		Size = NumberSequence.new(10),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.4, 0.6),
		Rate = 1000,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(80, 100),
	})

	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(hot),
		LightEmission = 1,
		Size = NumberSequence.new(0.5),
		Lifetime = NumberRange.new(0.4, 0.7),
		Rate = 240,
		Speed = NumberRange.new(40, 80),
		SpreadAngle = Vector2.new(180, 180),
	})

	makeLight(parent, cyan, 36, 12)
	quickFade(attach, 1.5)
end

function Presets.KaiokenAura(parent: BasePart)
	local attach = ensureAttachment(parent)
	local red = Color3.fromRGB(255, 60, 60)
	local hot = Color3.fromRGB(255, 200, 160)

	makeEmitter(attach, {
		Texture = TEX.fire,
		Color = makeColorSeq({ { 0, hot }, { 0.4, red }, { 1, Color3.fromRGB(120, 0, 0) } }),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 2.0 }, { 0.5, 3.5 }, { 1, 4.5 } }),
		Transparency = makeNumberSeq({ { 0, 0.05 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.5, 0.9),
		Rate = 140,
		EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(6, 12),
		SpreadAngle = Vector2.new(15, 15),
	})

	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(red),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 0.4 }, { 0.5, 0.8 }, { 1, 0 } }),
		Transparency = makeNumberSeq({ { 0, 0.1 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.6, 1.0),
		Rate = 60,
		EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(20, 40),
		SpreadAngle = Vector2.new(8, 8),
	})

	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(hot),
		LightEmission = 1,
		Size = NumberSequence.new(0.4),
		Lifetime = NumberRange.new(0.6, 1.0),
		Rate = 80,
		Speed = NumberRange.new(4, 10),
		SpreadAngle = Vector2.new(180, 180),
	})

	makeLight(parent, red, 24, 6)
	quickFade(attach, 12)
end

function Presets.FinalFlashBeam(parent: BasePart)
	local color = Color3.fromRGB(255, 240, 80)
	local hot = Color3.fromRGB(255, 255, 200)
	local attach = ensureAttachment(parent)

	local beams = makeBeam(
		parent,
		160,
		makeNumberSeq({ { 0, 14 }, { 0.3, 18 }, { 1, 4 } }),
		makeColorSeq({ { 0, hot }, { 0.5, color }, { 1, Color3.fromRGB(120, 80, 0) } }),
		TEX.beam,
		makeNumberSeq({ { 0, 0.05 }, { 0.7, 0.1 }, { 1, 1 } })
	)
	quickFade(beams[1], 1.6)

	makeShellBurst(attach, hot, 18, 0.8)

	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = ColorSequence.new(hot),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 6 }, { 1, 22 } }),
		Transparency = makeNumberSeq({ { 0, 0.1 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.5, 0.8),
		Rate = 60,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(180, 220),
		RotSpeed = NumberRange.new(-360, 360),
	})

	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(color),
		LightEmission = 1,
		Size = NumberSequence.new(14),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.5, 0.8),
		Rate = 1200,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(80, 120),
	})

	makeLight(parent, color, 50, 16)
	quickFade(attach, 2)
end

function Presets.BlindingFlash(parent: BasePart)
	local attach = ensureAttachment(parent)
	local white = Color3.fromRGB(255, 255, 255)

	makeEmitter(attach, {
		Texture = TEX.flash,
		Color = ColorSequence.new(white),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 60 }, { 0.4, 50 }, { 1, 0 } }),
		Transparency = makeNumberSeq({ { 0, 0 }, { 0.6, 0.2 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.7, 0.9),
		Rate = 0,
	}):Emit(2)

	makeShellBurst(attach, white, 80, 1.0)

	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(white),
		LightEmission = 1,
		Size = NumberSequence.new(0.8),
		Lifetime = NumberRange.new(0.5, 0.8),
		Rate = 0,
		Speed = NumberRange.new(80, 140),
		SpreadAngle = Vector2.new(180, 180),
	}):Emit(60)

	makeLight(parent, white, 120, 20)
	quickFade(attach, 1)
end

function Presets.SpiritBomb(parent: BasePart)
	local attach = ensureAttachment(parent)
	local cyan = Color3.fromRGB(120, 220, 255)
	local hot = Color3.fromRGB(220, 250, 255)

	makeEmitter(attach, {
		Texture = TEX.soft,
		Color = ColorSequence.new(hot),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 6 }, { 0.5, 8 }, { 1, 6 } }),
		Transparency = NumberSequence.new(0.1),
		Lifetime = NumberRange.new(2.5, 3.5),
		Rate = 200,
		Speed = NumberRange.new(0, 0),
	})

	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = makeColorSeq({ { 0, hot }, { 0.5, cyan }, { 1, Color3.fromRGB(40, 100, 180) } }),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 0.5 }, { 0.5, 14 }, { 1, 12 } }),
		Transparency = makeNumberSeq({ { 0, 0.05 }, { 1, 1 } }),
		Lifetime = NumberRange.new(2, 3.5),
		Rate = 400,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-180, 180),
		Speed = NumberRange.new(0, 2),
	})

	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(cyan),
		LightEmission = 1,
		Size = NumberSequence.new(0.6),
		Lifetime = NumberRange.new(1.5, 2.5),
		Rate = 240,
		Speed = NumberRange.new(30, 60),
		SpreadAngle = Vector2.new(180, 180),
		Drag = 5,
	})

	makeLight(parent, cyan, 70, 14)
	quickFade(attach, 6)
end

-- ─── ONE PIECE — FIRE ───────────────────────────────────────────────────────
function Presets.FireFist(parent: BasePart)
	local attach = ensureAttachment(parent)
	local hot = Color3.fromRGB(255, 240, 180)
	local orange = Color3.fromRGB(255, 120, 30)

	-- Inner white-hot core blade.
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(hot),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 2 }, { 1, 0 } }),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.3, 0.5),
		Rate = 300,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(80, 120),
	})

	-- Body of the fire fist.
	makeEmitter(attach, {
		Texture = TEX.fire,
		Color = makeColorSeq({
			{ 0, hot },
			{ 0.4, Color3.fromRGB(255, 80, 20) },
			{ 1, Color3.fromRGB(40, 0, 0) },
		}),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 6 }, { 0.4, 7 }, { 1, 0.5 } }),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.6, 1.0),
		Rate = 280,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(40, 60),
		SpreadAngle = Vector2.new(8, 8),
	})

	-- Ember trail behind.
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(orange),
		LightEmission = 1,
		Size = NumberSequence.new(0.5),
		Lifetime = NumberRange.new(0.6, 1.2),
		Rate = 120,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(20, 40),
		SpreadAngle = Vector2.new(40, 40),
		Acceleration = Vector3.new(0, -8, 0),
	})

	makeLight(parent, orange, 24, 8)
	quickFade(attach, 1.6)
end

function Presets.FireBullets(parent: BasePart)
	local attach = ensureAttachment(parent)
	local orange = Color3.fromRGB(255, 160, 30)
	local hot = Color3.fromRGB(255, 220, 120)

	-- Bullet cores.
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = makeColorSeq({ { 0, hot }, { 0.5, orange }, { 1, Color3.fromRGB(120, 40, 0) } }),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 0.6 }, { 1, 0 } }),
		Lifetime = NumberRange.new(0.3, 0.5),
		Rate = 500,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(80, 110),
		SpreadAngle = Vector2.new(6, 6),
	})

	-- Trail glow behind each bullet.
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(orange),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 0.3 }, { 1, 0 } }),
		Transparency = makeNumberSeq({ { 0, 0.1 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.4, 0.6),
		Rate = 200,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(40, 70),
		SpreadAngle = Vector2.new(8, 8),
	})

	-- Muzzle flash burst.
	makeShellBurst(attach, hot, 4, 0.3)

	makeLight(parent, orange, 16, 5)
	quickFade(attach, 0.8)
end

function Presets.HeatWave(parent: BasePart)
	local attach = ensureAttachment(parent)
	local warm = Color3.fromRGB(255, 180, 60)
	local pale = Color3.fromRGB(255, 220, 140)

	-- Distortion-style heat haze.
	makeEmitter(attach, {
		Texture = TEX.smoke,
		Color = ColorSequence.new(warm),
		LightEmission = 0.5,
		Size = makeNumberSeq({ { 0, 4 }, { 0.6, 7 }, { 1, 9 } }),
		Transparency = makeNumberSeq({ { 0, 0.3 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.7, 1.2),
		Rate = 200,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(20, 30),
		SpreadAngle = Vector2.new(25, 25),
	})

	-- Visible flame body.
	makeEmitter(attach, {
		Texture = TEX.fire,
		Color = makeColorSeq({ { 0, pale }, { 0.5, warm }, { 1, Color3.fromRGB(120, 40, 0) } }),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 3 }, { 1, 0 } }),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.5, 0.8),
		Rate = 240,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(30, 50),
		SpreadAngle = Vector2.new(15, 15),
	})

	makeLight(parent, warm, 22, 4)
	quickFade(attach, 1.4)
end

function Presets.FireRain(parent: BasePart)
	local attach = ensureAttachment(parent)
	local red = Color3.fromRGB(255, 100, 30)
	local hot = Color3.fromRGB(255, 220, 120)

	-- Falling fire drops.
	makeEmitter(attach, {
		Texture = TEX.fire,
		Color = makeColorSeq({ { 0, hot }, { 0.5, red }, { 1, Color3.fromRGB(40, 0, 0) } }),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 3 }, { 0.5, 2 }, { 1, 0.5 } }),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(1.2, 1.8),
		Rate = 130,
		Speed = NumberRange.new(40, 70),
		Acceleration = Vector3.new(0, -120, 0),
		SpreadAngle = Vector2.new(180, 180),
	})

	-- Rising heat haze under each drop.
	makeEmitter(attach, {
		Texture = TEX.smoke,
		Color = ColorSequence.new(red),
		LightEmission = 0.3,
		Size = makeNumberSeq({ { 0, 2 }, { 1, 6 } }),
		Transparency = makeNumberSeq({ { 0, 0.5 }, { 1, 1 } }),
		Lifetime = NumberRange.new(1.5, 2.5),
		Rate = 30,
		Speed = NumberRange.new(2, 4),
		SpreadAngle = Vector2.new(180, 180),
	})

	-- Trailing sparks.
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(hot),
		LightEmission = 1,
		Size = NumberSequence.new(0.4),
		Lifetime = NumberRange.new(0.8, 1.4),
		Rate = 80,
		Speed = NumberRange.new(20, 40),
		Acceleration = Vector3.new(0, -120, 0),
		SpreadAngle = Vector2.new(180, 180),
	})

	makeLight(parent, red, 36, 6)
	quickFade(attach, 6)
end

function Presets.EnteiBlast(parent: BasePart)
	local attach = ensureAttachment(parent)
	local hot = Color3.fromRGB(255, 240, 120)
	local red = Color3.fromRGB(255, 80, 0)

	-- Massive flame column.
	makeEmitter(attach, {
		Texture = TEX.fire,
		Color = makeColorSeq({
			{ 0, hot },
			{ 0.5, red },
			{ 1, Color3.fromRGB(60, 0, 0) },
		}),
		LightEmission = 1,
		Size = makeNumberSeq({ { 0, 14 }, { 0.4, 18 }, { 1, 0 } }),
		Transparency = makeNumberSeq({ { 0, 0.05 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.8, 1.4),
		Rate = 700,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(40, 80),
	})

	-- Outward shockwave shells — staggered to telegraph the explosion.
	for i = 1, 3 do
		task.delay((i - 1) * 0.12, function()
			if attach.Parent then
				makeShellBurst(attach, hot, 14 + i * 6, 0.8)
			end
		end)
	end

	-- Outward debris embers.
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(hot),
		LightEmission = 1,
		Size = NumberSequence.new(0.6),
		Lifetime = NumberRange.new(1.0, 1.6),
		Rate = 200,
		Speed = NumberRange.new(40, 80),
		SpreadAngle = Vector2.new(180, 180),
		Acceleration = Vector3.new(0, -10, 0),
	})

	makeLight(parent, red, 60, 16)
	quickFade(attach, 4)
end

-- ─── JUJUTSU KAISEN — RYU ISHIGORI ──────────────────────────────────────────
-- Ryu's signature visual is *unfiltered cursed energy*: jagged red-orange
-- beams with white-hot cores, heat-haze trails, and a deep red point light
-- that floods the arena. Each preset layers a beam emitter, an inner spark
-- emitter, and an outer ember emitter so the effect reads at any distance.

local RYU_RED = Color3.fromRGB(255, 70, 30)
local RYU_ORANGE = Color3.fromRGB(255, 160, 60)
local RYU_DEEP = Color3.fromRGB(140, 20, 10)
local RYU_HOT = Color3.fromRGB(255, 240, 200)

function Presets.CursedEnergyDischarge(parent: BasePart)
	local attach = ensureAttachment(parent)

	-- Hot inner core — narrow, blinding beam.
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new(RYU_HOT),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 3),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new(0.05),
		Lifetime = NumberRange.new(0.25, 0.4),
		Rate = 600,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(160, 200),
	})

	-- Outer red plasma envelope.
	makeEmitter(attach, {
		Texture = TEX.fire,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, RYU_RED),
			ColorSequenceKeypoint.new(0.5, RYU_ORANGE),
			ColorSequenceKeypoint.new(1, RYU_DEEP),
		}),
		LightEmission = 0.9,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 5),
			NumberSequenceKeypoint.new(1, 0.5),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.4, 0.6),
		Rate = 350,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(120, 160),
		SpreadAngle = Vector2.new(3, 3),
	})

	-- Trailing embers that fall away.
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(RYU_ORANGE),
		LightEmission = 1,
		Size = NumberSequence.new(0.5),
		Lifetime = NumberRange.new(0.6, 1.0),
		Rate = 140,
		Speed = NumberRange.new(20, 50),
		SpreadAngle = Vector2.new(20, 20),
		Acceleration = Vector3.new(0, -10, 0),
	})

	makeLight(parent, RYU_RED, 22, 8)
	quickFade(attach, 1.4)
end

function Presets.GraniteBlast(parent: BasePart)
	local attach = ensureAttachment(parent)

	-- Massive white-hot lance.
	makeEmitter(attach, {
		Texture = TEX.beam,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, RYU_HOT),
			ColorSequenceKeypoint.new(0.4, RYU_ORANGE),
			ColorSequenceKeypoint.new(1, RYU_RED),
		}),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 18),
			NumberSequenceKeypoint.new(0.7, 14),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new(0.02),
		Lifetime = NumberRange.new(0.6, 1.0),
		Rate = 1200,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(0, 0),
	})

	-- Compression rings — the air around the beam visibly tearing.
	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = ColorSequence.new(RYU_ORANGE),
		LightEmission = 0.9,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 4),
			NumberSequenceKeypoint.new(1, 24),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.5, 0.8),
		Rate = 50,
		EmissionDirection = Enum.NormalId.Front,
		Speed = NumberRange.new(80, 120),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-180, 180),
	})

	-- Charge-up sparks at the muzzle.
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(RYU_HOT),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Lifetime = NumberRange.new(0.3, 0.6),
		Rate = 600,
		Speed = NumberRange.new(40, 80),
		SpreadAngle = Vector2.new(180, 180),
	})

	makeLight(parent, RYU_RED, 60, 14)
	quickFade(attach, 2.2)
end

function Presets.HollowWickerBurst(parent: BasePart)
	local attach = ensureAttachment(parent)

	-- Outward shockwave shell — a single big flash that expands and fades.
	local shell = makeEmitter(attach, {
		Texture = TEX.flash,
		Color = ColorSequence.new(RYU_ORANGE),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 22),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.5, 0.7),
		Rate = 0,
		Speed = NumberRange.new(0, 0),
	})
	shell:Emit(1)

	-- Radial spark spray.
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(RYU_RED),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Lifetime = NumberRange.new(0.4, 0.7),
		Rate = 300,
		Speed = NumberRange.new(60, 90),
		SpreadAngle = Vector2.new(180, 180),
	})

	makeLight(parent, RYU_ORANGE, 32, 10)
	quickFade(attach, 1.2)
end

function Presets.BodySpikeShockwave(parent: BasePart)
	local attach = ensureAttachment(parent)

	-- A very brief, very bright punch flash.
	local punch = makeEmitter(attach, {
		Texture = TEX.flash,
		Color = ColorSequence.new(RYU_HOT),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(1, 12),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.35, 0.55),
		Rate = 0,
		Speed = NumberRange.new(0, 0),
	})
	punch:Emit(1)

	-- Embers that arc outward and fall.
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(RYU_ORANGE),
		LightEmission = 1,
		Size = NumberSequence.new(0.4),
		Lifetime = NumberRange.new(0.5, 0.9),
		Rate = 200,
		Speed = NumberRange.new(30, 60),
		SpreadAngle = Vector2.new(120, 120),
		Acceleration = Vector3.new(0, -50, 0),
	})

	makeLight(parent, RYU_HOT, 18, 7)
	quickFade(attach, 1.0)
end

function Presets.CursedChargeAura(parent: BasePart)
	local attach = ensureAttachment(parent)

	-- Slow upward-drifting flame plumes — Ryu visibly *charging*.
	makeEmitter(attach, {
		Texture = TEX.fire,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, RYU_HOT),
			ColorSequenceKeypoint.new(0.5, RYU_RED),
			ColorSequenceKeypoint.new(1, RYU_DEEP),
		}),
		LightEmission = 0.9,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 2),
			NumberSequenceKeypoint.new(1, 5),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.7, 1.1),
		Rate = 90,
		Speed = NumberRange.new(6, 12),
		SpreadAngle = Vector2.new(15, 15),
		Acceleration = Vector3.new(0, 4, 0),
	})

	-- Heat shimmer — wide, low-rate, almost-transparent.
	makeEmitter(attach, {
		Texture = TEX.smoke,
		Color = ColorSequence.new(RYU_ORANGE),
		LightEmission = 0.4,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 3),
			NumberSequenceKeypoint.new(1, 7),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.6),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(1.0, 1.6),
		Rate = 30,
		Speed = NumberRange.new(2, 5),
		SpreadAngle = Vector2.new(180, 180),
	})

	makeLight(parent, RYU_RED, 22, 5)
	-- Aura is gated to the buff duration in Animes.lua (durationSec = 8).
	quickFade(attach, 9)
end

function Presets.MaximumCursedDischarge(parent: BasePart)
	local attach = ensureAttachment(parent)

	-- Phase 1: ground-zero white flash.
	local flash = makeEmitter(attach, {
		Texture = TEX.flash,
		Color = ColorSequence.new(RYU_HOT),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 4),
			NumberSequenceKeypoint.new(1, 80),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.8, 1.2),
		Rate = 0,
		Speed = NumberRange.new(0, 0),
	})
	flash:Emit(1)

	-- Phase 2: roaring red plasma column.
	makeEmitter(attach, {
		Texture = TEX.fire,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, RYU_HOT),
			ColorSequenceKeypoint.new(0.5, RYU_RED),
			ColorSequenceKeypoint.new(1, RYU_DEEP),
		}),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 12),
			NumberSequenceKeypoint.new(1, 0.5),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(1.5, 2.5),
		Rate = 400,
		Speed = NumberRange.new(40, 70),
		SpreadAngle = Vector2.new(180, 180),
	})

	-- Phase 3: outward spark shower.
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(RYU_ORANGE),
		LightEmission = 1,
		Size = NumberSequence.new(0.8),
		Lifetime = NumberRange.new(1.0, 1.6),
		Rate = 800,
		Speed = NumberRange.new(60, 120),
		SpreadAngle = Vector2.new(180, 180),
		Acceleration = Vector3.new(0, -20, 0),
	})

	-- Phase 4: rising smoke plume that lingers.
	makeEmitter(attach, {
		Texture = TEX.smoke,
		Color = ColorSequence.new(Color3.fromRGB(40, 20, 20)),
		LightEmission = 0.1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 6),
			NumberSequenceKeypoint.new(1, 24),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.3),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(2, 4),
		Rate = 80,
		Speed = NumberRange.new(8, 14),
		SpreadAngle = Vector2.new(40, 40),
		Acceleration = Vector3.new(0, 6, 0),
	})

	makeLight(parent, RYU_RED, 90, 18)
	quickFade(attach, 6)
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
