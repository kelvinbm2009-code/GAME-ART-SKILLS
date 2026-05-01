--!strict
--[[
	FXProfiles — Maps a skill's `vfxPreset` (or fxProfile, when provided) to a
	bundle of post-processing, camera, and impact effects. The VFXController
	reads this when SkillFired arrives and orchestrates the local-player FX.

	Each profile is OPTIONAL — a missing profile means "play the particle
	preset only, with no extra juice". This lets us add presets to the
	registry incrementally without breaking existing skills.

	Schema:
	  postFX  : ProfileEntry passed to PostFXController:Pulse
	  camera  : { shake, fov, hitStop, slowMo, kick }
	  impact  : { scorch, shockwave, debris, fissures, screenFlash }
	  origin  : "self" | "target"  -- where impact effects spawn
]]

local Profiles = {}

-- ─── RYU ISHIGORI ────────────────────────────────────────────────────────────
Profiles.CursedEnergyDischarge = {
	postFX = {
		bloom = { Intensity = 1.4, Size = 36, Threshold = 0.7 },
		color = {
			Saturation = 0.25,
			Contrast = 0.18,
			TintColor = Color3.fromRGB(255, 220, 200),
		},
		chroma = { Intensity = 0.4 },
		attack = 0.08,
		hold = 0.18,
		release = 0.4,
	},
	camera = { shake = 0.18, fov = 4, hitStop = 0.02 },
	impact = {
		scorch = { radius = 6, color = Color3.fromRGB(70, 30, 30), lifetime = 4 },
		shockwave = { startRadius = 0.5, endRadius = 12, color = Color3.fromRGB(255, 100, 60) },
	},
}

Profiles.GraniteBlast = {
	postFX = {
		bloom = { Intensity = 3.2, Size = 56, Threshold = 0.55 },
		color = {
			Saturation = 0.35,
			Contrast = 0.3,
			Brightness = 0.06,
			TintColor = Color3.fromRGB(255, 200, 170),
		},
		chroma = { Intensity = 0.7 },
		dof = { FarIntensity = 0.45, FocusDistance = 60, InFocusRadius = 18, NearIntensity = 0.1 },
		attack = 0.18,
		hold = 0.6,
		release = 0.7,
	},
	camera = { shake = 0.55, fov = 12, hitStop = 0.06, kick = { magnitude = 6 } },
	impact = {
		scorch = { radius = 14, color = Color3.fromRGB(80, 25, 18), lifetime = 8 },
		shockwave = { startRadius = 1, endRadius = 32, color = Color3.fromRGB(255, 110, 40), thickness = 0.6 },
		debris = { count = 18, speed = 90, color = Color3.fromRGB(120, 90, 70) },
		fissures = { count = 6, length = 14, color = Color3.fromRGB(255, 100, 50), lifetime = 6 },
	},
}

Profiles.HollowWickerBurst = {
	postFX = {
		bloom = { Intensity = 2.0, Size = 42, Threshold = 0.6 },
		color = {
			Saturation = 0.18,
			Contrast = 0.2,
			TintColor = Color3.fromRGB(255, 215, 200),
		},
		chroma = { Intensity = 0.3 },
		attack = 0.1,
		hold = 0.2,
		release = 0.5,
	},
	camera = { shake = 0.35, fov = 6, hitStop = 0.04 },
	impact = {
		scorch = { radius = 10, color = Color3.fromRGB(60, 25, 25), lifetime = 5 },
		shockwave = { startRadius = 1, endRadius = 22, color = Color3.fromRGB(255, 120, 70) },
		debris = { count = 8, speed = 50 },
	},
}

Profiles.BodySpikeShockwave = {
	postFX = {
		bloom = { Intensity = 2.6, Size = 46, Threshold = 0.6 },
		color = {
			Saturation = 0.3,
			Contrast = 0.28,
			TintColor = Color3.fromRGB(255, 210, 190),
		},
		chroma = { Intensity = 0.55 },
		attack = 0.1,
		hold = 0.18,
		release = 0.5,
	},
	camera = { shake = 0.5, fov = 9, hitStop = 0.07, kick = { magnitude = 4 } },
	impact = {
		scorch = { radius = 8, color = Color3.fromRGB(70, 30, 30), lifetime = 5 },
		shockwave = { startRadius = 1, endRadius = 18, color = Color3.fromRGB(255, 130, 80) },
		debris = { count = 14, speed = 70 },
	},
}

Profiles.CursedChargeAura = {
	postFX = {
		bloom = { Intensity = 2.0, Size = 50, Threshold = 0.6 },
		color = {
			Saturation = 0.2,
			Contrast = 0.18,
			TintColor = Color3.fromRGB(255, 200, 180),
		},
		chroma = { Intensity = 0.3 },
		attack = 0.45,
		hold = 7.0,
		release = 1.2,
	},
	camera = { shake = 0.25, fov = 6 },
	impact = {
		shockwave = { startRadius = 0.5, endRadius = 14, color = Color3.fromRGB(255, 130, 90) },
	},
}

Profiles.MaximumCursedDischarge = {
	postFX = {
		bloom = { Intensity = 4.5, Size = 72, Threshold = 0.4 },
		color = {
			Saturation = 0.45,
			Contrast = 0.4,
			Brightness = 0.12,
			TintColor = Color3.fromRGB(255, 180, 150),
		},
		chroma = { Intensity = 1.0 },
		dof = { FarIntensity = 0.6, FocusDistance = 35, InFocusRadius = 12, NearIntensity = 0.2 },
		sun = { Intensity = 0.5, Spread = 0.85 },
		attack = 0.3,
		hold = 1.2,
		release = 1.6,
	},
	camera = {
		shake = 1.0,
		fov = 22,
		hitStop = 0.18,
		slowMo = { duration = 0.7, fovZoom = 18 },
		kick = { magnitude = 10 },
	},
	impact = {
		scorch = { radius = 28, color = Color3.fromRGB(40, 14, 14), lifetime = 14 },
		shockwave = { startRadius = 2, endRadius = 60, color = Color3.fromRGB(255, 90, 40), thickness = 1.2 },
		debris = { count = 36, speed = 130, color = Color3.fromRGB(100, 70, 60) },
		fissures = { count = 12, length = 24, color = Color3.fromRGB(255, 90, 40), lifetime = 12 },
		screenFlash = { color = Color3.fromRGB(255, 200, 170), peakAlpha = 0.85, duration = 0.55 },
	},
}

-- ─── EXISTING JJK CURSED ENERGY (rework) ─────────────────────────────────────
Profiles.CrimsonSlash = {
	postFX = {
		bloom = { Intensity = 1.6, Size = 32, Threshold = 0.7 },
		color = {
			Saturation = 0.25,
			TintColor = Color3.fromRGB(255, 200, 200),
		},
		chroma = { Intensity = 0.35 },
		attack = 0.06,
		hold = 0.1,
		release = 0.32,
	},
	camera = { shake = 0.2, fov = 4 },
	impact = {
		shockwave = { startRadius = 0.5, endRadius = 9, color = Color3.fromRGB(220, 60, 60) },
	},
}

Profiles.HollowPurpleOrb = {
	postFX = {
		bloom = { Intensity = 3.5, Size = 60, Threshold = 0.5 },
		color = {
			Saturation = 0.4,
			Contrast = 0.32,
			Brightness = 0.08,
			TintColor = Color3.fromRGB(220, 180, 255),
		},
		chroma = { Intensity = 0.85 },
		dof = { FarIntensity = 0.5, FocusDistance = 45, InFocusRadius = 14 },
		attack = 0.22,
		hold = 0.7,
		release = 0.9,
	},
	camera = {
		shake = 0.7,
		fov = 14,
		hitStop = 0.1,
		kick = { magnitude = 8 },
	},
	impact = {
		scorch = { radius = 18, color = Color3.fromRGB(60, 30, 80), lifetime = 8 },
		shockwave = { startRadius = 1, endRadius = 40, color = Color3.fromRGB(180, 80, 255), thickness = 0.8 },
		debris = { count = 22, speed = 100, color = Color3.fromRGB(120, 80, 140) },
		fissures = { count = 8, length = 18, color = Color3.fromRGB(190, 100, 255), lifetime = 8 },
	},
}

Profiles.VoidBubble = {
	postFX = {
		bloom = { Intensity = 2.4, Size = 48, Threshold = 0.55 },
		color = {
			Saturation = -0.1,
			Contrast = 0.2,
			TintColor = Color3.fromRGB(220, 200, 255),
		},
		chroma = { Intensity = 0.5 },
		dof = { FarIntensity = 0.35, FocusDistance = 50, InFocusRadius = 20 },
		attack = 0.2,
		hold = 0.5,
		release = 0.8,
	},
	camera = { shake = 0.4, fov = 8 },
	impact = {
		shockwave = { startRadius = 1, endRadius = 28, color = Color3.fromRGB(180, 160, 230) },
	},
}

Profiles.ShockwavePunch = {
	postFX = {
		bloom = { Intensity = 1.2, Size = 30, Threshold = 0.75 },
		color = { Saturation = 0.2, TintColor = Color3.fromRGB(255, 230, 220) },
		chroma = { Intensity = 0.35 },
		attack = 0.05,
		hold = 0.08,
		release = 0.28,
	},
	camera = { shake = 0.3, fov = 6, hitStop = 0.05, kick = { magnitude = 3 } },
	impact = {
		shockwave = { startRadius = 0.5, endRadius = 14, color = Color3.fromRGB(255, 200, 180) },
		debris = { count = 6, speed = 50 },
	},
}

Profiles.DomainExpansion = {
	postFX = {
		bloom = { Intensity = 4.0, Size = 80, Threshold = 0.4 },
		color = {
			Saturation = 0.35,
			Contrast = 0.4,
			Brightness = 0.05,
			TintColor = Color3.fromRGB(180, 140, 220),
		},
		chroma = { Intensity = 0.9 },
		dof = { FarIntensity = 0.7, FocusDistance = 40, InFocusRadius = 12, NearIntensity = 0.2 },
		sun = { Intensity = 0.4, Spread = 0.9 },
		attack = 0.5,
		hold = 1.6,
		release = 1.8,
	},
	camera = {
		shake = 0.85,
		fov = 18,
		hitStop = 0.12,
		slowMo = { duration = 0.6, fovZoom = 14 },
	},
	impact = {
		shockwave = { startRadius = 1, endRadius = 50, color = Color3.fromRGB(160, 100, 255), thickness = 1.1 },
		fissures = { count = 10, length = 22, color = Color3.fromRGB(200, 130, 255), lifetime = 10 },
		screenFlash = { color = Color3.fromRGB(180, 140, 230), peakAlpha = 0.7, duration = 0.5 },
	},
}

-- ─── BLEACH (rework) ─────────────────────────────────────────────────────────
Profiles.CrescentSlash = {
	postFX = {
		bloom = { Intensity = 2.4, Size = 44, Threshold = 0.55 },
		color = {
			Saturation = 0.3,
			Contrast = 0.25,
			TintColor = Color3.fromRGB(255, 220, 230),
		},
		chroma = { Intensity = 0.55 },
		attack = 0.1,
		hold = 0.25,
		release = 0.55,
	},
	camera = { shake = 0.35, fov = 8, hitStop = 0.05 },
	impact = {
		scorch = { radius = 10, color = Color3.fromRGB(40, 20, 30), lifetime = 5 },
		shockwave = { startRadius = 1, endRadius = 24, color = Color3.fromRGB(80, 30, 60) },
	},
}

Profiles.BankaiAscension = {
	postFX = {
		bloom = { Intensity = 3.0, Size = 60, Threshold = 0.5 },
		color = {
			Saturation = 0.35,
			Contrast = 0.3,
			Brightness = 0.08,
			TintColor = Color3.fromRGB(255, 215, 230),
		},
		chroma = { Intensity = 0.7 },
		dof = { FarIntensity = 0.4, FocusDistance = 40, InFocusRadius = 18 },
		attack = 0.45,
		hold = 1.4,
		release = 1.0,
	},
	camera = {
		shake = 0.6,
		fov = 14,
		hitStop = 0.08,
		slowMo = { duration = 0.5, fovZoom = 10 },
	},
	impact = {
		shockwave = { startRadius = 1, endRadius = 32, color = Color3.fromRGB(255, 60, 90) },
		screenFlash = { color = Color3.fromRGB(255, 230, 230), peakAlpha = 0.5, duration = 0.4 },
	},
}

Profiles.FlashStep = {
	postFX = {
		bloom = { Intensity = 1.8, Size = 32, Threshold = 0.7 },
		color = { Brightness = 0.05, TintColor = Color3.fromRGB(255, 245, 245) },
		chroma = { Intensity = 0.35 },
		attack = 0.04,
		hold = 0.05,
		release = 0.25,
	},
	camera = { shake = 0.1, fov = -3 },
}

Profiles.CeroBeam = {
	postFX = {
		bloom = { Intensity = 3.0, Size = 56, Threshold = 0.5 },
		color = {
			Saturation = 0.35,
			Contrast = 0.28,
			Brightness = 0.06,
			TintColor = Color3.fromRGB(255, 200, 230),
		},
		chroma = { Intensity = 0.7 },
		dof = { FarIntensity = 0.45, FocusDistance = 45, InFocusRadius = 16 },
		attack = 0.22,
		hold = 0.8,
		release = 0.9,
	},
	camera = {
		shake = 0.7,
		fov = 13,
		hitStop = 0.1,
		kick = { magnitude = 6 },
	},
	impact = {
		shockwave = { startRadius = 1, endRadius = 36, color = Color3.fromRGB(255, 60, 120), thickness = 0.9 },
		debris = { count = 16, speed = 90 },
		fissures = { count = 6, length = 16, color = Color3.fromRGB(255, 80, 130), lifetime = 8 },
	},
}

Profiles.HollowAura = {
	postFX = {
		bloom = { Intensity = 2.2, Size = 44, Threshold = 0.6 },
		color = {
			Saturation = 0.32,
			Contrast = 0.22,
			Brightness = -0.02,
			TintColor = Color3.fromRGB(255, 180, 200),
		},
		chroma = { Intensity = 0.45 },
		attack = 0.4,
		hold = 4.0,
		release = 1.0,
	},
	camera = { shake = 0.3, fov = 7 },
	impact = {
		shockwave = { startRadius = 0.5, endRadius = 14, color = Color3.fromRGB(220, 60, 90) },
	},
}

-- ─── NARUTO (rework) ─────────────────────────────────────────────────────────
Profiles.RasenganOrb = {
	postFX = {
		bloom = { Intensity = 1.4, Size = 32, Threshold = 0.7 },
		color = { Saturation = 0.18, TintColor = Color3.fromRGB(220, 240, 255) },
		chroma = { Intensity = 0.3 },
		attack = 0.08,
		hold = 0.12,
		release = 0.4,
	},
	camera = { shake = 0.18, fov = 3 },
}

Profiles.LightningStream = {
	postFX = {
		bloom = { Intensity = 2.6, Size = 50, Threshold = 0.55 },
		color = {
			Saturation = 0.3,
			Contrast = 0.28,
			Brightness = 0.06,
			TintColor = Color3.fromRGB(220, 230, 255),
		},
		chroma = { Intensity = 0.6 },
		attack = 0.1,
		hold = 0.3,
		release = 0.55,
	},
	camera = {
		shake = 0.5,
		fov = 9,
		hitStop = 0.06,
		kick = { magnitude = 4 },
	},
	impact = {
		scorch = { radius = 8, color = Color3.fromRGB(40, 50, 80), lifetime = 5 },
		shockwave = { startRadius = 0.5, endRadius = 18, color = Color3.fromRGB(180, 220, 255) },
		fissures = { count = 5, length = 12, color = Color3.fromRGB(180, 220, 255), lifetime = 6 },
	},
}

Profiles.KamuiPortal = {
	postFX = {
		bloom = { Intensity = 2.2, Size = 46, Threshold = 0.55 },
		color = {
			Saturation = 0.35,
			Contrast = 0.25,
			TintColor = Color3.fromRGB(255, 200, 240),
		},
		chroma = { Intensity = 0.55 },
		dof = { FarIntensity = 0.35, FocusDistance = 35, InFocusRadius = 14 },
		attack = 0.18,
		hold = 0.4,
		release = 0.7,
	},
	camera = { shake = 0.3, fov = 6 },
	impact = {
		shockwave = { startRadius = 1, endRadius = 22, color = Color3.fromRGB(220, 100, 200) },
	},
}

Profiles.BlackFlame = {
	postFX = {
		bloom = { Intensity = 3.8, Size = 64, Threshold = 0.45 },
		color = {
			Saturation = 0.3,
			Contrast = 0.32,
			Brightness = 0.06,
			TintColor = Color3.fromRGB(255, 190, 160),
		},
		chroma = { Intensity = 0.75 },
		dof = { FarIntensity = 0.5, FocusDistance = 40, InFocusRadius = 14 },
		attack = 0.18,
		hold = 0.7,
		release = 0.9,
	},
	camera = {
		shake = 0.6,
		fov = 12,
		hitStop = 0.1,
		slowMo = { duration = 0.4, fovZoom = 12 },
	},
	impact = {
		scorch = { radius = 14, color = Color3.fromRGB(20, 10, 10), lifetime = 12 },
		fissures = { count = 8, length = 18, color = Color3.fromRGB(20, 0, 0), lifetime = 10 },
		screenFlash = { color = Color3.fromRGB(0, 0, 0), peakAlpha = 0.4, duration = 0.4 },
	},
}

Profiles.SusanooConstruct = {
	postFX = {
		bloom = { Intensity = 2.4, Size = 46, Threshold = 0.55 },
		color = {
			Saturation = 0.32,
			Contrast = 0.28,
			TintColor = Color3.fromRGB(255, 225, 200),
		},
		chroma = { Intensity = 0.55 },
		attack = 0.12,
		hold = 0.35,
		release = 0.65,
	},
	camera = { shake = 0.45, fov = 10, hitStop = 0.08, kick = { magnitude = 5 } },
	impact = {
		shockwave = { startRadius = 1, endRadius = 26, color = Color3.fromRGB(255, 130, 70) },
	},
}

-- ─── DBZ KI (rework) ─────────────────────────────────────────────────────────
Profiles.KamehamehaBeam = {
	postFX = {
		bloom = { Intensity = 3.4, Size = 60, Threshold = 0.5 },
		color = {
			Saturation = 0.35,
			Contrast = 0.3,
			Brightness = 0.08,
			TintColor = Color3.fromRGB(200, 230, 255),
		},
		chroma = { Intensity = 0.85 },
		dof = { FarIntensity = 0.55, FocusDistance = 50, InFocusRadius = 16 },
		attack = 0.25,
		hold = 0.9,
		release = 1.0,
	},
	camera = {
		shake = 0.85,
		fov = 16,
		hitStop = 0.12,
		slowMo = { duration = 0.5, fovZoom = 14 },
		kick = { magnitude = 8 },
	},
	impact = {
		scorch = { radius = 18, color = Color3.fromRGB(20, 50, 80), lifetime = 10 },
		shockwave = { startRadius = 1, endRadius = 44, color = Color3.fromRGB(120, 200, 255), thickness = 1.0 },
		debris = { count = 20, speed = 100 },
		fissures = { count = 8, length = 20, color = Color3.fromRGB(120, 200, 255), lifetime = 8 },
	},
}

Profiles.KaiokenAura = {
	postFX = {
		bloom = { Intensity = 2.6, Size = 50, Threshold = 0.55 },
		color = {
			Saturation = 0.4,
			Brightness = 0.06,
			TintColor = Color3.fromRGB(255, 245, 200),
		},
		chroma = { Intensity = 0.4 },
		attack = 0.4,
		hold = 4.0,
		release = 0.9,
	},
	camera = { shake = 0.35, fov = 8 },
	impact = {
		shockwave = { startRadius = 0.5, endRadius = 16, color = Color3.fromRGB(255, 245, 120) },
	},
}

Profiles.FinalFlashBeam = {
	postFX = {
		bloom = { Intensity = 4.0, Size = 70, Threshold = 0.45 },
		color = {
			Saturation = 0.4,
			Contrast = 0.35,
			Brightness = 0.1,
			TintColor = Color3.fromRGB(255, 240, 180),
		},
		chroma = { Intensity = 1.0 },
		dof = { FarIntensity = 0.6, FocusDistance = 55, InFocusRadius = 14, NearIntensity = 0.2 },
		sun = { Intensity = 0.5, Spread = 0.85 },
		attack = 0.3,
		hold = 1.0,
		release = 1.2,
	},
	camera = {
		shake = 1.0,
		fov = 18,
		hitStop = 0.15,
		slowMo = { duration = 0.6, fovZoom = 16 },
		kick = { magnitude = 10 },
	},
	impact = {
		scorch = { radius = 22, color = Color3.fromRGB(80, 60, 20), lifetime = 12 },
		shockwave = { startRadius = 1, endRadius = 56, color = Color3.fromRGB(255, 240, 100), thickness = 1.2 },
		debris = { count = 28, speed = 110 },
		fissures = { count = 10, length = 22, color = Color3.fromRGB(255, 240, 100), lifetime = 10 },
		screenFlash = { color = Color3.fromRGB(255, 250, 220), peakAlpha = 0.7, duration = 0.5 },
	},
}

Profiles.BlindingFlash = {
	postFX = {
		bloom = { Intensity = 5.0, Size = 80, Threshold = 0.3 },
		color = {
			Saturation = -0.4,
			Contrast = 0.4,
			Brightness = 0.25,
			TintColor = Color3.fromRGB(255, 255, 255),
		},
		chroma = { Intensity = 1.2 },
		attack = 0.05,
		hold = 0.2,
		release = 0.7,
	},
	camera = { shake = 0.5, fov = 6, hitStop = 0.08 },
	impact = {
		shockwave = { startRadius = 1, endRadius = 30, color = Color3.fromRGB(255, 255, 255) },
		screenFlash = { color = Color3.fromRGB(255, 255, 255), peakAlpha = 0.95, duration = 0.6 },
	},
}

Profiles.SpiritBomb = {
	postFX = {
		bloom = { Intensity = 3.6, Size = 64, Threshold = 0.5 },
		color = {
			Saturation = 0.35,
			Contrast = 0.28,
			Brightness = 0.06,
			TintColor = Color3.fromRGB(200, 230, 255),
		},
		chroma = { Intensity = 0.7 },
		dof = { FarIntensity = 0.5, FocusDistance = 50, InFocusRadius = 16 },
		attack = 0.5,
		hold = 2.0,
		release = 1.4,
	},
	camera = {
		shake = 0.7,
		fov = 14,
		hitStop = 0.12,
		slowMo = { duration = 0.6, fovZoom = 14 },
	},
	impact = {
		shockwave = { startRadius = 1, endRadius = 48, color = Color3.fromRGB(160, 220, 255), thickness = 1.0 },
		screenFlash = { color = Color3.fromRGB(220, 240, 255), peakAlpha = 0.7, duration = 0.5 },
		fissures = { count = 8, length = 18, color = Color3.fromRGB(160, 220, 255), lifetime = 8 },
	},
}

-- ─── ONE PIECE (rework) ──────────────────────────────────────────────────────
Profiles.FireFist = {
	postFX = {
		bloom = { Intensity = 1.4, Size = 30, Threshold = 0.7 },
		color = { Saturation = 0.18, TintColor = Color3.fromRGB(255, 230, 230) },
		chroma = { Intensity = 0.3 },
		attack = 0.05,
		hold = 0.1,
		release = 0.3,
	},
	camera = { shake = 0.22, fov = 4, hitStop = 0.04, kick = { magnitude = 3 } },
	impact = {
		shockwave = { startRadius = 0.5, endRadius = 12, color = Color3.fromRGB(255, 180, 180) },
	},
}

Profiles.FireBullets = {
	postFX = {
		bloom = { Intensity = 1.6, Size = 32, Threshold = 0.7 },
		color = { Saturation = 0.22, TintColor = Color3.fromRGB(255, 220, 180) },
		chroma = { Intensity = 0.35 },
		attack = 0.04,
		hold = 0.08,
		release = 0.28,
	},
	camera = { shake = 0.18, fov = 3, hitStop = 0.03 },
	impact = {
		shockwave = { startRadius = 0.4, endRadius = 8, color = Color3.fromRGB(255, 180, 60) },
	},
}

Profiles.HeatWave = {
	postFX = {
		bloom = { Intensity = 2.2, Size = 42, Threshold = 0.6 },
		color = { Saturation = 0.3, Contrast = 0.2, TintColor = Color3.fromRGB(255, 215, 200) },
		chroma = { Intensity = 0.5 },
		attack = 0.4,
		hold = 3.0,
		release = 0.8,
	},
	camera = { shake = 0.4, fov = 8 },
}

Profiles.FireRain = {
	postFX = {
		bloom = { Intensity = 2.6, Size = 50, Threshold = 0.55 },
		color = {
			Saturation = 0.32,
			Contrast = 0.22,
			Brightness = 0.04,
			TintColor = Color3.fromRGB(255, 200, 160),
		},
		chroma = { Intensity = 0.6 },
		attack = 0.4,
		hold = 4.0,
		release = 1.0,
	},
	camera = { shake = 0.45, fov = 7 },
	impact = {
		scorch = { radius = 12, color = Color3.fromRGB(60, 30, 20), lifetime = 10 },
		shockwave = { startRadius = 0.5, endRadius = 18, color = Color3.fromRGB(255, 140, 60) },
	},
}

Profiles.EnteiBlast = {
	postFX = {
		bloom = { Intensity = 3.2, Size = 56, Threshold = 0.5 },
		color = {
			Saturation = 0.4,
			Contrast = 0.35,
			Brightness = 0.04,
			TintColor = Color3.fromRGB(180, 160, 200),
		},
		chroma = { Intensity = 0.7 },
		dof = { FarIntensity = 0.5, FocusDistance = 50, InFocusRadius = 14 },
		attack = 0.3,
		hold = 1.2,
		release = 1.2,
	},
	camera = {
		shake = 0.6,
		fov = 12,
		hitStop = 0.1,
		slowMo = { duration = 0.4, fovZoom = 10 },
	},
	impact = {
		shockwave = { startRadius = 1, endRadius = 36, color = Color3.fromRGB(140, 120, 200) },
		screenFlash = { color = Color3.fromRGB(40, 20, 60), peakAlpha = 0.55, duration = 0.45 },
	},
}

return Profiles
