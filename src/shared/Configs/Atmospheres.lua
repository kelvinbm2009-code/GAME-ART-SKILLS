--!strict
--[[
	Atmospheres — Per-biome Lighting / Atmosphere / Sky configuration. The
	BattlegroundService applies the matching profile when an arena is built;
	properties replicate automatically to all clients via the Lighting service.

	Schema (all fields optional — missing fields keep current values):
	  lighting       : table of Lighting properties to assign
	  atmosphere     : table of Atmosphere properties (creates one if absent)
	  sky            : table of Sky properties (creates one if absent)
	  postFXBaseline : passed to PostFXController:SetBaseline (client-side)
]]

local Atmospheres: { [string]: any } = {}

-- ─── KONOHA ──────────────────────────────────────────────────────────────────
Atmospheres.konoha = {
	lighting = {
		Brightness = 2.4,
		ClockTime = 13.5,
		ColorShift_Top = Color3.fromRGB(255, 240, 220),
		ColorShift_Bottom = Color3.fromRGB(190, 220, 255),
		Ambient = Color3.fromRGB(100, 110, 110),
		OutdoorAmbient = Color3.fromRGB(140, 150, 150),
		FogColor = Color3.fromRGB(190, 210, 220),
		FogStart = 200,
		FogEnd = 1500,
	},
	atmosphere = {
		Density = 0.32,
		Offset = 0.25,
		Color = Color3.fromRGB(199, 199, 199),
		Decay = Color3.fromRGB(106, 112, 125),
		Glare = 0.35,
		Haze = 1.4,
	},
	sky = {
		SkyboxBk = "rbxasset://textures/sky/sky512_bk.tex",
		SkyboxDn = "rbxasset://textures/sky/sky512_dn.tex",
		SkyboxFt = "rbxasset://textures/sky/sky512_ft.tex",
		SkyboxLf = "rbxasset://textures/sky/sky512_lf.tex",
		SkyboxRt = "rbxasset://textures/sky/sky512_rt.tex",
		SkyboxUp = "rbxasset://textures/sky/sky512_up.tex",
		StarCount = 0,
		SunAngularSize = 11,
		MoonAngularSize = 11,
	},
	postFXBaseline = {
		bloom = { Intensity = 0.8, Size = 28, Threshold = 0.85 },
		color = {
			Brightness = 0,
			Contrast = 0.08,
			Saturation = 0.08,
			TintColor = Color3.fromRGB(255, 252, 240),
		},
		chroma = { Intensity = 0.05 },
		dof = { FarIntensity = 0, FocusDistance = 100, InFocusRadius = 50, NearIntensity = 0 },
		sun = { Intensity = 0.18, Spread = 0.7 },
	},
}

-- ─── CULLED COLONY ───────────────────────────────────────────────────────────
-- Bruised cursed-energy red sky, heavy haze, low-key warm fog so the JJK
-- output VFX read against a brooding palette.
Atmospheres.culledColony = {
	lighting = {
		Brightness = 1.6,
		ClockTime = 17.5,
		ColorShift_Top = Color3.fromRGB(255, 110, 90),
		ColorShift_Bottom = Color3.fromRGB(200, 80, 70),
		Ambient = Color3.fromRGB(70, 40, 50),
		OutdoorAmbient = Color3.fromRGB(120, 70, 70),
		FogColor = Color3.fromRGB(120, 50, 60),
		FogStart = 80,
		FogEnd = 800,
	},
	atmosphere = {
		Density = 0.55,
		Offset = 0.4,
		Color = Color3.fromRGB(150, 80, 80),
		Decay = Color3.fromRGB(70, 28, 32),
		Glare = 0.95,
		Haze = 2.4,
	},
	sky = {
		SkyboxBk = "rbxassetid://2402875811",
		SkyboxDn = "rbxassetid://2402875811",
		SkyboxFt = "rbxassetid://2402875811",
		SkyboxLf = "rbxassetid://2402875811",
		SkyboxRt = "rbxassetid://2402875811",
		SkyboxUp = "rbxassetid://2402875811",
		StarCount = 0,
		SunAngularSize = 22,
		MoonAngularSize = 22,
	},
	postFXBaseline = {
		bloom = { Intensity = 1.2, Size = 36, Threshold = 0.7 },
		color = {
			Brightness = 0,
			Contrast = 0.18,
			Saturation = 0.12,
			TintColor = Color3.fromRGB(255, 220, 210),
		},
		chroma = { Intensity = 0.12 },
		dof = { FarIntensity = 0.18, FocusDistance = 80, InFocusRadius = 30, NearIntensity = 0 },
		sun = { Intensity = 0.4, Spread = 0.85 },
	},
}

return Atmospheres
