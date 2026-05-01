--!strict
--[[
	Animes — Power-set definitions.

	Each entry is a "spirit/fruit" the player can equip. Skills are validated by
	`FruitService` and consumed by `CombatController` for input bindings.

	Schema:
		name        : Display name
		anime       : Which anime it's from
		rarity      : "Common" | "Rare" | "Epic" | "Legendary" | "Mythic"
		element     : Drives VFX preset selection (see Constants.Elements)
		dropChance  : Weight 0..1 used by chest drops
		passive     : { description, statMods }
		skills      : array of skill definitions

	Skill schema:
		key         : Stable identifier (used for cooldown maps, telemetry)
		name        : Display name
		bind        : Which keybind slot (skill1..skill6 or "ult")
		cooldown    : Seconds
		energyCost  : Energy stat cost
		damage      : Base damage (server scales by level/mastery)
		range       : Studs
		hitboxShape : "Sphere" | "Box" | "Cone" | "Beam"
		hitboxSize  : Vector3 or number for sphere
		startupTime : Seconds before damage applies (animation windup)
		recoveryTime: Seconds locked into recovery (no other skill can fire)
		vfxPreset   : Key into VFX.Presets
		sfxId       : Roblox asset id (placeholder ids — replace with your own)
		animationId : Roblox asset id
		flags       : { ranged, projectile, beam, transformation, ultimate, areaOfEffect }
]]

local Constants = require(script.Parent.Parent.Constants)
local Elements = Constants.Elements

local Animes = {}

-- ─────────────────────────────────────────────────────────────────────────────
-- NARUTO — Sharingan / Lightning / Fire
-- ─────────────────────────────────────────────────────────────────────────────
Animes.sharingan = {
	name = "Sharingan",
	anime = "Naruto",
	rarity = "Legendary",
	element = Elements.Lightning,
	dropChance = 0.04,
	passive = {
		description = "+15% movement speed, +10% crit chance, predicts attacks (+0.05s i-frames after blocking)",
		statMods = { walkSpeed = 1.15, critChance = 0.10, blockIFrameBonus = 0.05 },
	},
	skills = {
		{
			key = "rasengan",
			name = "Rasengan",
			bind = "skill1",
			cooldown = 4,
			energyCost = 18,
			damage = 35,
			range = 14,
			hitboxShape = "Sphere",
			hitboxSize = 6,
			startupTime = 0.45,
			recoveryTime = 0.6,
			vfxPreset = "RasenganOrb",
			sfxId = "rbxassetid://9118823104",
			animationId = "rbxassetid://7095012408",
			flags = { areaOfEffect = true },
		},
		{
			key = "chidori",
			name = "Chidori",
			bind = "skill2",
			cooldown = 6,
			energyCost = 22,
			damage = 48,
			range = 18,
			hitboxShape = "Beam",
			hitboxSize = Vector3.new(4, 4, 18),
			startupTime = 0.6,
			recoveryTime = 0.7,
			vfxPreset = "LightningStream",
			sfxId = "rbxassetid://5466745807",
			animationId = "rbxassetid://7095020310",
			flags = { ranged = true },
		},
		{
			key = "amaterasu",
			name = "Amaterasu",
			bind = "skill3",
			cooldown = 12,
			energyCost = 38,
			damage = 28,
			range = 60,
			hitboxShape = "Sphere",
			hitboxSize = 8,
			startupTime = 0.9,
			recoveryTime = 0.5,
			vfxPreset = "BlackFlame",
			sfxId = "rbxassetid://5466976263",
			animationId = "rbxassetid://7095007441",
			flags = { ranged = true, projectile = true },
		},
		{
			key = "kamui",
			name = "Kamui Warp",
			bind = "skill4",
			cooldown = 18,
			energyCost = 30,
			damage = 0,
			range = 80,
			hitboxShape = "Sphere",
			hitboxSize = 4,
			startupTime = 0.3,
			recoveryTime = 0.4,
			vfxPreset = "KamuiPortal",
			sfxId = "rbxassetid://9112604376",
			animationId = "rbxassetid://7095004849",
			flags = { utility = true },
		},
		{
			key = "susanoo",
			name = "Susanoo",
			bind = "ult",
			cooldown = 90,
			energyCost = 80,
			damage = 18,
			range = 18,
			hitboxShape = "Sphere",
			hitboxSize = 12,
			startupTime = 1.6,
			recoveryTime = 1.0,
			vfxPreset = "SusanooConstruct",
			sfxId = "rbxassetid://5466701893",
			animationId = "rbxassetid://7095000937",
			flags = { transformation = true, ultimate = true, areaOfEffect = true },
		},
	},
}

-- ─────────────────────────────────────────────────────────────────────────────
-- BLEACH — Soul Reaper / Spirit
-- ─────────────────────────────────────────────────────────────────────────────
Animes.soulReaper = {
	name = "Soul Reaper",
	anime = "Bleach",
	rarity = "Legendary",
	element = Elements.Spirit,
	dropChance = 0.05,
	passive = {
		description = "Spirit pressure aura: nearby enemies move 8% slower. +12% damage to ragdolled foes.",
		statMods = { auraSlow = 0.08, ragdollDamageBonus = 0.12 },
	},
	skills = {
		{
			key = "getsugaTensho",
			name = "Getsuga Tensho",
			bind = "skill1",
			cooldown = 4,
			energyCost = 16,
			damage = 30,
			range = 50,
			hitboxShape = "Box",
			hitboxSize = Vector3.new(8, 14, 50),
			startupTime = 0.5,
			recoveryTime = 0.55,
			vfxPreset = "CrescentSlash",
			sfxId = "rbxassetid://7407028999",
			animationId = "rbxassetid://7099253015",
			flags = { ranged = true, projectile = true },
		},
		{
			key = "cero",
			name = "Hollow Cero",
			bind = "skill2",
			cooldown = 7,
			energyCost = 24,
			damage = 42,
			range = 80,
			hitboxShape = "Beam",
			hitboxSize = Vector3.new(6, 6, 80),
			startupTime = 0.85,
			recoveryTime = 0.9,
			vfxPreset = "CeroBeam",
			sfxId = "rbxassetid://1839685753",
			animationId = "rbxassetid://7099263032",
			flags = { ranged = true, beam = true },
		},
		{
			key = "hollowMask",
			name = "Hollow Mask",
			bind = "skill3",
			cooldown = 25,
			energyCost = 35,
			damage = 0,
			range = 0,
			hitboxShape = "Sphere",
			hitboxSize = 0,
			startupTime = 0.4,
			recoveryTime = 0.4,
			vfxPreset = "HollowAura",
			sfxId = "rbxassetid://1839685753",
			animationId = "rbxassetid://7099235381",
			flags = { transformation = true, buff = true },
		},
		{
			key = "shunpo",
			name = "Shunpo",
			bind = "skill4",
			cooldown = 5,
			energyCost = 12,
			damage = 0,
			range = 35,
			hitboxShape = "Sphere",
			hitboxSize = 3,
			startupTime = 0.05,
			recoveryTime = 0.15,
			vfxPreset = "FlashStep",
			sfxId = "rbxassetid://9112672715",
			animationId = "rbxassetid://7095007441",
			flags = { utility = true, dash = true },
		},
		{
			key = "bankai",
			name = "Bankai: Final Form",
			bind = "ult",
			cooldown = 110,
			energyCost = 90,
			damage = 80,
			range = 35,
			hitboxShape = "Sphere",
			hitboxSize = 28,
			startupTime = 1.8,
			recoveryTime = 1.4,
			vfxPreset = "BankaiAscension",
			sfxId = "rbxassetid://5985623829",
			animationId = "rbxassetid://7099251064",
			flags = { transformation = true, ultimate = true, areaOfEffect = true },
		},
	},
}

-- ─────────────────────────────────────────────────────────────────────────────
-- JUJUTSU KAISEN — Cursed Energy
-- ─────────────────────────────────────────────────────────────────────────────
Animes.cursedEnergy = {
	name = "Cursed Energy",
	anime = "Jujutsu Kaisen",
	rarity = "Mythic",
	element = Elements.Curse,
	dropChance = 0.025,
	passive = {
		description = "Build Cursed Charge on hit. At full charge, next M1 becomes a Black Flash (3x damage).",
		statMods = { blackFlashChance = 0.20, blackFlashMultiplier = 3.0 },
	},
	skills = {
		{
			key = "dismantle",
			name = "Dismantle",
			bind = "skill1",
			cooldown = 3,
			energyCost = 14,
			damage = 26,
			range = 30,
			hitboxShape = "Box",
			hitboxSize = Vector3.new(2, 14, 30),
			startupTime = 0.3,
			recoveryTime = 0.4,
			vfxPreset = "CrimsonSlash",
			sfxId = "rbxassetid://4499427861",
			animationId = "rbxassetid://7099253015",
			flags = { ranged = true },
		},
		{
			key = "hollowPurple",
			name = "Hollow Purple",
			bind = "skill2",
			cooldown = 14,
			energyCost = 40,
			damage = 70,
			range = 90,
			hitboxShape = "Beam",
			hitboxSize = Vector3.new(10, 10, 90),
			startupTime = 1.0,
			recoveryTime = 1.0,
			vfxPreset = "HollowPurpleOrb",
			sfxId = "rbxassetid://5466701893",
			animationId = "rbxassetid://7099263032",
			flags = { ranged = true, beam = true },
		},
		{
			key = "infiniteVoid",
			name = "Infinite Void",
			bind = "skill3",
			cooldown = 15,
			energyCost = 32,
			damage = 0,
			range = 22,
			hitboxShape = "Sphere",
			hitboxSize = 22,
			startupTime = 0.7,
			recoveryTime = 0.7,
			vfxPreset = "VoidBubble",
			sfxId = "rbxassetid://1839685753",
			animationId = "rbxassetid://7095000937",
			flags = { areaOfEffect = true, debuff = true },
		},
		{
			key = "maxOutput",
			name = "Maximum Output",
			bind = "skill4",
			cooldown = 9,
			energyCost = 28,
			damage = 50,
			range = 14,
			hitboxShape = "Sphere",
			hitboxSize = 9,
			startupTime = 0.55,
			recoveryTime = 0.7,
			vfxPreset = "ShockwavePunch",
			sfxId = "rbxassetid://5466745807",
			animationId = "rbxassetid://7099251064",
			flags = { areaOfEffect = true },
		},
		{
			key = "domainExpansion",
			name = "Domain Expansion",
			bind = "ult",
			cooldown = 120,
			energyCost = 95,
			damage = 100,
			range = 40,
			hitboxShape = "Sphere",
			hitboxSize = 40,
			startupTime = 2.2,
			recoveryTime = 1.8,
			vfxPreset = "DomainExpansion",
			sfxId = "rbxassetid://5985623829",
			animationId = "rbxassetid://7095004849",
			flags = { transformation = true, ultimate = true, areaOfEffect = true, sureHit = true },
		},
	},
}

-- ─────────────────────────────────────────────────────────────────────────────
-- JUJUTSU KAISEN — Ryu Ishigori (Cursed Energy Output Specialist)
--
-- Ryu's whole identity is *raw cursed energy output*. He has no fancy innate
-- technique — he simply has more cursed energy than anyone else and fires it
-- in a straight line. The kit reflects that: every offensive skill is a beam
-- or shockwave of pure cursed energy, charge stacks scale damage, and the
-- ultimate is a 360° release of his maximum output.
--
-- Skills are tuned for a Roblox Battlegrounds-style flow:
--   skill1 — fast, low-cost spammable poke
--   skill2 — long-range power beam (signature move, big windup, big damage)
--   skill3 — short-range AoE clear
--   skill4 — close-range empowered melee
--   skill5 — buff stance that builds output stacks
--   ult    — full-body discharge that wipes the arena
--
-- All skill keys begin with "ryu" so cooldowns and mastery never collide with
-- the generic JJK `cursedEnergy` kit above.
-- ─────────────────────────────────────────────────────────────────────────────
Animes.ryuIshigori = {
	name = "Ryu Ishigori",
	anime = "Jujutsu Kaisen",
	rarity = "Mythic",
	element = Elements.Curse,
	dropChance = 0.02,
	passive = {
		description = "Cursed Output: every hit grants 1 Output Stack (max 5). At 5 stacks, the next skill deals +60% damage and consumes all stacks. Energy regen +30%.",
		statMods = {
			energyRegenMult = 1.3,
			outputStackMax = 5,
			outputStackBonus = 0.6,
		},
	},
	skills = {
		{
			key = "ryuDischarge",
			name = "Cursed Energy Discharge",
			bind = "skill1",
			cooldown = 2.2,
			energyCost = 12,
			damage = 22,
			range = 70,
			hitboxShape = "Beam",
			hitboxSize = Vector3.new(4, 4, 70),
			startupTime = 0.25,
			recoveryTime = 0.45,
			vfxPreset = "CursedEnergyDischarge",
			sfxId = "rbxassetid://5466745807",
			animationId = "rbxassetid://7099263032",
			flags = { ranged = true, beam = true },
		},
		{
			key = "ryuGraniteBlast",
			name = "Granite Blast",
			bind = "skill2",
			cooldown = 11,
			energyCost = 42,
			damage = 95,
			range = 140,
			hitboxShape = "Beam",
			hitboxSize = Vector3.new(16, 16, 140),
			startupTime = 1.2,
			recoveryTime = 1.1,
			vfxPreset = "GraniteBlast",
			sfxId = "rbxassetid://5985623829",
			animationId = "rbxassetid://7099263032",
			flags = { ranged = true, beam = true, charge = true },
		},
		{
			key = "ryuHollowWicker",
			name = "Hollow Wicker Basket",
			bind = "skill3",
			cooldown = 7,
			energyCost = 26,
			damage = 38,
			range = 22,
			hitboxShape = "Sphere",
			hitboxSize = 22,
			startupTime = 0.5,
			recoveryTime = 0.7,
			vfxPreset = "HollowWickerBurst",
			sfxId = "rbxassetid://5466701893",
			animationId = "rbxassetid://7099251064",
			flags = { areaOfEffect = true },
		},
		{
			key = "ryuBodySpike",
			name = "Maximum Output: Body Spike",
			bind = "skill4",
			cooldown = 5,
			energyCost = 20,
			damage = 44,
			range = 12,
			hitboxShape = "Sphere",
			hitboxSize = 9,
			startupTime = 0.35,
			recoveryTime = 0.55,
			vfxPreset = "BodySpikeShockwave",
			sfxId = "rbxassetid://5466976263",
			animationId = "rbxassetid://7099251064",
			flags = { areaOfEffect = true, consumesStacks = true },
		},
		{
			key = "ryuChargeStance",
			name = "Cursed Charge Stance",
			bind = "skill5",
			cooldown = 22,
			energyCost = 25,
			damage = 0,
			range = 0,
			hitboxShape = "Sphere",
			hitboxSize = 0,
			startupTime = 0.3,
			recoveryTime = 0.3,
			vfxPreset = "CursedChargeAura",
			sfxId = "rbxassetid://5466701893",
			animationId = "rbxassetid://7099235381",
			flags = { transformation = true, buff = true, durationSec = 8 },
		},
		{
			key = "ryuMaxOutput",
			name = "Maximum Cursed Energy Output",
			bind = "ult",
			cooldown = 110,
			energyCost = 90,
			damage = 140,
			range = 50,
			hitboxShape = "Sphere",
			hitboxSize = 50,
			startupTime = 1.8,
			recoveryTime = 1.6,
			vfxPreset = "MaximumCursedDischarge",
			sfxId = "rbxassetid://5985623829",
			animationId = "rbxassetid://7095000937",
			flags = { ultimate = true, areaOfEffect = true, knockback = true },
		},
	},
}

-- ─────────────────────────────────────────────────────────────────────────────
-- DRAGON BALL Z — Ki Energy
-- ─────────────────────────────────────────────────────────────────────────────
Animes.kiEnergy = {
	name = "Ki Warrior",
	anime = "Dragon Ball Z",
	rarity = "Epic",
	element = Elements.Energy,
	dropChance = 0.06,
	passive = {
		description = "Flight unlocked. Ki regenerates 50% faster while charging (hold C).",
		statMods = { canFly = true, kiChargeMult = 1.5 },
	},
	skills = {
		{
			key = "kamehameha",
			name = "Kamehameha",
			bind = "skill1",
			cooldown = 6,
			energyCost = 28,
			damage = 55,
			range = 100,
			hitboxShape = "Beam",
			hitboxSize = Vector3.new(10, 10, 100),
			startupTime = 1.2,
			recoveryTime = 1.0,
			vfxPreset = "KamehamehaBeam",
			sfxId = "rbxassetid://1839685753",
			animationId = "rbxassetid://7099263032",
			flags = { ranged = true, beam = true, charge = true },
		},
		{
			key = "kaioken",
			name = "Kaioken x10",
			bind = "skill2",
			cooldown = 30,
			energyCost = 30,
			damage = 0,
			range = 0,
			hitboxShape = "Sphere",
			hitboxSize = 0,
			startupTime = 0.3,
			recoveryTime = 0.3,
			vfxPreset = "KaiokenAura",
			sfxId = "rbxassetid://5466701893",
			animationId = "rbxassetid://7099235381",
			flags = { transformation = true, buff = true },
		},
		{
			key = "finalFlash",
			name = "Final Flash",
			bind = "skill3",
			cooldown = 16,
			energyCost = 50,
			damage = 90,
			range = 130,
			hitboxShape = "Beam",
			hitboxSize = Vector3.new(14, 14, 130),
			startupTime = 1.8,
			recoveryTime = 1.4,
			vfxPreset = "FinalFlashBeam",
			sfxId = "rbxassetid://5466745807",
			animationId = "rbxassetid://7099263032",
			flags = { ranged = true, beam = true, charge = true },
		},
		{
			key = "solarFlare",
			name = "Solar Flare",
			bind = "skill4",
			cooldown = 25,
			energyCost = 22,
			damage = 0,
			range = 30,
			hitboxShape = "Sphere",
			hitboxSize = 30,
			startupTime = 0.4,
			recoveryTime = 0.4,
			vfxPreset = "BlindingFlash",
			sfxId = "rbxassetid://9112604376",
			animationId = "rbxassetid://7095004849",
			flags = { areaOfEffect = true, debuff = true },
		},
		{
			key = "spiritBomb",
			name = "Spirit Bomb",
			bind = "ult",
			cooldown = 100,
			energyCost = 85,
			damage = 130,
			range = 60,
			hitboxShape = "Sphere",
			hitboxSize = 30,
			startupTime = 3.5,
			recoveryTime = 1.2,
			vfxPreset = "SpiritBomb",
			sfxId = "rbxassetid://5985623829",
			animationId = "rbxassetid://7095000937",
			flags = { ranged = true, projectile = true, ultimate = true, areaOfEffect = true, charge = true },
		},
	},
}

-- ─────────────────────────────────────────────────────────────────────────────
-- ONE PIECE — Mera Mera no Mi (Fire fruit)
-- ─────────────────────────────────────────────────────────────────────────────
Animes.meraMeraNoMi = {
	name = "Mera Mera no Mi",
	anime = "One Piece",
	rarity = "Legendary",
	element = Elements.Fire,
	dropChance = 0.05,
	passive = {
		description = "Logia: 25% chance to ignore physical attacks. Burn aura damages nearby enemies.",
		statMods = { logiaImmunityChance = 0.25, burnAuraDPS = 4 },
	},
	skills = {
		{
			key = "hiken",
			name = "Hiken (Fire Fist)",
			bind = "skill1",
			cooldown = 4,
			energyCost = 18,
			damage = 38,
			range = 40,
			hitboxShape = "Box",
			hitboxSize = Vector3.new(8, 8, 40),
			startupTime = 0.5,
			recoveryTime = 0.6,
			vfxPreset = "FireFist",
			sfxId = "rbxassetid://1839685753",
			animationId = "rbxassetid://7099253015",
			flags = { ranged = true, projectile = true },
		},
		{
			key = "higan",
			name = "Higan (Fire Bullets)",
			bind = "skill2",
			cooldown = 5,
			energyCost = 14,
			damage = 12,
			range = 70,
			hitboxShape = "Sphere",
			hitboxSize = 2,
			startupTime = 0.2,
			recoveryTime = 0.4,
			vfxPreset = "FireBullets",
			sfxId = "rbxassetid://4499427861",
			animationId = "rbxassetid://7099263032",
			flags = { ranged = true, projectile = true, multiHit = 8 },
		},
		{
			key = "kagero",
			name = "Kagero (Heat Haze)",
			bind = "skill3",
			cooldown = 7,
			energyCost = 22,
			damage = 30,
			range = 25,
			hitboxShape = "Cone",
			hitboxSize = Vector3.new(20, 14, 25),
			startupTime = 0.45,
			recoveryTime = 0.5,
			vfxPreset = "HeatWave",
			sfxId = "rbxassetid://5466976263",
			animationId = "rbxassetid://7099251064",
			flags = { ranged = true, areaOfEffect = true },
		},
		{
			key = "enkai",
			name = "Enkai (Fire Garden)",
			bind = "skill4",
			cooldown = 18,
			energyCost = 45,
			damage = 60,
			range = 35,
			hitboxShape = "Sphere",
			hitboxSize = 35,
			startupTime = 1.0,
			recoveryTime = 1.0,
			vfxPreset = "FireRain",
			sfxId = "rbxassetid://5466745807",
			animationId = "rbxassetid://7095004849",
			flags = { areaOfEffect = true, dot = true },
		},
		{
			key = "daienkai",
			name = "Daienkai: Entei",
			bind = "ult",
			cooldown = 95,
			energyCost = 80,
			damage = 110,
			range = 80,
			hitboxShape = "Sphere",
			hitboxSize = 25,
			startupTime = 1.6,
			recoveryTime = 1.4,
			vfxPreset = "EnteiBlast",
			sfxId = "rbxassetid://5985623829",
			animationId = "rbxassetid://7095000937",
			flags = { ranged = true, projectile = true, ultimate = true, areaOfEffect = true },
		},
	},
}

-- ─────────────────────────────────────────────────────────────────────────────
-- API
-- ─────────────────────────────────────────────────────────────────────────────
local API = {}

API.Definitions = Animes

function API.getById(id: string)
	return Animes[id]
end

function API.getSkill(animeId: string, skillKey: string)
	local def = Animes[animeId]
	if not def then
		return nil
	end
	for _, s in ipairs(def.skills) do
		if s.key == skillKey then
			return s
		end
	end
	return nil
end

function API.list(): { string }
	local out = {}
	for id in pairs(Animes) do
		table.insert(out, id)
	end
	table.sort(out)
	return out
end

function API.weightedList(): { { value: string, weight: number } }
	local out = {}
	for id, def in pairs(Animes) do
		table.insert(out, { value = id, weight = def.dropChance })
	end
	return out
end

return API
