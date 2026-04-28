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

-- ─── COMBAT FEEDBACK (BLOCK / PARRY / DASH / STUN) ──────────────────────────
function Presets.BlockGuard(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.flash,
		Color = ColorSequence.new(Color3.fromRGB(180, 220, 255)),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.6),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.18, 0.28),
		Rate = 0,
		Speed = NumberRange.new(0, 0),
	}):Emit(8)
	makeLight(parent, Color3.fromRGB(140, 200, 255), 14, 4)
	quickFade(attach, 0.4)
end

function Presets.ParryFlash(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.flash,
		Color = ColorSequence.new(Color3.fromRGB(255, 255, 240)),
		LightEmission = 1,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 4),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.25, 0.35),
		Rate = 0,
		Speed = NumberRange.new(0, 0),
	}):Emit(1)
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(Color3.fromRGB(255, 245, 180)),
		LightEmission = 1,
		Size = NumberSequence.new(0.5),
		Transparency = NumberSequence.new(0.1),
		Lifetime = NumberRange.new(0.2, 0.4),
		Rate = 0,
		Speed = NumberRange.new(20, 40),
		SpreadAngle = Vector2.new(180, 180),
	}):Emit(36)
	makeLight(parent, Color3.fromRGB(255, 240, 180), 24, 8)
	quickFade(attach, 0.6)
end

function Presets.GuardBreak(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(Color3.fromRGB(255, 80, 80)),
		LightEmission = 1,
		Size = NumberSequence.new(0.6),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.3, 0.5),
		Rate = 0,
		Speed = NumberRange.new(15, 30),
		SpreadAngle = Vector2.new(180, 180),
	}):Emit(40)
	makeEmitter(attach, {
		Texture = TEX.smoke,
		Color = ColorSequence.new(Color3.fromRGB(120, 30, 30)),
		LightEmission = 0.2,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 3),
			NumberSequenceKeypoint.new(1, 6),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.4),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.6, 0.9),
		Rate = 0,
		Speed = NumberRange.new(0, 4),
	}):Emit(10)
	makeLight(parent, Color3.fromRGB(255, 100, 100), 16, 5)
	quickFade(attach, 0.9)
end

function Presets.DashTrail(parent: BasePart)
	local attach = ensureAttachment(parent)
	makeEmitter(attach, {
		Texture = TEX.soft,
		Color = ColorSequence.new(Color3.fromRGB(220, 240, 255)),
		LightEmission = 0.8,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.4),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.18, 0.28),
		Rate = 220,
		Speed = NumberRange.new(0, 4),
	})
	makeEmitter(attach, {
		Texture = TEX.spark,
		Color = ColorSequence.new(Color3.fromRGB(200, 230, 255)),
		LightEmission = 1,
		Size = NumberSequence.new(0.3),
		Transparency = NumberSequence.new(0.1),
		Lifetime = NumberRange.new(0.15, 0.25),
		Rate = 80,
		Speed = NumberRange.new(2, 8),
		SpreadAngle = Vector2.new(60, 60),
	})
	quickFade(attach, 0.4)
end

function Presets.StunRing(parent: BasePart)
	local attach = ensureAttachment(parent)
	-- Spinning yellow swirl above target.
	attach.Position = Vector3.new(0, 3.5, 0)
	makeEmitter(attach, {
		Texture = TEX.swirl,
		Color = ColorSequence.new(Color3.fromRGB(255, 230, 120)),
		LightEmission = 0.8,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.4),
			NumberSequenceKeypoint.new(1, 0.4),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.7, 1.0),
		Rate = 30,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-360, 360),
		Speed = NumberRange.new(0, 0),
	})
	quickFade(attach, 1.6)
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
