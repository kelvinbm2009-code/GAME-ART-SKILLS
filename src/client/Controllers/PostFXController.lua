--!strict
--[[
	PostFXController — Manages Lighting post-processing effects (Bloom,
	ColorCorrection, ChromaticAberration, DepthOfField, SunRays).

	Each effect is created once and lives forever in `Lighting`; we tween its
	properties to "pulse" the screen during skills/hits and tween back to the
	current biome baseline when the pulse ends.

	Profiles are passed in by key (see Configs/FXProfiles.lua). A profile
	describes the *peak* values the effect should reach during a pulse; the
	controller handles ease-in / ease-out automatically.

	Biome baselines (see Configs/Atmospheres.lua) are applied through
	:SetBaseline(profile) — typically called by BattlegroundService when a
	player enters an arena.
]]

local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local PostFXController = {}

local effects: {
	bloom: Bloom,
	color: ColorCorrectionEffect,
	chroma: ChromaticAberration,
	dof: DepthOfFieldEffect,
	sun: SunRaysEffect,
	atmos: Atmosphere?,
} =
	{} :: any

-- Sane "neutral" baseline. SetBaseline overrides this when the player enters
-- a battleground; ResetBaseline restores it.
local DEFAULT_BASELINE = {
	bloom = { Intensity = 0.4, Size = 24, Threshold = 0.95 },
	color = {
		Brightness = 0,
		Contrast = 0.05,
		Saturation = 0.05,
		TintColor = Color3.fromRGB(255, 255, 255),
	},
	chroma = { Intensity = 0 },
	dof = { FarIntensity = 0, FocusDistance = 100, InFocusRadius = 50, NearIntensity = 0 },
	sun = { Intensity = 0.05, Spread = 0.7 },
}

local currentBaseline = DEFAULT_BASELINE

local function applyImmediate(target: { [string]: any }, props: { [string]: any })
	for k, v in pairs(props) do
		(target :: any)[k] = v
	end
end

local function tweenTo(target: Instance, props: { [string]: any }, duration: number, style: Enum.EasingStyle?)
	local info = TweenInfo.new(duration, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(target, info, props):Play()
end

local function ensureEffects()
	local function ensure<T>(className: string, name: string): T
		local existing = Lighting:FindFirstChild(name)
		if existing and existing.ClassName == className then
			return existing :: any
		end
		local fx = Instance.new(className)
		fx.Name = name
		fx.Parent = Lighting
		return fx :: any
	end

	effects.bloom = ensure("BloomEffect", "PostFX_Bloom") :: any
	effects.color = ensure("ColorCorrectionEffect", "PostFX_Color") :: any
	effects.chroma = ensure("ChromaticAberration", "PostFX_Chroma") :: any
	effects.dof = ensure("DepthOfFieldEffect", "PostFX_DOF") :: any
	effects.sun = ensure("SunRaysEffect", "PostFX_Sun") :: any
end

local function applyBaseline(baseline: typeof(DEFAULT_BASELINE), duration: number)
	if duration <= 0 then
		applyImmediate(effects.bloom :: any, baseline.bloom)
		applyImmediate(effects.color :: any, baseline.color)
		applyImmediate(effects.chroma :: any, baseline.chroma)
		applyImmediate(effects.dof :: any, baseline.dof)
		applyImmediate(effects.sun :: any, baseline.sun)
	else
		tweenTo(effects.bloom, baseline.bloom, duration)
		tweenTo(effects.color, baseline.color, duration)
		tweenTo(effects.chroma, baseline.chroma, duration)
		tweenTo(effects.dof, baseline.dof, duration)
		tweenTo(effects.sun, baseline.sun, duration)
	end
end

function PostFXController:Init()
	ensureEffects()
	applyBaseline(DEFAULT_BASELINE, 0)
end

-- Apply a biome baseline (called by BattlegroundService on arena enter).
function PostFXController:SetBaseline(profile: typeof(DEFAULT_BASELINE), fadeSec: number?)
	currentBaseline = profile
	applyBaseline(profile, fadeSec or 1.2)
end

function PostFXController:ResetBaseline(fadeSec: number?)
	currentBaseline = DEFAULT_BASELINE
	applyBaseline(DEFAULT_BASELINE, fadeSec or 1.2)
end

-- Pulse: tween to peak values over `attack` seconds, hold for `hold` seconds,
-- then tween back to current baseline over `release` seconds.
function PostFXController:Pulse(profile: {
	bloom: { [string]: any }?,
	color: { [string]: any }?,
	chroma: { [string]: any }?,
	dof: { [string]: any }?,
	sun: { [string]: any }?,
	attack: number?,
	hold: number?,
	release: number?,
}): ()
	ensureEffects()
	local attack = profile.attack or 0.12
	local hold = profile.hold or 0.1
	local release = profile.release or 0.45

	if profile.bloom then
		tweenTo(effects.bloom, profile.bloom, attack)
	end
	if profile.color then
		tweenTo(effects.color, profile.color, attack)
	end
	if profile.chroma then
		tweenTo(effects.chroma, profile.chroma, attack)
	end
	if profile.dof then
		tweenTo(effects.dof, profile.dof, attack)
	end
	if profile.sun then
		tweenTo(effects.sun, profile.sun, attack)
	end

	task.delay(attack + hold, function()
		if profile.bloom then
			tweenTo(effects.bloom, currentBaseline.bloom, release)
		end
		if profile.color then
			tweenTo(effects.color, currentBaseline.color, release)
		end
		if profile.chroma then
			tweenTo(effects.chroma, currentBaseline.chroma, release)
		end
		if profile.dof then
			tweenTo(effects.dof, currentBaseline.dof, release)
		end
		if profile.sun then
			tweenTo(effects.sun, currentBaseline.sun, release)
		end
	end)
end

-- Quick helper for "white screen flash" used by big ults. Bypasses the
-- pulse/baseline machinery — drives ColorCorrection.Brightness directly.
function PostFXController:Flash(color: Color3, intensity: number, duration: number)
	ensureEffects()
	local original = {
		Brightness = (effects.color :: any).Brightness,
		TintColor = (effects.color :: any).TintColor,
	}
	tweenTo(effects.color, {
		Brightness = intensity,
		TintColor = color,
	}, 0.04, Enum.EasingStyle.Linear)
	task.delay(0.06, function()
		tweenTo(effects.color, original, duration)
	end)
end

return PostFXController
